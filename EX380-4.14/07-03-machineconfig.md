# 🧪 EX380 – Task 8: MachineConfig and MachineConfigPool Practice

## 🛠️ Part 1: How to Prepare the Lab

```
### Step 1: Label the worker nodes

Assign the custom node-role labels:


oc label node worker01 node-role.kubernetes.io/datacenter=""
oc label node worker02 node-role.kubernetes.io/cloud=""
oc label node worker03 node-role.kubernetes.io/customer1=""

### Step 2: Create the directory structure


mkdir -p /home/student/ex380/task8/machineconfig/base
mkdir -p /home/student/ex380/task8/machineconfig/overlays/development

cd /home/student/ex380/task8/machineconfig/


### Step 3: Create the base ConfigMap

Create `base/configmap.yaml`:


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
```
---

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

## 



<img width="1908" height="1032" alt="Screenshot 2026-12-10 at 11 07 39 PM" src="https://github.com/user-attachments/assets/762bf294-f60e-4ba4-a926-b35b02fa74ab" />


## ✅ Final Validation

After completing the exercise, verify that:

- All three MachineConfig resources are present in the Git repository.
- Each MachineConfig targets the correct node role.
- Each file has the requested path, filesystem, overwrite policy, permissions, and content.
- The configurations are applied to the intended nodes.
- The Git repository contains the required changes.
