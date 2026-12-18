#!/usr/bin/env bash
set -e

DEVICE=$(adb devices | awk '/^emulator-.*device$/{print $1; exit}')
[ -z "$DEVICE" ] && { echo "ERROR: No emulator detected"; adb devices -l; exit 1; }

export ANDROID_DEVICE_NAME="$DEVICE"
export ANDROID_UDID="$DEVICE"
echo "Using device: $DEVICE"

# Appium is started by the pytest 'appium_service' fixture (conftest.py);
# starting a second server here would conflict on port 4723.
set +e
python -m pytest -v -rA --show-capture=all
RESULT=$?
if [ $RESULT -ne 0 ]; then
  echo "===== LOGCAT (app/crash related) ====="
  adb logcat -d -t 400 | grep -iE "smarthq|AndroidRuntime|FATAL|ANR" | tail -100 || true
fi
exit $RESULT

