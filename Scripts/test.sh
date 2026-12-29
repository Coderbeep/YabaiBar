#!/bin/bash
# Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
# Run the maintained package tests for the local YabaiBar build.

set -euo pipefail

if [ -z "${DEVELOPER_DIR:-}" ] && [ -d /Applications/Xcode.app/Contents/Developer ]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for package in Domain Data Presentation; do
    echo "Testing ${package}..."
    (cd "${project_root}/Packages/${package}" && xcrun swift test)
done
