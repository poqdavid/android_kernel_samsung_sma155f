### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

# scripts/flashable-zip --anykernel puts this in the AnyKernel3 zip.
# The release name comes from the version file, which AnyKernel3 prints itself.

# do.devicecheck compares ro.product.device, which would refuse other G99
# phones. The chip is checked below instead.
properties() { '
kernel.string=Kernel for the Galaxy A15 4G
do.devicecheck=0
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=1
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; }

BLOCK=boot;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

# Keep these checks the same as in update-binary, the other installer.
# The device tree comes from the phone itself, while a ported recovery can carry
# the wrong platform props. MT8781 is the tablet version of the Helio G99.
SOC=$(cat /proc/device-tree/compatible 2>/dev/null)
[ -n "$SOC" ] || SOC=$(getprop ro.boot.hardware)
[ -n "$SOC" ] || SOC=$(getprop ro.board.platform)
case "$SOC" in
    *[Mm][Tt]6789*|*[Mm][Tt]8781*) ui_print "- Chip: Helio G99" ;;
    *) abort "! This is not a MediaTek Helio G99 device (chip: ${SOC:-unknown}). Nothing was changed" ;;
esac

# Other phones and firmware can work too, so this only warns
FIRMWARE=$(getprop ro.boot.bootloader)
SUPPORTED=$(file_getprop kernel.prop firmware)
ui_print "- Firmware: ${FIRMWARE:-unknown}"
case " $SUPPORTED " in
    *" ${FIRMWARE:-unknown} "*) ;;
    *)
        ui_print "  WARNING: this kernel is made for:"
        for fw in $SUPPORTED; do
            ui_print "    $fw"
        done
        ui_print "  If the device does not start, restore your Boot backup."
    ;;
esac

# split_boot and flash_boot don't change any files in the ramdisk, so the phone
# keeps its own init and anything patched into it, such as Magisk
split_boot;
flash_boot;
