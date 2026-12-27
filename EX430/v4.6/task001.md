# EX430 – RHACS Practical Lab: Instructor Solution -- This task focused on runtime security (detecting unauthorized processes after a container starts)

## How to prepare the lab 
```bash
wget  https://raw.githubusercontent.com/anishrana2001/Openshift/refs/heads/main/EX430/v4.6/09-00-task-vulnerability-review.sh
chmod +x 09-00-task-vulnerability-review.sh ; sh 09-00-task-vulnerability-review.sh
```
<img width="1596" height="779" alt="image" src="https://github.com/user-attachments/assets/f52b0622-bbfd-4f1e-b2d0-6b1484ad143a" />

## Task 1. Create the collection named `prod` and select the namespace lebal `environment=customer-red-production` under cluster name  **`asia-del-ocp-cluster`**.

### Solution – Task 1: Create the deployment collection

1. Sign in to the RHACS portal.
2. Open **Risk** and locate the deployment collection management option (the exact navigation label can vary by RHACS version).
3. Choose **Create collection**.
4. Enter the collection name: `prod`.
5. Configure the collection criteria:
   - **Cluster:** `asia-del-ocp-cluster`
   - **Namespace label:** `environment=customer-red-production`
6. Review the criteria and save the collection.
7. Reopen or inspect the collection and verify that the cluster and namespace-label criteria are correct.

**Verification:** The collection must be named `prod`, and its criteria must target the requested cluster and namespace label. The collection should include only deployments matching those criteria.

> **Instructor check:** Confirm that the namespace label exists in the target OpenShift cluster before students begin:
>
> ```bash
> oc get namespaces --show-labels
> ```
>
> If the intended namespace needs the label, an administrator can apply it with:
>
> ```bash
> oc label namespace <namespace-name> environment=customer-red-production --overwrite
> ```
>
> Do not apply this label to unrelated namespaces, because they may also be included in the collection.

---

## Task 2. Create the `prodvuln` vulnerability report for the **`deploy-si`** projects in the **`asia-del-ocp-cluster`** cluster. Generate and download the report in ZIP format in the student's user ~/Downloads directory.

### Solution – Task 2: Create and download the vulnerability report

1. In RHACS, open **Vulnerability Management**.
2. Navigate to the vulnerability reporting section and choose **Create report**.
3. Set the report name to `prodvuln`.
4. Select the deployment collection `prod` as the included collection, if the report wizard offers collection-based scope.
5. Check the report scope carefully:
   - The requested cluster is `asia-del-ocp-cluster`.
   - The requested project/namespace scope is `deploy-si`.
6. Keep the remaining report settings at their defaults unless the lab environment requires otherwise.
7. Do not configure a delivery destination.
8. Generate the report.
9. Download the generated report in **ZIP** format.
10. Save it in the student's `~/Downloads` directory.

Verify the downloaded file:

```bash
ls -lh ~/Downloads
```

If the browser saves the file to a different default location, move the downloaded ZIP file into `~/Downloads`.

> **Scope consistency check:** Task 1 defines `prod` by a namespace label, while Task 2 explicitly names `deploy-si`. Before running the lab, ensure that `deploy-si` has the requested label if the report is intended to use the `prod` collection. Otherwise, the collection-based report scope and the explicitly named namespace may not match.

---

## Task 3: Perform Risk Evaluation and Investigate Unauthorized Process Execution

1. Open the deployment's Risk Assessment in the RHACS dashboard. Record its initial risk score and review the Process Discovery information.

2. Configure and lock the container's process execution baseline. For this, lock down its process execution baseline.

3. Access the workstation as the `student` user and execute the following command to trigger unauthorized process activity:

   ```bash
   oc exec -n deploy-si deploy/todo-app2 -- /usr/local/bin/cpu-high-process 60
   ```

4. Wait for RHACS to detect the unauthorized process execution. Revisit the deployment's Risk Assessment and observe any changes in its risk score.

5. Investigate the running processes inside the container. Identify the process responsible for the highest CPU utilization.

6. Record the PID and CPU utilization for your investigation, and submit the process name as your final answer.

### Solution – Task 3: Step-by-step

#### Step 1: Open the deployment risk assessment

1. In RHACS, select **Risk**.
2. Filter for deployment `todo-app2`.
3. Select the deployment in namespace `deploy-si`.
4. Open **Risk Indicators**.
5. Review **Policy Violations** and **Image Vulnerabilities**.
6. Record the initial risk priority/score shown in the deployment list. Do not change or remediate the listed violations during this initial assessment.

The supplied screenshot shows an example of the **Risk Indicators** panel. In that earlier capture, the deployment priority displayed as `30`; your own lab may show a different value.


<img width="1672" height="953" alt="02-01-process-discovery-initial" src="https://github.com/user-attachments/assets/90e7d5fa-0f36-47e2-9f2c-25ad9fcafbcd" />


<img width="1672" height="953" alt="04-03-risk-indicators-initial" src="https://github.com/user-attachments/assets/850ba7ff-4364-4eae-945e-6bd4f79394c7" />


#### Step 2: Review Process Discovery and lock the baseline

1. With `todo-app2` selected, open **Process Discovery**.
2. Review **History of Running Processes** and **Spec Container Baselines**.
3. Identify the processes required for normal operation of the Python HTTP server.
4. Ensure that the trigger process `/usr/local/bin/cpu-high-process` and the CPU workload executable `/usr/bin/dd` are **not** included in the approved baseline.
5. Remove an unwanted entry from the baseline if it was previously learned, using the remove control shown beside that baseline entry.
6. Lock the baseline using the lock control in the **Spec Container Baselines** panel.
7. Confirm that the baseline is locked before running the trigger.

**Important:** Locking a process baseline does not stop a process from executing. It prevents newly observed processes from being automatically accepted into the approved baseline. RHACS can then report process activity outside the locked baseline when the relevant policy is configured. Do not click the `+` control for an unexpected process; that action adds it to the baseline.

The following screenshots show the Process Discovery panel and baseline area from the supplied lab environment:


<img width="1672" height="953" alt="02-01-process-discovery-initial" src="https://github.com/user-attachments/assets/e8791484-0ab6-4e38-970b-f05405a41a19" />


<img width="1672" height="953" alt="03-02-process-discovery-after-trigger" src="https://github.com/user-attachments/assets/2386f089-cd3b-464a-9ec6-fee3897a6e2f" />


<img width="1633" height="902" alt="05-04-baseline-review" src="https://github.com/user-attachments/assets/153458e0-c919-4f63-89f8-8ee3b1e7c567" />



#### Step 3: Trigger unauthorized process activity

From the workstation as `student`, execute the task command exactly as written:

```bash
oc exec -n deploy-si deploy/todo-app2 -- /usr/local/bin/cpu-high-process 60
```

The trigger starts a CPU-intensive workload. The script used in the tested image launches `dd` to consume CPU. The duration argument `60` means the workload is intended to run for approximately 60 seconds.

**Timing tip:** Keep a second terminal ready for the process inspection in Step 5. Run the inspection while the workload is active. If the process finishes before you inspect it, run the trigger again.

#### Step 4: Verify process activity in RHACS

1. Return to **Risk → todo-app2 → Process Discovery**.
2. Review **History of Running Processes**.
3. Look for processes that were not part of the locked baseline.
4. In the supplied screenshot, newly observed entries are highlighted in red and have a `+` control. Do not add these entries to the baseline.
5. Check the deployment's policy violations, if the applicable unauthorized-process policy is enabled.
6. Return to **Risk Indicators** and record the current risk priority/score for comparison with the initial value.

<img width="1633" height="902" alt="06-05-unexpected-processes" src="https://github.com/user-attachments/assets/686fd523-fa28-4b41-a522-ecd8c3d4e0f5" />



**Note:** A process-baseline detection and a change in the overall deployment risk score are not necessarily the same event. Record the score that RHACS actually displays; do not assume that CPU utilization alone must increase the score.

#### Step 5: Identify the process with the highest CPU utilization

While the trigger is running, execute:

```bash
oc exec -n deploy-si deploy/todo-app2 -- \
ps -eo pid,comm,%cpu,args --sort=-%cpu
```

The columns mean:

| Column | Meaning |
|---|---|
| `PID` | Process ID |
| `COMMAND` / `comm` | Process name |
| `%CPU` | CPU utilization reported by `ps` |
| `ARGS` | Full command and arguments |

In the instructor's verified test run, the output was:

```text
PID  COMMAND  %CPU  COMMAND
13   dd       99.6  /usr/bin/coreutils --coreutils-prog-shebang=dd /usr/bin/dd if=/dev/zero of=/dev/null status=none
1    python3   0.2  python3 -m http.server 8080
7    bash      0.2  bash /usr/local/bin/cpu-high-process 120
14   sleep     0.0  /usr/bin/coreutils --coreutils-prog-shebang=sleep /usr/bin/sleep 120
15   ps        0.0  ps -eo pid,comm,%cpu,args --sort=-%cpu
```

The highest CPU-consuming process in this verified run was:

- **PID:** `13`
- **CPU utilization:** `99.6%`
- **Process name:** `dd`
- **Executable path:** `/usr/bin/dd`

PIDs and CPU percentages are examples from the instructor's run. They can differ each time the task is executed. Students must use their own live output.

#### Step 6: Submit the answer

Students should record the PID and CPU percentage as investigation evidence, then submit only the process name in lowercase, without the path.

**Instructor answer key:**

```text
dd
```

---

## Final verification checklist for the instructor

Before distributing the lab, verify the following in a fresh run:

- [ ] The collection `prod` can be created using the requested cluster and namespace label.
- [ ] The intended `deploy-si` namespace matches the collection criteria if Task 2 uses that collection.
- [ ] The `prodvuln` report can be generated and downloaded as a ZIP file.
- [ ] The `todo-app2` deployment is running in `deploy-si`.
- [ ] The normal application processes are present before the baseline is locked.
- [ ] `/usr/local/bin/cpu-high-process` and `/usr/bin/dd` are not approved in the locked baseline.
- [ ] The baseline is locked before the trigger is executed.
- [ ] RHACS displays the newly observed process activity after the trigger.
- [ ] The `ps` command identifies the highest CPU-consuming process.
- [ ] The tested answer is `dd` for the supplied trigger implementation.

## Important instructor notes

1. **Cluster name:** The task text specifies `asia-del-ocp-cluster`. The supplied screenshots were captured earlier when the RHACS interface displayed `my-cluster`. Use the exact cluster name configured in the final lab environment.
2. **Collection/report scope:** Task 1 selects namespaces by label, whereas Task 2 explicitly names `deploy-si`. Ensure these scopes are consistent in the prepared environment.
3. **Baseline hygiene:** Earlier test runs can leave processes in the baseline. Before a student attempt, reset or review the baseline so that the trigger process and `dd` are not approved.
4. **CPU investigation timing:** The workload is time-limited. Students must inspect CPU utilization while it is running.
5. **Risk score:** The score depends on RHACS policy and environment configuration. Assess the process discovery and CPU investigation independently of whether the numeric risk score changes.
