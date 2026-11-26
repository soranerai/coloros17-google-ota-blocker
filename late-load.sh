#!/system/bin/sh
# KernelSU late-load replaces post-fs-data with this stage.
MODDIR=${0%/*}
sh "$MODDIR/post-fs-data.sh"
