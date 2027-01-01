LOG_STEP_IN "- Applying clean Multi-Resolution support for beyond1lte"

DECODE_APK "system" "system/priv-app/SecSettings/SecSettings.apk"

python3 - << 'PYEOF'
import glob, os, re

apktool_dir = os.environ["APKTOOL_DIR"]
matches = glob.glob(f"{apktool_dir}/system/priv-app/SecSettings/SecSettings.apk/smali*/com/samsung/android/settings/display/SecDisplayUtils.smali")
assert matches, "SecDisplayUtils.smali not found"

for f in matches:
    s = open(f).read()

    # 1. Populate mSupportedResolutions and mHDWidth/mFHDWidth/mWQHDWidth in <clinit>
    old_clinit = """    sput-object v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->SIGNATURES:[Landroid/content/pm/Signature;

    const/4 v0, 0x0

    sput-object v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->mSupportedResolutions:Ljava/util/Set;

    sput v2, Lcom/samsung/android/settings/display/SecDisplayUtils;->mHDWidth:I

    sput v2, Lcom/samsung/android/settings/display/SecDisplayUtils;->mFHDWidth:I

    sput v2, Lcom/samsung/android/settings/display/SecDisplayUtils;->mWQHDWidth:I"""

    new_clinit = """    sput-object v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->SIGNATURES:[Landroid/content/pm/Signature;

    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    new-instance v1, Landroid/graphics/Point;

    const/16 v2, 0x2d0

    const/16 v3, 0x5f0

    invoke-direct {v1, v2, v3}, Landroid/graphics/Point;-><init>(II)V

    invoke-virtual {v0, v1}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    new-instance v1, Landroid/graphics/Point;

    const/16 v2, 0x438

    const/16 v3, 0x8e8

    invoke-direct {v1, v2, v3}, Landroid/graphics/Point;-><init>(II)V

    invoke-virtual {v0, v1}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    new-instance v1, Landroid/graphics/Point;

    const/16 v2, 0x5a0

    const/16 v3, 0xbe0

    invoke-direct {v1, v2, v3}, Landroid/graphics/Point;-><init>(II)V

    invoke-virtual {v0, v1}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    sput-object v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->mSupportedResolutions:Ljava/util/Set;

    const/16 v0, 0x2d0

    sput v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->mHDWidth:I

    const/16 v0, 0x438

    sput v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->mFHDWidth:I

    const/16 v0, 0x5a0

    sput v0, Lcom/samsung/android/settings/display/SecDisplayUtils;->mWQHDWidth:I"""

    assert old_clinit in s, "old_clinit not found in SecDisplayUtils.smali"
    s = s.replace(old_clinit, new_clinit, 1)
    s = s.replace(".method static constructor <clinit>()V\n    .locals 3", ".method static constructor <clinit>()V\n    .locals 4", 1)

    # 2. Replace setDisplayMode cleanly without crashing SystemUI
    new_set_mode = """.method public static setDisplayMode(Landroid/content/Context;Ljava/lang/String;Landroid/view/Display;)V
    .locals 8

    :try_start_0
    invoke-static {p1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    invoke-static {}, Landroid/view/WindowManagerGlobal;->getWindowManagerService()Landroid/view/IWindowManager;

    move-result-object v1

    const/4 v2, 0x0

    const/4 v3, 0x2

    if-ne v0, v3, :cond_0

    const/16 v3, 0x5a0

    const/16 v4, 0xbe0

    const/16 v5, 0x230

    goto :goto_1

    :cond_0
    const/4 v3, 0x1

    if-ne v0, v3, :cond_1

    const/16 v3, 0x438

    const/16 v4, 0x8e8

    const/16 v5, 0x1a4

    goto :goto_1

    :cond_1
    const/16 v3, 0x2d0

    const/16 v4, 0x5f0

    const/16 v5, 0x118

    :goto_1
    const/4 v6, 0x1

    const/4 v7, -0x1

    invoke-interface/range {v1 .. v7}, Landroid/view/IWindowManager;->setForcedDisplaySizeDensity(IIIIZI)V

    :goto_0
    new-instance p1, Landroid/content/Intent;

    const-string p2, "com.samsung.intent.action.ACTION_DISPLAY_RESOLUTION_CHANGED"

    invoke-direct {p1, p2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const/high16 p2, 0x1000000

    invoke-virtual {p1, p2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    invoke-virtual {p0, p1}, Landroid/content/Context;->sendBroadcast(Landroid/content/Intent;)V

    invoke-static {}, Landroid/app/ActivityTaskManager;->getService()Landroid/app/IActivityTaskManager;

    move-result-object p1

    const/4 p2, 0x0

    invoke-interface {p1, p2}, Landroid/app/IActivityTaskManager;->updateConfiguration(Landroid/content/res/Configuration;)Z

    const-string p1, "activity"

    invoke-virtual {p0, p1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/app/ActivityManager;

    if-eqz p0, :cond_skip_am

    const-string p1, "com.sec.android.app.launcher"

    invoke-virtual {p0, p1}, Landroid/app/ActivityManager;->forceStopPackage(Ljava/lang/String;)V

    :cond_skip_am
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception p0

    const-string p1, "SecDisplayUtils"

    const-string/jumbo p2, "setDisplayMode() failed"

    invoke-static {p1, p2, p0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    return-void
.end method"""

    s, n = re.subn(
        r'\.method public static setDisplayMode\(Landroid/content/Context;Ljava/lang/String;Landroid/view/Display;\)V.*?\.end method',
        new_set_mode,
        s,
        count=1,
        flags=re.DOTALL
    )
    assert n == 1, "setDisplayMode method not found in SecDisplayUtils.smali"
    open(f, "w").write(s)
    print(f"Patched {f} successfully!")
PYEOF

APPLY_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" "$MODPATH/smali/system_ext/priv-app/SystemUI/SystemUI.apk/0001-Refresh-QS-tile-icons-on-resolution-change.patch"

LOG_STEP_OUT
