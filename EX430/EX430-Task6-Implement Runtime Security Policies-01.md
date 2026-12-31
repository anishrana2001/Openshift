
## EX430 – Task 6- Implement Runtime Security Policies

![OpenShift](https://img.shields.io/badge/OpenShift-4.18-EE0000?logo=redhatopenshift&logoColor=white)
![Build](https://img.shields.io/badge/Implement_Runtime_Security_policies-2496ED?logo=docker&logoColor=white)
![Project](https://img.shields.io/badge/Project-atlas-7B42BC)
![Guide](https://img.shields.io/badge/Guide-Student_Ready-2EA44F)

</div>


### Task 5.1. Create a Runtime Security Policy

In RHACS, create a security policy named `Block-Unauthorized-Package-Installation` with **High** severity and configure it to evaluate workloads during the **Runtime** lifecycle stage.
- Configure the policy to detect and prevent unauthorized software installation using package management utilities inside running containers based on Red Hat Enterprise Linux (RHEL), Fedora Linux or CentOS Linux.
- Apply the policy only to namespaces whose names maching `atlas`. For example, namespaces named `atlas-apps`, `server-atlas-testing` and `atlas-production` must be included in the policy scope, while namespaces outside this naming pattern must remain outside its scope.
- Configure the policy action as **Inform and enforce**, and **`enable runtime`** enforcement so that RHACS terminates offending pods when a matching software installation process is detected.

### Task 5.2. Validate Runtime Policy Enforcement Across Multiple Namespaces

- Verify that the policy created in Task 5.1 is enforced in namespaces covered by the `atlas` naming pattern.
- Create a deployment named `package-manager-test` using the image `registry.access.redhat.com/ubi9/ubi:latest` in each of the following namespaces:

  - `atlas-apps`
  - `atlas-testing`
  - `atlas-production`

- Ensure that the containers remain running so that runtime testing can be performed.
- Access each running container and attempt to install the `tree` package using an appropriate package management utility.
- For each test, verify that RHACS detects the software installation attempt and initiates runtime enforcement against the offending pod.
- Review the corresponding policy violation in the RHACS portal and record the result of each test.

### Task 5.3. Verify That Namespaces Outside the Policy Scope Are Not Affected

- Verify that the policy does not apply to namespaces whose names do not begin with `atlas`.
- Create a deployment named `package-manager-test` using the same container image in each of the following namespaces:

  - `nova-apps`
  - `cosmos-testing`
  - `stellar-production`

- Access each running container and attempt to install the `tree` package.
- Confirm that the `Block-Unauthorized-Package-Installation` policy does not trigger runtime enforcement against these workloads.
- Record the result of each test.

### Task 5.4. Verify That Normal Container Operations Are Not Affected

- Verify that the policy created in Task 5.1 does not interfere with normal container operations in namespaces covered by the policy scope.
- Access a running container in the `atlas-apps` namespace and perform the following operations:

  - Display the operating system information.
  - List the contents of the `/tmp` directory.
  - Display the current user identity.
  - Create a temporary file named `runtime-validation.txt` in the `/tmp` directory.
  - Display the contents of the temporary file.

- Verify that these operations do not trigger the `Block-Unauthorized-Package-Installation` policy and that the pod remains operational.
- Record the result of the test.

### Task 5.5. Investigate Runtime Policy Violations

In the RHACS portal, review the runtime policy violations generated during Task 5.2.

Identify and record the following information for each violation:

- Policy name
- Policy severity
- Lifecycle stage
- Cluster name
- Namespace
- Deployment name
- Pod name
- Violating process name
- Process arguments
- Enforcement action
- Violation timestamp

Determine whether the enforcement action was successfully executed against each offending pod.

<details>
<summary><strong>✅ 🚀 Show the complete solution and explanation</strong></summary>




## Solution:

Yes, we can clone the existing Red Hat policy. **For this EX430 exercise, cloning is the better approach.** I overlooked the built-in policy when preparing the earlier solution.

I verified this against the official Red Hat RHACS 4.6 documentation.

## 1. Existing Red Hat policy

Red Hat already provides the following default security policy. [docs.redhat.com](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/pdf/operating/Red_Hat_Advanced_Cluster_Security_for_Kubernetes-4.6-Operating-en-US.pdf?utm_source=chatgpt.com#page=104)

| Parameter | Default configuration |
|---|---|
| Policy name | **Red Hat Package Manager Execution** |
| Lifecycle stage | Runtime |
| Status | Enabled |
| Purpose | Detect package manager execution on Red Hat, Fedora and CentOS containers |

Red Hat also explicitly states that default policies must be cloned before their criteria can be edited. [Red Hat Documentation](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/html/operating/managing-security-policies?utm_source=chatgpt.com)

## 2. Revised solution for Task 5.1

### Step 1. Locate the existing policy

1. Log in to the RHACS portal.
2. Navigate to **Platform Configuration → Policy Management**.
3. Search for the following policy.

```text
Red Hat Package Manager Execution
```

### Step 2. Clone the existing policy

1. Select **Red Hat Package Manager Execution**.
2. Click **Actions → Clone policy**.
3. Configure the cloned policy with the following details.

| Parameter | Value |
|---|---|
| Policy name | `Block-Unauthorized-Package-Installation` |
| Severity | High |
| Category | Retain the existing category |
| Lifecycle stage | Runtime |
| Event source | Deployment |
| Rules | Retain the existing rules initially |

### Step 3. Review the existing policy rules

Keep the inherited process detection criteria initially.

Verify whether the existing rules cover the package managers required for Task 5.6.

- `yum`
- `dnf`
- `microdnf`
- `rpm`

Modify the cloned policy only if the required coverage is missing.

**Important:** The built-in policy detects package manager execution, which is broader than software installation alone. If you want to restrict only installation commands, additional process argument criteria may be necessary.

### Step 4. Configure policy scope

Navigate to **Policy behavior → Scope → Add inclusion scope**.

| Parameter | Value |
|---|---|
| Cluster | Your secured lab cluster |
| Namespace | `^atlas.*$` |
| Deployment labels | Leave empty |
| Exclusion scope | None |

### Step 5. Configure enforcement

Navigate to **Policy behavior → Actions**.

| Parameter | Value |
|---|---|
| Activation state | Enabled |
| Enforcement | Inform and enforce |
| Runtime enforcement | Enabled |
| Notifications | Optional |

### Step 6. Post checks.
```
[student@workstation ~]$ oc project
Using project "default" on server "https://api.ocp4-mng.example.com:6443".

[student@workstation ~]$ oc new-project atlas-apps
[student@workstation ~]$ oc create deployment image3 --image=registry.access.redhat.com/ubi9/httpd-24:1-331
deployment.apps/image3 created
[student@workstation ~]$ oc get pods
NAME                      READY   STATUS    RESTARTS   AGE
image3-68f67b6dc5-r6qdr   1/1     Running   0          6s

[student@workstation ~]$ oc exec -it image3-68f67b6dc5-r6qdr -- /bin/bash
bash-5.1$ yum install httpd
command terminated with exit code 137

[student@workstation ~]$ oc new-project test-domain
[student@workstation ~]$ oc create deployment image3 --image=registry.access.redhat.com/ubi9/httpd-24:1-331
deployment.apps/image3 created

[student@workstation ~]$ oc get pods
NAME                      READY   STATUS    RESTARTS   AGE
image3-68f67b6dc5-fgd47   1/1     Running   0          6s

[student@workstation ~]$ oc exec -it image3-68f67b6dc5-fgd47 -- /bin/bash
bash-5.1$ yum install httpd 
2026-12-30 03:35:42,225 [ERROR] yum:242:MainThread @logutil.py:241 - [Errno 13] Permission denied: '/opt/app-root/src/.cache' - Further logging output will be written to stderr
Not root, Subscription Management repositories not updated
Error: This command has to be run with superuser privileges (under the root user on most systems).
bash-5.1$ 
```
# 🎓 End of Lab

</details>

