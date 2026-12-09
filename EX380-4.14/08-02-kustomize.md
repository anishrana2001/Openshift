# 🚀 OpenShift Kustomize – Hands-on Lab

**Level:** Intermediate  
**Platform:** Red Hat OpenShift  
**Tools:** `oc`, Kustomize, YAML  
**Application:** Nginx  
**Lab Type:** Practical / Hands-on

---

## 🎯 Lab Objectives

By completing this lab, students will learn how to:

- Understand Kustomize Base and Overlay architecture.
- Create reusable Kubernetes manifests.
- Deploy applications in Development and Production environments.
- Customize application configurations using ConfigMap generators.
- Modify Deployment replicas using patches.
- Apply Kubernetes resources using `oc apply -k`.
- Expose applications using OpenShift Routes.

## 📁 Exercise 1 – Create the Lab Directory Structure

Create directories for Base, Development and Production configurations.

```bash
mkdir -p kustomize-lab/base
mkdir -p kustomize-lab/overlays/development
mkdir -p kustomize-lab/overlays/production
```

Navigate to the lab directory:

```bash
cd kustomize-lab
```

The directory structure will look like this:

```text
kustomize-lab/
├── base/
│
└── overlays/
    ├── development/
    │
    └── production/
```

## ⚙️ Exercise 2 – Create Base Kubernetes Resources

The Base directory contains common Kubernetes resources that can be reused across multiple environments.

### 2.1 Create Deployment

Create `base/deployment.yaml`:

```bash
cat << 'EOF' > base/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-app
  labels:
    app: nginx-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-app
  template:
    metadata:
      labels:
        app: nginx-app
    spec:
      containers:
        - name: nginx
          image: nginxinc/nginx-unprivileged
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: nginx-config
EOF
```

### 2.2 Create Service

Create `base/service.yaml`:

```bash
cat << 'EOF' > base/service.yaml
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
spec:
  selector:
    app: nginx-app
  ports:
    - port: 80
      targetPort: 8080
EOF
```

### 2.3 Create ConfigMap

Create `base/configmap.yaml`:

```bash
cat << 'EOF' > base/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
data:
  APP_ENV: base
  APP_MESSAGE: Welcome to Kustomize
EOF
```

### 2.4 Create Kustomization File

Create `base/kustomization.yaml`:

```bash
cat << 'EOF' > base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - deployment.yaml
  - service.yaml
  - configmap.yaml
EOF
```

### 2.5 Build the Base Configuration

Kustomize generates the combined Kubernetes manifests without deploying anything.

```bash
oc kustomize base/
```

**Expected result:** You should see the combined Deployment, Service and ConfigMap YAML resources.

### 2.6 Validate the Configuration

Validate the generated manifests:

```bash
oc apply -k base/ --dry-run=client
```

> 💡 **Note:** The dry-run command validates the resources without actually creating them. For server-side validation against the OpenShift API, you can also use `--dry-run=server`.

---

## 🧪 Exercise 3 – Create Development Overlay

The Development overlay customizes the Base configuration for the Development environment.

### 3.1 Create Deployment Patch

Create `overlays/development/deployment-patch.yaml`:

```bash
cat << 'EOF' > overlays/development/deployment-patch.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-app
spec:
  replicas: 2
EOF
```

### 3.2 Create Development Kustomization File

Create `overlays/development/kustomization.yaml`:

```bash
cat << 'EOF' > overlays/development/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: kustomize-dev

resources:
  - ../../base

namePrefix: dev-

labels:
  - pairs:
      environment: development

configMapGenerator:
  - name: nginx-config
    behavior: merge
    literals:
      - APP_ENV=development
      - APP_MESSAGE=Development Environment

patches:
  - path: deployment-patch.yaml
EOF
```

### 3.3 Build Development Configuration

Build the Development manifests:

```bash
oc kustomize overlays/development/
```

Observe the following changes:

- Resource names receive the `dev-` prefix.
- Namespace is set to `kustomize-dev`.
- Environment label is set to `development`.
- ConfigMap values are customized.
- Deployment replicas will change to 2.

### 3.4 Create Development Project

Create the OpenShift project:

```bash
oc new-project kustomize-dev
```

### 3.5 Deploy Development Application

Deploy all resources using Kustomize:

```bash
oc apply -k overlays/development/
```

### 3.6 Verify Development Deployment

Check the deployed resources:

```bash
oc get all -n kustomize-dev
```

Check ConfigMaps:

```bash
oc get configmap -n kustomize-dev
```

Check Deployment:

```bash
oc get deployment -n kustomize-dev
```

Check Pods:

```bash
oc get pods -n kustomize-dev
```

---

## 🏭 Exercise 4 – Create Production Overlay

The Production overlay reuses the same Base resources but applies different configurations.

### 4.1 Create Production Deployment Patch

Create `overlays/production/deployment-patch.yaml`:

```bash
cat << 'EOF' > overlays/production/deployment-patch.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-app
spec:
  replicas: 3
EOF
```

### 4.2 Create Production Kustomization File

Create `overlays/production/kustomization.yaml`:

```bash
cat << 'EOF' > overlays/production/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: kustomize-prod

resources:
  - ../../base

namePrefix: prod-

labels:
  - pairs:
      environment: production

configMapGenerator:
  - name: nginx-config
    behavior: merge
    literals:
      - APP_ENV=production
      - APP_MESSAGE=Production Environment

patches:
  - path: deployment-patch.yaml
EOF
```

### 4.3 Build Production Configuration

```bash
oc kustomize overlays/production/
```

Observe the differences between Development and Production configurations.

| Configuration | Development | Production |
|---|---|---|
| Namespace | kustomize-dev | kustomize-prod |
| Resource Prefix | dev- | prod- |
| Replicas | 1 | 3 |
| Environment | development | production |
| ConfigMap | Development | Production |

### 4.4 Create Production Project

```bash
oc new-project kustomize-prod
```

### 4.5 Deploy Production Application

```bash
oc apply -k overlays/production/
```

### 4.6 Verify Production Deployment

```bash
oc get all -n kustomize-prod

oc get deployment -n kustomize-prod

oc get pods -n kustomize-prod

oc get configmap -n kustomize-prod
```

**Expected result:** The Production Deployment should have three replicas.

---

## 🌐 Exercise 5 – Expose Applications Using OpenShift Routes

OpenShift Routes allow external clients to access applications running inside the cluster.

### 5.1 Expose Development Application

```bash
oc expose svc/dev-nginx-service -n kustomize-dev
```

### 5.2 Expose Production Application

```bash
oc expose svc/prod-nginx-service -n kustomize-prod
```

### 5.3 Verify Routes

```bash
oc get routes -A
```

### 5.4 Access Development Application

```bash
curl http://$(oc get route dev-nginx-service \
  -n kustomize-dev \
  -o jsonpath='{.spec.host}')
```

### 5.5 Access Production Application

```bash
curl http://$(oc get route prod-nginx-service \
  -n kustomize-prod \
  -o jsonpath='{.spec.host}')
```

**Expected result:** Both applications should be accessible through their respective OpenShift Routes.

---

## 🔍 Exercise 6 – Compare Base and Overlays

Review the architecture created during this lab.

```
cd ..
```
```
tree kustomize-lab/
```

```text
kustomize-lab/
│
├── base/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── configmap.yaml
│   └── kustomization.yaml
│
└── overlays/
    │
    ├── development/
    │   ├── deployment-patch.yaml
    │   └── kustomization.yaml
    │
    └── production/
        ├── deployment-patch.yaml
        └── kustomization.yaml
```

### Key Concepts

| Component | Purpose |
|---|---|
| Base | Contains reusable Kubernetes manifests |
| Overlay | Customizes Base for a specific environment |
| Kustomization.yaml | Defines resources and customization rules |
| namePrefix | Adds prefixes to resource names |
| commonLabels | Adds common labels to resources |
| configMapGenerator | Generates or customizes ConfigMaps |
| patches | Modifies existing Kubernetes resources |
| oc kustomize | Builds Kustomize manifests |
| oc apply -k | Applies Kustomize configurations |

---

## 📝 Exercise 7 – Student Challenges

Complete the following tasks independently:

1. Change the Development replica count from 1 to 2.
2. Change the Production replica count from 3 to 5.
3. Add a new environment variable to the Base ConfigMap.
4. Override the ConfigMap message in Development.
5. Override the ConfigMap message in Production.
6. Change the application image in the Production overlay.
7. Add a new label called `team: devops`.
8. Explain the difference between `oc apply -f` and `oc apply -k`.
9. Explain why Base and Overlay configurations are useful in DevOps.
10. Deploy the same application into a new Testing environment.

---

## 🧹 Exercise 8 – Lab Cleanup

After completing the lab, remove the OpenShift projects:

```bash
oc delete project kustomize-dev
oc delete project kustomize-prod
rm -rf kustomize-lab/
```

Verify:

```bash
oc get projects
```

---

## 🎓 Lab Completion Checklist

- [ ] Created Base directory and Kubernetes resources.
- [ ] Created Base kustomization.yaml.
- [ ] Built Base configuration using `oc kustomize`.
- [ ] Created Development overlay.
- [ ] Deployed Development application.
- [ ] Created Production overlay.
- [ ] Deployed Production application.
- [ ] Verified Deployment replicas.
- [ ] Exposed applications using OpenShift Routes.
- [ ] Accessed applications using curl.
- [ ] Completed student challenges.

**Congratulations! You have successfully completed the OpenShift Kustomize Base and Overlay lab.**

---

**🚀 DevOps-Wala | Learn. Practice. Automate.**
