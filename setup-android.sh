#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
npm install
if [ ! -d android ]; then
  npx cap add android
fi
npx cap sync android
MANIFEST="android/app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST" ]; then
  python3 - "$MANIFEST" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1]); s=p.read_text()
perms=['android.permission.POST_NOTIFICATIONS','android.permission.RECEIVE_BOOT_COMPLETED']
for perm in perms:
    tag=f'<uses-permission android:name="{perm}" />'
    if perm not in s:
        s=s.replace('<application', tag+'\n    <application', 1)
p.write_text(s)
PY
fi
cp -r android-icons/. android/app/src/main/res/
printf '\nپروژه اندروید آماده است. آن را با Android Studio باز کن.\n'
printf 'برای تست: cd android && ./gradlew assembleDebug\n'
printf 'برای انتشار: ابتدا کلید امضای خودت را در Android Studio تنظیم کن.\n'
