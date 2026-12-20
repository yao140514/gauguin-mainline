#!/bin/bash
set -e
T=/home/yao14/gauguin/tmp
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== 从 stable DTS 生成 full v4（含 wcd9370） ==="
cp $T/gauguin-dts-apps39-stable.dts "$D"
python3 - <<'PY'
import pathlib
T = pathlib.Path("/home/yao14/gauguin/tmp")
D = pathlib.Path("/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts")
cur = T.joinpath("gauguin-dts-apps39-stable.dts").read_text()
full = T.joinpath("gauguin-full-v4.dts").read_text()
i = full.index("/* gauguin sound codec v3")
out = cur.rstrip("\n") + "\n\n" + full[i:]
T.joinpath("gauguin-v4-new.dts").write_text(out)
D.write_text(out)
print("lines:", out.count("\n") + 1, "wcd9370:", "wcd9370:" in out)
PY
grep -n "codec v3\|wcd9370\|vol-up\|swr1:\|vamacro:" "$D" | head
echo AUDIO_PREP_V4_DONE
