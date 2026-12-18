# Quntur: "Q in flight". A Q ring that opens at the lower right and lets out three condor feathers.
# Generates the SVGs (color on light, color on dark, mono, reverse, app tile), the construction sheet and samples.html,
# and checks the geometry. With --png <chrome.exe> it also renders quntur-<n>.png and quntur.ico from the app tile.
import math, os, subprocess, sys, struct, tempfile, time
OUT = os.path.dirname(os.path.abspath(__file__))
# Parameters (viewBox 64, unit = 1/64). The mark is symmetric about the 45 degree axis through the ring center.
RING_R, RING_T = 19, 9            # ring centerline radius and thickness
AXIS, SPREAD = 45, 24             # middle feather on the axis, the other two at +-SPREAD degrees
W, GAP = 6, 2.5                   # feather width (round ends) and the clear gap between a feather and the ring cut
R_START = 17                      # feathers start inside the ring band, on rays from the ring center
R_END_MID, R_END_SIDE = 38, 34    # the middle feather is the longest
TILE_RX, TILE_MARK = 14, 52       # app tile corner radius and the size of the mark inside it
INK, SNOW, GOLD_HI, EMBER = '#15171C', '#F7F7F5', '#F0C46A', '#C9702E'

RO, RI = RING_R + RING_T / 2, RING_R - RING_T / 2
D = W / 2 + GAP                   # the ring is cut by lines parallel to the outer feathers, D away from their rays
def ray(a, r): return (r * math.cos(math.radians(a)), r * math.sin(math.radians(a)))
def f(v): return ('%.3f' % v).rstrip('0').rstrip('.')
ANG = (AXIS - SPREAD, AXIS, AXIS + SPREAD)
ENDS = (R_END_SIDE, R_END_MID, R_END_SIDE)
# Extent from the ring center, then the center that puts the mark in the middle of the 64 box (same on both axes).
reach = max(max(ray(a, e)[0] for a, e in zip(ANG, ENDS)) + W / 2, RO)
def inside(x, y):
    # True when (x, y), relative to the ring center, is on the filled mark (ring minus its cut, or a feather).
    if RI <= math.hypot(x, y) <= RO:
        s0 = math.cos(math.radians(ANG[0])) * y - math.sin(math.radians(ANG[0])) * x
        s2 = math.cos(math.radians(ANG[2])) * y - math.sin(math.radians(ANG[2])) * x
        if not (s0 > -D and s2 < D and x * math.cos(math.radians(AXIS)) + y * math.sin(math.radians(AXIS)) > 0): return True
    for a, e in zip(ANG, ENDS):
        u = ray(a, 1); t = min(max(x * u[0] + y * u[1], R_START), e)
        if math.hypot(x - t * u[0], y - t * u[1]) <= W / 2: return True
    return False
# Optical center: the centroid of the filled area goes to the middle of the box (the ring alone would pull the mark up
# and to the left), and the mark is scaled by K so the feather tips keep MARGIN to the edge.
MARGIN, STEP = 2, .1
grid = [k * STEP for k in range(int(-RO / STEP) - 1, int(reach / STEP) + 2)]
hits = [(x, y) for x in grid for y in grid if inside(x, y)]
DX, DY = sum(p[0] for p in hits) / len(hits), sum(p[1] for p in hits) / len(hits)
assert abs(DX - DY) < 1e-6, 'the mark is not symmetric about its axis'
K = min(1, (32 - MARGIN) / (reach - DX))
C = 32 - K * DX
def P(p): return (C + K * p[0], C + K * p[1])

def cut(a, rho, side):
    # Point on the circle of radius rho on the line parallel to the ray at angle a, D to the side (-1: smaller angles).
    u = (math.cos(math.radians(a)), math.sin(math.radians(a))); n = (-u[1] * side, u[0] * side)
    t = math.sqrt(rho * rho - D * D)
    return (D * n[0] + t * u[0], D * n[1] + t * u[1])
B_OUT, B_IN = cut(ANG[0], RO, -1), cut(ANG[0], RI, -1)
A_OUT, A_IN = cut(ANG[2], RO, 1), cut(ANG[2], RI, 1)
def pt(p): q = P(p); return '%s %s' % (f(q[0]), f(q[1]))
RING = 'M%s A%s %s 0 1 1 %s L%s A%s %s 0 1 0 %s Z' % (pt(A_OUT), f(RO * K), f(RO * K), pt(B_OUT), pt(B_IN), f(RI * K), f(RI * K), pt(A_IN))
def feather(a, e):
    p1, p2 = ray(a, R_START), ray(a, e); u = (math.cos(math.radians(a)), math.sin(math.radians(a))); n = (-u[1] * W / 2, u[0] * W / 2)
    q = lambda p, s: (p[0] + s * n[0], p[1] + s * n[1]); r = f(W / 2 * K)
    return 'M%s L%s A%s %s 0 0 0 %s L%s A%s %s 0 0 0 %s Z' % (pt(q(p1, 1)), pt(q(p2, 1)), r, r, pt(q(p2, -1)), pt(q(p1, -1)), r, r, pt(q(p1, 1)))
FEATHERS = [feather(a, e) for a, e in zip(ANG, ENDS)]

# Geometry checks
def ang(p): return math.degrees(math.atan2(p[1], p[0])) % 360
for p, rho in ((A_OUT, RO), (A_IN, RI), (B_OUT, RO), (B_IN, RI)): assert abs(math.hypot(*p) - rho) < 1e-9, 'a cut end is off its circle'
for (p, q), a in (((A_OUT, A_IN), ANG[2]), ((B_OUT, B_IN), ANG[0])):
    e = (p[0] - q[0], p[1] - q[1]); u = ray(a, 1)
    assert abs(e[0] * u[1] - e[1] * u[0]) < 1e-9, 'a ring cut is not parallel to its feather'
    for x in (p, q):  # distance from the cut end to the feather's ray = D, so the clear gap is GAP
        assert abs(abs(x[0] * u[1] - x[1] * u[0]) - D) < 1e-9, 'the gap between ring and feather is not GAP'
assert all(ang(p) < ANG[0] or ang(p) > 300 for p in (B_OUT, B_IN)) and all(ANG[2] < ang(p) < 120 for p in (A_OUT, A_IN)), 'the ring cut is on the wrong side'
base_gap = 2 * R_START * math.sin(math.radians(SPREAD / 2)) - W
tip_gap = 2 * R_END_SIDE * math.sin(math.radians(SPREAD / 2)) - W
assert base_gap > 0, 'the feathers overlap at their base'
assert tip_gap >= 4, 'the feather tips merge at 16 px'
assert R_START - W / 2 > RI - W / 2 and R_START < RO, 'the feathers must start inside the ring band'
margin = min(C - K * RO, 64 - (C + K * reach))
assert margin >= MARGIN - 1e-9, 'the mark is closer than MARGIN to the edge'

def mark(ring, feathers, defs=''):
    return '%s<path d="%s" fill="%s"/><path d="%s" fill="%s"/>' % (defs, RING, ring, ' '.join(FEATHERS), feathers)
def grad(gid):
    a, b = P(ray(AXIS, R_START - W / 2)), P(ray(AXIS, R_END_MID + W / 2))
    return ('<defs><linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="%s" y1="%s" x2="%s" y2="%s"><stop offset="0" stop-color="%s"/>'
            '<stop offset="1" stop-color="%s"/></linearGradient></defs>') % (gid, f(a[0]), f(a[1]), f(b[0]), f(b[1]), GOLD_HI, EMBER)
def svg(body, extra=''): return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"%s>%s</svg>\n' % (extra, body)
s = TILE_MARK / 64; o = (64 - TILE_MARK) / 2
TILE = '<rect width="64" height="64" rx="%s" fill="%s"/><g transform="translate(%s %s) scale(%s)">%s</g>' % (f(TILE_RX), INK, f(o), f(o), f(s), mark(SNOW, 'url(#t)', grad('t')))
files = {
    'quntur.svg': svg(mark(INK, 'url(#q)', grad('q'))),
    'quntur-dark.svg': svg(mark(SNOW, 'url(#q)', grad('q'))),
    'quntur-mono.svg': svg(mark('#000', '#000')),
    'quntur-reverse.svg': svg(mark('#fff', '#fff')),
    'quntur-tile.svg': svg(TILE),
}
for n, v in files.items(): open(os.path.join(OUT, n), 'w', encoding='utf-8').write(v)

# Construction sheet (B style): grid, ring circles, feather rays, cut lines, start and end radii, dimensions on the figure.
cc = '#E0685A'; g = []
for i in range(0, 65, 4): g.append('<path d="M%d 0V64M0 %dH64" stroke="#2FBFCC" stroke-opacity=".16" stroke-width=".12"/>' % (i, i))
for r, dash in ((RO, ''), (RI, ''), (RING_R, ' stroke-dasharray=".8 .6"'), (R_START, ' stroke-dasharray=".4 .6"'), (R_END_SIDE, ' stroke-dasharray=".4 .6"'), (R_END_MID, ' stroke-dasharray=".4 .6"')):
    g.append('<circle cx="%s" cy="%s" r="%s" fill="none" stroke="%s" stroke-opacity=".7" stroke-width=".15"%s/>' % (f(C), f(C), f(r * K), cc, dash))
for a in ANG:
    e = P(ray(a, 44)); g.append('<path d="M%s %s L%s %s" stroke="%s" stroke-width=".15"/>' % (f(C), f(C), f(e[0]), f(e[1]), cc))
ax0, ax1 = P(ray(AXIS + 180, 30)), P(ray(AXIS, 44))
g.append('<path d="M%s %s L%s %s" stroke="#2FBFCC" stroke-width=".2" stroke-dasharray="1 1"/>' % (f(ax0[0]), f(ax0[1]), f(ax1[0]), f(ax1[1])))
for a, side in ((ANG[0], -1), (ANG[2], 1)):
    p, q = P(cut(a, RO + 4, side)), P(cut(a, max(D + .01, RI - 6), side))
    g.append('<path d="M%s %s L%s %s" stroke="%s" stroke-width=".18" stroke-dasharray=".6 .4"/>' % (f(p[0]), f(p[1]), f(q[0]), f(q[1]), cc))
g.append('<circle cx="%s" cy="%s" r=".6" fill="%s"/>' % (f(C), f(C), cc))
lab = lambda x, y, t: '<text x="%s" y="%s" font-size="1.7" font-family="Segoe UI" fill="#F2F4F7">%s</text>' % (f(x), f(y), t)
g += [lab(C + 3, C - RO * K - .6, 'R %s / %s' % (f(RO), f(RI))), lab(C - RI * K + .8, C + .6, 't %s' % f(RING_T)),
      lab(C + 1, C + 2.5, 'C'), lab(*P(ray(AXIS - 4, R_END_MID + 2)), '%s deg' % AXIS),
      lab(*P(ray(ANG[0] - 7, 30)), '%s deg' % SPREAD), lab(*P(ray(ANG[2] + 9, R_END_SIDE + 2)), 'w %s' % f(W)),
      lab(*P(ray(ANG[2] + 13, RO + 1)), 'gap %s' % f(GAP)), lab(1, 63, 'unit 1 = 1/64; feathers %s to %s/%s' % (f(R_START), f(R_END_SIDE), f(R_END_MID)))]
sheet = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="-2 -2 68 68" width="680" height="680"><rect x="-2" y="-2" width="68" height="68" fill="#0F1319"/>'
         '%s%s</svg>\n') % (mark('#F7F7F5', '#E0A94A'), ''.join(g))
open(os.path.join(OUT, 'quntur-construction.svg'), 'w', encoding='utf-8').write(sheet)

# ui/theme.xaml: LogoLight and LogoDark between the logo markers; ui/common.ps1 points LogoImg at the one for the theme.
def xaml(key, ring):
    a, z = P(ray(AXIS, R_START - W / 2)), P(ray(AXIS, R_END_MID + W / 2))
    return ('    <DrawingImage x:Key="%s">\n      <DrawingImage.Drawing>\n        <DrawingGroup>\n'
            '          <GeometryDrawing Brush="Transparent" Geometry="M0,0 H64 V64 H0 Z"/>\n'
            '          <GeometryDrawing Brush="%s" Geometry="%s"/>\n'
            '          <GeometryDrawing Geometry="%s">\n            <GeometryDrawing.Brush>\n'
            '              <LinearGradientBrush MappingMode="Absolute" StartPoint="%s,%s" EndPoint="%s,%s">\n'
            '                <GradientStop Color="%s" Offset="0"/>\n                <GradientStop Color="%s" Offset="1"/>\n'
            '              </LinearGradientBrush>\n            </GeometryDrawing.Brush>\n          </GeometryDrawing>\n'
            '        </DrawingGroup>\n      </DrawingImage.Drawing>\n    </DrawingImage>\n') % (key, ring, RING, ' '.join(FEATHERS), f(a[0]), f(a[1]), f(z[0]), f(z[1]), GOLD_HI, EMBER)
TX = os.path.join(os.path.dirname(OUT), 'ui', 'theme.xaml')
tx = open(TX, encoding='utf-8', newline='').read(); i, j = tx.index('<!-- logo:begin'), tx.index('<!-- logo:end -->')
block = ('<!-- logo:begin (generated by brand/build_logo.py) -->\n' + xaml('LogoLight', INK) + xaml('LogoDark', SNOW)
         + '    <StaticResource x:Key="LogoImg" ResourceKey="LogoLight"/>\n    ')
if '\r\n' in tx: block = block.replace('\n', '\r\n')
open(TX, 'w', encoding='utf-8', newline='').write(tx[:i] + block + tx[j:])

# samples.html: the mark on dark and light grounds and the app tile, at the sizes Windows uses.
SIZES = (16, 20, 24, 32, 40, 48, 64, 256)
def img(name, n): return '<img src="%s" width="%d" height="%d" alt="">' % (name, n, n)
row = lambda bg, name, sz: '<div style="background:%s;display:flex;gap:24px;align-items:end;padding:20px">%s</div>' % (bg, ''.join(img(name, n) for n in sz))
open(os.path.join(OUT, 'samples.html'), 'w', encoding='utf-8').write(
    '<!DOCTYPE html><html><head><meta charset="utf-8"><title>Quntur logo samples</title></head><body style="margin:0">'
    + row('#F3F3F3', 'quntur.svg', (256, 96, 48, 32, 24, 16)) + row('#202020', 'quntur-dark.svg', (256, 96, 48, 32, 24, 16))
    + row('#F3F3F3', 'quntur-tile.svg', (256, 96, 48, 32, 24, 16)) + row('#202020', 'quntur-tile.svg', (256, 96, 48, 32, 24, 16)) + '</body></html>\n')
print('C=%s K=%s centroid=%s margin=%s base gap=%s tip gap=%s' % (f(C), f(K), f(C + K * DX), f(margin), f(base_gap), f(tip_gap)))

def ico(frames):
    # ICO with PNG frames (Vista and later); 256 is stored as 0.
    head = struct.pack('<HHH', 0, 1, len(frames)); off = 6 + 16 * len(frames); dirs = b''; data = b''
    for n, png in frames:
        dirs += struct.pack('<BBBBHHII', n % 256, n % 256, 0, 0, 1, 32, len(png), off + len(data)); data += png
    return head + dirs + data

if len(sys.argv) > 2 and sys.argv[1] == '--png':
    from PIL import Image
    tmp = tempfile.mkdtemp(prefix='quntur-logo-')
    x, cells = 0, []
    for n in SIZES: cells.append((n, x)); x += n + 8
    page = os.path.join(tmp, 'r.html'); shot = os.path.join(tmp, 'r.png')
    open(page, 'w', encoding='utf-8').write('<!DOCTYPE html><html><body style="margin:0;background:transparent">' + ''.join(
        '<img src="file:///%s" style="position:absolute;left:%dpx;top:0;width:%dpx;height:%dpx">' % (os.path.join(OUT, 'quntur-tile.svg').replace('\\', '/'), x0, n, n) for n, x0 in cells) + '</body></html>')
    subprocess.run([sys.argv[2], '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files', '--force-device-scale-factor=1',
                    '--default-background-color=00000000', '--user-data-dir=' + os.path.join(tmp, 'p'), '--window-size=%d,%d' % (x, 300), '--screenshot=' + shot, 'file:///' + page.replace('\\', '/')], check=True)
    for _ in range(300):  # chrome.exe hands the work to a child process and may return before the file exists
        if os.path.exists(shot) and os.path.getsize(shot) > 0: break
        time.sleep(.1)
    time.sleep(.5); im = Image.open(shot).convert('RGBA'); frames = []
    for n, x0 in cells:
        out = os.path.join(OUT, 'quntur-%d.png' % n); im.crop((x0, 0, x0 + n, n)).save(out, optimize=True)
        frames.append((n, open(out, 'rb').read()))
    open(os.path.join(OUT, 'quntur.ico'), 'wb').write(ico([fr for fr in frames if fr[0] in (16, 20, 24, 32, 40, 48, 64, 256)]))
    print('png + ico written')
