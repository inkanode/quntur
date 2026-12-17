# Quntur: condor-shield. Generates the SVGs (color, mono, reverse) and the construction sheet, and checks the tangencies.
import math, sys, os
OUT = os.path.dirname(os.path.abspath(__file__))
# Parameters (viewBox 64, unit x = 1)
CX = 32
TOP_OUT, TOP_IN = 13, 20          # top edge of the wing: outer tip and center (soft V)
TIP_X = 62                        # wingspan: 2..62
STEPS = [(62, 21), (57, 21), (57, 25), (51, 25), (51, 29), (42, 29)]   # stepped primary feathers (right side)
ARC_START = (42, 33)              # start of the shield arc, vertical tangent
APEX = (32, 57)                   # shield point (tail)
HEAD_C, HEAD_R = (32, 11), 4.5  # head = InkaNode node
BEAK_A, BEAK_B = -42, 32         # angles (degrees) where the beak leaves the head circle
BEAK_RIDGE, BEAK_TIP, BEAK_NOTCH = (38.8, 10), (40.2, 14.6), (37.9, 13.2)   # ridge, downward tip and notch of the hook
GOLD, GOLD_DIM, TEAL = '#E0A94A', '#B9822C', '#2FBFCC'

# Arc with a vertical tangent at ARC_START that passes through APEX: center (ARC_START.x - R, ARC_START.y)
dx, dy = ARC_START[0] - APEX[0], APEX[1] - ARC_START[1]
R = (dx * dx + dy * dy) / (2 * dx)
C = (ARC_START[0] - R, ARC_START[1])

def mirror(p): return (2 * CX - p[0], p[1])
def f(v): return ('%.3f' % v).rstrip('0').rstrip('.')
def body_path():
    right = [(TIP_X, TOP_OUT)] + STEPS + [ARC_START]
    d = 'M%s %s L%s %s ' % (f(CX), f(TOP_IN), f(TIP_X), f(TOP_OUT))
    d += ' '.join('L%s %s' % (f(x), f(y)) for x, y in right[1:])
    d += ' A%s %s 0 0 1 %s %s' % (f(R), f(R), f(APEX[0]), f(APEX[1]))
    l = mirror(ARC_START)
    d += ' A%s %s 0 0 1 %s %s' % (f(R), f(R), f(l[0]), f(l[1]))
    d += ' ' + ' '.join('L%s %s' % (f(x), f(y)) for x, y in map(mirror, reversed([(TIP_X, TOP_OUT)] + STEPS)))
    return d + ' Z'

# Geometry checks
def dist(a, b): return math.hypot(a[0] - b[0], a[1] - b[1])
assert abs(dist(C, ARC_START) - R) < 1e-9 and abs(dist(C, APEX) - R) < 1e-9, 'the arc does not pass through its end points'
rv = (ARC_START[0] - C[0], ARC_START[1] - C[1]); seg = (0, ARC_START[1] - STEPS[-1][1])
assert abs(rv[0] * seg[0] + rv[1] * seg[1]) < 1e-9, 'the vertical run is not tangent to the arc'
ra = (APEX[0] - C[0], APEX[1] - C[1]); tip_angle = 2 * math.degrees(math.atan2(abs(ra[0]), abs(ra[1])))
gap = (TOP_IN - (HEAD_C[1] + HEAD_R))
assert gap >= 4, 'the head touches the wing at 16 px'
for (x1, y1), (x2, y2) in zip([(TIP_X, TOP_OUT)] + STEPS, STEPS + [ARC_START]):
    assert x1 == x2 or y1 == y2, 'step is not orthogonal'
    assert abs(x1 - x2) + abs(y1 - y2) >= 4, 'step smaller than 1 px at 16 px'

def on_circle(a): return (HEAD_C[0] + HEAD_R * math.cos(math.radians(a)), HEAD_C[1] + HEAD_R * math.sin(math.radians(a)))
BA, BB = on_circle(BEAK_A), on_circle(BEAK_B)
for q in (BA, BB): assert abs(dist(q, HEAD_C) - HEAD_R) < 1e-9, 'the beak does not start on the circle'
HEAD = 'M%s %s Q%s %s %s %s L%s %s L%s %s A%s %s 0 1 1 %s %s Z' % (f(BA[0]), f(BA[1]), f(BEAK_RIDGE[0]), f(BEAK_RIDGE[1]), f(BEAK_TIP[0]), f(BEAK_TIP[1]), f(BEAK_NOTCH[0]), f(BEAK_NOTCH[1]), f(BB[0]), f(BB[1]), f(HEAD_R), f(HEAD_R), f(BA[0]), f(BA[1]))
wing_y = TOP_IN - (BEAK_TIP[0] - CX) * (TOP_IN - TOP_OUT) / (TIP_X - CX)
assert wing_y - BEAK_TIP[1] >= 3, 'the beak touches the wing (%.2f)' % (wing_y - BEAK_TIP[1])
assert BEAK_TIP[1] > BEAK_NOTCH[1] > BB[1] - 1, 'the hook does not point down'
D = body_path()
def svg(body_fill, head_fill, defs=''):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">%s<path d="%s" fill="%s"/>'
            '<path d="%s" fill="%s"/></svg>\n') % (defs, D, body_fill, HEAD, head_fill)
grad = ('<defs><linearGradient id="k" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F0C46A"/>'
        '<stop offset=".55" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs>') % (GOLD, GOLD_DIM)
files = {
    'quntur.svg': svg('url(#k)', TEAL, grad),
    'quntur-mono.svg': svg('#000', '#000'),
    'quntur-reverse.svg': svg('#fff', '#fff'),
}
for n, s in files.items(): open(os.path.join(OUT, n), 'w', encoding='utf-8').write(s)

# Sheet B: grid, axes, arc circle, head circle, dimensions
g = []
for i in range(0, 65, 4): g.append('<path d="M%d 0V64M0 %dH64" stroke="#2FBFCC" stroke-opacity=".18" stroke-width=".12"/>' % (i, i))
g.append('<path d="M32 0V64" stroke="#2FBFCC" stroke-width=".2" stroke-dasharray="1 1"/>')
for y in (TOP_OUT, TOP_IN, 21, 25, 29, ARC_START[1], APEX[1]): g.append('<path d="M0 %s H64" stroke="#E0685A" stroke-opacity=".5" stroke-width=".12"/>' % f(y))
g.append('<circle cx="%s" cy="%s" r="%s" fill="none" stroke="#E0685A" stroke-width=".18" stroke-dasharray=".8 .6"/>' % (f(C[0]), f(C[1]), f(R)))
g.append('<circle cx="%s" cy="%s" r=".5" fill="#E0685A"/>' % (f(C[0]), f(C[1])))
g.append('<path d="M%s %s L%s %s" stroke="#E0685A" stroke-width=".15"/>' % (f(C[0]), f(C[1]), f(ARC_START[0]), f(ARC_START[1])))
lab = lambda x, y, t: '<text x="%s" y="%s" font-size="1.6" font-family="Segoe UI" fill="#F2F4F7">%s</text>' % (f(x), f(y), t)
g += [lab(C[0] + 1, C[1] - 1, 'R %s' % f(round(R, 2))), lab(43, 32, 'tangent'), lab(HEAD_C[0] + 6, HEAD_C[1], 'r %s (node)' % f(HEAD_R)),
      lab(40, TOP_IN - 1, 'V 13/20'), lab(58, 23.5, '5 x 4'), lab(APEX[0] + 1.5, APEX[1] + 2, '%s deg' % f(round(tip_angle, 1))), lab(1, 63, 'unit 1 = 1/64; steps 5/6/9 x 4')]
sheet = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="-2 -2 68 68" width="680" height="680"><rect x="-2" y="-2" width="68" height="68" fill="#0F1319"/>'
         '<path d="%s" fill="#E0A94A" fill-opacity=".9"/><path d="%s" fill="#2FBFCC"/><circle cx="%s" cy="%s" r="%s" fill="none" stroke="#E0685A" stroke-width=".15" stroke-dasharray=".6 .5"/>%s</svg>\n') % (D, HEAD, f(HEAD_C[0]), f(HEAD_C[1]), f(HEAD_R), ''.join(g))
open(os.path.join(OUT, 'quntur-construction.svg'), 'w', encoding='utf-8').write(sheet)
print('R=%.3f center=(%.2f,%.2f) tip=%.1f deg head gap=%s' % (R, C[0], C[1], tip_angle, gap))
