## How to create lab.
```
oc new-project watch
oc create deployment webserver-customer1 --image=registry.access.redhat.com/ubi9/httpd-24:1-331 -n watch
```

## Q3. Analyze Workload Vulnerabilities and Generate a Vulnerability Report

Your organization's security team has identified several vulnerabilities affecting active deployments running on the `central-cluster` **asia-del-ocp-cluster** OpenShift cluster. The application team has acknowledged these vulnerabilities and plans to deploy the necessary security patches within the next two weeks.

As a security administrator, you are responsible for analyzing workload vulnerabilities, managing vulnerability exceptions, and generating a vulnerability report for the application team.

Complete the following tasks:

- Identify the workload CVE with the highest **Top CVSS score** affecting active deployments.
- Submit and approve a vulnerability deferral request for the identified CVE for **30 days**.
- Create a deployment collection that includes all deployments whose names contain the string `webserver`.
- Generate an on-demand vulnerability report using the following configuration:

  | Parameter | Value |
  |---|---|
  | Cluster name | `central-cluster` |
  | Collection name | `webserver-collection` |
  | Deployment name pattern | `webserver` |
  | Report name | `webserver-vulnerabilities` |
  | Deferral period | `30 days` |
  | Destination machine | `workstation` |
  | Destination directory | `/home/student` |
  | Report format | ZIP archive |

- Download the generated vulnerability report and save it in the `/home/student` directory on the `workstation` machine.
- Ensure that the downloaded report is the only archive file in the destination directory.

---

# Solution

## Step 1. Identify the Highest-Severity Workload CVE

1. Log in to the RHACS Central web console using the `admin` account.

   **RHACS URL:**  
   https://central-stackrox.apps.ocp4.example.com

2. Navigate to **Vulnerability Management → Workload CVEs**.
3. Remove unnecessary filters and select the `central-cluster` cluster.
4. Ensure that you are viewing observed vulnerabilities affecting deployed images.

*[Screenshot – Workload CVEs dashboard]*

5. Click the **Top CVSS** column to sort vulnerabilities in descending order.
6. Identify and record the CVE with the highest CVSS score.

*[Screenshot – Workload CVEs sorted by Top CVSS]*

**Note:** The CVE identifier may differ depending on the container images deployed in your lab environment and the vulnerability database updates.

For this exercise, use the highest Top CVSS score as the selection criterion. The number of affected workloads is a separate metric.

---

## Step 2. Submit a Vulnerability Deferral Request

1. Locate the CVE identified in the previous step.
2. Click the vertical three-dot menu (**⋮**) next to the CVE.
3. Select **Defer CVE**.

*[Screenshot – Defer CVE option]*

4. Configure the deferral request using the following parameters.

   | Parameter | Value |
   |---|---|
   | Deferral period | `30 days` |
   | Scope | Default scope |
   | Rationale | Vulnerability acknowledged by the application team. Security patches are scheduled for deployment within two weeks. |

5. Review the default scope to confirm which images are affected.
6. Click **Submit request**.

*[Screenshot – Vulnerability deferral request configuration]*

The deferral request remains pending until an authorized user approves it. [docs.redhat.com](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/pdf/operating/Red_Hat_Advanced_Cluster_Security_for_Kubernetes-4.6-Operating-en-US.pdf?utm_source=chatgpt.com#page=182)

---

## Step 3. Approve the Vulnerability Deferral Request

1. Navigate to **Vulnerability Management → Exception Management**.
2. Select the **Pending requests** tab.
3. Locate the request associated with the previously identified CVE.
4. Click the corresponding request name.

*[Screenshot – Pending vulnerability exception requests]*

5. Review the CVE details, scope, and deferral period.
6. Click **Approve request**.
7. Enter the following approval rationale.

   ```text
   Risk acknowledged. Remediation is scheduled within two weeks.
   Temporary deferral approved for 30 days.
   ```

8. Click **Approve**.

*[Screenshot – Approve vulnerability exception request]*

### Verify the deferral

- Navigate to **Vulnerability Management → Workload CVEs**.
- Select the **Deferred** tab.
- Verify that the selected CVE appears in the deferred vulnerability list.

*[Screenshot – Deferred workload CVEs]*

---

## Step 4. Create a Deployment Collection

1. Navigate to **Platform Configuration → Collections**.
2. Click **Create collection**.

*[Screenshot – Create deployment collection]*

3. Configure the collection using the following parameters.

   | Parameter | Value |
   |---|---|
   | Name | `webserver-collection` |
   | Description | Collection of webserver application deployments |
   | Deployment rule | Deployments with names matching |
   | Matching type | Regular expression (Regex) |
   | Deployment name | `.*webserver.*` |
   | Cluster rule | Clusters with names matching |
   | Cluster name | `central-cluster` |
   | Namespaces | All namespaces |

Using the regular expression `.*webserver.*` allows the collection to include deployments such as:

- `webserver`
- `webserver-app`
- `production-webserver`
- `webserver-frontend`
- `dev-webserver-app`

RHACS supports regular expressions when defining deployment collection rules. [Red Hat Documentation](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/html/operating/create-use-collections?utm_source=chatgpt.com)

4. Review the collection preview and confirm that the expected deployments are included.
5. Click **Save**.

*[Screenshot – webserver collection configuration]*

---

## Step 5. Create a Vulnerability Report

1. Navigate to **Vulnerability Management → Vulnerability Reporting**.
2. Click **Create report**.

*[Screenshot – Create vulnerability report]*

3. On the **Configure report parameters** page, provide the following information.

   | Parameter | Value |
   |---|---|
   | Report name | `webserver-vulnerabilities` |
   | Description | Vulnerability assessment report for webserver deployments |
   | CVE severity | All severities |
   | CVE status | Fixable and Unfixable |
   | Image type | Deployed images |
   | CVEs discovered since | All time |
   | Collection | `webserver-collection` |

4. Leave the remaining settings at their default values.
5. Click **Next**.

*[Screenshot – Vulnerability report parameters]*

6. On the **Configure delivery destinations** page, leave the settings unchanged.
7. Click **Next**.
8. Review the report configuration.
9. Click **Create**.

*[Screenshot – Review and create vulnerability report]*

Since this exercise requires an on-demand downloadable report, email notification and scheduled delivery are unnecessary.

---

## Step 6. Generate and Download the Vulnerability Report

1. Navigate to **Vulnerability Management → Vulnerability Reporting**.
2. Locate the `webserver-vulnerabilities` report configuration.
3. Click the vertical three-dot menu (**⋮**).
4. Select **Generate download**.

*[Screenshot – Generate download option]*

5. Wait until the report processing completes.
6. Click the `webserver-vulnerabilities` report name.
7. Select **All report jobs**.
8. Click **Ready for download**.

*[Screenshot – Vulnerability report ready for download]*

RHACS generates the vulnerability report in CSV format and compresses it into a ZIP archive. [docs.redhat.com](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/pdf/operating/Red_Hat_Advanced_Cluster_Security_for_Kubernetes-4.6-Operating-en-US.pdf?utm_source=chatgpt.com#page=182)

---

## Step 7. Move the Report to the Required Directory

On the `workstation` machine, open a terminal as the `student` user.

### Verify the downloaded report

```bash
ls -lh /home/student/Downloads/
```

Assuming the downloaded archive name begins with `webserver-vulnerabilities`, move it to the required location.

```bash
mv -i /home/student/Downloads/webserver-vulnerabilities*.zip \
/home/student/webserver-vulnerabilities.zip
```

If the generated filename differs, substitute the actual downloaded filename.

### Verify the destination

```bash
ls -lh /home/student/*.zip
```

**Expected output (example)**

```text
-rw-r--r--. 1 student student 25K Dec 20 14:30 /home/student/webserver-vulnerabilities.zip
```

### Verify the archive contents

```bash
unzip -l /home/student/webserver-vulnerabilities.zip
```

### Verify that only one archive exists

```bash
find /home/student -maxdepth 1 -type f \
\( -iname "*.zip" -o -iname "*.tar" -o -iname "*.gz" \
-o -iname "*.tgz" -o -iname "*.bz2" -o -iname "*.xz" \
-o -iname "*.7z" -o -iname "*.rar" \)
```

**Expected output**

```text
/home/student/webserver-vulnerabilities.zip
```

If other archives exist, move them to a separate directory before completing the exercise.

---

## Final Verification Checklist

| Task | Expected result |
|---|---|
| Highest Top CVSS workload CVE | Identified |
| Vulnerability deferral | 30 days |
| Exception request | Approved |
| CVE status | Deferred |
| Collection name | `webserver-collection` |
| Deployment matching pattern | `.*webserver.*` |
| Cluster | `central-cluster` |
| Report name | `webserver-vulnerabilities` |
| Report generated | Successfully |
| Report downloaded | Successfully |
| Report location | `/home/student/webserver-vulnerabilities.zip` |
| Number of archives in destination | 1 |

---

## Lab Preparation Requirements

**You do not need a dedicated `lab start` command for this exercise** if your existing environment already contains the required resources.

Before recording your YouTube demonstration, verify the following prerequisites.

| Prerequisite | Requirement |
|---|---|
| RHACS Central | Installed and accessible |
| Secured cluster | `central-cluster` registered and healthy |
| RHACS Scanner | Operational |
| webserver deployment | Running |
| Workload CVEs | Available |
| Deferral duration | 30-day option available |
| User permissions | Administrator or equivalent |
| Workstation user | `student` |

Check whether webserver deployments already exist in your cluster.

```bash
oc get deployments -A | grep -i webserver
```

If no deployments are returned, prepare webserver workloads before beginning this exercise.

**My recommendation:** Create at least two practice deployments named `webserver-app` and `webserver-frontend`. This will demonstrate the usefulness of collection-based filtering and make your vulnerability reporting exercise more practical.

I have retained the `webserver` application and 30-day deferral period while changing the report name, collection name, destination machine, and directory to match your practice lab. The procedure follows RHACS 4.6 documentation and has not been executed against your live cluster.
