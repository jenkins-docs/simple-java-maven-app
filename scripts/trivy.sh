
#!/bin/bash

set -e

# Receive image name from Jenkins
IMAGE="${1:?Usage: ./scripts/trivy.sh IMAGE_NAME}"

IMAGE_ARCHIVE="trivy-image.tar"

URL="https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/html.tpl"

trap 'rm -f "$IMAGE_ARCHIVE"' EXIT

echo "======== Downloading Trivy HTML template ========"

curl -fsSL "$URL" -o html.tpl

echo "======== Exporting Podman image ========"

podman save \
    --format docker-archive \
    -o "$IMAGE_ARCHIVE" \
    "$IMAGE"

echo "======== Scanning image with Trivy ========"

trivy image \
    --input "$IMAGE_ARCHIVE" \
    --format template \
    --template "@./html.tpl" \
    --severity HIGH,CRITICAL \
    --exit-code 1 \
    --output trivy-report.html

echo "======== Trivy scan completed ========"
echo "======== Report saved as trivy-report.html ========"
