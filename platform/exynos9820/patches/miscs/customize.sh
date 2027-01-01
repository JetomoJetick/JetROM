LOG_STEP_IN "- Setting casefold props"
SET_PROP "vendor" "external_storage.projid.enabled" "1"
SET_PROP "vendor" "external_storage.casefold.enabled" "1"
SET_PROP "vendor" "external_storage.sdcardfs.enabled" "0"
SET_PROP "vendor" "persist.sys.fuse.passthrough.enable" "true"
LOG_STEP_OUT

LOG "- Disabling encryption"
LINE=$(sed -n "/^\/dev\/block\/by-name\/userdata/=" "$WORK_DIR/vendor/etc/fstab.exynos9820")
sed -i "${LINE}s/,fileencryption=ice//g" "$WORK_DIR/vendor/etc/fstab.exynos9820"

# ODE
sed -i -e "/ODE/d" -e "/keydata/d" -e "/keyrefuge/d" "$WORK_DIR/vendor/etc/fstab.exynos9820"

LOG_STEP_IN "- Enabling updateable APEX images"
SET_PROP "vendor" "ro.apex.updatable" "true"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling IncrementalFS"
SET_PROP "vendor" "ro.incremental.enable" "yes"
LOG_STEP_OUT

LOG_STEP_IN "- Enabling FS Verity"
SET_PROP "vendor" "ro.apk_verity.mode" "2"
LOG_STEP_OUT

LOG_STEP_IN "- Setting /data to F2FS"
FROM="noatime,nosuid,nodev,noauto_da_alloc,discard,journal_checksum,data=ordered,errors=panic"
TO="noatime,nosuid,nodev,discard,usrquota,grpquota,fsync_mode=nobarrier,reserve_root=32768,resgid=5678"
sed -i -e "${LINE}s/ext4/f2fs/g" -e "${LINE}s/$FROM/$TO/g" "$WORK_DIR/vendor/etc/fstab.exynos9820"
LOG_STEP_OUT

if [[ "$SOURCE_PLATFORM_SDK_VERSION" -ge 36 ]]; then
    LOG_STEP_IN "- Updating Codec2 seccomp policy"
    CODEC2_POLICY="$WORK_DIR/vendor/etc/seccomp_policy/samsung.software.media.c2-base-policy"
    CODEC2_OLD_RULE="mremap: arg3 == 3"
    CODEC2_NEW_RULE="mremap: arg3 == 3 || arg3 == MREMAP_MAYMOVE"

    if [ ! -f "$CODEC2_POLICY" ]; then
        LOG "  - Codec2 seccomp policy is not present; skipping"
    else
        if grep -q -F -x "$CODEC2_NEW_RULE" "$CODEC2_POLICY"; then
            LOG "  - MREMAP_MAYMOVE is already allowed"
        elif grep -q -F -x "$CODEC2_OLD_RULE" "$CODEC2_POLICY"; then
            LOG "  - Allowing MREMAP_MAYMOVE in ${CODEC2_POLICY//$WORK_DIR\//}"
            EVAL "sed -i 's/^mremap: arg3 == 3$/mremap: arg3 == 3 || arg3 == MREMAP_MAYMOVE/' \"$CODEC2_POLICY\""
        elif grep -q '^mremap:' "$CODEC2_POLICY"; then
            ABORT "Unsupported mremap rule in ${CODEC2_POLICY//$WORK_DIR\//}"
        else
            LOG "  - Adding the missing mremap rule to ${CODEC2_POLICY//$WORK_DIR\//}"
            EVAL "printf '%s\\n' '$CODEC2_NEW_RULE' >> \"$CODEC2_POLICY\""
        fi

        grep -q -F -x "$CODEC2_NEW_RULE" "$CODEC2_POLICY" || \
            ABORT "Failed to update ${CODEC2_POLICY//$WORK_DIR\//}"

        for CODEC2_SYSCALL_RULE in "setsockopt: 1" "listen: 1" "bind: 1"; do
            if ! grep -q -F -x "$CODEC2_SYSCALL_RULE" "$CODEC2_POLICY"; then
                grep -q -F -x "prctl: 1" "$CODEC2_POLICY" || \
                    ABORT "Unable to locate the Codec2 syscall insertion point"
                LOG "  - Allowing ${CODEC2_SYSCALL_RULE%%:*}"
                EVAL "sed -i '/^prctl: 1$/i$CODEC2_SYSCALL_RULE' \"$CODEC2_POLICY\""
            fi
        done

        for CODEC2_SYSCALL_RULE in "setsockopt: 1" "listen: 1" "bind: 1"; do
            grep -q -F -x "$CODEC2_SYSCALL_RULE" "$CODEC2_POLICY" || \
                ABORT "Failed to add $CODEC2_SYSCALL_RULE to ${CODEC2_POLICY//$WORK_DIR\//}"
        done
    fi
    unset CODEC2_POLICY CODEC2_OLD_RULE CODEC2_NEW_RULE CODEC2_SYSCALL_RULE
    LOG_STEP_OUT
fi

LOG_STEP_IN "- Disabling A2DP Offload"
SET_PROP "system" persist.bluetooth.a2dp_offload.disabled "true"
LOG_STEP_OUT

if ${SOURCE_USE_NATIVE_DISPLAY_STACK:-false}; then
    LOG "- Preserving native SurfaceFlinger timing and HFR properties"
else
    LOG_STEP_IN "- Setting SF flags"
    SET_PROP "vendor" "debug.sf.latch_unsignaled" "1"
    SET_PROP "vendor" "debug.sf.high_fps_late_app_phase_offset_ns" "0"
    SET_PROP "vendor" "debug.sf.high_fps_late_sf_phase_offset_ns" "0"
    LOG_STEP_OUT

    LOG_STEP_IN "- Disabling HFR"
    SET_PROP "vendor" "debug.sf.show_refresh_rate_overlay_render_rate" "true"
    SET_PROP "vendor" "ro.surface_flinger.game_default_frame_rate_override" "60"
    SET_PROP "vendor" "ro.surface_flinger.enable_frame_rate_override" "false"
    SET_PROP "vendor" "ro.surface_flinger.use_content_detection_for_refresh_rate" "false"
    LOG_STEP_OUT
fi

LOG_STEP_IN "- Enabling Vulkan"
SET_PROP "vendor" "ro.hwui.use_vulkan" "true"
SET_PROP "vendor" "debug.hwui.use_hint_manager" "true"
LOG_STEP_OUT

# For some reason we are missing 2 permissions here: android.hardware.security.model.compatible and android.software.controls
# First one is related to encryption and second one to SmartThings Device Control
LOG "- Patching vendor permissions"
sed -i '$d' "$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml"
{
    echo ""
    echo "    <!-- Indicate support for the Android security model per the CDD. -->"
    echo "    <feature name=\"android.hardware.security.model.compatible\"/>"
    echo ""
    echo "    <!--  Feature to specify if the device supports controls.  -->"
    echo "    <feature name=\"android.software.controls\"/>"
    echo "</permissions>"
} >> "$WORK_DIR/vendor/etc/permissions/handheld_core_hardware.xml"

LOG_STEP_IN "- Setting stock Bluetooth profiles"
SET_PROP "product" "bluetooth.profile.asha.central.enabled" "true"
SET_PROP "product" "bluetooth.profile.a2dp.source.enabled" "true"
SET_PROP "product" "bluetooth.profile.avrcp.target.enabled" "true"
SET_PROP "product" "bluetooth.profile.bap.broadcast.assist.enabled" "false"
SET_PROP "product" "bluetooth.profile.bap.broadcast.source.enabled" "false"
SET_PROP "product" "bluetooth.profile.bap.unicast.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.bas.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.csip.set_coordinator.enabled" "false"
SET_PROP "product" "bluetooth.profile.gatt.enabled" "true"
SET_PROP "product" "bluetooth.profile.hap.client.enabled" "false"
SET_PROP "product" "bluetooth.profile.hfp.ag.enabled" "true"
SET_PROP "product" "bluetooth.profile.hid.device.enabled" "true"
SET_PROP "product" "bluetooth.profile.hid.host.enabled" "true"
SET_PROP "product" "bluetooth.profile.map.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.mcp.server.enabled" "false"
SET_PROP "product" "bluetooth.profile.opp.enabled" "false"
SET_PROP "product" "bluetooth.profile.pan.nap.enabled" "true"
SET_PROP "product" "bluetooth.profile.pan.panu.enabled" "true"
SET_PROP "product" "bluetooth.profile.pbap.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.sap.server.enabled" "true"
SET_PROP "product" "bluetooth.profile.ccp.server.enabled" "false"
SET_PROP "product" "bluetooth.profile.vcp.controller.enabled" "false"

if [[ "$SOURCE_PLATFORM_SDK_VERSION" -ge 36 ]]; then
    LOG "  - Keeping source Bluetooth APEX for framework ABI compatibility"
elif [[ "$TARGET_CODENAME" == "r8s" ]]; then
    ADD_TO_WORK_DIR "r11sxxx" "system" "system/apex/com.android.btservices.apex" 0 0 644 "u:object_r:system_file:s0"
else
    ADD_TO_WORK_DIR "b0sxxx" "system" "system/apex/com.android.bt.apex" 0 0 644 "u:object_r:system_file:s0"
fi
LOG_STEP_OUT

if [ -f "$SRC_DIR/target/$TARGET_CODENAME/vintf/manifest.xml" ]; then
    cp -f "$SRC_DIR/target/$TARGET_CODENAME/vintf/manifest.xml" "$WORK_DIR/system/system/etc/vintf/manifest.xml"
fi

# Mount tmpfs on /metadata in early-init so aconfigd can store Android 16 flags on Exynos 9820
if [ -f "$WORK_DIR/system/system/etc/init/aconfigd.rc" ] && ! grep -q "mount tmpfs tmpfs /metadata" "$WORK_DIR/system/system/etc/init/aconfigd.rc"; then
    LOG "- Adding tmpfs /metadata mount to aconfigd.rc"
    sed -i "/^on early-init$/a \    mount tmpfs tmpfs /metadata mode=0755,uid=0,gid=1000\n    restorecon /metadata" "$WORK_DIR/system/system/etc/init/aconfigd.rc"
fi

# Patch NetBpfLoad kernel 5.10 requirement & skip uprobestats (5.8+ ringbuf)
TETH_CAPEX="$WORK_DIR/system/system/apex/com.google.android.tethering_compressed.apex"
if [ -f "$TETH_CAPEX" ]; then
    LOG_STEP_IN "- Extracting and patching NetBpfLoad for kernel 5.4 compatibility"
    rm -rf "$TMP_DIR" && mkdir -p "$TMP_DIR/outer" "$TMP_DIR/inner" "$TMP_DIR/mnt"
    unzip -q "$TETH_CAPEX" -d "$TMP_DIR/outer"
    unzip -q "$TMP_DIR/outer/original_apex" -d "$TMP_DIR/inner"
    sudo mount -t ext4 -o ro,loop "$TMP_DIR/inner/apex_payload.img" "$TMP_DIR/mnt"
    sudo cp "$TMP_DIR/mnt/bin/netbpfload" "$TMP_DIR/netbpfload_patched"
    sudo chown "$(id -u):$(id -g)" "$TMP_DIR/netbpfload_patched"
    sudo umount "$TMP_DIR/mnt"
    python3 -c "
p = '$TMP_DIR/netbpfload_patched'
d = bytearray(open(p, 'rb').read())
assert d[0xb0f0:0xb0f4] == bytes.fromhex('88010054')
assert d[0xb3dc:0xb3e0] == bytes.fromhex('e2010054')
assert d[0xb410:0xb414] == bytes.fromhex('68f80737')
assert d[0xba5c:0xba60] == bytes.fromhex('011f0094')
d[0xb0f0:0xb0f4] = bytes.fromhex('0c000014')
d[0xb3dc:0xb3e0] = bytes.fromhex('1f000014')
d[0xb410:0xb414] = bytes.fromhex('1f2003d5')
d[0xba5c:0xba60] = bytes.fromhex('1f2003d5')
open(p, 'wb').write(d)
"
    cp -f "$TMP_DIR/netbpfload_patched" "$WORK_DIR/system/system/bin/netbpfload_patched"
    SET_METADATA "system" "system/bin/netbpfload_patched" 0 2000 755 "u:object_r:bpfloader_exec:s0"
    sed -i 's|    exec_start bpfloader|    exec_start bpfloader_patched|' "$WORK_DIR/system/system/etc/init/hw/init.rc"
    cat << 'EOF' >> "$WORK_DIR/system/system/etc/init/hw/init.rc"

service bpfloader_patched /system/bin/netbpfload_patched
    capabilities CHOWN SYS_ADMIN NET_ADMIN
    group root graphics network_stack net_admin net_bw_acct net_bw_stats net_raw system
    user root
    seclabel u:r:bpfloader:s0
    file /dev/kmsg w
    rlimit memlock 1073741824 1073741824
    oneshot
EOF
    rm -rf "$TMP_DIR"
    LOG_STEP_OUT
fi

# Disable 5.8+ ringbuf BPF programs that panic Rust BpfLoader-rs on kernel 4.14
for bpf_prog in \
    "system/system/etc/bpf/memevents/bpfMemEvents.bpf" \
    "system/system/etc/bpf/memevents/bpfMemEventsTest.bpf" \
    "system/system/etc/bpf/bpfRingbufProg.bpf" \
    "system/system/etc/bpf/fuseMedia.bpf"; do
    if [ -f "$WORK_DIR/$bpf_prog" ]; then
        mv -f "$WORK_DIR/$bpf_prog" "$WORK_DIR/${bpf_prog}.disabled"
        rel_path="${bpf_prog#system/}"
        sed -i "s|^${rel_path} |${rel_path}.disabled |g" "$WORK_DIR/configs/fs_config-system"
        if grep -q "^/${rel_path//./\\.} " "$WORK_DIR/configs/file_context-system"; then
            sed -i "s|^/${rel_path//./\\.} |/${rel_path//./\\.}\\.disabled |g" "$WORK_DIR/configs/file_context-system"
        else
            echo "/${rel_path//./\\.}\\.disabled u:object_r:system_file:s0" >> "$WORK_DIR/configs/file_context-system"
        fi
    fi
done

# Fix FORTIFY fread buffer overflow (512 -> 254 bytes) in ACodec::reconfigEncoder4OtherApps
LOG_STEP_IN "- Patching libstagefright.so FORTIFY fread check"
HEX_PATCH "$WORK_DIR/system/system/lib64/libstagefright.so" \
    "e04300912100805202408052e30314aae41f8052" \
    "e043009121008052c21f8052e30314aae41f8052"
LOG_STEP_OUT
