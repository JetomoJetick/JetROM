#!/system/bin/sh
DB="/data/data/com.google.android.gms/databases/phenotype.db"
DONE_FLAG="/data/system/jetrom_motion_cues.done"

[ -f "$DONE_FLAG" ] && exit 0
for i in $(seq 1 30); do
    [ -f "$DB" ] && break
    sleep 2
done
[ -f "$DB" ] || exit 0

if command -v sqlite3 >/dev/null 2>&1; then
    sqlite3 "$DB" "INSERT OR REPLACE INTO flag_overrides (config_package_id, config_package_name, account_id, active, name, value, type, source) SELECT config_package_id, NULL, account_id, 1, 'Motionsicknessassist__enabled', 1, 1, 1 FROM config_packages, accounts WHERE name LIKE '%motionsicknessassist%';" 2>/dev/null
    touch "$DONE_FLAG"
fi
