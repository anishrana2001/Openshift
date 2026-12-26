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

### Task 5.6. Validate Enforcement Across Multiple Package Management Utilities

Verify that the policy created in Task 5.1 detects software installation attempts performed using different package management utilities commonly available in RHEL-based container images.

Create the following deployments in the `atlas-testing` namespace:

| Deployment name | Container image |
|---|---|
| `dnf-validation` | `registry.access.redhat.com/ubi9/ubi:latest` |
| `yum-validation` | `registry.access.redhat.com/ubi9/ubi:latest` |
| `microdnf-validation` | `registry.access.redhat.com/ubi9/ubi-minimal:latest` |

Ensure that all three deployments have running containers.

Access each container and attempt to install the `tree` package using the package management utility corresponding to its deployment name.

Verify that the policy detects each installation attempt and initiates runtime enforcement against the offending pod.

Review the corresponding violations in the RHACS portal and identify the actual executable name and process arguments captured for each installation attempt.

Correct the policy criteria if any required package management utility is not detected.

Record the result of each test.

### Task 5.7. Verify Pod Termination and Automatic Workload Recovery

Verify the behaviour of an OpenShift deployment following runtime enforcement by RHACS.

Create a deployment named `runtime-recovery-test` with **three replicas** in the `atlas-production` namespace using the image `registry.access.redhat.com/ubi9/ubi:latest`.

Ensure that all three pods are running and ready.

Record the following information before triggering the policy violation:

- Deployment name
- Desired replica count
- Available replica count
- Pod names
- Pod UIDs
- Pod restart counts

Access one of the running pods and attempt to install the `tree` package.

Monitor the deployment and its associated pods during and after runtime enforcement.

Verify that the following conditions are satisfied:

- RHACS detects the unauthorized software installation attempt.
- RHACS terminates the offending pod.
- The remaining two pods continue running without interruption.
- The OpenShift deployment controller automatically creates a replacement pod.
- The replacement pod has a different UID from the terminated pod.
- The deployment returns to three available replicas.
- The corresponding runtime policy violation remains available for investigation in the RHACS portal.

Record the observations before and after enforcement.

---

## Evaluation

Review the results of all tests and confirm that:

- The `Block-Unauthorized-Package-Installation` policy is configured with High severity.
- The policy is configured for the Runtime lifecycle stage.
- The policy detects software installation processes associated with RHEL, Fedora Linux and CentOS Linux.
- Runtime enforcement is enabled.
- Software installation attempts trigger enforcement in namespaces whose names begin with `atlas`.
- The policy does not apply to namespaces outside the `atlas` naming pattern.
- Normal container operations do not trigger the policy.
- Software installation attempts using `dnf`, `yum` and `microdnf` are detected.
- Runtime policy violations are visible in the RHACS portal.
- Offending pods are terminated without unnecessarily disrupting other replicas.
- The deployment controller automatically restores the desired replica count following runtime enforcement.

Correct any configuration issues and repeat the relevant tests until the expected behaviour is verified.

---

## Important

- The RHACS Sensor and Collector components must be installed and operational on the secured cluster.
- Runtime process monitoring and enforcement must be operational before students start the exercise.
- The namespace scope must match names beginning with `atlas`. Use the regular expression `^atlas.*$` in the policy's namespace scope configuration.
- Ensure that all six test namespaces exist before running the validation steps.
- Ensure that the required package management utilities are available inside their respective container images.
- Package repository connectivity, insufficient container privileges and unrelated security policies may independently prevent software installation. Verify specifically whether the policy created in Task 5.1 triggers enforcement.
- Runtime process detection and pod termination can occur after an installation process starts. Verify enforcement through RHACS violations and pod events.
- Testing with UBI images validates RHEL-based workloads. Separate Fedora and CentOS images are required to independently validate those distributions.

**Note:** The following container images can be used for testing purposes.

```text
registry.access.redhat.com/ubi9/ubi:latest
registry.access.redhat.com/ubi9/ubi-minimal:latest
```

---

**The two additional tasks introduced are:**

- **Task 5.6 – Multiple Package Management Utilities:** Tests students' understanding of process-based policy criteria and detection coverage.
- **Task 5.7 – Pod Termination and Automatic Workload Recovery:** Tests students' understanding of RHACS runtime enforcement, pod lifecycle, replica management and OpenShift workload recovery.
