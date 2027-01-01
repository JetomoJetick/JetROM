# KernelSU Next (latest official release matching legacy kernel UAPI)
REPO_PATH="KernelSU-Next/KernelSU-Next"
FALLBACK_URL="https://github.com"
APK_PATH="system/preload/KernelSU-Next/com.rifsxd.ksunext-mesa==/base.apk"

KERNELSU_MANAGER_APK=""
if command -v gh >/dev/null 2>&1; then
    KERNELSU_MANAGER_APK="$(gh api "repos/${REPO_PATH}/releases/latest" --jq '.assets[] | select(.name | endswith("-release.apk")) | .browser_download_url' 2>/dev/null | grep -v "spoofed" | head -n 1)"
fi
[ -z "$KERNELSU_MANAGER_APK" ] && KERNELSU_MANAGER_APK="$FALLBACK_URL"

LOG "- Adding KernelSU-Next.apk ($KERNELSU_MANAGER_APK) to preload apps"
mkdir -p "$WORK_DIR/system/$(dirname "$APK_PATH")"
DOWNLOAD_FILE "$KERNELSU_MANAGER_APK" "$WORK_DIR/system/$APK_PATH"

while IFS= read -r i; do
    i="${i//$WORK_DIR\/system\//}"

    if [ -d "$WORK_DIR/system/$i" ]; then
        SET_METADATA "system" "$i" 0 0 755 "u:object_r:system_file:s0"
    else
        SET_METADATA "system" "$i" 0 0 644 "u:object_r:system_file:s0"
    fi

    if [[ "$i" == *".apk" ]] && \
            ! grep -q "$i" "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"; then
        LOG "- Adding \"$i\" to /system/system/etc/vpl_apks_count_list.txt"
        EVAL "echo \"$i\" >> \"$WORK_DIR/system/system/etc/vpl_apks_count_list.txt\""
    fi
done <<< "$(find "$WORK_DIR/system/system/preload")"
