LOG "- Setting key code 703 to VOICE_ASSIST"
for kl in Generic_internal.kl Generic.kl Vendor_0075_Product_0100.kl; do
    KL_PATH="$WORK_DIR/system/system/usr/keylayout/$kl"
    if [ -f "$KL_PATH" ]; then
        sed -i "s/WINK/VOICE_ASSIST/g" "$KL_PATH"
        grep -q "^key 703 " "$KL_PATH" || echo "key 703   VOICE_ASSIST" >> "$KL_PATH"
    fi
done

LOG "- Adding Bixby key action remapping hook to services.jar"
DECODE_APK "system" "system/framework/services.jar"
cp -a "$MODPATH/smali/system/framework/services.jar/"* "$APKTOOL_DIR/system/framework/services.jar/"

python3 - << 'PYEOF'
import os

p = os.path.join(os.environ["APKTOOL_DIR"], "system/framework/services.jar/smali_classes2/com/android/server/policy/PhoneWindowManager.smali")
s = open(p).read()

target = """:cond_6d
    if-nez v25, :cond_5d"""

replacement = """:cond_6d
    if-nez v25, :cond_5d

    iget-object v0, v1, Lcom/android/server/policy/PhoneWindowManager;->mContext:Landroid/content/Context;

    invoke-static {v0}, Lio/mesalabs/unica/BixbyKeyHandler;->handleBixbyKey(Landroid/content/Context;)Z

    move-result v0

    if-eqz v0, :cond_bixby_default

    goto/16 :goto_33

    :cond_bixby_default"""

assert target in s, ":cond_6d block not found in PhoneWindowManager.smali"
s = s.replace(target, replacement, 1)
open(p, "w").write(s)
PYEOF
