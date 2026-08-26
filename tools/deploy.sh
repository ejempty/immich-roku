#!/usr/bin/env bash
# Sideload dist/immich-roku.zip to a Roku in Developer Mode.
# Usage: ROKU_IP=192.168.0.192 ROKU_PASS=yourpass bash tools/deploy.sh
set -euo pipefail

ROKU_IP="${ROKU_IP:?set ROKU_IP}"
ROKU_PASS="${ROKU_PASS:?set ROKU_PASS}"
ZIP="$(dirname "$0")/../dist/immich-roku.zip"

python "$(dirname "$0")/build.py"

echo "Sideloading $ZIP -> $ROKU_IP"
curl -sS --anyauth -u "rokudev:${ROKU_PASS}" \
  -F "mysubmit=Install" \
  -F "archive=@${ZIP}" \
  "http://${ROKU_IP}/plugin_install" \
  | grep -oiE "(Install Success|Application Received|Identical|Failed|error[^<]*)" | head -3 || true
echo
echo "Debug console: telnet ${ROKU_IP} 8085"
