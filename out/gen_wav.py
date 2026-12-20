import wave, struct, math

w = wave.open('/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/t10.wav', 'wb')
w.setnchannels(2)
w.setsampwidth(2)
w.setframerate(48000)
fr = bytearray()
for i in range(48000 * 15):
    v = int(14000 * math.sin(2 * math.pi * 440 * i / 48000))
    fr += struct.pack('<hh', v, v)
w.writeframes(bytes(fr))
w.close()
print('wav written')
