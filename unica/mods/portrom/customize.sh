SKIPUNZIP=1

LOG "- Merging PortROM system audio into /system/media/audio"
mkdir -p "$WORK_DIR/system/system/media/audio"
cp -rn "$MODPATH/system/media/audio/." "$WORK_DIR/system/system/media/audio/"

find "$WORK_DIR/system/system/media/audio" -type d | while read -r d; do
    rel="${d#$WORK_DIR/system/}"
    SET_METADATA "system" "$rel" 0 0 755 "u:object_r:system_file:s0"
done
find "$WORK_DIR/system/system/media/audio" -type f | while read -r f; do
    rel="${f#$WORK_DIR/system/}"
    SET_METADATA "system" "$rel" 0 0 644 "u:object_r:system_file:s0"
done

LOG_STEP_OUT
