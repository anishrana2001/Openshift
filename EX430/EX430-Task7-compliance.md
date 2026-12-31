## Task: Deploy and configure the **`compliance operator`** on the secured cluster so that the following conditions are true:
  - The compliance operator is deployed in the **`openshift-compliance`** namespace of the `asia-del-ocp-cluster` secured cluster.
  - A tailored profile named **`ex430-tailored-disable-etcd-ca`** exists in the **`openshift-compliance`** namespace.
  - The tailored profile extends the **`ocp4-cis-node`** profile.
  - The tailored profile disables the **`ocp4-api-server-etcd-ca`** rule.


### Solution: 

## How to check the rules?
```
oc -n openshift-compliance get rules | grep etcd
```

### How to check the profiles (extent)
```
oc -n openshift-compliance get profiles | grep cis
```

### Below is the final yaml file.

apiVersion: compliance.openshift.io/v1alpha1

kind: TailoredProfile

  name: **`ocp4-cis-node-tailored`**

  namespace: **`openshift-compliance`**

spec:

  description: Example of a tailoredProfile that extends OCP4 FedRAMP Moderate ocp4-cis-node-tailored

  disableRules:

  - name: **`ocp4-api-server-etcd-ca`**

    rationale: This breaks X application ocp4-file-permissions-etcd-data-dir

  extends: **`ocp4-cis-node`**

  title: My little profile ocp4-cis-node-tailored


```
[student@workstation ~]$ oc -n openshift-compliance get tailoredprofile ocp4-cis-node-tailored
NAME                     STATE
ocp4-cis-node-tailored   READY
[student@workstation ~]$ 
```
