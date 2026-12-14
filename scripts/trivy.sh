#!/bin/bash

set -euo pipefail

# Receive the image name from Jenkins
IMAGE="${1:?Usage: ./scripts/trivy.sh IMAGE_NAME}"

URL="https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/html.tpl"

# Temporary directory for the OCI archive
TMP_DIR=$(mktemp -d)
ARCHIVE="$TMP_DIR/image.tar"

# Clean up temporary files when the script exits
trap 'rm -rf "$TMP_DIR"' EXIT

echo "======== Downloading the Trivy HTML template ========"

curl -fsSL "$URL" -o html.tpl

echo "======== Exporting Podman image to OCI archive ========"

podman save \
    --format docker-archive \
    -o "$ARCHIVE" \
    "$IMAGE"

echo "======== Scanning OCI image archive: $IMAGE ========"

trivy image \
    --input "$ARCHIVE" \
    --format template \
    --template "@./html.tpl" \
    --severity HIGH,CRITICAL \
    --output trivy-report.html

echo "======== Trivy scan completed ========"
echo "======== Report saved as trivy-report.html ========"
