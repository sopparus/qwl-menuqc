#!/usr/bin/env python3
"""fteqcc reads `a || b ? x : y` as `a || (b ? x : y)` and `x = a && b` as `(x = a) && b`, silently
when the types allow: puts the brackets in that say what was meant. parens.py <file.qc>..."""
import sys
def mask(s):
    o = list(s); i = 0; n = len(s)
    while i < n:
        if s.startswith('//', i):
            while i < n and s[i] != '\n': o[i] = ' '; i += 1
        elif s.startswith('/*', i):
            e = s.find('*/', i) + 2
            for k in range(i, e): o[k] = ' '
            i = e
        elif s[i] in '"\'':
            q = s[i]; i += 1
            while s[i] != q:
                if s[i] == '\\': o[i] = '_'; i += 1
                o[i] = '_'; i += 1
            i += 1
        else: i += 1
    return ''.join(o)
def back(m, i):
    """start of the condition that ends at i, and whether && or || stands bare in it"""
    d = 0; bare = False; k = i - 1
    while k >= 0:
        c = m[k]
        if c in ')]}': d += 1
        elif c in '([{':
            if d == 0: break
            d -= 1
        elif d == 0:
            if c in ',;?:': break
            if c == '=' and m[k-1] not in '=!<>+-*/|&' and m[k+1] != '=': break
            if c == '=' and m[k-1] in '+-*/' and m[k+1] != '=': break
            if m[k-5:k+1] == 'return': break
            if m[k-1:k+1] in ('&&', '||'): bare = True
        k -= 1
    k += 1
    while m[k].isspace(): k += 1
    return k, bare
def fix(s):
    n = 0
    while True:
        m = mask(s); done = True; i = m.find('?')
        while i >= 0:
            a, bare = back(m, i)
            if bare:
                e = i
                while m[e-1].isspace(): e -= 1
                s = s[:a] + '(' + s[a:e] + ')' + s[e:]; n += 1; done = False; break
            i = m.find('?', i + 1)
        if done: break
    while True:      # x = a && b;
        m = mask(s); done = True
        for i in range(1, len(m)):
            if m[i] != '=' or m[i-1] in '=!<>' or m[i+1] == '=': continue
            d = 0; k = i + 1; bare = False
            while True:
                c = m[k]
                if c in '([{': d += 1
                elif c in ')]}':
                    if d == 0: break
                    d -= 1
                elif d == 0 and c in ';,?': break
                elif d == 0 and m[k:k+2] in ('&&', '||'): bare = True
                k += 1
            if bare and m[k] == ';' :
                a = i + 1
                while m[a].isspace(): a += 1
                s = s[:a] + '(' + s[a:k] + ')' + s[k:]; n += 1; done = False; break
        if done: break
    return s, n
for f in sys.argv[1:]:
    s = open(f).read(); t, n = fix(s)
    if n: open(f, 'w').write(t); print(f.split('/')[-1], n)
