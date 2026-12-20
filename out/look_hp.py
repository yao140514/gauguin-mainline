import re, pathlib

p = pathlib.Path('/home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml')
s = p.read_text(errors='ignore')

# find <path name="headphones"> ... </path>
m = re.search(r'<path name="headphones">(.*?)</path>', s, re.S)
if not m:
    print('not found; searching alternates')
    for mm in re.finditer(r'<path name="([^"]*headphone[^"]*)">', s):
        print('found path:', mm.group(1))
else:
    print(m.group(0)[:4000])
