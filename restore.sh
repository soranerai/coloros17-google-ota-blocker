#!/system/bin/sh
failed=0
settings put global ota_disable_automatic_update 0 >/dev/null 2>&1 || failed=1
for pkg in com.oplus.ota com.oplus.cota com.cota.notification com.oplus.romupdate; do
  if pm list packages --user 0 | grep -Fxq "package:$pkg"; then
    pm enable --user 0 "$pkg" >/dev/null 2>&1 || failed=1
  fi
done
for component in com.google.android.gms/.update.SystemUpdateService com.google.android.gms/.update.SystemUpdateGcmTaskService com.google.android.gms/.update.SystemUpdateActivity; do
  pm enable --user 0 "$component" >/dev/null 2>&1 || failed=1
done
[ "$failed" = 0 ] || exit 1
rm -f /data/adb/oneplus_google_ota_blocker/restore.sh
rm -f /data/adb/oneplus_google_ota_blocker/boot.log
rmdir /data/adb/oneplus_google_ota_blocker/empty 2>/dev/null
rmdir /data/adb/oneplus_google_ota_blocker 2>/dev/null
exit 0
