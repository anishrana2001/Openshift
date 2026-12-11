# 🧪 EX380 – Task 8: MachineConfig and MachineConfigPool Practice

## 🛠️ Part 1: How to Prepare the Lab

```
### Step 1: Label the worker nodes
oc login -u admin -p redhatocp https://api.ocp4.example.com:6443
## Assign the custom node-role labels:


oc label node worker01 node-role.kubernetes.io/datacenter=""
oc label node worker02 node-role.kubernetes.io/cloud=""
oc label node worker03 node-role.kubernetes.io/customer1=""

### Step 2: Create the directory structure


mkdir -p /home/student/ex380/task8/machineconfig/base
mkdir -p /home/student/ex380/task8/machineconfig/overlays/development

cd /home/student/ex380/task8/machineconfig/


### Step 3: Create the base ConfigMap

#### Create `base/configmap.yaml`:


cat << 'EOF' > base/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
data:
  APP_ENV: base
  APP_MESSAGE: Welcome to Kustomize
EOF

## Step 4: Create the base Kustomization

### Create `base/kustomization.yaml`:


cat <<EOF > base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - configmap.yaml
EOF


### Step 5: Create the development overlay

##  Create `overlays/development/kustomization.yaml`:


cat <<EOF > overlays/development/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - ../../base
EOF


### Step 6: Initialize the Git repository

git init -b main

git config user.name "Student"
git config user.email "student@ocp4.example.com"

git remote add origin https://developer:d3v3lop3r@git.ocp4.example.com/developer/task8-machineconfig.git

git config --global credential.helper store

echo "https://developer:d3v3lop3r@git.ocp4.example.com" > ~/.git-credentials
chmod 600 ~/.git-credentials


### Step 7: Commit and push the initial files

git add .
git commit -m "Add EX380 practice files for Task8"
git push -u origin main
git remote remove origin
```
---

## Login into the GitOps and create a token.

1. Create a Personal Access Token

Log in to GitLab and navigate to:

Profile → Edit profile → Access Tokens

Create a token with:

- Token name: EX380-Cleanup

- Scope: api

Select the **PRIVATE-TOKEN** header for API authentication.


<img width="1208" height="749" alt="image" src="https://github.com/user-attachments/assets/b22b8c91-1753-404c-8446-0382a403f376" />

<img width="952" height="749" alt="image" src="https://github.com/user-attachments/assets/6dcd6c97-7602-4631-8de8-1257ac2b0658" />

## Now, save the gitlab token. 

```
GITLAB_TOKEN=PASTE_YOUR_TOKEN
```

## 🎯 Task 8 – Student Exercise

### 📌 Objective

The Git repository below must contain **three MachineConfig resources** with the specified configurations:

**Git repository:**

`https://git.ocp4.example.com/developer/task8-machineconfig.git`

### 1. 🖥️ Datacenter HDD MachineConfig

Create a file named **`61-datacenter-hdd.yaml`** with the following configuration:

- Use Ignition version `3.4.0`, supported by the OpenShift 4.14 environment.
- Create a file at **`/etc/datacenter-hdd.txt`**.
- The filesystem must be `root`.
- The overwrite policy must be `true`.
- Apply this MachineConfig only to nodes marked with the following role:

  `machineconfiguration.openshift.io/role: datacenter`

- Set the file permission to **`0744`** (`rwxr--r--`).
- The content of the source file `08-09-datacenter-hdd.yaml` must be visible in `/etc/datacenter-hdd.txt`.

**Source file:**

https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX380-4.14/08-09-datacenter-hdd.yaml

### 2. ☁️ Cloud SSD MachineConfig

Create a file named **`61-cloud-ssd.yaml`** with the following configuration:

- Use Ignition version `3.4.0`, supported by the OpenShift 4.14 environment.
- Create a file at **`/etc/cloud-ssd.txt`**.
- The filesystem must be `root`.
- The overwrite policy must be `true`.
- Apply this MachineConfig only to nodes marked with the following role:

  `machineconfiguration.openshift.io/role: cloud`

- Set the file permission to **`rw-rw-r--`** (`0664`).
- The content of the source file `08-09-cloud-ssd.yaml` must be visible in `/etc/cloud-ssd.txt`.

**Source file:**

https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX380-4.14/08-09-cloud-ssd.yaml

### 3. 🔐 Customer1 Certificate MachineConfig

Create a file named **`99-customer1-cert.yaml`** with the following configuration:

- Use Ignition version `3.4.0`, supported by the OpenShift 4.14 environment.
- Create a file at **`/etc/customer1-cert.crt`**.
- The filesystem must be `root`.
- The overwrite policy must be `true`.
- Apply this MachineConfig only to nodes marked with the following role:

  `machineconfiguration.openshift.io/role: customer1`

- Set the file permission to **`r--r--r--`** (`0444`).
- The content of the source file `08-09-customer1-cert.crt` must be visible in `/etc/customer1-cert.crt`.

**Source file:**

https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX380-4.14/08-09-customer1-cert.crt

---

## 📝 Permission Reference

Students should be familiar with both numeric and symbolic Linux file permissions.

| Numeric permission | Symbolic permission | Description |
|---|---|---|
| `0744` | `rwxr--r--` | Owner: read, write, execute; Group and Others: read |
| `0664` | `rw-rw-r--` | Owner and Group: read, write; Others: read |
| `0444` | `r--r--r--` | Everyone: read only |

**Important:** Ignition's JSON `mode` field uses an integer. The equivalent decimal values are:

| Linux permission | Ignition `mode` integer |
|---|---:|
| `0744` | `484` |
| `0664` | `436` |
| `0444` | `292` |

Students should understand the difference between Linux octal permissions and the integer representation used in Ignition.

---


## Instructor Solution Guide (OpenShift 4.14)

---

## 1. Verify access and node labels

Log in to the cluster and confirm the current context:

```bash
oc whoami
oc project
oc get nodes
```

Confirm the three lab nodes exist:

```bash
oc get nodes
```

---

## 2. Move to the prepared Git working directory

```bash
cd /home/student/ex380/task8/machineconfig/
```

## Git clone
```bash
git clone https://git.ocp4.example.com/developer/task8-machineconfig.git
```

```
cd task8-machineconfig ; ls -ltr
```


---

## 4. Create the three custom MachineConfigPools

Create the MCP manifests under `base/`.

You can take a reference from below.

<img width="1908" height="1032" alt="Screenshot 2026-12-10 at 11 07 39 PM" src="https://github.com/user-attachments/assets/762bf294-f60e-4ba4-a926-b35b02fa74ab" />


### 4.1 Datacenter MCP
```
[student@workstation base]$ cat mcp-hdd.yaml mcp-ssd.yaml mcp-customer1.yaml 
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: datacenter
spec:
  machineConfigSelector:
    matchExpressions:
      - {key: machineconfiguration.penshift.io/role, operator: In, values: [worker,datacenter]} 
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/datacenter: "" 
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: cloud
spec:
  machineConfigSelector:
    matchExpressions:
      - {key: machineconfiguration.penshift.io/role, operator: In, values: [worker,cloud]} 
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/cloud: "" 
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: customer1
spec:
  machineConfigSelector:
    matchExpressions:
      - {key: machineconfiguration.penshift.io/role, operator: In, values: [worker,customer1]} 
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/customer1: "" 
[student@workstation base]$ 
```

### 4.4 Understand the MCP selectors

| MCP | `nodeSelector` | `machineConfigSelector` role values |
|---|---|---|
| `datacenter` | `node-role.kubernetes.io/datacenter=""` | `worker`, `datacenter` |
| `cloud` | `node-role.kubernetes.io/cloud=""` | `worker`, `cloud` |
| `customer1` | `node-role.kubernetes.io/customer1=""` | `worker`, `customer1` |

The two selectors do different jobs:

- `nodeSelector` chooses which nodes belong to the MCP.
- `machineConfigSelector` chooses which MachineConfigs are combined for that MCP.

No additional MCP metadata labels are required for this exercise. The node selector and machine-config selector provide the required pool membership and configuration matching.

---

## 5. Create the three MachineConfigs

Each MachineConfig writes one file to the intended node.

Ignition `mode` is an integer. The decimal equivalents of the requested Linux permission values are:

# Calculating Ignition File Permission Modes

Ignition expects the `mode` value in **decimal format**, while Linux file permissions are commonly written in **octal format**.

For example, Linux permission `0744` must be converted to decimal before it is entered as an Ignition `mode`.

## 1. Understand Linux permission values

Linux permissions are divided into three groups:

- **Owner (user)**
- **Group**
- **Others**

Each permission has a numerical value:

| Permission | Symbol | Value |
|---|---|---:|
| Read | `r` | 4 |
| Write | `w` | 2 |
| Execute | `x` | 1 |
| No permission | `-` | 0 |

### Example: `0744`

- Owner: `7 = 4 + 2 + 1 = rwx`
- Group: `4 = r`
- Others: `4 = r`

Therefore, `0744` means:

```text
rwxr--r--
```

## 2. Understand octal-to-decimal conversion

Octal uses **base 8**, whereas decimal uses **base 10**.

The conversion formula is:

\[
(abc)_8 = a \times 8^2 + b \times 8^1 + c \times 8^0
\]

Remember:

- \(8^2 = 64\)
- \(8^1 = 8\)
- \(8^0 = 1\)

For a three-digit Linux permission, multiply:

- The first digit by 64.
- The second digit by 8.
- The third digit by 1.

Add the results to get the decimal value.

## 3. Calculate the three examples

### Example 1: Linux permission `0744`

Ignore the leading zero for the conversion.

\[
744_8 = (7 \times 64) + (4 \times 8) + (4 \times 1)
\]

\[
= 448 + 32 + 4
\]

\[
= 484
\]

**Ignition mode: `484`**

```yaml
mode: 484
```

### Example 2: Linux permission `0664`

Ignore the leading zero for the conversion.

\[
664_8 = (6 \times 64) + (6 \times 8) + (4 \times 1)
\]

\[
= 384 + 48 + 4
\]

\[
= 436
\]

**Ignition mode: `436`**

```yaml
mode: 436
```

### Example 3: Linux permission `0444`

Ignore the leading zero for the conversion.

\[
444_8 = (4 \times 64) + (4 \times 8) + (4 \times 1)
\]

\[
= 256 + 32 + 4
\]

\[
= 292
\]

**Ignition mode: `292`**

```yaml
mode: 292
```

## 4. Quick reference table

| Linux permission (octal) | Permission description | Ignition mode (decimal) |
|---|---|---:|
| `0744` | `rwxr--r--` | `484` |
| `0664` | `rw-rw-r--` | `436` |
| `0444` | `r--r--r--` | `292` |

## 5. Important EX380 reminder

When configuring files through a MachineConfig, use the decimal equivalent in the Ignition `mode` field.

For example:

```yaml
storage:
  files:
    - filesystem: root
      path: /etc/example.conf
      mode: 420
      overwrite: true
      contents:
        source: data:text/plain;charset=utf-8;base64,ZXhhbXBsZQ==
```

Here, `420` is the decimal equivalent of Linux permission `0644`.

**Remember:** Convert the octal permission to decimal before entering it as the Ignition `mode` value.

| Requested Linux mode | Ignition `mode` |
|---|---:|
| `0744` | `484` |
| `0664` | `436` |
| `0444` | `292` |

The `contents.source` values below are data URLs containing the exact text from the three source files in the exercise repository.

### 5.1 Datacenter HDD MachineConfig

Create `base/61-datacenter-hdd.yaml`:

```bash
cat <<'EOF' > base/61-datacenter-hdd.yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 61-datacenter-hdd
  labels:
    machineconfiguration.openshift.io/role: datacenter
spec:
  config:
    ignition:
      version: 3.4.0
    storage:
      files:
        - filesystem: root
          path: /etc/datacenter-hdd.txt
          mode: 484
          overwrite: true
          contents:
            source: data:text/plain;charset=utf-8;base64,VGhpcyBmaWxlIGlzIGJlbG9uZ3MgdG8gaGRkIG5vZGVzLg==
EOF
```

This creates:

- Path: `/etc/datacenter-hdd.txt`
- Filesystem: `root`
- Permission: `0744`
- Overwrite: `true`
- MachineConfig role: `datacenter`

### 5.2 Cloud SSD MachineConfig

Create `base/61-cloud-ssd.yaml`:

```bash
cat <<'EOF' > base/61-cloud-ssd.yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 61-cloud-ssd
  labels:
    machineconfiguration.openshift.io/role: cloud
spec:
  config:
    ignition:
      version: 3.4.0
    storage:
      files:
        - filesystem: root
          path: /etc/cloud-ssd.txt
          mode: 436
          overwrite: true
          contents:
            source: data:text/plain;charset=utf-8;base64,VGhpcyBmaWxlIGJlbG9uZ3MgdG8gU0REIG5vZGVzLg==
EOF
```

This creates:

- Path: `/etc/cloud-ssd.txt`
- Filesystem: `root`
- Permission: `0664`
- Overwrite: `true`
- MachineConfig role: `cloud`

**Source-file note:** The supplied source file currently says `SDD`, not `SSD`. The data URL deliberately preserves the source file's exact text. Correct the source file separately if that spelling is not intentional.

### 5.3 Customer1 Certificate MachineConfig

Create `base/99-customer1-cert.yaml`:

```bash
cat <<'EOF' > base/99-customer1-cert.yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-customer1-cert
  labels:
    machineconfiguration.openshift.io/role: customer1
spec:
  config:
    ignition:
      version: 3.4.0
    storage:
      files:
        - filesystem: root
          path: /etc/customer1-cert.crt
          mode: 292
          overwrite: true
          contents:
            source: data:text/plain;charset=utf-8;base64,VGhpcyBjZXJ0aWZpY2F0ZSBpcyBiZWxvbmdzIHRvIGN1c3RvbWVyMQ==
EOF
```

This creates:

- Path: `/etc/customer1-cert.crt`
- Filesystem: `root`
- Permission: `0444`
- Overwrite: `true`
- MachineConfig role: `customer1`

**Certificate note:** The current source file is a plain English placeholder, not a PEM-encoded X.509 certificate. It is suitable only for this file-delivery exercise; it must not be used as a real TLS certificate.

---

## 6. Update the base Kustomization

Edit `base/kustomization.yaml` so it includes the ConfigMap, all three MCPs and all three MachineConfigs.

Replace its contents with:

```bash
cat <<'EOF' > base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - configmap.yaml
  - 90-mcp-datacenter.yaml
  - 90-mcp-cloud.yaml
  - 90-mcp-customer1.yaml
  - 61-datacenter-hdd.yaml
  - 61-cloud-ssd.yaml
  - 99-customer1-cert.yaml
EOF
```

The development overlay should continue to reference the base directory.

Check `overlays/development/kustomization.yaml`:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - ../../base
```

---

## 7. Review the final directory structure

Run:

```bash
find . -maxdepth 3 -type f | sort
```

The relevant structure should be:

```text
.
├── base
│   ├── 61-cloud-ssd.yaml
│   ├── 61-datacenter-hdd.yaml
│   ├── 90-mcp-cloud.yaml
│   ├── 90-mcp-customer1.yaml
│   ├── 90-mcp-datacenter.yaml
│   ├── 99-customer1-cert.yaml
│   ├── configmap.yaml
│   └── kustomization.yaml
└── overlays
    └── development
        └── kustomization.yaml
```

---

## 8. Validate the Kustomize build before deployment

First, render the complete overlay:

```bash
oc kustomize overlays/development
```

If the command is not available in the installed client, use:

```bash
kubectl kustomize overlays/development
```

Check that the rendered output contains:

- 3 `MachineConfigPool` objects.
- 3 `MachineConfig` objects.
- 1 existing `ConfigMap` object.

You can also validate the YAML through the API server without persisting the resources:

```bash
oc apply --dry-run=server -k overlays/development
```

Resolve any YAML, API-version or selector errors before applying.

---

## 9. Apply the complete configuration

Apply all resources through the development overlay:

```bash
oc apply -k overlays/development
```

Check that the resources exist:

```bash
oc get mcp
oc get machineconfig
oc get configmap nginx-config
```

The custom MCPs should be named:

```text
datacenter
cloud
customer1
```

The MachineConfigs should be named:

```text
61-datacenter-hdd
61-cloud-ssd
99-customer1-cert
```

---

## 10. Monitor MachineConfigPool rollout

Watch the pools:

```bash
oc get mcp -w
```

Wait for the relevant pools to settle. The expected healthy status is:

| MCP | UPDATED | UPDATING | DEGRADED |
|---|---|---|---|
| `datacenter` | `True` | `False` | `False` |
| `cloud` | `True` | `False` | `False` |
| `customer1` | `True` | `False` | `False` |

Check node counts and pool status:

```bash
oc get mcp
oc describe mcp datacenter
oc describe mcp cloud
oc describe mcp customer1
```

Each custom MCP should select the intended single lab node, assuming the lab has exactly the three specified custom-role labels and no additional nodes carry them.

**Operational warning:** MachineConfig changes can cause the Machine Config Operator to cordon and drain nodes and reboot them while applying the rendered configuration. Run this only in the intended lab environment and wait for nodes to return to `Ready`.

---

## 11. Verify the node-role labels and pool membership

Check the node labels:

```bash
oc get nodes --show-labels
```

Check the three individual nodes:

```bash
oc describe node worker01
oc describe node worker02
oc describe node worker03
```

Confirm the expected custom labels:

| Node | Expected custom role |
|---|---|
| `worker01` | `datacenter` |
| `worker02` | `cloud` |
| `worker03` | `customer1` |

Check each pool's selected node count:

```bash
oc get mcp
```

For this lab design, each custom MCP should report one machine, provided no other node has the same custom role label.

---

## 12. Verify the files and permissions on the nodes

Use `oc debug` to inspect each node's host filesystem. Run the commands for one node at a time.

### 12.1 Verify worker01 — datacenter HDD

```bash
oc debug node/worker01
```

Inside the debug shell:

```bash
chroot /host
cat /etc/datacenter-hdd.txt
stat -c '%a %n' /etc/datacenter-hdd.txt
exit
```

Expected file content:

```text
This file is belongs to hdd nodes.
```

Expected permission:

```text
744 /etc/datacenter-hdd.txt
```

Exit the debug session:

```bash
exit
```

### 12.2 Verify worker02 — cloud SSD

```bash
oc debug node/worker02
```

Inside the debug shell:

```bash
chroot /host
cat /etc/cloud-ssd.txt
stat -c '%a %n' /etc/cloud-ssd.txt
exit
```

Expected file content:

```text
This file belongs to SDD nodes.
```

Expected permission:

```text
664 /etc/cloud-ssd.txt
```

Exit the debug session:

```bash
exit
```

### 12.3 Verify worker03 — customer1 certificate placeholder

```bash
oc debug node/worker03
```

Inside the debug shell:

```bash
chroot /host
cat /etc/customer1-cert.crt
stat -c '%a %n' /etc/customer1-cert.crt
exit
```

Expected file content:

```text
This certificate is belongs to customer1
```

Expected permission:

```text
444 /etc/customer1-cert.crt
```

Exit the debug session:

```bash
exit
```

---

## 13. Verify that the MachineConfigs target the correct roles

Run:

```bash
oc get machineconfig 61-datacenter-hdd -o yaml
oc get machineconfig 61-cloud-ssd -o yaml
oc get machineconfig 99-customer1-cert -o yaml
```

Confirm the labels:

```yaml
machineconfiguration.openshift.io/role: datacenter
```

```yaml
machineconfiguration.openshift.io/role: cloud
```

```yaml
machineconfiguration.openshift.io/role: customer1
```

Confirm that each MachineConfig has:

- Ignition version `3.4.0`.
- Filesystem `root`.
- The requested destination path.
- `overwrite: true`.
- The correct Ignition integer permission.
- The intended role label.

---

## 14. Commit and push the completed solution

Once the cluster validation is successful, review the Git changes:

```bash
git status
git diff
```

Stage and commit the solution:

```bash
git add base/
git commit -m "Add role-specific MachineConfigs and MachineConfigPools"
```

Push the changes:

```bash
git push origin main
```

Verify the final commit:

```bash
git log -1 --oneline
git status -sb
```

Do not put passwords or access tokens in the Git remote URL, Markdown file or shell history.

---

## 15. Final instructor validation checklist

| No. | Validation item | Expected result |
|---:|---|---|
| 1 | Datacenter node label | Present on `worker01` |
| 2 | Cloud node label | Present on `worker02` |
| 3 | Customer1 node label | Present on `worker03` |
| 4 | Datacenter MCP | Created and selects `worker01` |
| 5 | Cloud MCP | Created and selects `worker02` |
| 6 | Customer1 MCP | Created and selects `worker03` |
| 7 | Datacenter MachineConfig | Targets role `datacenter` |
| 8 | Cloud MachineConfig | Targets role `cloud` |
| 9 | Customer1 MachineConfig | Targets role `customer1` |
| 10 | Kustomize base | Includes all 6 MCP/MC resources |
| 11 | Development overlay | References `../../base` |
| 12 | Deployment | `oc apply -k` succeeds |
| 13 | MCP health | Updated=True, Updating=False, Degraded=False |
| 14 | Datacenter file | Correct path, content and `0744` |
| 15 | Cloud file | Correct path, content and `0664` |
| 16 | Customer1 file | Correct path, content and `0444` |
| 17 | Git | Changes committed and pushed |

---

## 16. Troubleshooting reference

### A. MCP does not select a node

Check:

```bash
oc get nodes --show-labels
oc describe mcp datacenter
```

Verify that the MCP `nodeSelector` exactly matches the node label, including the custom role name.

### B. MachineConfig is not selected by the MCP

Check:

```bash
oc get machineconfig --show-labels
oc get mcp datacenter -o yaml
```

Verify that:

- The MachineConfig has `machineconfiguration.openshift.io/role: datacenter`.
- The MCP's `machineConfigSelector` includes both `worker` and `datacenter`.

Repeat the same check for `cloud` and `customer1`.

### C. MCP shows DEGRADED=True

Inspect:

```bash
oc describe mcp datacenter
oc describe mcp cloud
oc describe mcp customer1
```

Also inspect the Machine Config Operator:

```bash
oc get pods -n openshift-machine-config-operator
oc get events -n openshift-machine-config-operator --sort-by=.lastTimestamp
```

Do not keep reapplying MachineConfigs blindly. Identify and correct the reported error first.

### D. File is missing

Check the rendered MachineConfig and its role label:

```bash
oc get machineconfig 61-datacenter-hdd -o yaml
```

Then inspect the node's current and desired MachineConfig annotations:

```bash
oc get node worker01 -o jsonpath='{.metadata.annotations.machineconfiguration\.openshift\.io/currentConfig}{"\n"}'
oc get node worker01 -o jsonpath='{.metadata.annotations.machineconfiguration\.openshift\.io/desiredConfig}{"\n"}'
oc get node worker01 -o jsonpath='{.metadata.annotations.machineconfiguration\.openshift\.io/state}{"\n"}'
```

Wait until the node has completed its configuration update before checking the file again.

---

## 17. Key learning points for the instructor

The hidden MCP requirement tests whether the student understands the complete relationship between:

1. Node role labels.
2. MachineConfigPool `nodeSelector`.
3. MachineConfigPool `machineConfigSelector`.
4. MachineConfig role labels.
5. Worker configuration inheritance.
6. Kustomize resource registration.
7. Machine Config Operator reconciliation and node validation.

The student should discover that creating a MachineConfig with a custom role label is not sufficient by itself. A matching custom MCP is required to select the node and the role-specific MachineConfig.

**Keep the student task outcome-oriented. Do not add explicit MCP creation instructions to the student-facing exercise.**

---

## References

- [Red Hat OpenShift Container Platform 4.14 — Machine management](https://docs.redhat.com/en/documentation/openshift_container_platform/4.14/html-single/machine_management/index)
- [Red Hat OpenShift Container Platform 4.14 — Postinstallation machine configuration tasks](https://docs.redhat.com/en/documentation/openshift_container_platform/4.14/html/post_installation_configuration/post-install-machine-configuration-tasks)




## ✅ Final Validation

After completing the exercise, verify that:

- All three MachineConfig resources are present in the Git repository.
- Each MachineConfig targets the correct node role.
- Each file has the requested path, filesystem, overwrite policy, permissions, and content.
- The configurations are applied to the intended nodes.
- The Git repository contains the required changes.


### How to clean the lab ?
```
curl -sS --request DELETE \
  --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  "https://git.ocp4.example.com/api/v4/projects/developer%2Ftask8-machineconfig"
git remote remove origin
rm -rf /home/student/ex380/

```
