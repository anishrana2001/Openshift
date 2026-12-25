# EX430 -- RHACS Risk Evaluation and Unauthorized Process Investigation

## Instructor solution and step-by-step lab walkthrough

This guide uses the custom OpenShift application:

-   **Deployment:** `todo-app2`
-   **Namespace:** `deploy-si`
-   **Expected legitimate application:** Python HTTP server on port
    `8080`
-   **Trigger script:** `/usr/local/bin/cpu-high-process`

The objective is to establish a normal process baseline, lock it,
execute an additional process, detect the baseline violation in RHACS,
and identify the process consuming the most CPU.

> **Important distinction:** A process-baseline violation is the
> dependable outcome of this exercise. CPU consumption by itself does
> not guarantee that RHACS will increase the deployment risk score.
> Record the risk score before and after, but do not make a particular
> score increase an unconditional pass criterion unless you have tested
> it in your RHACS version and policy configuration.

------------------------------------------------------------------------

## 1. Confirm the application is running normally

Log in to the OpenShift cluster as the `student` user.

``` bash
oc project deploy-si
oc get deployment todo-app2
oc get pods -o wide
oc rollout status deployment/todo-app2
```

Check that the application responds:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  python3 -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8080').status)"
```

Expected result:

``` text
200
```

If the deployment or pod is not ready, resolve that before continuing.

## 2. Make sure the trigger script is present, but is not started automatically

The container must contain the trigger script, but the normal container
startup must launch only the Python web server. Otherwise, the trigger
process will already be running when students create the baseline.

The relevant Dockerfile lines should look like this:

``` dockerfile
RUN microdnf install -y python3 bash procps-ng && \
    microdnf clean all && \
    mkdir -p /devopswala

COPY cpu-high-process /usr/local/bin/cpu-high-process

RUN chmod 0755 /usr/local/bin/cpu-high-process

EXPOSE 8080
USER 1001
WORKDIR /devopswala

CMD ["python3", "-m", "http.server", "8080"]
```

`procps-ng` provides the `ps` utility used later to inspect CPU
consumption. If your image already contains `ps`, installing this
package may not be necessary.

Do **not** use a startup command that launches `cpu-high-process` in the
background. The trigger must run only after the baseline is locked.

### Commit and push the image changes, if required

From the source repository:

``` bash
cd /home/student/ex430-task2-build

git add Dockerfile cpu-high-process
git commit -m "Prepare normal startup and process investigation tools"
git push origin main
```

If Git reports that there is nothing to commit, continue.

Start a new OpenShift build:

``` bash
oc start-build todo-app2 -n deploy-si --follow
```

Wait for the deployment rollout:

``` bash
oc rollout status deployment/todo-app2 -n deploy-si --timeout=600s
```

Confirm the trigger is available:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  test -x /usr/local/bin/cpu-high-process
echo $?
```

Expected result: `0`.

Confirm the normal application is responding again:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  python3 -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8080').status)"
```

Expected result: `200`.

## Step 3: Perform Initial Risk Assessment
1. Navigate to RHACS → Risk.
2. Locate and select the todo-app2 deployment in the deploy-si namespace.
3. Open the Risk Indicators tab.
4. Review the existing Policy Violations and Image Vulnerabilities.
5. Record the initial deployment priority score.
Do not modify any policies or attempt to resolve the existing violations.

Use this record:
```
  Observation                Value
  -------------------------- ---------------------------------
  Deployment                 `todo-app2`
  Namespace                  `deploy-si`
  Initial risk score         Record the value shown in RHACS
  Initial process activity   Record the processes shown
```
Do not assume a particular initial score. It depends on the cluster,
image, policies and RHACS configuration.

## 4. Review Process Discovery

1.  Keep the `todo-app2` deployment selected.
2.  Open the **Process Discovery** tab.
3.  Review **History of Running Processes**.
4.  Review **Spec Container Baselines**.
5.  Identify the normal application process.

For this lab, the expected application process is the Python HTTP
server. Depending on the image and RHACS display, its executable may
appear as `/usr/bin/python3` or another Python path.

Do not automatically approve every process just because it appears in
the list. Approve only processes required for normal application
operation.

### Baseline checklist

  -----------------------------------------------------------------------
  Process                             Treatment
  ----------------------------------- -----------------------------------
  Python HTTP server                  Allow as the normal application
                                      process

  `cpu-high-process`                  Do not allow in the normal baseline

  Bash used by the trigger            Do not allow as a normal
                                      application process unless your
                                      tested application genuinely
                                      requires it
  -----------------------------------------------------------------------

If the baseline contains unexpected processes, investigate why they are
running before locking it.

## 5. Lock the process execution baseline

1.  In **Spec Container Baselines**, review the listed processes.
2.  Ensure the baseline contains only the legitimate process or
    processes required by the normal application.
3.  Use the lock control in the baseline panel to lock the baseline.
4.  Confirm that the UI indicates the baseline is locked.

**Do not execute the trigger before locking the baseline.** If you
execute it first and then approve or lock the resulting process list,
you may accidentally authorize the process that the exercise is intended
to detect.

Record:

  Observation                    Value
  ------------------------------ --------------------
  Baseline configured            Yes / No
  Baseline locked                Yes / No
  Approved application process   Python HTTP server

## 6. Trigger the additional CPU-consuming process

After the baseline is locked, return to the workstation terminal.

Run:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  /usr/local/bin/cpu-high-process 60
```

The argument `60` requests a 60-second run.

The script starts its CPU workers and then exits after the specified
duration. The worker processes may be visible only while the trigger is
running. If the process has already exited before you inspect it, run
the trigger again and investigate immediately.

Do not run the trigger before the baseline is locked.

## 7. Verify the unauthorized process activity in RHACS

While the trigger is running:

1.  Return to RHACS.
2.  Open **Risk** and select `todo-app2`.
3.  Open **Process Discovery**.
4.  Review **Event Timeline** and **History of Running Processes**.
5.  Look for the process activity that was not part of the locked
    baseline.
6.  Check the RHACS violations view for a process-baseline or
    unauthorized-process-execution violation, if the applicable policy
    is enabled.

Record the observations:

  Observation                      Value
  -------------------------------- ----------------------------
  Additional process detected      Yes / No
  Unauthorized process violation   Yes / No
  Process shown by RHACS           Record the displayed name
  Risk score after trigger         Record the displayed value

The exact wording and timing of a violation depend on the RHACS version,
baseline state and policy configuration. Process discovery activity and
a policy violation are related but are not the same thing.

## 8. Identify the process with the highest CPU utilization

Run this command while the trigger is still active:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  ps -eo pid,ppid,comm,%cpu,args --sort=-%cpu
```

The columns mean:

  Column   Meaning
  -------- ----------------------------------
  `PID`    Process ID
  `PPID`   Parent process ID
  `COMM`   Process name
  `%CPU`   CPU utilization reported by `ps`
  `ARGS`   Full command and arguments

Inspect the highest CPU entries. The process with the largest `%CPU`
value is the candidate to report.

If the output is difficult to read, run:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  top -b -n 2
```

If `ps` or `top` is unavailable, ensure the image includes `procps-ng`,
rebuild it, and repeat the test.

### Important note about this trigger script

The supplied `cpu-high-process` script starts three background CPU
workers using Bash. Depending on how the shell and operating system
expose those worker processes, the CPU-consuming entries may be reported
as Bash processes rather than as the parent script's path.

Therefore, **do not assume that the answer is `cpu-high-process`**. Use
the actual `ps` output from your running container. Record the PID and
CPU percentage as evidence, then submit the process name from the `COMM`
column in lowercase, without a path.

A PID is temporary and can change after a restart or a new trigger run.
The process name is the requested final answer.

## 9. Compare the risk assessment

Return to the RHACS deployment view and compare the risk score with the
value recorded in Step 3.

  Measurement                        Before trigger   After trigger
  -------------------------------- ---------------- ---------------
  Risk score                           Record value    Record value
  Process activity                     Record value    Record value
  Unauthorized-process violation       Record value    Record value

Do not claim that CPU load alone caused a risk-score increase. If the
score does not change, the process-baseline detection can still
demonstrate the intended learning outcome. Review the applicable RHACS
policy and risk indicators if a score change is a required assessment
criterion.

## 10. Suggested student submission

Students should submit:

1.  Initial deployment risk score.
2.  Confirmation that the process baseline was locked.
3.  Confirmation that the additional process was detected.
4.  PID of the highest CPU-consuming process during the test.
5.  CPU utilization observed for that process.
6.  Final answer: the process name only, lowercase and without its path.

### Final-answer format

``` text
process-name
```

The instructor should determine the expected process name from a test
run on the actual lab image and RHACS environment. Do not publish a
guessed answer.

------------------------------------------------------------------------

## 11. Troubleshooting

### The trigger command says permission denied

Check the executable bit in the image:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  ls -l /usr/local/bin/cpu-high-process
```

The file should have execute permission. If it does not, add this to the
Dockerfile and rebuild:

``` dockerfile
RUN chmod 0755 /usr/local/bin/cpu-high-process
```

### The trigger command says file not found

Check that the script was copied into the image:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  ls -l /usr/local/bin/cpu-high-process
```

Check that Bash is installed:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  bash --version
```

### No unauthorized process appears

-   Confirm that the baseline was locked before running the trigger.
-   Confirm that the trigger actually started.
-   Inspect the pod's process list while the trigger is active.
-   Check that the correct deployment and container are selected in
    RHACS.
-   Allow time for RHACS to collect and display process activity.
-   Confirm that the relevant RHACS policy is enabled if you expect a
    violation.

### The process has disappeared

The trigger is time-limited. Run it again with a longer duration, for
example:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  /usr/local/bin/cpu-high-process 180
```

Then inspect CPU utilization immediately.

### The deployment restarts or becomes unavailable

Check:

``` bash
oc get pods -n deploy-si
oc describe deployment todo-app2 -n deploy-si
oc logs deployment/todo-app2 -n deploy-si
```

Your deployment has a CPU limit of one core. Three workers may compete
for that limited CPU. If the application becomes unresponsive, stop the
test and review the resource settings before repeating it.

------------------------------------------------------------------------

## 12. Restore the normal lab state

After completing the exercise, allow the trigger to finish. Confirm that
the normal application is still available:

``` bash
oc exec -n deploy-si deploy/todo-app2 -- \
  python3 -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8080').status)"
```

Expected result:

``` text
200
```

If the exercise requires a clean baseline for the next student, follow
your lab reset procedure. Do not leave the baseline in an unintended
unlocked or modified state.
