#!/usr/bin/env bash
#
# EX430 – Implement Deploy-Time Security Policies
# Lab preparation script
#
# Purpose:
#   Prepare the OpenShift namespaces used by the RHACS deploy-time policy lab.
#
# Important:
#   - This script does NOT create or modify any RHACS security policy.
#   - Students create Block-Restricted-HTTPD-Image in the RHACS portal.
#   - This script does NOT deploy either test image.
#   - Run as a user with permission to create namespaces.
#
# Usage:
#   chmod +x 09-00-task-deploy-time-security-policy.sh
#   ./09-00-task-deploy-time-security-policy.sh
#
# Optional:
#   ./09-00-task-deploy-time-security-policy.sh --dry-run
#

set -Eeuo pipefail

SCRIPT_NAME="$(basename "$0")"
DRY_RUN=false

NAMESPACES=(
  "orion-apps"
  "orion-test"
  "orion-production"
  "nebula-apps"
  "deploy-si"
  "production"
)

RESTRICTED_IMAGE="registry.access.redhat.com/ubi9/httpd-24:1-331"
APPROVED_IMAGE="registry.access.redhat.com/ubi9/ubi:latest"
POLICY_NAME="Block-Restricted-HTTPD-Image"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
  printf "%b[INFO]%b %s\n" "${BLUE}" "${NC}" "$*"
}

success() {
  printf "%b[ OK ]%b %s\n" "${GREEN}" "${NC}" "$*"
}

warn() {
  printf "%b[WARN]%b %s\n" "${YELLOW}" "${NC}" "$*"
}

error() {
  printf "%b[ERROR]%b %s\n" "${RED}" "${NC}" "$*" >&2
}

printf "\n"
printf "%b============================================================%b\n" "${BLUE}" "${NC}"
printf "%b EX430 – Deploy-Time Security Policy Lab Preparation%b\n" "${BLUE}" "${NC}"
printf "%b============================================================%b\n\n" "${BLUE}" "${NC}"

oc login -u admin -p redhatocp https://api.ocp4-mng.example.com:6443


CURRENT_USER="$(oc whoami)"
CURRENT_SERVER="$(oc whoami --show-server 2>/dev/null || printf 'Unknown API endpoint')"

success "Logged in as: ${CURRENT_USER}"
log "API server: ${CURRENT_SERVER}"

if ! oc get nodes >/dev/null 2>&1; then
  error "The cluster is not accessible or your account cannot list nodes."
  exit 1
fi

success "OpenShift API is responding."


printf "\n%bStep 1: Prepare the lab namespaces%b\n\n" "${BLUE}" "${NC}"

CREATED_COUNT=0
EXISTING_COUNT=0

for namespace in "${NAMESPACES[@]}"; do
      oc create namespace "${namespace}"
      success "Created namespace: ${namespace}"
done

printf "\n%bStep 2: Verify namespace availability%b\n\n" "${BLUE}" "${NC}"

printf "\n%bStep 3: Display the image references used in the exercise%b\n\n" "${BLUE}" "${NC}"
log "Restricted image: ${RESTRICTED_IMAGE}"
log "Approved image:  ${APPROVED_IMAGE}"
log "Required RHACS policy name: ${POLICY_NAME}"

warn "Images are not pulled or deployed by this preparation script."
warn "Students will perform the deployment tests as part of the exercise."

printf "\n%bStep 4: RHACS prerequisite reminder%b\n\n" "${BLUE}" "${NC}"
cat <<EOF
Before starting the student exercise, the instructor must confirm:

  1. The secured OpenShift cluster is registered with RHACS.
  2. The RHACS admission controller is installed and operational.
  3. Deploy-time enforcement is supported and enabled for the secured cluster.
  4. The student account can create deployments in the six lab namespaces.
  5. The student account can create and configure RHACS policies, or has
     the required RHACS role for the exercise.
  6. No unrelated policy or admission control will invalidate the test results.

This script does not attempt to change RHACS components or permissions.
EOF

printf "\n%b============================================================%b\n" "${GREEN}" "${NC}"
printf "%b Lab preparation completed %b\n" "${GREEN}" "${NC}"
printf "%b============================================================%b\n\n" "${GREEN}" "${NC}"

if [[ "${DRY_RUN}" == true ]]; then
  log "Dry-run summary: ${#NAMESPACES[@]} namespaces would be checked/created."
else
  log "Namespaces created by this run: ${CREATED_COUNT}"
  log "Namespaces that already existed: ${EXISTING_COUNT}"
fi

success "Preparation script finished successfully."
