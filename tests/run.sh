#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for suite in camera queue conversation routes play visual; do
    log=$(godot --headless --fixed-fps 60 --quit-after 7000 -s "tests/$suite.gd" 2>&1) || { echo "$log"; exit 1; }
    echo "$log"
    if grep -q 'ERROR:' <<< "$log" || ! grep -q '^PASS' <<< "$log"; then exit 1; fi
done
