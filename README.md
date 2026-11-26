# OnePlus Google OTA Blocker

KernelSU module for OnePlus CPH2749 on ColorOS 17. It combines the package and overlay targets from OxygenOS 16 OTA Remover with the two Google Play services OTA services identified in Block OTA Update v7.3. It does not block the whole Google Play services package or modify update_engine.

After each boot it sets the Android global setting `ota_disable_automatic_update` to `1`, corresponding to turning off Automatic system updates in Developer options, and disables the GMS SystemUpdateActivity. The Settings entry may remain visible but fail to open. This does not guarantee blocking all OTA paths.

At post-fs-data the module bind-mounts an empty directory over existing OnePlus OTA directories, skipping paths that are already mount points. Bind mount visibility depends on Android mount namespaces and root implementation; it is not a guaranteed replacement for a metamodule. Remove the old oxygenos16-ota-remover module before installing this one: its uninstall script re-enables its OTA packages. Reboot after installation. The module does not clear package data or remove OTA payloads.

After boot, inspect `/data/adb/oneplus_google_ota_blocker/boot.log` for mount and Package Manager errors. A successful bind in the module's namespace does not by itself prove visibility to Android system processes.

On removal it attempts to unmount its own bind mounts and schedules restoration through KernelSU service.d after reboot. It enables all four named packages that are present, all three GMS components, and automatic system updates, including items that were disabled before installation. Failures are retried on later boots. Reboots and Play services updates can alter component state; the script reapplies its rules at boot. Blocking firmware updates also blocks firmware security patches.

Sources: OxygenOS 16 OTA Remover by crankshift (installed module); Block OTA Update v7.3 by manhgdev, https://github.com/manhgdev/Block-OTA-Update/tree/v7.3.
