LOG_STEP_IN "- Adding S21 FE (r9sxxx) MIDAS models and Photo Remaster Service"
DELETE_FROM_WORK_DIR "vendor" "etc/midas"
DELETE_FROM_WORK_DIR "vendor" "etc/VslMesDetector"
ADD_TO_WORK_DIR "r9sxxx" "vendor" "etc/midas"
ADD_TO_WORK_DIR "r9sxxx" "vendor" "etc/VslMesDetector"

DELETE_FROM_WORK_DIR "system" "system/priv-app/PhotoRemasterService/oat"
ADD_TO_WORK_DIR "r9sxxx" "system" "system/priv-app/PhotoRemasterService/PhotoRemasterService.apk"
LOG_STEP_OUT

LOG "- Fixing MIDAS model detection and switching TFLite models to XNNPACK"
sed -i "s/e2s/dummy/g" "$WORK_DIR/vendor/etc/midas/midas_config.json"
sed -i "s/r9s/e2s/g" "$WORK_DIR/vendor/etc/midas/midas_config.json"

python3 - << 'PYEOF'
import json, os

cfg_path = os.path.join(os.environ["WORK_DIR"], "vendor/etc/midas/midas_config.json")
with open(cfg_path, "r") as f:
    data = json.load(f)

for enh in data.get("enhancements", []):
    for info in enh.get("dnn_model_info", []):
        if info.get("version") == "default":
            models = []
            for cm in info.get("compatible_models", []):
                models.extend(cm.get("model_file", []))
            if models and all(m.endswith(".tflite") for m in models):
                info["inference_type"] = "TFLITE"
                info["compute_unit"] = "XNNPACK"
                info["model_format"] = "TENSORFLOWLITE"
                if any("FP32" in m for m in models):
                    info["exec_type"] = "FLOAT32"

with open(cfg_path, "w") as f:
    json.dump(data, f, indent=2)
PYEOF
