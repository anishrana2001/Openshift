lab:

```
oc login -u admin -p redhatocp  https://api.ocp4.example.com:6443
```

```
https://api.ocp4-mng.example.com:6443
```
```
https://console-openshift-console.apps.ocp4-mng.example.com
```

oc project stackrox
oc get route central -n stackrox

Open a web browser and go to https://central-stackrox.apps.ocp4.example.com

Log in to the RHACS portal as the admin user, with the password from the secret. 

```
oc extract secret/central-htpasswd --keys password --to -
```

```
oc extract secret/central-htpasswd --to -
```

oc get route central

Open the web portal.

```
https://central-stackrox.apps.ocp4.example.com
```



---
**`uro-fr-ocp-cluster`**   ==> https://api.ocp4.example.com:6443

**`asia-del-ocp-cluster`** ==> https://api.ocp4-mng.example.com:6443

# OpenShift Clusters

| Cluster Name | API Server URL | | Console URL | Username |
| :--- | :--- | :--- | :---|
| uro-fr-ocp-cluster | `https://api.ocp4.example.com:6443` | https://console-openshift-console.apps.ocp4.example.com | admin |
| asia-del-ocp-cluster | `https://api.ocp4-mng.example.com:6443` | https://console-openshift-console.apps.ocp4-mng.example.com. | admin |

---



## Q1. Deploy RHACS Secured Cluster Services

Your organization has deployed Red Hat Advanced Cluster Security for Kubernetes (RHACS) and wants to extend its security monitoring capabilities to an existing Red Hat OpenShift clusterw named **`uro-fr-ocp-cluster`** and **`asia-del-ocp-cluster`**

As an OpenShift administrator, you are responsible for configuring the cluster to communicate with the existing RHACS Central instance.

Complete the following tasks:

- Install the required RHACS Operator in the **`rhacs-operator`** project on the **`asia-del-ocp-cluster`** cluster.
- Generate a cluster initialization bundle named **`install-import`** using the RHACS Central instance.
- Apply the generated initialization bundle to the **`stackrox`** project on **`asia-del-ocp-cluster`**.
- Deploy the **`SecuredCluster`** custom resource with the following configuration:

  | Parameter | Value1 | Value2 |
  |---|---|--|
  | Resource name | **`stackrox-secured-cluster-services`** | **`stackrox-secured-cluster-services`** |
  | Project       | **`stackrox`**                          | **`stackrox`** |
  | Cluster name  | **`asia-del-ocp-cluster`**              |**`uro-fr-ocp-cluster`** |

For both the  secured clusters configuration:
 - make sure **`sensor Resources`** 
   - memory requests must be `512Mi`
   - cpu request mube be `250m`
   - memory limit must be `4Gi`
   - cpu limit must be `2`

- For **`scanner`**:
   - analyzer `autoscaling` must be disabled.
   - It should have `1 replicas` only. 
 

- Configure the secured cluster to communicate with the existing RHACS Central instance.
- Verify that **`uro-fr-ocp-cluster`** and **`asia-del-ocp-cluster`** are successfully registered and reports a healthy status in the RHACS web console.

### Please note that we already installed Central on **`uro-fr-ocp-cluster`** cluster on previous task. So there is no need to install Central on **`asia-del-ocp-cluster`** cluster. 

## Solution


```
[student@workstation ~]$ oc whoami --show-console 
https://console-openshift-console.apps.ocp4.example.com

[student@workstation ~]$ oc project stackrox 

[student@workstation ~]$ oc get route 
NAME           HOST/PORT                                PATH   SERVICES   PORT    TERMINATION   WILDCARD
central        central-stackrox.apps.ocp4.example.com          central    https   passthrough   None
central-mtls   central.stackrox                                central    https   passthrough   None


[student@workstation ~]$ oc whoami --show-console 
https://console-openshift-console.apps.ocp4.example.com



[student@workstation ~]$ oc -n stackrox extract secrets/central-htpasswd --to=-
# htpasswd
admin:$2a$05$C6.9mLGZC7.aFo7ZBIz80eFEN220rVP38Nn82WqomkwZet78Px56q
# password
VP9GCX7SwEftExslcrPJU9q4v

[student@workstation ~]$ oc project -q
stackrox

[student@workstation ~]$ oc apply -f Downloads/install-import-Operator-secrets-cluster-init-bundle.yaml 
secret/collector-tls created
secret/sensor-tls created
secret/admission-control-tls created


[student@workstation ~]$ oc get all
Warning: apps.openshift.io/v1 DeploymentConfig is deprecated in v4.14+, unavailable in v4.10000+
NAME                                      READY   STATUS    RESTARTS   AGE
pod/admission-control-66555cc9d-bxzbk     1/1     Running   0          21m
pod/admission-control-66555cc9d-p4jbz     1/1     Running   0          21m
pod/admission-control-66555cc9d-w6zpn     1/1     Running   0          21m
pod/central-66457d6f9d-x94tz              1/1     Running   1          5h10m
pod/central-db-6dc57777f7-prq2z           1/1     Running   1          5h10m
pod/collector-9bcch                       3/3     Running   0          21m
pod/config-controller-775f7bbb47-lmlsc    1/1     Running   1          5h10m
pod/scanner-db-5ff649f95-bbsdl            1/1     Running   1          5h10m
pod/scanner-ffdbc688b-8ldpn               1/1     Running   1          5h10m
pod/scanner-v4-db-74c48ddb77-mmrff        1/1     Running   1          5h10m
pod/scanner-v4-indexer-5d8fd89b96-f675x   1/1     Running   1          5h10m
pod/scanner-v4-matcher-55f45577cb-tf5rm   1/1     Running   1          5h10m
pod/sensor-658c6cdb5f-sg9pq               1/1     Running   0          9m

NAME                         TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)             AGE
service/admission-control    ClusterIP   172.30.228.150   <none>        443/TCP             21m
service/central              ClusterIP   172.30.252.248   <none>        443/TCP,9091/TCP    5h10m
service/central-db           ClusterIP   172.30.226.78    <none>        5432/TCP            5h10m
service/scanner              ClusterIP   172.30.127.104   <none>        8080/TCP,8443/TCP   5h10m
service/scanner-db           ClusterIP   172.30.55.116    <none>        5432/TCP            5h10m
service/scanner-v4-db        ClusterIP   172.30.49.204    <none>        5432/TCP            5h10m
service/scanner-v4-indexer   ClusterIP   None             <none>        8443/TCP,9091/TCP   5h10m
service/scanner-v4-matcher   ClusterIP   None             <none>        8443/TCP,9091/TCP   5h10m
service/sensor               ClusterIP   172.30.240.139   <none>        443/TCP,9091/TCP    21m
service/sensor-webhook       ClusterIP   172.30.55.153    <none>        443/TCP             21m

NAME                       DESIRED   CURRENT   READY   UP-TO-DATE   AVAILABLE   NODE SELECTOR   AGE
daemonset.apps/collector   1         1         1       1            1           <none>          21m

NAME                                 READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/admission-control    3/3     3            3           21m
deployment.apps/central              1/1     1            1           5h10m
deployment.apps/central-db           1/1     1            1           5h10m
deployment.apps/config-controller    1/1     1            1           5h10m
deployment.apps/scanner              1/1     1            1           5h10m
deployment.apps/scanner-db           1/1     1            1           5h10m
deployment.apps/scanner-v4-db        1/1     1            1           5h10m
deployment.apps/scanner-v4-indexer   1/1     1            1           5h10m
deployment.apps/scanner-v4-matcher   1/1     1            1           5h10m
deployment.apps/sensor               1/1     1            1           21m

NAME                                            DESIRED   CURRENT   READY   AGE
replicaset.apps/admission-control-66555cc9d     3         3         3       21m
replicaset.apps/central-66457d6f9d              1         1         1       5h10m
replicaset.apps/central-db-6dc57777f7           1         1         1       5h10m
replicaset.apps/config-controller-775f7bbb47    1         1         1       5h10m
replicaset.apps/scanner-db-5ff649f95            1         1         1       5h10m
replicaset.apps/scanner-ffdbc688b               1         1         1       5h10m
replicaset.apps/scanner-v4-db-74c48ddb77        1         1         1       5h10m
replicaset.apps/scanner-v4-indexer-5d8fd89b96   1         1         1       5h10m
replicaset.apps/scanner-v4-matcher-55f45577cb   1         1         1       5h10m
replicaset.apps/sensor-658c6cdb5f               1         1         1       9m
replicaset.apps/sensor-6d549499b9               0         0         0       21m

NAME                                    HOST/PORT                                PATH   SERVICES   PORT    TERMINATION   WILDCARD
route.route.openshift.io/central        central-stackrox.apps.ocp4.example.com          central    https   passthrough   None
route.route.openshift.io/central-mtls   central.stackrox                                central    https   passthrough   None
[student@workstation ~]$ 


[student@workstation ~]$ oc get securedclusters.platform.stackrox.io 
NAME                                AGE
stackrox-secured-cluster-services   21m
[student@workstation ~]$ 

```

## Login into the 2nd Server
```
[student@workstation ~]$ oc whoami
admin
[student@workstation ~]$ oc whoami --show-server
https://api.ocp4-mng.example.com:6443

[student@workstation ~]$ oc get nodes
NAME        STATUS   ROLES                         AGE    VERSION
master101   Ready    control-plane,master,worker   661d   v1.29.6+aba1e8d
[student@workstation ~]$ 
```

## print screen

<img width="1596" height="779" alt="image" src="https://github.com/user-attachments/assets/f52b0622-bbfd-4f1e-b2d0-6b1484ad143a" />
