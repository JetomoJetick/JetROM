LOG_STEP_IN "- Enabling 5GHz Mobile Hotspot (dynamic smali patch)"

DECODE_APK "system" "system/framework/semwifi-service.jar"
DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

python3 - << 'PYEOF'
import glob, os, re

apktool_dir = os.environ["APKTOOL_DIR"]

# 1. Patch semwifi-service.jar (channel 149 -> 36 & isInternal2GCountry -> false)
ap_files = glob.glob(f"{apktool_dir}/system/framework/semwifi-service.jar/smali*/com/samsung/android/server/wifi/ap/**/*.smali", recursive=True)
assert ap_files, "semwifi-service.jar ap smali files not found"

patched_ch = 0
for f in ap_files:
    s = open(f).read()
    new_s = re.sub(r'(const/16 [vp]\d+, )0x95\b', r'\g<1>0x24', s)
    if new_s != s:
        open(f, "w").write(new_s)
        patched_ch += 1

cfg_files = glob.glob(f"{apktool_dir}/system/framework/semwifi-service.jar/smali*/com/samsung/android/server/wifi/ap/SemSoftApConfiguration.smali")
assert cfg_files, "SemSoftApConfiguration.smali not found"

m_pattern = re.compile(
    r"\.method public isInternal2GCountry\(Ljava/lang/String;\)Z.*?\.end method",
    re.DOTALL
)
m_replacement = """.method public isInternal2GCountry(Ljava/lang/String;)Z
    .locals 0

    const/4 p0, 0x0

    return p0
.end method"""

for f in cfg_files:
    s = open(f).read()
    assert m_pattern.search(s), f"isInternal2GCountry not found in {f}"
    s = m_pattern.sub(m_replacement, s, count=1)
    open(f, "w").write(s)

print(f"Patched semwifi-service.jar ({patched_ch} files channel 0x95->0x24 + isInternal2GCountry)")

# 2. Patch SecSettings.apk (remove dual-band 2.4+5GHz option)
utils_files = glob.glob(f"{apktool_dir}/system/priv-app/SecSettings/SecSettings.apk/smali*/com/samsung/android/settings/wifi/mobileap/utils/WifiApSoftApUtils.smali")
assert utils_files, "WifiApSoftApUtils.smali not found"

dual_pattern = re.compile(
    r"invoke-virtual \{v1\}, Lcom/samsung/android/wifi/SemWifiManager;->supportWifiAp5GBasedOnCountry\(\)Z\s+"
    r"move-result v1\s+"
    r"const/4 v2, 0x1\s+"
    r"if-eqz v1, :cond_0\s+"
    r"new-instance v1, Lcom/samsung/android/settings/wifi/mobileap/datamodels/WifiApBandConfig;\s+"
    r"sget-object v3, Lcom/samsung/android/settings/wifi/mobileap/utils/WifiApSoftApUtils;->BAND_2GHZ_AND_5GHZ_ARRAY:\[I\s+"
    r"invoke-direct \{v1, p0, v3, v2\}, Lcom/samsung/android/settings/wifi/mobileap/datamodels/WifiApBandConfig;-><init>\(Landroid/content/Context;\[II\)V\s+"
    r"invoke-virtual \{v0, v1\}, Ljava/util/ArrayList;->add\(Ljava/lang/Object;\)Z\s+"
    r"const/4 v2, 0x2\s+"
    r":cond_0",
    re.DOTALL
)

for f in utils_files:
    s = open(f).read()
    assert dual_pattern.search(s), f"Dual-band block not found in {f}"
    s = dual_pattern.sub("const/4 v2, 0x1", s, count=1)
    open(f, "w").write(s)
    print(f"Patched {f} successfully!")
PYEOF

LOG_STEP_OUT
