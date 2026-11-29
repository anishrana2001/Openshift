# **Kustomize in OpenShift – Complete Beginner-to-Architect Explanation**

Let's understand Kustomize from an OpenShift Architect's perspective, starting with the basics and then moving towards practical enterprise use cases.

## **1. What is Kustomize?**

**Kustomize is a Kubernetes configuration management tool that allows you to customize Kubernetes YAML files for different environments without modifying the original/base YAML files.**

In simple words:

Imagine you have one application that needs to run in three environments:

- Development
- Testing / UAT
- Production

The application is the same, but some configurations are different:

| Configuration        | Dev             | UAT             | Production      |
| -------------------- | --------------- | --------------- | --------------- |
| Application replicas | 1               | 2               | 5               |
| Memory limit         | 512Mi           | 1Gi             | 2Gi             |
| Application URL      | dev.example.com | uat.example.com | app.example.com |
| Log level            | DEBUG           | INFO            | ERROR           |
| Namespace            | app-dev         | app-uat         | app-prod        |

Without Kustomize, you might maintain three separate sets of YAML files.

This creates problems:

- YAML duplication.
- Configuration inconsistencies.
- Difficult maintenance.
- Higher risk of deploying incorrect configurations.
- Changes need to be repeated across environments.

**Kustomize solves this problem by allowing you to maintain common YAML configurations once and apply environment-specific customizations separately.**

**The basic Kustomize concept**

**BASE CONFIGURATION**

Common Kubernetes YAML files

Deployment · Service · ConfigMap

Kustomize customizations

**DEV**

1 replica

DEBUG

**UAT**

2 replicas

INFO

**PROD**

5 replicas

ERROR

One common application definition, customized for three environments.

## **2. Why do we use Kustomize?**

The primary reason is to manage Kubernetes manifests efficiently across multiple environments.

Consider a real enterprise application running on OpenShift.

Suppose your organization has 20 microservices, each deployed in Dev, UAT and Production.

Without a configuration management approach, you could end up maintaining 60 different Deployment YAML files.

If you need to change a common container image setting, you may need to update many files.

With Kustomize:

1. Maintain common application configurations in a Base directory.
2. Create separate overlays for Dev, UAT and Production.
3. Customize only the values that differ.
4. Generate the final Kubernetes YAML dynamically.
5. Deploy the generated configuration to the appropriate OpenShift cluster or namespace.

### **Major benefits**

| Benefit                | Explanation                                     |
| ---------------------- | ----------------------------------------------- |
| Reusability            | Reuse common YAML files.                        |
| Less duplication       | Avoid maintaining separate complete manifests.  |
| Environment management | Customize Dev, UAT and Production.              |
| Consistency            | Keep common application configurations aligned. |
| Version control        | Store Base and Overlays in Git.                 |
| CI/CD integration      | Generate manifests during deployment pipelines. |
| Maintainability        | Update common configurations centrally.         |

## **3. Understanding Base and Overlay – The most important concept**

If you understand Base and Overlay, you understand approximately 70% of practical Kustomize usage.

### **A. What is Base?**

Base is the common configuration of your application.

For example, your application needs:

- Deployment
- Service
- ConfigMap

These resources are defined once and maintained in the Base directory.

### **B. What is Overlay?**

Overlay is an environment-specific customization of the Base.

For example:

- Dev Overlay: 1 replica, lower resource limits.
- UAT Overlay: 2 replicas, moderate resource limits.
- Production Overlay: 5 replicas, higher resource limits.

The Base remains unchanged. Kustomize combines Base and Overlay to produce the final YAML.

### **C. Typical directory structure**

Here is how I would organize a small OpenShift application repository:

```
my-application/
│
├── base/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── configmap.yaml
│   └── kustomization.yaml
│
└── overlays/
    │
    ├── dev/
    │   ├── kustomization.yaml
    │   └── replica-patch.yaml
    │
    ├── uat/
    │   ├── kustomization.yaml
    │   └── replica-patch.yaml
    │
    └── prod/
        ├── kustomization.yaml
        └── replica-patch.yaml
```

This is a commonly used Base/Overlay repository pattern.

## **4. Practical example – Deploy an application using Kustomize**

Let's perform a practical exercise as if we were deploying an application on OpenShift.

Our application name is `payment-service`.

### **Step 1: Create the Base Deployment**

File: `base/deployment.yaml`

```
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-service
spec:
  replicas: 1
  selector:
    matchLabels:
      app: payment-service
  template:
    metadata:
      labels:
        app: payment-service
    spec:
      containers:
        - name: payment-service
          image: nginx:1.27
          ports:
            - containerPort: 80
          resources:
            requests:
              memory: "128Mi"
              cpu: "100m"
            limits:
              memory: "512Mi"
              cpu: "500m"
```

This is our common Deployment configuration.

Notice that we have specified one replica and the default resource requirements.

### **Step 2: Create the Base Service**

File: `base/service.yaml`

```
apiVersion: v1
kind: Service
metadata:
  name: payment-service
spec:
  selector:
    app: payment-service
  ports:
    - port: 80
      targetPort: 80
  type: ClusterIP
```

This Service allows other applications inside the cluster to communicate with our payment service.

### **Step 3: Create the Base Kustomization file**

File: `base/kustomization.yaml`

```
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - deployment.yaml
  - service.yaml
```

**What is happening here?**

We are telling Kustomize:

"Take deployment.yaml and service.yaml, combine them, and treat them as one application configuration."

### **Step 4: Create the Development Overlay**

File: `overlays/dev/kustomization.yaml`

```
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - ../../base

namespace: payment-dev

replicas:
  - name: payment-service
    count: 1
```

This overlay reuses the Base and applies the Dev namespace and replica configuration.

### **Step 5: Create the Production Overlay**

File: `overlays/prod/kustomization.yaml`

```
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - ../../base

namespace: payment-prod

replicas:
  - name: payment-service
    count: 5

images:
  - name: nginx
    newName: nginx
    newTag: "1.28"
```

Now, production has:

- Namespace: payment-prod
- Replicas: 5
- Container image: nginx:1.28

Notice something important: We have not changed the original Deployment YAML.

### **Step 6: Generate the final YAML**

To generate the Dev configuration:

```
oc kustomize overlays/dev
```

To generate the Production configuration:

```
oc kustomize overlays/prod
```

Kustomize combines the Base and the selected Overlay and generates the final Kubernetes YAML.

### **Step 7: Deploy to OpenShift**

First, make sure the target project exists and you are connected to the correct cluster.

```
oc project payment-dev
```

Then deploy:

```
oc apply -k overlays/dev
```

For Production:

```
oc project payment-prod
oc apply -k overlays/prod
```

You can check the deployment:

```
oc get deployments
oc get pods
oc get svc
```

**Architect's observation:** One common Base can serve multiple environments without maintaining multiple copies of the Deployment and Service definitions.

Kustomize officially supports resource composition, patches, image customization, namespace customization and generated ConfigMaps/Secrets.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://kubernetes.io\&sz=32)

Kubernetes+1



## **5. When should we use Kustomize in OpenShift?**

Here are six practical enterprise scenarios.

| Scenario              | How Kustomize helps                                        |
| --------------------- | ---------------------------------------------------------- |
| Multiple environments | Maintain Dev, UAT and Prod configurations.                 |
| Multiple clusters     | Customize configurations for different OpenShift clusters. |
| Microservices         | Reuse common deployment patterns.                          |
| Image promotion       | Change image tags between environments.                    |
| Resource management   | Customize CPU, memory and replica counts.                  |
| OpenShift GitOps      | Manage application configuration through Git repositories. |

### **Scenario 1: Dev, UAT and Production deployments**

[The Living Platform: Building Self-Service Infrastructure Through GitOps — A Modern Platform Engineering Journey | by Salwan Mohamed | Medium](https://images.openai.com/static-rsc-4/2rthbrnpGJCf9S880QZrqSWuCdAR5e-H13xW8OFUAH4d-2V4MpSBop-f--QR29fR5s-zbDaVyvD9qnAy62YXbyik-VosWWt-Uh-bwdT1cTWAXdwGcSsQgvPaE-wHyWK23MEVOrjkILLIcKVJ8ztEO_P9kOTLzvqwyOGxPNP4rXY?purpose=inline)

[medium.com](https://medium.com/%40salwan.mohamed/the-living-platform-building-self-service-infrastructure-through-gitops-a-modern-platform-f5c8c3935b23?utm_source=chatgpt.com)

Imagine your organization has three OpenShift environments:

- `ocp-dev`
- `ocp-uat`
- `ocp-prod`

Your application has the same code in all three environments.

However, the infrastructure requirements are different.

Kustomize allows you to maintain environment-specific overlays and generate the correct manifests for each environment.

### **Scenario 2: Different container image versions**

Suppose your Dev environment is using:

```
image: payment-service:v1.5
```

After testing, you want to deploy the same application version to UAT and then Production.

You can use the Kustomize `images` field to customize image references.

For example:

```
images:
  - name: payment-service
    newName: registry.example.com/payment-service
    newTag: v1.5
```

You can update the image tag without changing the original Deployment YAML.

### **Scenario 3: Different resource requirements**

Suppose the same application requires different resources:

| Environment | CPU Limit | Memory Limit |
| ----------- | --------- | ------------ |
| Dev         | 500m      | 512Mi        |
| UAT         | 1 CPU     | 1Gi          |
| Prod        | 2 CPU     | 2Gi          |

You can maintain these differences through environment-specific patches.

This is particularly useful when your OpenShift Production cluster has higher capacity and different performance requirements.

### **Scenario 4: OpenShift GitOps (Argo CD)**

[Accessing the Cluster GitOps Dashboard :: Summit 2023 - GitOps Workshop Guide](https://images.openai.com/static-rsc-4/RDDnok10fkeeKXtThcj9A5lr0hepngqQrmQTZX7v_OqM67TErgE0xoqJXmqdOZzy1pNhNi4ZDfYUioliy6AIdhnjSEZV63KSIVWD7SYR_0f3SHzTFk1CZzVax8on5WRG8kRf1a4ApBBdu4kdBVgOytN-XZGuxgFnoQmaGP0nqOg?purpose=inline)

[evanshortiss.com](https://evanshortiss.com/rht-summit-2023-lab-guide/summit-2023-gitops-workshop-guide/main/m2-argocd-introduction/accessing-argocd.html?utm_source=chatgpt.com)

This is one of the most important enterprise use cases.

Imagine your organization follows GitOps.

The workflow looks like this:

**Git Repository**

Base + Dev/UAT/Prod Overlays

**OpenShift GitOps / Argo CD**

Reads Git and renders Kustomize manifests

**OpenShift Cluster**

Deploys and reconciles application resources

The advantage is that you can control what is deployed through Git.

For example:

1. Developer commits a change to the Dev overlay.
2. Argo CD detects the change.
3. Argo CD renders the Kustomize configuration.
4. Argo CD applies the resources to OpenShift.
5. Once tested, the approved configuration is promoted to UAT and Production.

Kustomize handles configuration customization, while Argo CD handles GitOps reconciliation and deployment.

They are complementary technologies, not alternatives.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://developers.redhat.com\&sz=32)

Red Hat Developer+1



## **6. Important Kustomize features every OpenShift Architect should know**

These are the features you will frequently use in real projects.

| Feature              | Purpose                      | Example                   |
| -------------------- | ---------------------------- | ------------------------- |
| `resources`          | Include YAML files           | Deployment, Service       |
| `namespace`          | Set target namespace         | payment-prod              |
| `replicas`           | Change replica count         | 1 to 5                    |
| `images`             | Change container image       | v1.5 to v1.6              |
| `patches`            | Modify existing resources    | CPU/memory limits         |
| `configMapGenerator` | Generate ConfigMaps          | application.properties    |
| `secretGenerator`    | Generate Secrets             | Configuration credentials |
| `namePrefix`         | Add prefix to resource names | prod-payment              |
| `commonAnnotations`  | Add annotations              | owner, environment        |
| `labels`             | Add common labels            | environment=prod          |

For detailed reference, see the [official Kubernetes Kustomize documentation](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/?utm_source=chatgpt.com).

## **7. Kustomize vs Helm – What is the difference?**

This is a very common interview question for DevOps and OpenShift Architects.

[10 open source Kubernetes tools you need to know - Spectro Cloud](https://images.openai.com/static-rsc-4/nYrHxr8EDiJw0Tegt_8txKARbI_M7XS5V4RqIrX9cREocTSub41fr1xFsGKTKmyRKBKplBgAgpbQwgwv0NmnKQXo5U7ubTWZrU8yRm2Hg7My_6Ytg_XrKv7A1qfqWPWm09mIlehti0aSo0jLB2fcwefSIaEW1tJuSJwNFJWyFE4?purpose=inline)

**Kustomize**

Template-free

- Uses standard YAML.
- Uses Base and Overlay.
- Customizes existing resources.
- Good for environment-specific configurations.

[Applikationen mit Helm auf Kubernetes deployen - blog.ordix.de](https://images.openai.com/static-rsc-4/gGMkH32Q0iaURaWTqHnICnboT3ckKuPsgwM83Hl24aclhk7XZJvRd5w4ZyW7NiT0hJQsUJSSd703H9aqbJ2tmT8b4H4OaGqc947CLWti11VpoAOq3uSTfHWJVDa0GdEBAi4imas1EoEWHU0hgaV5pTvJi64jz23oPVDU0vztV08?purpose=inline)

**Helm**

Templating-based

- Uses Helm charts.
- Uses templates and values.yaml.
- Packages applications.
- Good for reusable application distribution.

### **Example**

In Kustomize:

```
replicas:
  - name: payment-service
    count: 5
```

In Helm:

```
replicaCount: 5
```

The Helm template uses this value to generate the final Deployment YAML.

### **When should you choose which?**

| Requirement                                | Recommended  |
| ------------------------------------------ | ------------ |
| Same application across Dev/UAT/Prod       | Kustomize    |
| Environment-specific YAML customization    | Kustomize    |
| Distributing reusable application packages | Helm         |
| Complex conditional templating             | Helm         |
| Installing third-party applications        | Usually Helm |
| GitOps with relatively simple manifests    | Kustomize    |

As an architect, you should understand both. Many enterprises use both tools depending on the application and deployment requirements.

## **8. OpenShift-specific considerations**

Kustomize is not an OpenShift-specific product. It works with Kubernetes resources, including supported OpenShift API resources.

For example, you can manage these resources:

- Deployment
- Service
- ConfigMap
- Secret
- Route
- DeploymentConfig
- PersistentVolumeClaim
- NetworkPolicy
- Custom Resources (CRs)

However, remember these important points:

1. Kustomize generates YAML; it does not itself deploy applications.
2. OpenShift API validation happens when resources are submitted to the cluster.
3. Kustomize does not automatically create an OpenShift namespace just because you specify `namespace:` in the configuration.
4. Sensitive credentials should not be committed as plaintext Secrets in Git. Use an appropriate external secrets solution or encryption workflow.
5. Resource patches must be designed carefully, particularly when working with OpenShift Custom Resources.

## **9. Essential commands for practical work**

| Command                        | Purpose                                         |
| ------------------------------ | ----------------------------------------------- |
| `kustomize build overlays/dev` | Generate Dev YAML                               |
| `oc kustomize overlays/dev`    | Generate YAML, if supported by your CLI version |
| `oc apply -k overlays/dev`     | Apply manifests                                 |
| `oc get pods`                  | Check Pods                                      |
| `oc get deployment`            | Check Deployments                               |
| `oc get route`                 | Check OpenShift Routes                          |
| `oc diff -k overlays/dev`      | Review differences, if supported by your CLI    |
| `oc delete -k overlays/dev`    | Delete resources managed by the overlay         |

You can also use `kubectl kustomize` to render manifests and `kubectl diff -k` to review changes. Check the installed CLI versions and capabilities before using these commands in a production pipeline.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://v1-35.docs.kubernetes.io\&sz=32)

Kubernetes+1



## **10. Test your understanding – Architect-level questions**

Let's check whether you have understood the concept.

**Kustomize knowledge test**

0/5 answered

**Q1. What is the primary purpose of Kustomize?**

To build Docker images

To customize Kubernetes YAML without modifying original files

To monitor Pods

To create Kubernetes clusters

**Q2. What is a Base in Kustomize?**

Production-only configuration

A common set of reusable Kubernetes resources

A Docker image

A Git branch

**Q3. You want 2 replicas in Dev and 10 in Production. What should you use?**

Two separate complete Deployment files

Base and environment-specific Overlays

Docker Compose

SCC

**Q4. Does Kustomize itself deploy an application?**

Yes, always

No, it renders customized manifests; a deployment tool applies them

Only on OpenShift

Only through Helm

**Q5. In OpenShift GitOps, what is Argo CD's role?**

Build container images

Manage Git-based synchronization and reconciliation

Create Dockerfiles

Replace Kustomize

Submit answers

## **11. My recommended learning roadmap**

If your goal is to work as an OpenShift Administrator, DevOps Engineer or OpenShift Architect, I recommend learning Kustomize in this sequence:

1. Kubernetes YAML fundamentals.
2. Deployment, Service, ConfigMap and Secret.
3. Kustomize Base and Overlay.
4. Patches and image customization.
5. Environment-specific deployments.
6. OpenShift Routes and other OpenShift resources.
7. OpenShift GitOps (Argo CD).
8. CI/CD integration and production deployment strategies.

**My architectural recommendation:** Don't think of Kustomize simply as a tool to avoid YAML duplication. Think of it as a configuration management layer between your application manifests and your OpenShift environments.

**Next, I recommend a hands-on enterprise project:** Deploy one microservice to Dev, UAT and Production using Kustomize, then integrate the same repository with OpenShift GitOps (Argo CD). This will help you understand how Kustomize is actually used in enterprise OpenShift environments.
