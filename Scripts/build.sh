#!/bin/bash
# Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
set -euo pipefail

usage() {
    echo "Usage: $0 [-c|--configuration Debug|Release] [--clean] [-h|--help]"
}

configuration=Release
actions=()
while (( $# )); do
    case "$1" in
        -c|--configuration)
            case "${2:-}" in
                Debug|Release) configuration="$2" ;;
                *) usage >&2; exit 2 ;;
            esac
            shift 2 ;;
        --clean) actions=(clean); shift ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
actions+=(build)

if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

cd "$(dirname "${BASH_SOURCE[0]}")/.."
xcodebuild -project AeroSpaceBar.xcodeproj -scheme AeroSpaceBar \
    -configuration "$configuration" -derivedDataPath "$PWD/build" "${actions[@]}"
echo "Built $PWD/build/Build/Products/$configuration/YabaiBar.app"
