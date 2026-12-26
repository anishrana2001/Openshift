# EX430 – Implement Runtime Security Policies

## How to prepare the lab

As the `student` user on the `workstation` machine, prepare the lab environment by running the following commands:

```bash
wget https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX430/v4.6/10-00-task-runtime-security-policy.sh
chmod +x 10-00-task-runtime-security-policy.sh
bash 10-00-task-runtime-security-policy.sh
```

> **Instructor note:** The above preparation script is a proposed filename and must be created and uploaded to the repository before use.

## Task 5. Implement Runtime Security Policies

### Task 5.1. Create a Runtime Security Policy

In RHACS, create a security policy named `Block-Unauthorized-Package-Installation` with **High** severity and configure it to evaluate workloads during the **Runtime** lifecycle stage.
- Configure the policy to detect and prevent unauthorized software installation using package management utilities inside running containers based on Red Hat Enterprise Linux (RHEL), Fedora Linux or CentOS Linux.
- Apply the policy only to namespaces whose names has `atlas`. For example, namespaces named `atlas-apps`, `server-atlas-testing` and `atlas-production` must be included in the policy scope, while namespaces outside this naming pattern must remain outside its scope.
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

### Step 6. Review and save

Review the cloned policy configuration and click **Save**.

Leave the original Red Hat policy unchanged.

## 3. Important consideration during validation

Because the original Red Hat policy is enabled by default, you may still receive violations outside the `atlas` namespaces from the original policy.

| Namespace | Original policy | Cloned policy |
|---|---|---|
| `atlas-apps` | May alert | Enforce |
| `atlas-testing` | May alert | Enforce |
| `atlas-production` | May alert | Enforce |
| `nova-apps` | May alert | Outside scope |
| `cosmos-testing` | May alert | Outside scope |
| `stellar-production` | May alert | Outside scope |

Students must verify the **exact policy name** when investigating violations.

## 4. Official Red Hat references

- [RHACS 4.6 – Managing Security Policies](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/html/operating/managing-security-policies)
  - Section 6.2.3 – Modifying existing security policies
  - Section 6.3.5 – Default security policies
- [RHACS 4.6 – Operating Guide PDF, page 104](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/pdf/operating/Red_Hat_Advanced_Cluster_Security_for_Kubernetes-4.6-Operating-en-US.pdf#page=104)

**My recommendation for your EX430 lab:** Keep the original question unchanged so students must determine the appropriate implementation method themselves. In the solution document, use the cloning approach as the primary method. This teaches students how to discover, reuse and customize existing Red Hat security policies.
**The two additional tasks introduced are:**

- **Task 5.6 – Multiple Package Management Utilities:** Tests students' understanding of process-based policy criteria and detection coverage.
- **Task 5.7 – Pod Termination and Automatic Workload Recovery:** Tests students' understanding of RHACS runtime enforcement, pod lifecycle, replica management and OpenShift workload recovery.

# 🎓 End of Lab

</details>
