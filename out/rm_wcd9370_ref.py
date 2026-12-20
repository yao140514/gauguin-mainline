import pathlib, re, sys
p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
text = p.read_text()
m = re.search(r'\n&wcd9370\s*\{', text)
if m:
    i = text.index('{', m.start())
    depth = 0; j = i
    while j < len(text):
        if text[j] == '{': depth += 1
        elif text[j] == '}':
            depth -= 1
            if depth == 0:
                k = j + 1
                while k < len(text) and text[k] in ' \t\n': k += 1
                if k < len(text) and text[k] == ';': k += 1
                text = text[:m.start()] + text[k:]
                break
        j += 1
    p.write_text(text)
    print('removed &wcd9370 block')
else:
    print('no &wcd9370 block found')
