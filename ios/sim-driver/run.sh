#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

export HOMEBREW_NO_AUTO_UPDATE=1
if ! command -v xcodegen >/dev/null; then
  brew install xcodegen
fi
xcodebuild -version
xcodegen generate

# Only consider iPhone runtimes supported by the active Xcode installation.
sdk="$(xcrun --sdk iphonesimulator --show-sdk-version)"
device="$(xcrun simctl list devices available -j | python3 -c '
import json, re, sys
sdk = int(sys.argv[1].split(".")[0])
choices = []
for identifier, devices in json.load(sys.stdin)["devices"].items():
    match = re.search(r"\.iOS-([0-9-]+)$", identifier)
    if not match:
        continue
    version = tuple(map(int, match.group(1).split("-")))
    if not 16 <= version[0] <= sdk:
        continue
    for device in devices:
        name = device["name"]
        if name.startswith("iPhone") and device["isAvailable"]:
            choices.append((version, "Pro Max" in name, name, device["udid"]))
if not choices:
    sys.exit("No compatible iPhone Simulator is available.")
version, _, name, udid = max(choices)
print("Using", name, "iOS", ".".join(map(str, version)), file=sys.stderr)
print(udid)
' "$sdk")"

xcrun simctl bootstatus "$device" -b
build=(xcodebuild -project SafariProbe.xcodeproj -scheme SafariProbe
       -destination "platform=iOS Simulator,id=$device" -parallel-testing-enabled NO
       -derivedDataPath "$PWD/DerivedData")
"${build[@]}" -quiet build-for-testing
xcrun simctl openurl "$device" http://127.0.0.1:8765/
"${build[@]}" test-without-building
