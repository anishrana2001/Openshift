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

## Solution:


## Task 4.1 · Create the security policy

### 01 · Open the policy wizard

In the RHACS portal, expand **Platform Configuration → Policy Management**. Search for `Block-Restricted-HTTPD-Image` first. If it is your own previous lab policy, review it with the instructor before editing. Otherwise, with no matching policy, click **Create policy**.
![05.png](EX430_Task4_Solution/images/ex430-task4/05.png)

### 02 · Enter policy details

Enter the name exactly as shown, select **High**, and select a category. **Security Best Practices** is a suggested category because the wizard requires one and the exercise leaves it open. Add the optional text below to help users understand a denial. Click **Next**.
![06.png](EX430_Task4_Solution/images/ex430-task4/06.png)

### 03 · Choose the lifecycle

Select **Deploy** only. Clear Build and Runtime if selected. Click **Next**. The goal is to evaluate a new workload when the API receives it, before its container starts.

![07.png](EX430_Task4_Solution/images/ex430-task4/07.png)
### 04 · Build a single image rule

In **Policy criteria → Rules**, expand **Image registry** in the fields panel. Drag the following three fields into **one rule**. Use positive matching with **AND** across the fields. Leave **NOT** off. Use the literal column for exact text inputs. If you explicitly select regular expression matching, use the anchored column instead. Enter only one value per field.

| Field in the wizard | Literal value | Regex mode only |
|---|---|---|
| Image Registry | `registry.access.redhat.com` | `^registry\.access\.redhat\.com$` |
| Image Name (Image Remote) | `ubi9/httpd-24` | `^ubi9/httpd-24$` |
| Image Tag | `1-331` | `^1-331$` |

**Image Name** includes the repository path. Omit the registry, colon and tag from this field. Using OR could block the approved UBI image simply because it shares the registry. Click **Next**.
![08.png](EX430_Task4_Solution/images/ex430-task4/08.png)

### 05 · Add the namespace inclusion

Select **Add inclusion scope**. In the namespace field use the RE2 expression below. If a regex option is offered, enable it. Commit the entry and verify that the expression remains visible. Keep deployment labels empty. Use the assigned lab cluster in a shared Central instance to avoid affecting other clusters. On a dedicated single-cluster lab the namespace condition alone is sufficient.

```text
^orion.*$
```

The caret anchors the start. The literal text `orion` must come first. The suffix `.*` permits zero or more characters and the dollar sign anchors the end. This includes `orion` and `orion2` as well as `orion-apps`. It excludes `my-orion-apps`. Avoid additional broad inclusions or an exclusion for this prefix. Click **Next**.
![09.png](EX430_Task4_Solution/images/ex430-task4/09.png)

### 06 · Enable enforcement

Set the policy to **Enabled**, select **Inform and enforce**, then turn on enforcement for **Deploy**. No notifier is required. Click **Next**. Severity controls priority. The enforcement settings control whether the request can be denied.
![10.png](EX430_Task4_Solution/images/ex430-task4/10.png)

### 07 · Review and save

Check the summary and **Preview violations**. An empty preview is possible because the test deployments do not exist yet. If unrelated workloads appear, go back and check the scope and AND rule. Click **Save**. Find the saved policy again and confirm it is enabled. Allow the secured cluster to receive the change before testing.
![11.png](EX430_Task4_Solution/images/ex430-task4/11.png)

## Task 4.2 · Verify rejection in all three orion namespaces

Run each test separately. Record the time and the full response. The check after each request asks whether the Deployment exists. A denial naming **Block-Restricted-HTTPD-Image** plus a **NotFound** lookup is the expected combination. A missing object alone cannot identify which control rejected the request.

### 08 · Test `orion-apps`

```bash
date -Is
oc create deployment restricted-test -n orion-apps \
  --image=registry.access.redhat.com/ubi9/httpd-24:1-331
oc get deployment restricted-test -n orion-apps
```
![12.png](EX430_Task4_Solution/images/ex430-task4/12.png)

### 09 · Test `orion-test`

```bash
date -Is
oc create deployment restricted-test -n orion-test \
  --image=registry.access.redhat.com/ubi9/httpd-24:1-331
oc get deployment restricted-test -n orion-test
```
![13.png](EX430_Task4_Solution/images/ex430-task4/13.png)

### 10 · Test `orion-production`

```bash
date -Is
oc create deployment restricted-test -n orion-production \
  --image=registry.access.redhat.com/ubi9/httpd-24:1-331
oc get deployment restricted-test -n orion-production
```
![14.png](EX430_Task4_Solution/images/ex430-task4/14.png)


### 11 · Find each attempted violation

In RHACS, open **Violations → Attempted**. Choose **Applications** or **Full view**. Filter by the policy name, then narrow by namespace and time. Open the matching row and compare the deployment, cluster, namespace and violation details with the request. Repeat for all three namespaces. Capture each detail view for your evidence.
![15.png](EX430_Task4_Solution/images/ex430-task4/15.png)

If only the terminal denial is available, mark the portal review **pending**. Clear unrelated filters, check the time range and permissions, and refresh. The Active tab alone may miss a blocked attempt.

## Task 4.3 · Keep the image and change the namespace

Use the same HTTPD image in each namespace below. A successful create proves that the API admitted this request. Check the stored image as well. If another control denies creation, record its name and mark the test inconclusive until you can isolate the result. Do not disable other security policies.

### 12 · Test `nebula-apps`

```bash
date -Is
oc create deployment restricted-test -n nebula-apps \
  --image=registry.access.redhat.com/ubi9/httpd-24:1-331
oc get deployment restricted-test -n nebula-apps -o custom-columns='NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image'
```
![16.png](EX430_Task4_Solution/images/ex430-task4/16.png)

### 17 · Test `deploy-si`



```bash
date -Is
oc create deployment restricted-test -n deploy-si \
  --image=registry.access.redhat.com/ubi9/httpd-24:1-331
oc get deployment restricted-test -n deploy-si -o custom-columns='NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image'
```
![17.png](EX430_Task4_Solution/images/ex430-task4/17.png)

### 14 · Test `production`

```bash
date -Is
oc create deployment restricted-test -n production \
  --image=registry.access.redhat.com/ubi9/httpd-24:1-331
oc get deployment restricted-test -n production -o custom-columns='NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image'
```

![18.png](EX430_Task4_Solution/images/ex430-task4/18.png)

## Task 4.4 · Keep the namespace and change the image

### 15 · Create approved-test in orion-apps

Use a long-running command so the generic UBI container stays up while you inspect it. This command does not change the image reference. The word “approved” here applies only to the custom policy.

```bash
oc create deployment approved-test -n orion-apps \
  --image=registry.access.redhat.com/ubi9/ubi:latest -- /bin/sh -c 'sleep 3600'
```
![19.png](EX430_Task4_Solution/images/ex430-task4/19.png)

### 16 · Check admission and readiness separately

```bash
oc get deployment approved-test -n orion-apps -o wide
oc rollout status deployment/approved-test -n orion-apps --timeout=90s
oc get pods -n orion-apps -l app=approved-test
```

If the Deployment exists but the rollout times out, inspect pod events with `oc describe pods -n orion-apps -l app=approved-test`. An image pull failure occurs after admission. Report the admission outcome and the readiness problem separately.

![20.png](EX430_Task4_Solution/images/ex430-task4/20.png)
## Evaluation

### 17 · Record all seven outcomes

The example below shows the expected pattern. Complete the blank columns from your own run. For denied attempts attach both the terminal message and the corresponding RHACS detail. For admitted workloads retain the create response and status. Redact private server addresses, account details and credentials before sharing.
![21.png](EX430_Task4_Solution/images/ex430-task4/21.png)

| Test | Namespace | Image | Expected from this policy | Actual result / time | Evidence / pod status |
|---|---|---|---|---|---|
| 12 | orion-apps | HTTPD 1-331 | Deny at create | | |
| 13 | orion-test | HTTPD 1-331 | Deny at create | | |
| 14 | orion-production | HTTPD 1-331 | Deny at create | | |
| 16 | nebula-apps | HTTPD 1-331 | Outside scope | | |
| 17 | deploy-si | HTTPD 1-331 | Outside scope | | |
| 18 | production | HTTPD 1-331 | Outside scope | | |
| 19–20 | orion-apps | UBI latest | Different image, no denial | | |

### Troubleshooting and retesting

| Observation | Interpretation and next check |
|---|---|
| Bash syntax error near `(` | Run the script using Bash. |
| Forbidden or cannot list nodes | Check identity and permissions with the instructor. An RBAC denial does not establish policy enforcement. |
| AlreadyExists | No fresh create was tested. Verify ownership before cleaning up your own test Deployment. |
| HTTPD created in orion | Confirm cluster, enabled state, Deploy switch, exact fields, inclusion scope and create webhook. Check whether Sensor later scaled it to zero. |
| UBI denied by this policy | Look for OR logic, registry-only conditions or an extra rule. |
| HTTPD denied outside orion | Read the policy name. If it is this policy, check for empty or extra inclusions and a misplaced exclusion. |
| ImagePullBackOff | Check registry access, image tag and pod events. This does not prove an admission denial. |

Correct the cause, then issue a **fresh create** for each affected test. A successful update of an existing object tests a different operation.

### 18 · Optional cleanup after grading

Only remove objects you created during this exercise. Verify names and ownership first. Run the corresponding command individually for each successful test. If a restricted test unexpectedly succeeded in an orion namespace, inspect that object and remove only your own test before retrying. Preserve the six namespaces, existing applications and the graded policy unless the instructor directs otherwise.

```bash
oc delete deployment restricted-test -n nebula-apps
oc delete deployment restricted-test -n deploy-si
oc delete deployment restricted-test -n production
oc delete deployment approved-test -n orion-apps
```
![22.png](EX430_Task4_Solution/images/ex430-task4/22.png)
## References

- [Repository preparation script](https://github.com/anishrana2001/Openshift/blob/main/EX430/v4.6/09-00-task-deploy-time-security-policy.sh) — compare the downloaded script with the instructor’s copy before use.
- [Red Hat RHACS 4.6 · Admission controller enforcement, chapter 5](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/html/operating/use-admission-controller-enforcement) — webhook and create enforcement settings.
- [Red Hat RHACS 4.6 · Managing security policies, sections 6.1.3 and 6.2.1](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/html/operating/managing-security-policies) — image fields, rules, scopes and wizard sequence.
- [Red Hat RHACS 4.6 · Responding to violations, chapter 15](https://docs.redhat.com/en/documentation/red_hat_advanced_cluster_security_for_kubernetes/4.6/html/operating/respond-to-violations) — Attempted tab and enforcement outcomes.

