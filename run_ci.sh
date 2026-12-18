#!/usr/bin/env bash
set -e

DEVICE=$(adb devices | awk '/^emulator-.*device$/{print $1; exit}')
[ -z "$DEVICE" ] && { echo "ERROR: No emulator detected"; adb devices -l; exit 1; }

export ANDROID_DEVICE_NAME="$DEVICE"
export ANDROID_UDID="$DEVICE"
echo "Using device: $DEVICE"

appium --log-level warn > appium.log 2>&1 &
APPIUM_PID=$!
sleep 8

set +e
python -m pytest -v
RESULT=$?
kill $APPIUM_PID 2>/dev/null
exit $RESULT

