# EX430 – Implement Deploy-Time Security Policies

## How to prepare the lab

As the `student` user on the `workstation` machine, prepare the lab environment by running the following commands:

```bash
wget https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX430/v4.6/09-00-task-deploy-time-security-policy.sh
chmod +x 09-00-task-deploy-time-security-policy.sh
sh 09-00-task-deploy-time-security-policy.sh
```

## Task 4. Implement Deploy-Time Security Policies

### Task 4.1. Create a Deploy-Time Security Policy

In RHACS, create a security policy named `Block-Restricted-HTTPD-Image` with **High** severity and with below requirements: 
- configure it to evaluate workloads during the **Deploy** lifecycle stage.
- Configure the policy to identify containers using the image `registry.access.redhat.com/ubi9/httpd-24:1-331`.
- Apply the policy only to namespaces whose names begin with `orion`. For example, namespaces named `orion-apps`, `orion-test` and `orion-production` must be included in the policy scope, while namespaces outside this naming pattern must remain outside its scope.
- Configure the policy action as **Inform and enforce**, and enable deploy-time enforcement so that matching workloads are rejected during deployment.

### Task 4.2. Validate Policy Enforcement Across Multiple Namespaces

- Verify that the policy created in Task 4.1 is enforced in namespaces covered by the `orion` naming pattern.
- Attempt to deploy the image `registry.access.redhat.com/ubi9/httpd-24:1-331` in each of the following namespaces: `orion-apps`, `orion-test` and `orion-production`.
- For each test, verify that RHACS rejects the deployment at deploy time and review the corresponding policy violation in the RHACS portal. Record the result of each test.

### Task 4.3. Verify That Namespaces Outside the Policy Scope Are Not Affected

- Verify that the policy does not apply to namespaces whose names do not begin with `orion`.
- Attempt to deploy the same image, `registry.access.redhat.com/ubi9/httpd-24:1-331`, in the `nebula-apps`, `deploy-si` and `production` namespaces.
- Confirm that this particular RHACS policy does not reject these deployments. Record the result of each test.
- Other RHACS policies, Kubernetes admission controls or image-pull failures may still prevent a deployment.
- For this task, verify specifically whether the policy created in Task 4.1 applies to the namespace being tested.

### Task 4.4. Verify Deployment of an Image That Is Not Restricted by This Policy

- Verify that the policy created in Task 4.1 does not block a different image in a namespace covered by the policy scope.
- Create a deployment named `approved-test` in the `orion-apps` namespace using the image `registry.access.redhat.com/ubi9/ubi:latest`.
- Verify that the deployment is not rejected by the `Block-Restricted-HTTPD-Image` policy and check its status in OpenShift.

**Record the result of this test.**

---

## Evaluation

Review the results of all tests and confirm that:

- The `Block-Restricted-HTTPD-Image` policy is configured for the Deploy lifecycle stage.
- The policy identifies the image `registry.access.redhat.com/ubi9/httpd-24:1-331`.
- Deployments using that image are rejected in namespaces whose names begin with `orion`.
- The policy does not apply to namespaces outside the `orion` naming pattern.
- A deployment using `registry.access.redhat.com/ubi9/ubi:latest` is not blocked by this policy in the `orion-apps` namespace.

Correct any configuration issues and repeat the relevant tests until the expected behaviour is verified.

## Important

The RHACS admission controller must be configured and operational on the secured cluster for deploy-time enforcement to reject matching workloads. Confirm this prerequisite before students start the exercise.

The namespace scope must match names beginning with `orion`; use the regular expression `^orion.*$` in the policy's namespace scope configuration. Ensure that the test namespaces exist before running the validation steps.
