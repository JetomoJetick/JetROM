SKIPUNZIP=1

LOG "- Merging PortROM system audio into /system/media/audio (skipping duplicate titles)"
DST_DIR="$WORK_DIR/system/system/media/audio"
AUDIO_SRC_DIR="$MODPATH/system/media/audio"
mkdir -p "$DST_DIR"

get_title() {
    ffprobe -v quiet -show_entries format_tags=title -of default=noprint_wrappers=1:nokey=1 "$1" 2>/dev/null | tr '[:upper:]' '[:lower:]' | xargs
}

EXISTING_TITLES=$(mktemp)
find "$WORK_DIR/system/system/media/audio" "$WORK_DIR/product/media/audio" -type f -name "*.ogg" 2>/dev/null | while read -r f; do
    t=$(get_title "$f")
    [ -n "$t" ] && echo "$t"
done | sort -u > "$EXISTING_TITLES"

find "$AUDIO_SRC_DIR" -type f | while read -r src_file; do
    rel_path="${src_file#$AUDIO_SRC_DIR/}"
    dst_file="$DST_DIR/$rel_path"
    
    [ -e "$dst_file" ] && continue

    if [[ "$src_file" == *.ogg ]]; then
        title=$(get_title "$src_file")
        if [ -n "$title" ] && grep -Fxq "$title" "$EXISTING_TITLES"; then
            continue
        fi
    fi

    mkdir -p "$(dirname "$dst_file")"
    cp -p "$src_file" "$dst_file"
done

rm -f "$EXISTING_TITLES"

find "$DST_DIR" -type d | while read -r d; do
    rel="${d#$WORK_DIR/system/}"
    SET_METADATA "system" "$rel" 0 0 755 "u:object_r:system_file:s0"
done
find "$DST_DIR" -type f | while read -r f; do
    rel="${f#$WORK_DIR/system/}"
    SET_METADATA "system" "$rel" 0 0 644 "u:object_r:system_file:s0"
done

LOG_STEP_OUT
