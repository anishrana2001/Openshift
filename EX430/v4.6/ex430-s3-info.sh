#!/usr/bin/env bash
# Usage: bash setup-s3.sh [--list]
# Optional environment overrides: NAMESPACE, CLAIM, ROUTE_NAMESPACE, ROUTE_NAME
set +x
set -euo pipefail
umask 077

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
if (( $# > 1 )) || [[ $# == 1 && $1 != --list ]]; then
    fail "Usage: bash setup-s3.sh [--list]"
fi
ns=${NAMESPACE:-integration-backup}
claim=${CLAIM:-backup-acs}
route_ns=${ROUTE_NAMESPACE:-openshift-storage}
route=${ROUTE_NAME:-s3}
config="${HOME:?}/.s3cfg"

host=$(oc -n "$route_ns" get route "$route" -o jsonpath='{.spec.host}')
bucket=$(oc -n "$ns" get configmap "$claim" -o jsonpath='{.data.BUCKET_NAME}')
[[ $host =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]] || fail "Missing or invalid route host"
[[ $bucket =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]] || fail "Missing or invalid BUCKET_NAME"

# Fetch both keys in one request so they come from the same Secret version.
pair=$(oc -n "$ns" get secret "$claim" -o jsonpath='{.data.AWS_ACCESS_KEY_ID}{":"}{.data.AWS_SECRET_ACCESS_KEY}')
[[ $pair == *:* ]] || fail "Unexpected Secret format"
access=$(printf '%s' "${pair%%:*}" | base64 --decode)
secret=$(printf '%s' "${pair#*:}" | base64 --decode)
[[ -n $access && -n $secret && $access$secret != *[[:space:]]* ]] ||
    fail "Missing or invalid S3 credentials in secret/$claim"

# Only replace the previous file after the complete new file has been written.
tmp=$(mktemp "$config.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
cat > "$tmp" <<CONFIG
access_key = $access
secret_key = $secret
host_base = $host
host_bucket = $host/%(bucket)s
signature_v2 = True
CONFIG
chmod 600 "$tmp"
mv -fT -- "$tmp" "$config"
trap - EXIT
unset access secret pair
printf 'Updated %s\n' "$config"
printf 's3cmd ls s3://%s\n' "$bucket"
if [[ ${1:-} == --list ]]; then
    s3cmd ls "s3://$bucket"
fi
