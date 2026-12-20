#!/usr/bin/env python3
p='/home/yao14/gauguin/tmp/mm-src/src/mm-shared-qmi.c'
lines=open(p).read().split('\n')
def find_func(n):
    # n is 1-based line number; search backwards for function definition
    for i in range(n-1, -1, -1):
        l=lines[i]
        if l.startswith('static ') or l.startswith('gboolean') or l.startswith('void') or l.startswith('QmiClient') or l.startswith('MM') or l.startswith('gchar') or l.startswith('guint') or l.startswith('gpointer'):
            # check if next non-empty lines contain '(' and look like function name line
            for j in range(i, min(i+3, len(lines))):
                if '(' in lines[j] and not lines[j].strip().startswith('*') and ';' not in lines[j]:
                    return lines[j].strip() + ('  <<< @%d' % (i+1))
            # multiline return type e.g. "static void\nfunc (" -> check following lines
    return '???'
for n in [4697, 5017, 5472, 5758, 6216, 6554, 6780]:
    print(n, '->', find_func(n), '|', lines[n-1].strip())
    # print 3 lines before for context
    for k in range(n-4, n+1):
        print('   ', k+1, lines[k])
