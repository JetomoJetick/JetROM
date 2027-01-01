LOG_STEP_IN "- Updating Vendor HALs"
BLOBS_LIST="
bin/hw/vendor.samsung.hardware.vibrator@2.2-service
etc/audio_policy_configuration_sec.xml
etc/init/vendor.samsung.hardware.vibrator@2.2-service.rc
lib/hw/android.hardware.graphics.mapper@2.0-impl.so
lib64/vendor.samsung.hardware.vibrator@2.0.so
lib64/vendor.samsung.hardware.vibrator@2.1.so
lib64/vendor.samsung.hardware.vibrator@2.2.so
lib64/hw/android.hardware.graphics.mapper@2.0-impl.so
"
for blob in $BLOBS_LIST
do
    DELETE_FROM_WORK_DIR "vendor" "$blob"
done
LOG_STEP_OUT

LOG_STEP_IN "- Removing RenderScript"
BLOBS_LIST="
bin/bcc_mali
lib/libmalicore.bc
lib/libclcore.bc
lib/libclcore_neon.bc
lib/libRSDriverArm.so
lib64/libLLVM_android_mali.so
lib64/libbcc_mali.so
lib64/libbccArm.so
lib64/libclcore.bc
lib64/libmalicore.bc
lib64/libRSDriverArm.so
"
for blob in $BLOBS_LIST
do
    DELETE_FROM_WORK_DIR "vendor" "$blob"
done
LOG_STEP_OUT

LOG "- Fixing SNAP AIDL SELinux rule"
sed -i "s/(allow snap_hidl hal_snap_service (service_manager (find)))/(allow snap_hidl hal_snap_service (service_manager (add find)))/g" "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"

LOG "- Fixing JSQZ node permission"
echo "/dev/jsqz                 0660   mediacodec     camera" >> $WORK_DIR/vendor/ueventd.rc

LOG_STEP_IN "- Adding S21 (p3sxxx) Light HAL"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "bin/hw/vendor.samsung.hardware.light-service"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "lib64/android.hardware.light-V1-ndk_platform.so"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "lib64/vendor.samsung.hardware.light-V1-ndk_platform.so"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "bin/hw/wpa_supplicant"
LOG_STEP_OUT

LOG_STEP_IN "- Updating Face HAL to 3.0 (p3sxxx)"
DELETE_FROM_WORK_DIR "vendor" "bin/hw/vendor.samsung.hardware.biometrics.face@2.0-service"
DELETE_FROM_WORK_DIR "vendor" "etc/init/vendor.samsung.hardware.biometrics.face@2.0-service.rc"

ADD_TO_WORK_DIR "p3sxxx" "vendor" "bin/hw/vendor.samsung.hardware.biometrics.face@3.0-service"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "etc/init/vendor.samsung.hardware.biometrics.face@3.0-service.rc"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "lib64/vendor.samsung.hardware.biometrics.face@2.0.so" 0 0 644 "u:object_r:vendor_file:s0"
ADD_TO_WORK_DIR "p3sxxx" "vendor" "lib64/vendor.samsung.hardware.biometrics.face@3.0.so" 0 0 644 "u:object_r:vendor_file:s0"
cp -f "$FW_DIR/${SOURCE_FIRMWARE//\//_}/system/system/lib64/android.hardware.biometrics.face@1.0.so" "$WORK_DIR/vendor/lib64/android.hardware.biometrics.face@1.0.so" && SET_METADATA "vendor" "lib64/android.hardware.biometrics.face@1.0.so" 0 0 644 "u:object_r:vendor_file:s0"

if [ -f "$WORK_DIR/vendor/etc/vintf/manifest.xml" ]; then
    sed -i '/<name>vendor.samsung.hardware.biometrics.face<\/name>/,/<\/hal>/ { s#<version>2.0</version>#<version>3.0</version>#; s#@2.0::ISehBiometricsFace/default#@3.0::ISehBiometricsFace/default#; }' "$WORK_DIR/vendor/etc/vintf/manifest.xml"
fi
LOG_STEP_OUT

LOG_STEP_IN "- Adding libmdf.so for vendor wpa_supplicant"
cp -f "$FW_DIR/SM-G973F_AUT/system/system/lib64/libmdf.so" "$WORK_DIR/vendor/lib64/libmdf.so"
SET_METADATA "vendor" "lib64/libmdf.so" 0 0 644 "u:object_r:same_process_hal_file:s0"
cp -f "$FW_DIR/SM-G973F_AUT/system/system/lib/libmdf.so" "$WORK_DIR/vendor/lib/libmdf.so"
SET_METADATA "vendor" "lib/libmdf.so" 0 0 644 "u:object_r:same_process_hal_file:s0"
LOG_STEP_OUT

LOG_STEP_IN "- Adding libfrigatebird_shared.so for libmdf.so"
cp -f "$FW_DIR/SM-G973F_AUT/system/system/lib64/libfrigatebird_shared.so" "$WORK_DIR/vendor/lib64/libfrigatebird_shared.so"
SET_METADATA "vendor" "lib64/libfrigatebird_shared.so" 0 0 644 "u:object_r:same_process_hal_file:s0"
LOG_STEP_OUT

if [ -f "$WORK_DIR/vendor/etc/vintf/manifest.xml" ]; then
    python3 -c '
import xml.etree.ElementTree as ET
path = "'"$WORK_DIR"'/vendor/etc/vintf/manifest.xml"
tree = ET.parse(path)
root = tree.getroot()
targets = {"vendor.samsung.hardware.bluetooth.audio", "vendor.samsung.hardware.bluetooth.a2dp"}
for hal in list(root.findall("hal")):
    name = hal.find("name")
    if name is not None and name.text in targets:
        root.remove(hal)
ET.indent(tree, space="    ")
tree.write(path, encoding="utf-8", xml_declaration=True)
'
fi
DELETE_FROM_WORK_DIR "vendor" "etc/vintf/manifest/android.hardware.wifi.supplicant.xml"

LOG_STEP_IN "- Fixing Samsung Bluetooth Audio AIDL SELinux context"
if [ -f "$WORK_DIR/system/system/etc/selinux/plat_service_contexts" ] && ! grep -q "ISehBluetoothAudioProviderFactory" "$WORK_DIR/system/system/etc/selinux/plat_service_contexts"; then
    echo "vendor.samsung.hardware.bluetooth.audio.ISehBluetoothAudioProviderFactory/default u:object_r:hal_audio_service:s0" >> "$WORK_DIR/system/system/etc/selinux/plat_service_contexts"
fi
LOG_STEP_OUT
