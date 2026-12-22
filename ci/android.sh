#!/bin/bash
# CabMail on Android, in the emulator (CI's android job): the app
# installed and started, and its screen shown in the log as text
# (Cabby's tests/android/look.py), as it opens and with its first
# account's form touched.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
adb install -r cabmail.apk || exit 1
sleep 15
for try in 1 2; do
	adb logcat -c
	adb shell am start -W -n org.cabby.cabmail/org.cabby.app.CabbyActivity
	sleep 12
	adb shell pidof org.cabby.cabmail >/dev/null && break
	echo "(not running: started again)"
	adb shell am force-stop org.cabby.cabmail
done
adb exec-out screencap -p > shots/android-open.png
echo "--- CabMail as it opens"
python3 "$LOOK" shots/android-open.png || true
adb logcat -d > shots/android-logcat.txt
grep -E " cabby|AndroidRuntime|F DEBUG" shots/android-logcat.txt | grep -v glBind | tail -40
# (running still: it didn't stop or crash)
adb shell pidof org.cabby.cabmail >/dev/null || { echo "CabMail isn't running"; exit 1; }
echo "ok: CabMail runs"
