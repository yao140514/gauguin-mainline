import pathlib, sys

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c')
lines = p.read_text().splitlines(keepends=True)

changed = []
for i, line in enumerate(lines):
    if '0x07, 0x03' in line or '0x07, 0x00' in line:
        ctx = line + (lines[i - 1] if i > 0 else '')
        if ('WCD937X_DIGITAL_PDM_WD_CTL0' in ctx or
                'WCD937X_DIGITAL_PDM_WD_CTL1' in ctx):
            newline = line.replace('0x07, 0x03', '0x17, 0x13').replace(
                '0x07, 0x00', '0x17, 0x00')
            if newline != line:
                lines[i] = newline
                changed.append((i + 1, line.strip(), newline.strip()))

if not changed:
    print('NO CHANGE (maybe already patched or pattern changed)')
    sys.exit(1)

p.write_text(''.join(lines))
for n, old, new in changed:
    print('L%d: %s  ==>  %s' % (n, old, new))
print('TOTAL %d lines patched' % len(changed))
