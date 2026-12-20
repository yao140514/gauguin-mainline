#!/usr/bin/env python3
# 给 &sound 节点加 audio-routing（对齐 sm8250-mtp / qcm6490-idp 参考 DTS）
import shutil

P = "/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts"
BAK = P + ".bak-rtng"
shutil.copy2(P, BAK)
print("backup ->", BAK)

src = open(P, encoding="utf-8").read()

anchor = '''&sound {
	compatible = "xiaomi,gauguin-sndcard";
	model = "Xiaomi Redmi Note 9 Pro 5G";
'''
assert anchor in src, "anchor not found"
add = anchor + '''
	audio-routing = "IN1_HPHL", "HPHL_OUT",
			"IN2_HPHR", "HPHR_OUT",
			"IN3_AUX", "AUX_OUT";
'''
if "audio-routing" in src:
    print("already has audio-routing; skip")
else:
    src = src.replace(anchor, add, 1)
    open(P, "w", encoding="utf-8").write(src)
    print("audio-routing added")

# 打印复核
i = src.find("&sound {")
print(src[i:i+400])
