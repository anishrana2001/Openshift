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


### Step 3: Create the base ConfigMap `base/configmap.yaml`:

cat << 'EOF' > base/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
  namespace: default
data:
  APP_ENV: base
  APP_MESSAGE: Welcome to Kustomize
EOF

## Step 4: Create the base Kustomization `base/kustomization.yaml`:

cat <<EOF > base/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - configmap.yaml
EOF


### Step 5: Create the development overlay `overlays/development/kustomization.yaml`:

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
cd /home/student/ex380/task8/machineconfig/
rm -rf *
