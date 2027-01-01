LOG_STEP_IN "- Fixing PhotoEditor AI black box on apply (Canvas fallback in LVMUtilityInterface)"

DECODE_APK "system" "system/priv-app/PhotoEditor_AIFull/PhotoEditor_AIFull.apk"

python3 - << 'PYEOF'
import glob, os

apktool_dir = os.environ["APKTOOL_DIR"]
matches = glob.glob(f"{apktool_dir}/system/priv-app/PhotoEditor_AIFull/PhotoEditor_AIFull.apk/smali*/com/samsung/android/visual/lvmutility/LVMUtilityInterface.smali")
assert matches, "LVMUtilityInterface.smali not found"

old_method = """.method public UpScaler(Landroid/graphics/Bitmap;Landroid/graphics/Bitmap;I)V
    .locals 0

    .line 1
    invoke-direct {p0, p1, p2, p3}, Lcom/samsung/android/visual/lvmutility/LVMUtilityInterface;->upScaler(Landroid/graphics/Bitmap;Landroid/graphics/Bitmap;I)V

    return-void
.end method"""

new_method = """.method public UpScaler(Landroid/graphics/Bitmap;Landroid/graphics/Bitmap;I)V
    .locals 3

    new-instance p0, Landroid/graphics/Canvas;

    invoke-direct {p0, p2}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    new-instance p3, Landroid/graphics/Rect;

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v0

    invoke-virtual {p2}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v1

    const/4 v2, 0x0

    invoke-direct {p3, v2, v2, v0, v1}, Landroid/graphics/Rect;-><init>(IIII)V

    new-instance v0, Landroid/graphics/Paint;

    const/4 v1, 0x2

    invoke-direct {v0, v1}, Landroid/graphics/Paint;-><init>(I)V

    const/4 v1, 0x0

    invoke-virtual {p0, p1, v1, p3, v0}, Landroid/graphics/Canvas;->drawBitmap(Landroid/graphics/Bitmap;Landroid/graphics/Rect;Landroid/graphics/Rect;Landroid/graphics/Paint;)V

    return-void
.end method"""

for f in matches:
    s = open(f).read()
    assert old_method in s, f"Target UpScaler method not found in {f}"
    s = s.replace(old_method, new_method, 1)
    open(f, "w").write(s)
    print(f"Patched {f} successfully!")
PYEOF

LOG_STEP_OUT
