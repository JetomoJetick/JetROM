LOG "- Installing Motion Cues Phenotype auto-enabler"
cp -a "$MODPATH/system/"* "$WORK_DIR/system/system/"
chmod 0755 "$WORK_DIR/system/system/bin/jetrom_motion_cues.sh"
chmod 0644 "$WORK_DIR/system/system/etc/init/jetrom_motion_cues.rc"
