## Q2. Integrate a Private Container Registry with RHACS

Your organization uses a private Red Hat Quay container registry to store and manage application images. As a security administrator, you are responsible for integrating the private registry with RHACS to enable image scanning and vulnerability assessment.

Complete the following tasks:

- Configure a new image integration using the **Red Hat Quay.io** integration type.
- Configure the registry integration with the following parameters:

  | Parameter | Value |
  |---|---|
  | Integration name | `Quay` |
  | Integration type | `Red Hat Quay.io` |
  | Registry endpoint | `registry.ocp4.example.com:8443` |
  | Username | `registryuser` |
  | Password | `Quay@123` |

- Configure authentication using the provided registry credentials.
- Test the integration to ensure that RHACS can successfully communicate with the private registry.
- Save the integration and verify that it appears under **Platform Configuration → Integrations** in the RHACS web console.

**Note:** I have changed the username and password to sample lab credentials. Ensure these credentials exist in your private registry before conducting the lab.

<details>
<summary><strong>✅ 🚀 Show the complete solution and explanation</strong></summary>
  
## Solution:


<img width="1661" height="855" alt="Screenshot 2026-12-29 at 8 42 36 AM" src="https://github.com/user-attachments/assets/bb6d5019-dd4d-447c-8de6-93524b248c9f" />

Click on "New integration"

<img width="1661" height="654" alt="image" src="https://github.com/user-attachments/assets/b315cc93-7eaa-498a-85e7-223ee20fb924" />

Test the connection if all are ok then "save" it.

<img width="1661" height="883" alt="Screenshot 2026-12-29 at 8 46 23 AM" src="https://github.com/user-attachments/assets/e2ad2850-7539-40df-84f1-368607f05a91" />
# 🎓 End of Lab

</details>

## Your task is to create a backup of RHACS.

## How to create the lab.
```
lab start --training do0006l integration-backup
wget https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX430/v4.6/ex430-s3-info.sh
chmod +x ex430-s3-info.sh
sh ex430-s3-info.sh

```
## Question: Integrate Object Storage (S3) with RHACS for Managing Backups with according to the following:
  - The name of the integration is `odf-integration`.
  - The information necessary to connect to the S3 instance is located at **`/home/student/.s3cfg`**.
  - The integration keep Backups to retain for 5 days.
  - The integration Schedule interval `Daily`
  - The backup happens once a day at `08:00 UTC`
  - Region	`us-east-1`
  - URL style `Path`
  - Trigger an on-demand backup to an S3 API compatible bucket by using the RHACS portal.Trigger an on-demand backup to an S3 API compatible bucket by using the RHACS portal.Trigger an on-demand backup to an S3 API compatible bucket by using the RHACS portal.

<details>
<summary><strong>✅ 🚀 Show the complete solution and explanation</strong></summary>


```
[student@workstation ~]$ oc get storageclusters.ocs.openshift.io -n openshift-storage 
NAME                 AGE     PHASE   EXTERNAL   CREATED AT             VERSION
ocs-storagecluster   7m17s   Ready              2026-12-29T14:05:11Z   4.16.8

[student@workstation ~]$ oc -n openshift-storage get noobaa
NAME     S3-ENDPOINTS                                            STS-ENDPOINTS                                           SYSLOG-ENDPOINTS   IMAGE                                                                                                            PHASE   AGE
noobaa   ["https://192.168.50.10:0","https://192.168.50.10:0"]   ["https://192.168.50.10:0","https://192.168.50.10:0"]                      registry.redhat.io/odf4/mcg-core-rhel9@sha256:34720fe8154ec1fbe6595ff512a38f17a190c463bf8ec723705821f8605e49cf   Ready   36m
[student@workstation ~]$


[student@workstation ~]$ oc get storageclasses.storage.k8s.io 
NAME                          PROVISIONER                                   RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
lvms-vg1                      topolvm.io                                    Delete          WaitForFirstConsumer   true                   663d
nfs-storage (default)         k8s-sigs.io/nfs-subdir-external-provisioner   Delete          Immediate              false                  697d
openshift-storage.noobaa.io   openshift-storage.noobaa.io/obc               Delete          Immediate              false                  7m12s


[student@workstation ~]$ oc -n integration-backup get obc
NAME         STORAGE-CLASS                 PHASE   AGE
backup-acs   openshift-storage.noobaa.io   Bound   8m43s


[student@workstation ~]$ oc -n integration-backup extract secrets/backup-acs --to=-
# AWS_SECRET_ACCESS_KEY
avXOGA6S2Cm+4k7skJQdOt/Xb+GdQzrqAY6TRZO8
# AWS_ACCESS_KEY_ID
yuRs9B2HVqmBgP0kp6Rx


[student@workstation ~]$ oc -n integration-backup extract cm/backup-acs --to=-
# BUCKET_PORT
443
# BUCKET_REGION

# BUCKET_SUBREGION

# BUCKET_HOST
s3.openshift-storage.svc
# BUCKET_NAME
backup-acs-477a3b52-2e75-4ac1-b96d-6a52267509a2


[student@workstation ~]$ oc get routes.route.openshift.io s3 -n openshift-storage 
NAME   HOST/PORT                                    PATH   SERVICES   PORT       TERMINATION       WILDCARD
s3     s3-openshift-storage.apps.ocp4.example.com          s3         s3-https   reencrypt/Allow   None
[student@workstation ~]$ 



[student@workstation ~]$ vim /home/student/.s3cfg
[student@workstation ~]$ cat .s3cfg 
access_key = yuRs9B2HVqmBgP0kp6Rx
secret_key = avXOGA6S2Cm+4k7skJQdOt/Xb+GdQzrqAY6TRZO8
host_base = s3-openshift-storage.apps.ocp4.example.com
host_bucket = s3-openshift-storage.apps.ocp4.example.com/%(bucket)s
signature_v2 = True

[student@workstation ~]$ s3cmd ls s3://backup-acs-477a3b52-2e75-4ac1-b96d-6a52267509a2
[student@workstation ~]$ 



<img width="710" height="742" alt="image" src="https://github.com/user-attachments/assets/bbec2d94-b606-4d2d-a806-0ed074fe8bb7" />


After that initiate the backup, then execute the below command. 

[student@workstation ~]$ s3cmd ls s3://backup-acs-477a3b52-2e75-4ac1-b96d-6a52267509a2
2026-12-29 14:33      7094139  s3://backup-acs-477a3b52-2e75-4ac1-b96d-6a52267509a2/backup_2026-12-29T14:32:56.zip

# 🎓 End of Lab

</details>
