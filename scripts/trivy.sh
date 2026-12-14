
#!/bin/bash

set -e

# Receive image name from Jenkins
IMAGE="${1:?Usage: ./scripts/trivy.sh IMAGE_NAME}"

URL="https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/html.tpl"

echo "======== Downloading Trivy HTML template ========"

curl -fsSL "$URL" -o html.tpl

echo "======== Exporting Podman image ========"

podman save \
    --format oci-archive \
    -o trivy-image.tar \
    "$IMAGE"

echo "======== Scanning image with Trivy ========"

trivy image \
    --input trivy-image.tar \
    --format template \
    --template "@./html.tpl" \
    --severity HIGH,CRITICAL \
    --exit-code 1 \
    --output trivy-report.html

echo "======== Trivy scan completed ========"
echo "======== Report saved as trivy-report.html ========"
