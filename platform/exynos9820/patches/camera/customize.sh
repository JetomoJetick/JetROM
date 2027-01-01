LOG_STEP_IN "- Replacing camera blobs"
BLOBS_LIST="
system/lib64/libenn_wrapper_system.so
system/lib64/libpic_best.arcsoft.so
system/lib64/libarcsoft_dualcam_portraitlighting.so
system/lib64/libdualcam_refocus_gallery_54.so
system/lib64/libdualcam_refocus_gallery_48.so
system/lib64/libhybrid_high_dynamic_range.arcsoft.so
system/lib64/libae_bracket_hdr.arcsoft.so
system/lib64/libface_recognition.arcsoft.so
system/lib64/libDualCamBokehCapture.camera.samsung.so
"
for blob in $BLOBS_LIST
do
    DELETE_FROM_WORK_DIR "system" "$blob" &
done

# shellcheck disable=SC2046
wait $(jobs -p) || exit 1

BLOBS_LIST="
system/lib64/libPortraitDistortionCorrectionCali.arcsoft.so
system/lib64/libMultiFrameProcessing10.camera.samsung.so
system/lib64/libMultiFrameProcessing20.camera.samsung.so
system/lib64/libMultiFrameProcessing20Day.camera.samsung.so
system/lib64/libMultiFrameProcessing30.camera.samsung.so
system/lib64/libMultiFrameProcessing30Tuning.camera.samsung.so
system/lib64/vendor.samsung_slsi.hardware.iva@1.0.so
system/lib64/vendor.samsung_slsi.hardware.MultiFrameProcessing20@1.0.so
"
for blob in $BLOBS_LIST
do
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "$blob" 0 0 644 "u:object_r:system_lib_file:s0" &
done

# shellcheck disable=SC2046
wait $(jobs -p) || exit 1

LOG_STEP_OUT

LOG_STEP_IN "- Removing HDR10+ check"
if [[ "$SOURCE_PLATFORM_SDK_VERSION" -lt 36 ]]; then
    ADD_TO_WORK_DIR "pa3qzcx" "system" "system/lib64/libstagefright.so" 0 0 644 "u:object_r:system_lib_file:s0"
    HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" \
        "010140f97069059420510034" \
        "010140f91f2003d51f2003d5"
else
    # Android 16 changed the Camera::connect ABI. Replacing this library with
    # the older pa3qzcx blob makes zygote, cameraserver and the media services
    # fail at link time, so retain the source firmware's matched media stack.
    LOG "Skipping legacy HDR10+ blob on Android 16"
    ADD_TO_WORK_DIR "$SOURCE_FIRMWARE" "system" \
        "system/lib64/libstagefright.so" 0 0 644 \
        "u:object_r:system_lib_file:s0"

    # The Android 16 media stack retained Samsung's background recording API,
    # but MediaCodecSource::suspendRecording(bool) is now a no-op. Exynos 990
    # Super Slow Motion still creates its persistent encoder input suspended
    # and relies on that method to resume it, otherwise the recording finishes
    # with zero encoded frames. Start that input active instead.
    HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" \
        "810240f97ef9019421f5ffd021481091e00314aa2200805225fd0194" \
        "810240f97ef9019421f5ffd021481091e00314aa0200805225fd0194"

    # Android 16 configures temporal SVC for high-frame-rate recordings. The
    # legacy Exynos HEVC OMX encoder does not implement the queried extension
    # and returns ERROR_UNSUPPORTED. Keep the encoder setup going without SVC;
    # AVC encoders that support the extension continue through the same path.
    HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" \
        "e10740b9e22340b9e00313aa44aa059420020034fa03002a" \
        "e10740b9e22340b9e00313aa44aa059411000014fa03002a"
        
    #Patch the backward-in-time check to fall through and adopt the new session's timestamp.
    #HEX_PATCH "$WORK_DIR/vendor/lib/libstagefright_bufferqueue_helper_vendor.so" \
    #    "d7e94601401b71eb060006da" \
    #    "d7e94601401b71eb060000bf"     
fi
LOG_STEP_OUT

BLOBS_LIST="
system/lib64/libeden_wrapper_system.so
system/lib64/libsnap_aidl.snap.samsung.so
"
for blob in $BLOBS_LIST
do
    ADD_TO_WORK_DIR "r9sxxx" "system" "$blob" 0 0 644 "u:object_r:system_lib_file:s0"
done
LOG_STEP_OUT

LOG_STEP_IN "- Adding S21 FE (r9sxxx) SWISP models"
DELETE_FROM_WORK_DIR "vendor" "saiv/swisp_1.0"
ADD_TO_WORK_DIR "r9sxxx" "vendor" "saiv/swisp_1.0"

BLOBS_LIST="
system/lib64/libSwIsp_core.camera.samsung.so
system/lib64/libSwIsp_wrapper_v1.camera.samsung.so
"
for blob in $BLOBS_LIST
do
    ADD_TO_WORK_DIR "r9sxxx" "system" "$blob" 0 0 644 "u:object_r:system_lib_file:s0" &
done
LOG_STEP_OUT

LOG_STEP_IN "- Adding A26 (a26xxx) Polarr SDK blobs"
ADD_TO_WORK_DIR "a26xxx" "system" "system/etc/public.libraries-polarr.txt" 0 0 644 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "a26xxx" "system" "system/lib64/libBestComposition.polarr.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "a26xxx" "system" "system/lib64/libFeature.polarr.so" 0 0 644 "u:object_r:system_lib_file:s0"
ADD_TO_WORK_DIR "a26xxx" "system" "system/lib64/libTracking.polarr.so" 0 0 644 "u:object_r:system_lib_file:s0"
LOG_STEP_OUT

LOG_STEP_IN "- Cleaning SamsungCamera OAT"
DELETE_FROM_WORK_DIR "system" "system/priv-app/SamsungCamera/oat"
DELETE_FROM_WORK_DIR "system" "system/priv-app/SamsungCamera/SamsungCamera.apk.prof"
DELETE_FROM_WORK_DIR "system" "system/app/FilterProvider/oat"
LOG_STEP_OUT

LOG_STEP_IN "- Replacing portrait_data with Exynos 9820 stock models"
DELETE_FROM_WORK_DIR "system" "system/cameradata/portrait_data"
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/cameradata/portrait_data"
LOG_STEP_OUT

LOG_STEP_IN "- Fixing AI Photo Editor"
cp -a --preserve=all \
    "$WORK_DIR/system/system/cameradata/portrait_data/single_bokeh_feature.json" \
    "$WORK_DIR/system/system/cameradata/portrait_data/nexus_bokeh_feature.json"
SET_METADATA "system" "system/cameradata/portrait_data/nexus_bokeh_feature.json" 0 0 644 "u:object_r:system_file:s0"
sed -i "s/MODEL_TYPE_INSTANCE_CAPTURE/MODEL_TYPE_OBJ_INSTANCE_CAPTURE/g" \
    "$WORK_DIR/system/system/cameradata/portrait_data/single_bokeh_feature.json"
sed -i \
    's/system\/cameradata\/portrait_data\/single_bokeh_feature.json/system\/cameradata\/portrait_data\/nexus_bokeh_feature.json\x00/g' \
    "$WORK_DIR/system/system/lib64/libPortraitSolution.camera.samsung.so"
LOG_STEP_OUT

LOG_STEP_IN "- Adding S21 FE (r9sxxx) SingleTake models"
DELETE_FROM_WORK_DIR "vendor" "etc/singletake"
ADD_TO_WORK_DIR "r9sxxx" "vendor" "etc/singletake"

BLOBS_LIST="
system/priv-app/SingleTakeService/SingleTakeService.apk
system/cameradata/singletake/service-feature.xml
"
for blob in $BLOBS_LIST
do
    ADD_TO_WORK_DIR "r9sxxx" "system" "$blob" 0 0 644 "u:object_r:system_file:s0" &
done

# shellcheck disable=SC2046
wait $(jobs -p) || exit 1

LOG "- Decompiling SamsungCamera" # To fool build system into recompiling + signing it at the end
DECODE_APK "system" "system/priv-app/SamsungCamera/SamsungCamera.apk"
if ! grep -q "com.samsung.keyguard.shortcut.icon" "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/AndroidManifest.xml"; then
    sed -i 's/android:name="com.sec.android.app.camera.Camera"[^>]*>/&\n            <meta-data android:name="com.samsung.keyguard.shortcut.icon" android:resource="@drawable\/sep_monochrome_icon" \/>/' "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/AndroidManifest.xml"
fi
rm -f "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/drawable/sep_monochrome_icon.xml"
cp -rf "$MODPATH/res_locales/"* "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/" 2>/dev/null || true
sed -i 's/android:extractNativeLibs="false"/android:extractNativeLibs="true"/g' "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/AndroidManifest.xml"
python3 -c '
import glob
for f in glob.glob("'"$APKTOOL_DIR"'/system/priv-app/SamsungCamera/SamsungCamera.apk/smali*/com/samsung/android/camera/core2/util/ImageUtils.smali"):
    txt = open(f).read()
    t = "    sput-object v0, Lcom/samsung/android/camera/core2/util/ImageUtils;->LIBRARY_LOADER:Lcom/samsung/android/camera/core2/util/DynamicLibraryLoader;"
    if t in txt and "watermark_fix" not in txt:
        open(f, "w").write(txt.replace(t, t + "\n\n    const-string v1, \"watermark_fix\"\n\n    invoke-static {v1}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V", 1))
'
cp -rf "$MODPATH/res_locales/"* "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/" 2>/dev/null || true

if [[ "$TARGET_CODENAME" == "beyond2lte" ]]; then
   LOG "- Adding stock cutout assets"
   cp -a "$MODPATH/assets/lottie_camera_punchcut_timer_b2.json" "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/raw/lottie_camera_punchcut_timer_b0.json"
   cp -a "$MODPATH/assets/face_unlocking_cutout_ic_b2.json" "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/raw/face_unlocking_cutout_ic_b0.json"
fi

if [[ "$TARGET_CODENAME" == "beyondx" ]]; then
   LOG "- Adding stock cutout assets"
   cp -a "$MODPATH/assets/lottie_camera_punchcut_timer_bx.json" "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/raw/lottie_camera_punchcut_timer_b0.json"
   cp -a "$MODPATH/assets/face_unlocking_cutout_ic_bx.json" "$APKTOOL_DIR/system/priv-app/SamsungCamera/SamsungCamera.apk/res/raw/face_unlocking_cutout_ic_b0.json"
fi

LOG_STEP_OUT

LOG_STEP_IN "- Extracting SamsungCamera native libraries"
mkdir -p "$WORK_DIR/system/system/priv-app/SamsungCamera/lib/arm64"
unzip -j -o "$MODPATH/system/priv-app/SamsungCamera/SamsungCamera.apk" "lib/arm64-v8a/*.so" \
    -d "$WORK_DIR/system/system/priv-app/SamsungCamera/lib/arm64" >/dev/null
SET_METADATA "system" "system/priv-app/SamsungCamera/lib" 0 0 755 "u:object_r:system_file:s0"
SET_METADATA "system" "system/priv-app/SamsungCamera/lib/arm64" 0 0 755 "u:object_r:system_file:s0"
for so_file in "$WORK_DIR/system/system/priv-app/SamsungCamera/lib/arm64/"*.so; do
    [ -f "$so_file" ] && SET_METADATA "system" "system/priv-app/SamsungCamera/lib/arm64/$(basename "$so_file")" 0 0 644 "u:object_r:system_lib_file:s0"
done
LOG_STEP_OUT


LOG_STEP_IN "- Patching libsnap_aidl.snap.samsung.so to avoid ISehSnap wait deadlock"
HEX_PATCH "$WORK_DIR/system/system/lib64/libsnap_aidl.snap.samsung.so" \
    "08034039090b40f91f0100722003899a8b0e0094" \
    "08034039090b40f91f0100722003899a830e0094"
LOG_STEP_OUT

LOG_STEP_IN "- Installing libwatermark_fix.so for SamsungCamera"
cp -f "$MODPATH/libs/libwatermark_fix.so" "$WORK_DIR/system/system/priv-app/SamsungCamera/lib/arm64/libwatermark_fix.so"
SET_METADATA "system" "system/priv-app/SamsungCamera/lib/arm64/libwatermark_fix.so" 0 0 644 "u:object_r:system_lib_file:s0"
LOG_STEP_OUT
