LOG_STEP_IN "- Enabling dynamic Full AOD support"

DECODE_APK "system" "system/priv-app/AODService_v80/AODService_v80.apk"
DECODE_APK "system_ext" "priv-app/SystemUI/SystemUI.apk"

python3 - << 'PYEOF'
import os

apktool_dir = os.environ["APKTOOL_DIR"]

# 1. AODService_v80.apk: Laod/u01;->c(ILjava/lang/String;)I
u01 = os.path.join(apktool_dir, "system/priv-app/AODService_v80/AODService_v80.apk/smali_classes3/aod/u01.smali")
s = open(u01).read()
target = """.method public static c(ILjava/lang/String;)I
    .locals 1"""
repl = """.method public static c(ILjava/lang/String;)I
    .locals 2

    const-string v0, "SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_not_full_aod

    const-string v0, "persist.sys.jetrom.full_aod"

    const/4 v1, 0x0

    invoke-static {v0, v1}, Landroid/os/SystemProperties;->getInt(Ljava/lang/String;I)I

    move-result v0

    return v0

    :cond_not_full_aod"""
assert target in s, "u01.c not found"
open(u01, "w").write(s.replace(target, repl, 1))

# 2. SystemUI.apk: LsRune, DisplayStateMonitorFactory, WallpaperUtils
sysui_base = os.path.join(apktool_dir, "system_ext/priv-app/SystemUI/SystemUI.apk")

lsrune = os.path.join(sysui_base, "smali/com/android/systemui/LsRune.smali")
s = open(lsrune).read()
old_ls = """    const-string v4, "SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN"

    const/4 v6, -0x1

    invoke-virtual {v1, v4, v6}, Lcom/samsung/android/feature/SemFloatingFeature;->getInt(Ljava/lang/String;I)I"""
new_ls = """    const-string v4, "persist.sys.jetrom.full_aod"

    const/4 v6, 0x0

    invoke-static {v4, v6}, Landroid/os/SystemProperties;->getInt(Ljava/lang/String;I)I"""
assert old_ls in s, "LsRune AOD_FULLSCREEN not found"
open(lsrune, "w").write(s.replace(old_ls, new_ls, 1))

dsmf = os.path.join(sysui_base, "smali_classes4/com/samsung/android/wallpaper/live/sdk/service/displaymonitor/DisplayStateMonitorFactory.smali")
s = open(dsmf).read()
old_dsmf = """    invoke-static {}, Lcom/samsung/android/feature/SemFloatingFeature;->getInstance()Lcom/samsung/android/feature/SemFloatingFeature;

    move-result-object v0

    const-string v1, "SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN"

    invoke-virtual {v0, v1}, Lcom/samsung/android/feature/SemFloatingFeature;->getInt(Ljava/lang/String;)I"""
new_dsmf = """    const-string v0, "persist.sys.jetrom.full_aod"

    const/4 v1, 0x0

    invoke-static {v0, v1}, Landroid/os/SystemProperties;->getInt(Ljava/lang/String;I)I"""
assert old_dsmf in s, "DisplayStateMonitorFactory AOD_FULLSCREEN not found"
open(dsmf, "w").write(s.replace(old_dsmf, new_dsmf, 1))

wpu = os.path.join(sysui_base, "smali_classes4/com/android/systemui/wallpaper/WallpaperUtils.smali")
s = open(wpu).read()
old_wpu = """    invoke-static {}, Lcom/samsung/android/feature/SemFloatingFeature;->getInstance()Lcom/samsung/android/feature/SemFloatingFeature;

    move-result-object p0

    const-string p1, "SEC_FLOATING_FEATURE_LCD_CONFIG_AOD_FULLSCREEN"

    const/4 v0, -0x1

    invoke-virtual {p0, p1, v0}, Lcom/samsung/android/feature/SemFloatingFeature;->getInt(Ljava/lang/String;I)I"""
new_wpu = """    const-string p1, "persist.sys.jetrom.full_aod"

    const/4 v0, 0x0

    invoke-static {p1, v0}, Landroid/os/SystemProperties;->getInt(Ljava/lang/String;I)I"""
assert old_wpu in s, "WallpaperUtils AOD_FULLSCREEN not found"
open(wpu, "w").write(s.replace(old_wpu, new_wpu, 1))
PYEOF

LOG_STEP_OUT
