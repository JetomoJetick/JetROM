LOG_STEP_IN "- Enabling Extra Dim support on Exynos 9820"

DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"
DECODE_APK "system" "system/system_ext/priv-app/SystemUI/SystemUI.apk"

python3 - << 'PYEOF'
import glob, os, re

apktool_dir = os.environ["APKTOOL_DIR"]
targets = [
    (glob.glob(f"{apktool_dir}/system/priv-app/SecSettings/SecSettings.apk/smali*/com/samsung/android/settings/accessibility/SecAccessibilityUtils.smali"), "isSupportReduceBrightColors"),
    (glob.glob(f"{apktool_dir}/system/system_ext/priv-app/SystemUI/SystemUI.apk/smali*/com/android/systemui/qs/tiles/ReduceBrightColorsTile.smali"), "isAvailable"),
]

for matches, method in targets:
    assert matches, f"Target smali for {method} not found"
    for f in matches:
        s = open(f).read()
        s = s.replace('const-string v1, "beyond"', 'const-string v1, "no"')
        s = re.sub(
            rf'(\.method public (?:static )?{method}\([^)]*\)Z\s+\.locals (\d+))',
            lambda m: f'{m.group(1)}.locals {max(1, int(m.group(2)))}\n\n    const/4 v0, 0x1\n\n    return v0',
            s,
            count=1
        )
        open(f, "w").write(s)
        print(f"Patched {f}")
PYEOF

LOG_STEP_OUT
