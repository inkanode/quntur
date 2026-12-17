# Quntur: the pictures in docs/img (banner, social preview and the three diagrams, light and dark), drawn with the logo
# that brand/build_logo.py generates. Run build_logo.py first. social-preview.png is rendered from social-preview.svg.
import math, os, re, html
BRAND = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(BRAND), 'docs', 'img')
F = "'Segoe UI Variable Text','Segoe UI',-apple-system,BlinkMacSystemFont,'Helvetica Neue',Arial,sans-serif"
TH = {
 'light': dict(bg='#F7F7F5', ink='#15171C', sub='#5A6170', line='#D9DBDF', card='#FFFFFF', gold='#E0A94A', ember='#C9702E', teal='#2FBFCC', tealtxt='#0E7C88', soft='#EFEFEC'),
 'dark':  dict(bg='#15171C', ink='#F7F7F5', sub='#A3A9B5', line='#2C3038', card='#1D2026', gold='#E0A94A', ember='#E08A45', teal='#2FBFCC', tealtxt='#5FD3DD', soft='#1A1D22'),
}
def T(x, y, s, size=15, w=400, fill='ink', a='start', c=None, op=None):
    o = f' opacity="{op}"' if op else ''
    return f'<text x="{x}" y="{y}" font-family="{F}" font-size="{size}" font-weight="{w}" fill="{c[fill] if fill in c else fill}" text-anchor="{a}"{o}>{html.escape(s)}</text>'
def lines(x, y, rows, c, size=14, fill='sub', a='start', lh=20):
    return ''.join(T(x, y + i * lh, r, size, 400, fill, a, c) for i, r in enumerate(rows))
def head(c, title, sub, w):
    return T(48, 58, title, 26, 600, 'ink', c=c) + T(48, 86, sub, 15, 400, 'sub', c=c)
SRC = open(os.path.join(BRAND, 'quntur.svg'), encoding='utf-8').read()
RING, FEATHERS = re.findall(r' d="([^"]+)"', SRC)
GRAD = re.search(r'<linearGradient id="q"(.*?)</linearGradient>', SRC).group(1)
def mark(c, x, y, s, uid):
    return (f'<g transform="translate({x} {y}) scale({s})"><defs><linearGradient id="g{uid}"{GRAD}</linearGradient></defs>'
            f'<path d="{RING}" fill="{c["ink"]}"/><path d="{FEATHERS}" fill="url(#g{uid})"/></g>')
def svg(w, h, c, body, title):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="{html.escape(title)}"><rect width="{w}" height="{h}" rx="16" fill="{c["bg"]}"/><rect x=".5" y=".5" width="{w-1}" height="{h-1}" rx="15.5" fill="none" stroke="{c["line"]}"/>{body}</svg>'
def arrowhead(x, y, ang, col, s=9):
    a = math.radians(ang)
    p = [(x + s * math.cos(a), y + s * math.sin(a)), (x + s * math.cos(a + 2.5), y + s * math.sin(a + 2.5)), (x + s * math.cos(a - 2.5), y + s * math.sin(a - 2.5))]
    return f'<path d="M{p[0][0]:.1f} {p[0][1]:.1f} L{p[1][0]:.1f} {p[1][1]:.1f} L{p[2][0]:.1f} {p[2][1]:.1f} Z" fill="{col}"/>'

# 1. How it works: the Q ring is the loop, the feathers are the way back
def how(t):
    c = TH[t]; cx, cy, r = 600, 380, 170
    pt = lambda deg, rr=r: (cx + rr * math.cos(math.radians(deg)), cy + rr * math.sin(math.radians(deg)))
    a0, a1 = pt(62), pt(28)
    b = [head(c, 'How Quntur works', 'A loop that keeps your choices in place, with a way back from every step.', 1200)]
    b.append(f'<circle cx="{cx}" cy="{cy}" r="{r+44}" fill="none" stroke="{c["line"]}" stroke-dasharray="2 7"/>')
    b.append(f'<path d="M{a0[0]:.1f} {a0[1]:.1f} A{r} {r} 0 1 1 {a1[0]:.1f} {a1[1]:.1f}" fill="none" stroke="{c["ink"]}" stroke-width="16" stroke-linecap="butt"/>')
    for deg in (225, 315, 112):
        x, y = pt(deg); b.append(arrowhead(x, y, deg + 90, c['gold'], 13))
    for pa, da, ln in ((33, 18, 96), (45, 45, 118), (57, 72, 96)):
        sx, sy = pt(pa, r - 10); ex2, ey2 = sx + ln * math.cos(math.radians(da)), sy + ln * math.sin(math.radians(da))
        b.append(f'<path d="M{sx:.1f} {sy:.1f} L{ex2:.1f} {ey2:.1f}" stroke="{c["gold"]}" stroke-width="13" stroke-linecap="round"/>')
    # center
    b.append(f'<rect x="{cx-78}" y="{cy-60}" width="156" height="96" rx="10" fill="{c["card"]}" stroke="{c["ink"]}" stroke-width="3"/><rect x="{cx-78}" y="{cy-60}" width="156" height="18" rx="10" fill="{c["ink"]}"/><rect x="{cx-78}" y="{cy-50}" width="156" height="8" fill="{c["ink"]}"/>')
    b.append(f'<path d="M{cx-22} {cy+36} L{cx-30} {cy+54} L{cx+30} {cy+54} L{cx+22} {cy+36}" fill="{c["ink"]}"/>')
    b.append(mark(c, cx - 22, cy - 34, 0.72, 'c' + t))
    b.append(T(cx, cy + 82, 'Your Windows 11', 16, 600, c=c, a='middle') + T(cx, cy + 102, '190 tweaks, you pick which', 13, 400, 'sub', 'middle', c))
    # stations
    st = [(180, '1', 'Check', ['Reads the current value of', 'every tweak. Writes nothing.'], 'end', -48, 0),
          (270, '2', 'Apply', ['Saves the previous value first,', 'then makes the change.'], 'middle', 0, -60),
          (0, '3', 'Guard', ['At sign-in and after each update,', 'puts back only what Windows reset.'], 'start', 48, 0)]
    for deg, n, name, desc, anc, dx, dy in st:
        x, y = pt(deg)
        b.append(f'<circle cx="{x}" cy="{y}" r="28" fill="{c["card"]}" stroke="{c["ink"]}" stroke-width="4"/>' + T(x, y + 7, n, 20, 700, c=c, a='middle'))
        tx, ty = x + dx, y + dy - (18 if dy == 0 else 34)
        b.append(T(tx, ty + 6, name, 20, 600, c=c, a=anc) + lines(tx, ty + 30, desc, c, a=anc))
    # windows update event
    ex, ey = cx + 70, cy + r + 92
    b.append(f'<path d="M{ex-60} {ey-18} Q{cx+40} {cy+r+40} {pt(78)[0]:.0f} {pt(78)[1]+12:.0f}" fill="none" stroke="{c["ember"]}" stroke-width="2.5" stroke-dasharray="6 5"/>')
    b.append(f'<rect x="{ex-250}" y="{ey-20}" width="196" height="40" rx="20" fill="{c["card"]}" stroke="{c["ember"]}" stroke-width="2"/><path d="M{ex-228} {ey-10} l-8 12 h8 l-6 12 l16 -16 h-8 l6 -8 z" fill="{c["ember"]}"/>' + T(ex - 206, ey + 5, 'Windows update', 15, 600, 'ember', c=c))
    b.append(T(ex - 152, ey + 40, 'may reset a setting', 13, 400, 'sub', 'middle', c))
    # undo
    ux, uy = 860, 600
    b.append(f'<rect x="{ux}" y="{uy-40}" width="300" height="92" rx="14" fill="{c["card"]}" stroke="{c["gold"]}" stroke-width="2"/>')
    b.append(f'<path d="M{ux+40} {uy-8} a14 14 0 1 1 -2 14" fill="none" stroke="{c["teal"]}" stroke-width="3.5" stroke-linecap="round"/>' + arrowhead(ux + 38, uy - 9, -120, c['teal'], 8))
    b.append(T(ux + 70, uy - 6, 'Undo, any time', 18, 600, c=c) + lines(ux + 70, uy + 18, ['Restores the saved value,', 'one tweak or all of them.'], c, 13, lh=18))
    return svg(1200, 700, c, ''.join(b), 'How Quntur works: check, apply, guard, with undo from any step')

# 2. One tweak over time: a smooth line that flies between Windows default and your choice
def timeline(t):
    c = TH[t]; hi, lo = 180, 290
    b = [head(c, 'Every change can go back', 'Quntur remembers the value it replaced, so undo is exact.', 1200)]
    b.append(T(48, hi + 5, 'Your choice', 14, 600, 'gold', c=c) + T(48, lo + 5, 'Windows default', 14, 600, 'sub', c=c))
    # (x0, x1, from, to, colour, dashed, number, name, note)
    steps = [(300, 380, lo, hi, 'gold', 0, '1', 'Apply', 'old value saved first'),
             (560, 640, hi, lo, 'ember', 1, '2', 'Windows update', 'can switch it back'),
             (760, 840, lo, hi, 'gold', 0, '3', 'Guard', 'puts your choice back'),
             (970, 1050, hi, lo, 'teal', 0, '4', 'Undo', 'exact old value returns')]
    x = 200
    b.append(f'<path d="M{x} {lo} H300" stroke="{c["ink"]}" stroke-width="6" stroke-linecap="round"/>')
    for i, (x0, x1, y0, y1, col, dash, n, name, note) in enumerate(steps):
        end = steps[i + 1][0] if i + 1 < len(steps) else 1150
        d = ' stroke-dasharray="8 7"' if dash else ''
        b.append(f'<path d="M{x0} {y0} C{x0+50} {y0} {x1-50} {y1} {x1} {y1} H{end}" fill="none" stroke="{c[col]}" stroke-width="6" stroke-linecap="round"{d}/>')
        mx, my = (x0 + x1) / 2, (y0 + y1) / 2
        b.append(f'<circle cx="{mx}" cy="{my}" r="17" fill="{c[col]}"/>' + T(mx, my + 6, n, 16, 700, c['bg'], 'middle', c))
        b.append(T(mx, 108, name, 16, 600, c=c, a='middle') + T(mx, 130, note, 13, 400, 'sub', 'middle', c))
    b.append(f'<circle cx="300" cy="{lo}" r="7" fill="{c["bg"]}" stroke="{c["teal"]}" stroke-width="3"/>')
    b.append(f'<path d="M300 {lo+14} C300 {lo+80} 1050 {lo+80} 1050 {lo+18}" fill="none" stroke="{c["teal"]}" stroke-width="2.5" stroke-dasharray="1 7" stroke-linecap="round"/>' + arrowhead(1050, lo + 14, -90, c['teal'], 9))
    b.append(T(675, lo + 82, 'undo brings back the value saved here', 13, 400, 'tealtxt', 'middle', c))
    b = [b[0], '<g transform="translate(0 36)">'] + b[1:] + ['</g>']
    return svg(1200, 446, c, ''.join(b), 'One tweak over time: apply, Windows update switches it back, guard restores it, undo returns the exact old value')

# 3. Architecture: one engine in the middle, what calls it on the left, what it reads on the right, Windows below
def arch(t):
    c = TH[t]; cx, cy, r = 600, 316, 88
    def pill(x, y, w, title, sub, accent, h=60):
        return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{h/2}" fill="{c["card"]}" stroke="{c["line"]}" stroke-width="1.5"/>'
                f'<circle cx="{x+h/2}" cy="{y+h/2}" r="7" fill="{c[accent]}"/>' + T(x + h / 2 + 20, y + 26, title, 16, 600, c=c) + T(x + h / 2 + 20, y + 45, sub, 12, 400, 'sub', c=c))
    def link(x1, y1, side, col, both=False, dash=''):
        dx = -1 if side == 'l' else 1
        ang = math.atan2(y1 - cy, x1 - cx); ex, ey = cx + (r + 6) * math.cos(ang), cy + (r + 6) * math.sin(ang)
        s = f'<path d="M{x1} {y1} C{x1 - dx * 90} {y1} {ex + dx * 50} {ey} {ex:.1f} {ey:.1f}" fill="none" stroke="{c[col]}" stroke-width="2.5"{dash}/>'
        s += arrowhead(ex, ey, 0 if side == 'l' else 180, c[col], 9)
        if both: s += arrowhead(x1 + dx * 4, y1, 180 if side == 'l' else 0, c[col], 9)
        return s
    b = [head(c, 'How the pieces fit', 'One engine does the work. Everything you click just asks it to.', 1200)]
    b.append(T(70, 176, 'You use', 13, 600, 'sub', c=c) + T(890, 196, 'It keeps', 13, 600, 'sub', c=c))
    left = [(196, 'Window', 'pick tweaks, apply, undo'), (286, 'Tray icon', 'gaming mode in one click'), (376, 'Scheduled task', 'at sign-in, after updates')]
    for y, title, sub in left:
        b.append(pill(60, y, 250, title, sub, 'gold') + link(310, y + 30, 'l', 'gold'))
    b.append(pill(890, 212, 250, 'Catalog', '190 tweaks and how to undo them', 'gold') + link(890, 242, 'r', 'gold'))
    b.append(pill(890, 330, 250, 'Saved state', 'the value each tweak replaced', 'teal') + link(890, 360, 'r', 'teal', True))
    b.append(T(1015, 418, 'saved before a change,', 12, 400, 'tealtxt', 'middle', c) + T(1015, 434, 'restored on undo', 12, 400, 'tealtxt', 'middle', c))
    b.append(f'<circle cx="{cx}" cy="{cy}" r="{r+16}" fill="none" stroke="{c["line"]}" stroke-dasharray="2 7"/><circle cx="{cx}" cy="{cy}" r="{r}" fill="{c["card"]}" stroke="{c["ink"]}" stroke-width="3"/>')
    b.append(mark(c, cx - 29, cy - 66, 1.0, 'a' + t) + T(cx, cy + 34, 'Engine', 18, 700, c=c, a='middle') + T(cx, cy + 54, 'guardian.ps1', 12, 400, 'sub', 'middle', c))
    # Windows as a horizon
    H = 720
    b = [b[0], '<g transform="translate(0 -40)">'] + b[1:]
    b.append(f'<path d="M24 640 Q600 450 1176 640 V{H+16} Q1176 {H+32} 1160 {H+32} H40 Q24 {H+32} 24 {H+16} Z" fill="{c["soft"]}"/>')
    b.append(f'<path d="M{cx} {cy+r+8} V528" stroke="{c["gold"]}" stroke-width="2.5"/>' + arrowhead(cx, 532, 90, c['gold'], 9) + T(cx + 14, 470, 'reads and changes', 12, 600, 'gold', c=c))
    b.append(T(cx, 572, 'Windows', 18, 700, c=c, a='middle'))
    chips = ['Registry', 'Services', 'Scheduled tasks', 'Store apps', 'Policies', 'Features']
    ws = [26 + len(ch) * 8.4 for ch in chips]; x = cx - (sum(ws) + 12 * (len(ws) - 1)) / 2
    for ch, w in zip(chips, ws):
        b.append(f'<rect x="{x:.0f}" y="592" width="{w:.0f}" height="36" rx="18" fill="{c["card"]}" stroke="{c["line"]}" stroke-width="1.5"/>' + T(x + w / 2, 615, ch, 14, 600, c=c, a='middle'))
        x += w + 12
    b.append(f'<rect x="220" y="656" width="760" height="56" rx="28" fill="none" stroke="{c["ember"]}" stroke-width="2" stroke-dasharray="8 6"/>')
    b.append(f'<rect x="252" y="680" width="18" height="15" rx="3" fill="{c["ember"]}"/><path d="M255.5 680 v-5 a5.5 5.5 0 0 1 11 0 v5" fill="none" stroke="{c["ember"]}" stroke-width="2.5"/>')
    b.append(T(284, 690, 'Never touched:', 15, 700, 'ember', c=c) + T(406, 690, 'WinSxS, Windows Update, Defender, SmartScreen, UAC, WebView2, XboxService', 14, 400, 'sub', c=c))
    b.append('</g>')
    return svg(1200, H, c, ''.join(b), 'Architecture: the window, tray and scheduled task call one engine, which reads the catalog, saves state and changes Windows, never the protected parts')

FD = "'Segoe UI Variable Display','Segoe UI',-apple-system,BlinkMacSystemFont,'Helvetica Neue',Arial,sans-serif"
def deco(c, x, y, s):
    # three feathers at the mark's angles, echoing the logo
    return ''.join(f'<path d="M{x + r0 * s * math.cos(math.radians(a)):.1f} {y + r0 * s * math.sin(math.radians(a)):.1f} L{x + r1 * s * math.cos(math.radians(a)):.1f} {y + r1 * s * math.sin(math.radians(a)):.1f}" stroke="{c["gold"]}" stroke-width="{6 * s:.1f}" stroke-linecap="round" opacity=".22"/>'
                   for a, r0, r1 in ((21, 17, 34), (45, 17, 38), (69, 17, 34)))
def banner(t):
    c = TH[t]; sub = c['sub']
    b = deco(c, 1010, 70, 5.2) + mark(c, 80, 64, 3.0, 'b' + t)
    b += (f'<text x="300" y="170" font-family="{FD}" font-size="96" font-weight="600" fill="{c["ink"]}" letter-spacing="-1">Quntur</text>'
          f'<text x="304" y="222" font-family="{FD}" font-size="30" fill="{sub}">Windows 11, quieter. Every change undoable.</text>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 320" width="1280" height="320" role="img" aria-label="Quntur: Windows 11, quieter. Every change undoable.">'
            f'<rect width="1280" height="320" rx="20" fill="{c["bg"]}"/><rect x=".5" y=".5" width="1279" height="319" rx="19.5" fill="none" stroke="{c["line"]}"/>'
            f'<clipPath id="cb"><rect width="1280" height="320" rx="20"/></clipPath><g clip-path="url(#cb)">{b}</g></svg>\n')
def social():
    c = TH['dark']
    b = mark(c, 96, 176, 4.5, 'social')
    b += (f'<text x="420" y="320" font-family="{FD}" font-size="132" font-weight="600" fill="{c["ink"]}" letter-spacing="-2">Quntur</text>'
          f'<text x="426" y="382" font-family="{FD}" font-size="38" fill="{c["ink"]}">Windows 11, quieter. Every change undoable.</text>'
          f'<text x="426" y="436" font-family="{FD}" font-size="26" fill="{c["sub"]}">190 tweaks with an undo for each one, in seven languages.</text>'
          f'<text x="426" y="540" font-family="{FD}" font-size="24" fill="{c["sub"]}">github.com/InkaNode/quntur</text>'
          f'<text x="1184" y="540" font-family="{FD}" font-size="24" fill="{c["gold"]}" text-anchor="end">Powered by InkaNode</text>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 640" width="1280" height="640" role="img" aria-label="Quntur: Windows 11, quieter. Every change undoable.">'
            f'<rect width="1280" height="640" fill="{c["bg"]}"/>{b}</svg>\n')

def write(name, text): open(os.path.join(OUT, name), 'w', encoding='utf-8').write(text)
for name, fn in (('how-it-works', how), ('one-tweak-over-time', timeline), ('architecture', arch)):
    write(name + '.svg', fn('light')); write(name + '-dark.svg', fn('dark'))
write('banner.svg', banner('light')); write('banner-dark.svg', banner('dark')); write('social-preview.svg', social())
print('ok')
