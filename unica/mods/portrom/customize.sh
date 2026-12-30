SKIPUNZIP=1

LOG "- Merging stock and PortROM system audio into /product/media/audio"
mkdir -p "$WORK_DIR/product/media/audio"
if [ -d "$WORK_DIR/system/system/media/audio" ]; then
    cp -a "$WORK_DIR/system/system/media/audio/." "$WORK_DIR/product/media/audio/"
    rm -rf "$WORK_DIR/system/system/media/audio"
fi
cp -rn "$MODPATH/system/media/audio/." "$WORK_DIR/product/media/audio/"

LOG_STEP_OUT
