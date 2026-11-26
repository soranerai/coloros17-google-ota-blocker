#!/system/bin/sh
STATE=/data/adb/oneplus_google_ota_blocker
mkdir -p "$STATE" /data/adb/service.d
# Only undo mounts created by this module in this mount namespace.
if [ -f "$STATE/mounts" ]; then
  while read -r id target; do
    current=$(awk -v p="$target" '$5 == p {id=$1} END {print id}' /proc/self/mountinfo)
    [ -n "$id" ] && [ "$current" = "$id" ] && umount "$target" 2>/dev/null
  done < "$STATE/mounts"
fi
rm -f "$STATE/mounts"
cp "${0%/*}/restore.sh" "$STATE/restore.sh" || exit 1
chmod 0700 "$STATE/restore.sh"
cat > /data/adb/service.d/oneplus_google_ota_blocker_restore.sh <<'EOF'
#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 5; done
sleep 10
/data/adb/oneplus_google_ota_blocker/restore.sh && rm -f /data/adb/service.d/oneplus_google_ota_blocker_restore.sh
EOF
chmod 0700 /data/adb/service.d/oneplus_google_ota_blocker_restore.sh
