#!/system/bin/sh
ui_print "Installing OnePlus Google OTA Blocker (bind mounts)"
set_perm_recursive "$MODPATH" 0 0 0755 0644
for script in post-fs-data.sh late-load.sh service.sh uninstall.sh restore.sh; do
  set_perm "$MODPATH/$script" 0 0 0755
done
