#!/system/bin/sh
# Bind before Android scans system packages. Do not cover another mount.
STATE=/data/adb/oneplus_google_ota_blocker
EMPTY="$STATE/empty"
mkdir -p "$EMPTY"
chmod 0755 "$STATE" "$EMPTY"
: > "$STATE/mounts"
: > "$STATE/boot.log"
for target in /product/app/RomUpdate /product/priv-app/Cota /product/priv-app/NOTIFICATION /system_ext/app/OTA /system_ext/app/SystemAppUpdateService; do
  if [ ! -d "$target" ]; then echo "absent: $target" >> "$STATE/boot.log"; continue; fi
  target=$(readlink -f "$target") || continue
  if awk -v p="$target" '$5 == p {found=1} END {exit !found}' /proc/self/mountinfo; then
    id=$(awk -v p="$target" '$5 == p && $4 == "/adb/oneplus_google_ota_blocker/empty" {id=$1} END {print id}' /proc/self/mountinfo)
    if [ -n "$id" ]; then
      printf '%s %s\n' "$id" "$target" >> "$STATE/mounts"
      echo "existing module bind: $target id=$id" >> "$STATE/boot.log"
    else
      echo "already mounted by another source, skipped: $target" >> "$STATE/boot.log"
    fi
    continue
  fi
  if mount --bind "$EMPTY" "$target"; then
    id=$(awk -v p="$target" '$5 == p {id=$1} END {print id}' /proc/self/mountinfo)
    [ -n "$id" ] && printf '%s %s\n' "$id" "$target" >> "$STATE/mounts"
    echo "bind: $target id=$id" >> "$STATE/boot.log"
  else
    echo "bind failed: $target" >> "$STATE/boot.log"
  fi
done
