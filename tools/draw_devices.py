#!/usr/bin/env python3
"""Draws the device pictures for Muster's Buttons sheet: Media/Pad*.tga.

Original drawings, no brands or logos. Each picture is 1024x1024; the drawing fills the top part,
which maps to the sheet's 560x330 canvas (texture coordinates 0..1 x 0..330/560). Every button
Muster places on a device has a spot at the same coordinates as in Devices/*.lua.

Needs Playwright with Chromium (the SVG filters need a browser) and Pillow:
    python3 tools/draw_devices.py Media
"""
import sys
from PIL import Image
from playwright.sync_api import sync_playwright

W, H = 560, 560          # SVG space (the sheet uses the top 560x330)
PX = 1024                # texture size

# ---------------------------------------------------------------------------
# Shared definitions: materials, lights, shadows
# ---------------------------------------------------------------------------
DEFS = '''
<defs>
  <filter id="drop" x="-20%" y="-20%" width="140%" height="160%">
    <feGaussianBlur in="SourceAlpha" stdDeviation="7"/>
    <feOffset dy="8" result="b"/>
    <feComponentTransfer><feFuncA type="linear" slope="0.75"/></feComponentTransfer>
    <feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge>
  </filter>
  <filter id="soft" x="-30%" y="-30%" width="160%" height="160%">
    <feGaussianBlur in="SourceAlpha" stdDeviation="2.2"/>
    <feOffset dy="2.5" result="b"/>
    <feComponentTransfer><feFuncA type="linear" slope="0.8"/></feComponentTransfer>
    <feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge>
  </filter>
  <filter id="blur3"><feGaussianBlur stdDeviation="3"/></filter>
  <filter id="blur6"><feGaussianBlur stdDeviation="6"/></filter>
  <filter id="blur12" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="12"/></filter>
  <filter id="grain" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency="1.4" numOctaves="3" seed="7" stitchTiles="stitch"/>
    <feColorMatrix type="saturate" values="0"/>
    <feComponentTransfer>
      <feFuncR type="linear" slope="2" intercept="-0.5"/><feFuncG type="linear" slope="2" intercept="-0.5"/>
      <feFuncB type="linear" slope="2" intercept="-0.5"/><feFuncA type="table" tableValues="0.10 0.10"/>
    </feComponentTransfer>
    <feComposite in2="SourceGraphic" operator="in"/>
  </filter>
  <!-- A recessed hole: dark at the top edge, lit at the bottom edge -->
  <linearGradient id="wellRim" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#000" stop-opacity="0.9"/><stop offset="0.55" stop-color="#000" stop-opacity="0.2"/>
    <stop offset="1" stop-color="#fff" stop-opacity="0.22"/>
  </linearGradient>
  <radialGradient id="wellFill" cx="0.5" cy="0.62" r="0.62">
    <stop offset="0" stop-color="#1d1f24"/><stop offset="1" stop-color="#060708"/>
  </radialGradient>
  <!-- A raised cap: lit at the top -->
  <radialGradient id="capDark" cx="0.42" cy="0.28" r="0.85">
    <stop offset="0" stop-color="#5b5f68"/><stop offset="0.45" stop-color="#2a2c32"/><stop offset="1" stop-color="#101114"/>
  </radialGradient>
  <linearGradient id="capRim" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#fff" stop-opacity="0.45"/><stop offset="0.5" stop-color="#fff" stop-opacity="0.05"/>
    <stop offset="1" stop-color="#000" stop-opacity="0.6"/>
  </linearGradient>
  <radialGradient id="stickTop" cx="0.5" cy="0.62" r="0.6">
    <stop offset="0" stop-color="#3a3d44"/><stop offset="0.75" stop-color="#17181c"/><stop offset="1" stop-color="#0b0c0e"/>
  </radialGradient>
  <linearGradient id="glass" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="#22374d"/><stop offset="0.45" stop-color="#0c1620"/><stop offset="1" stop-color="#040609"/>
  </linearGradient>
  <linearGradient id="reflect" x1="0" y1="0" x2="1" y2="0.6">
    <stop offset="0" stop-color="#fff" stop-opacity="0.16"/><stop offset="0.5" stop-color="#fff" stop-opacity="0.03"/>
    <stop offset="0.51" stop-color="#fff" stop-opacity="0"/>
  </linearGradient>
  <linearGradient id="padSurface" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#16171b"/><stop offset="1" stop-color="#25272d"/>
  </linearGradient>
  <linearGradient id="sheen" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#fff" stop-opacity="0.22"/><stop offset="0.3" stop-color="#fff" stop-opacity="0.04"/>
    <stop offset="0.31" stop-color="#fff" stop-opacity="0"/>
  </linearGradient>
  <linearGradient id="bottomShade" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0.55" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="0.45"/>
  </linearGradient>
  <linearGradient id="rimLight" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#fff" stop-opacity="0.55"/><stop offset="0.25" stop-color="#fff" stop-opacity="0.08"/>
    <stop offset="1" stop-color="#fff" stop-opacity="0"/>
  </linearGradient>
  <pattern id="grille" width="6" height="6" patternUnits="userSpaceOnUse">
    <circle cx="3" cy="3" r="1.25" fill="#050506"/>
  </pattern>
</defs>'''

_uid = [0]
def uid(p):
    _uid[0] += 1
    return f'{p}{_uid[0]}'


def body(path, top, mid, bottom, edge='#6d717a', shadow=True):
    """A moulded plastic shell: shadow, base colour, grain, sheen, rim light, bottom shade."""
    g, c = uid('g'), uid('c')
    s = (f'<linearGradient id="{g}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/>'
         f'<stop offset="0.5" stop-color="{mid}"/><stop offset="1" stop-color="{bottom}"/></linearGradient>'
         f'<clipPath id="{c}"><path d="{path}"/></clipPath>')
    s += f'<path d="{path}" fill="url(#{g})" {"filter=\"url(#drop)\"" if shadow else ""}/>'
    s += f'<g clip-path="url(#{c})">'
    s += f'<rect x="0" y="0" width="{W}" height="{H}" fill="#808080" filter="url(#grain)"/>'
    s += f'<path d="{path}" fill="url(#sheen)"/>'
    s += f'<path d="{path}" fill="url(#bottomShade)"/>'
    s += f'<path d="{path}" fill="none" stroke="url(#rimLight)" stroke-width="5" filter="url(#blur3)"/>'
    s += f'<path d="{path}" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="10" filter="url(#blur6)" transform="translate(0,6)"/>'
    s += '</g>'
    s += f'<path d="{path}" fill="none" stroke="{edge}" stroke-opacity="0.7" stroke-width="1.2"/>'
    return s


def well(x, y, r):
    """A round recess the icon sits in."""
    return (f'<circle cx="{x}" cy="{y}" r="{r+1.5}" fill="url(#wellRim)"/>'
            f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#wellFill)"/>'
            f'<circle cx="{x}" cy="{y}" r="{r-0.5}" fill="none" stroke="#000" stroke-opacity="0.7" stroke-width="2.5" filter="url(#blur3)"/>')


def button(x, y, r=20, tint=None):
    """A round raised button (face buttons): the icon covers its middle, the rim shows."""
    s = well(x, y, r + 3)
    s += f'<g filter="url(#soft)"><circle cx="{x}" cy="{y}" r="{r}" fill="url(#capDark)"/></g>'
    if tint:
        s += f'<circle cx="{x}" cy="{y}" r="{r-0.8}" fill="none" stroke="{tint}" stroke-opacity="0.55" stroke-width="1.6"/>'
    s += f'<circle cx="{x}" cy="{y}" r="{r-0.5}" fill="none" stroke="url(#capRim)" stroke-width="1.4"/>'
    return s


def stick(x, y, r=18):
    s = well(x, y, r + 9)
    s += f'<g filter="url(#soft)"><circle cx="{x}" cy="{y}" r="{r+2}" fill="#15161a"/></g>'
    s += f'<circle cx="{x}" cy="{y}" r="{r+2}" fill="none" stroke="#4a4d55" stroke-width="2.4" stroke-dasharray="1.2 2.2"/>'
    s += f'<circle cx="{x}" cy="{y}" r="{r-2}" fill="url(#stickTop)"/>'
    s += f'<circle cx="{x}" cy="{y}" r="{r-2}" fill="none" stroke="url(#capRim)" stroke-width="1.2"/>'
    s += f'<ellipse cx="{x-5}" cy="{y-8}" rx="7" ry="3" fill="#fff" opacity="0.08"/>'
    return s


def dpad(cx, cy, d=33, w=40):
    """A cross-shaped d-pad whose four arms carry the four icons."""
    a = d + w / 2 + 2
    hw = w / 2
    p = (f'M{cx-hw},{cy-a+6} Q{cx-hw},{cy-a} {cx-hw+6},{cy-a} H{cx+hw-6} Q{cx+hw},{cy-a} {cx+hw},{cy-a+6} '
         f'V{cy-hw} H{cx+a-6} Q{cx+a},{cy-hw} {cx+a},{cy-hw+6} V{cy+hw-6} Q{cx+a},{cy+hw} {cx+a-6},{cy+hw} '
         f'H{cx+hw} V{cy+a-6} Q{cx+hw},{cy+a} {cx+hw-6},{cy+a} H{cx-hw+6} Q{cx-hw},{cy+a} {cx-hw},{cy+a-6} '
         f'V{cy+hw} H{cx-a+6} Q{cx-a},{cy+hw} {cx-a},{cy+hw-6} V{cy-hw+6} Q{cx-a},{cy-hw} {cx-a+6},{cy-hw} H{cx-hw} Z')
    # the recess follows the cross
    s = f'<path d="{p}" fill="url(#wellFill)" stroke="url(#wellRim)" stroke-width="9" stroke-linejoin="round"/>'
    s += f'<path d="{p}" fill="none" stroke="#060708" stroke-width="5" stroke-linejoin="round"/>'
    s += f'<g filter="url(#soft)"><path d="{p}" fill="url(#capDark)"/></g>'
    s += f'<path d="{p}" fill="none" stroke="url(#capRim)" stroke-width="1.4"/>'
    s += f'<circle cx="{cx}" cy="{cy}" r="7" fill="#0d0e10" opacity="0.8"/>'
    return s


def pill(x, y, w, h, top='#5a5e67', bottom='#1d1f23'):
    g = uid('p')
    return (f'<linearGradient id="{g}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/>'
            f'<stop offset="1" stop-color="{bottom}"/></linearGradient>'
            f'<g filter="url(#soft)"><rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" rx="{h/2}" fill="url(#{g})"/></g>'
            f'<rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" rx="{h/2}" fill="none" stroke="url(#capRim)" stroke-width="1.2"/>')


def small(x, y, w=20, h=10):
    return pill(x, y, w, h, '#3c3f46', '#141518')


def glow(x, y, r, colour, opacity=0.6):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{colour}" opacity="{opacity}" filter="url(#blur12)"/>'


def back_panel(x, y, w, h, label, spots, paddle=True, top=False):
    """The strip under a device: its rear buttons, seen from behind."""
    p = f'M{x+18},{y} H{x+w-18} Q{x+w},{y} {x+w},{y+18} V{y+h-18} Q{x+w},{y+h} {x+w-18},{y+h} H{x+18} Q{x},{y+h} {x},{y+h-18} V{y+18} Q{x},{y} {x+18},{y} Z'
    s = body(p, '#26282d', '#1a1b1f', '#101114', '#4b4e56')
    s += (f'<text x="{x+w/2}" y="{(y+12) if top else (y+h/2+3)}" fill="#8b909a" font-family="Segoe UI, DejaVu Sans, sans-serif" '
          f'font-size="8.5" font-weight="600" text-anchor="middle" letter-spacing="1.6">{label}</text>')
    for sx, sy in spots:
        if paddle:
            s += well(sx, sy, 21)
            s += pill(sx, sy, 34, 40, '#4a4d55', '#1b1c20')
        else:
            s += button(sx, sy, 19)
    return s


def svg(inner):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{DEFS}{inner}</svg>'


# ---------------------------------------------------------------------------
# Devices. Coordinates of buttons and labels match Devices/*.lua
# ---------------------------------------------------------------------------
def deck():
    s = ''
    # shoulders and triggers behind the body
    for x, m in ((95, 1), (465, -1)):
        s += pill(x, 30, 120, 34, '#4b4f58', '#202227')
        s += pill(x, 20, 96, 22, '#686c76', '#2a2c31')
    shell = ('M70,40 H490 C536,40 552,66 555,110 L558,190 C560,236 540,252 506,252 '
             'C478,252 462,240 452,226 L108,226 C98,240 82,252 54,252 C20,252 0,236 2,190 L5,110 C8,66 24,40 70,40 Z')
    s += body(shell, '#4a4e57', '#2b2e34', '#16171b')
    # screen
    s += '<rect x="157" y="47" width="246" height="166" rx="12" fill="#050506"/>'
    s += '<rect x="157" y="47" width="246" height="166" rx="12" fill="none" stroke="#3d4047" stroke-width="1.2"/>'
    s += '<rect x="167" y="55" width="226" height="146" rx="5" fill="url(#glass)"/>'
    s += '<rect x="167" y="55" width="226" height="146" rx="5" fill="url(#reflect)"/>'
    s += glow(280, 128, 60, '#3a6ea8', 0.08)
    # speaker grilles
    s += '<rect x="22" y="56" width="16" height="26" rx="4" fill="url(#grille)" opacity="0.8"/>'
    s += '<rect x="522" y="56" width="16" height="26" rx="4" fill="url(#grille)" opacity="0.8"/>'
    # trackpads
    for x in (60, 452):
        s += f'<rect x="{x-2}" y="190" width="54" height="50" rx="9" fill="url(#wellRim)"/>'
        s += f'<rect x="{x}" y="192" width="50" height="46" rx="8" fill="url(#padSurface)"/>'
    s += stick(150, 176, 17) + stick(410, 176, 17)
    s += dpad(95, 105)
    s += button(430, 105) + button(465, 72) + button(500, 105) + button(465, 138, 18)
    s += small(230, 226) + small(330, 226)
    s += small(132, 62, 14, 14) + small(428, 62, 14, 14)
    s += back_panel(30, 256, 500, 58, 'BOTONES TRASEROS · BACK BUTTONS', ((70, 283), (125, 283), (435, 283), (490, 283)))
    return s


def steam_controller():
    s = ''
    for x in (95, 465):
        s += pill(x, 30, 120, 34, '#4b4f58', '#202227')
        s += pill(x, 20, 96, 22, '#686c76', '#2a2c31')
    shell = ('M96,40 H464 C520,40 544,76 550,126 L556,196 C560,238 540,254 510,254 C484,254 466,240 452,222 '
             'L108,222 C94,240 76,254 50,254 C20,254 0,238 4,196 L10,126 C16,76 40,40 96,40 Z')
    s += body(shell, '#3f434b', '#25272c', '#141518')
    # square trackpads
    for x in (176, 300):
        s += f'<rect x="{x-3}" y="115" width="90" height="90" rx="14" fill="url(#wellRim)"/>'
        s += f'<rect x="{x}" y="118" width="84" height="84" rx="12" fill="url(#padSurface)"/>'
        s += f'<rect x="{x}" y="118" width="84" height="84" rx="12" fill="url(#reflect)" opacity="0.5"/>'
    s += stick(95, 182, 17) + stick(465, 182, 17)
    s += dpad(95, 105)
    s += button(430, 105) + button(465, 72) + button(500, 105) + button(465, 138, 18)
    s += small(230, 72) + small(330, 72)
    s += back_panel(30, 256, 500, 58, 'BOTONES TRASEROS · GRIP BUTTONS', ((70, 283), (125, 283), (435, 283), (490, 283)))
    return s


def gamepad(playstation):
    s = ''
    if playstation:
        dX, dY, sX, sY = 95, 120, 195, 190
    else:
        dX, dY, sX, sY = 195, 190, 95, 120
    for x in (95, 465):
        s += pill(x, 28, 124, 34, '#4b4f58', '#202227')
        s += pill(x, 18, 100, 22, '#696d77', '#2a2c31')
    shell = ('M118,38 H442 C498,38 528,62 544,112 L560,184 C568,232 552,262 518,264 C492,266 474,248 456,222 '
             'L430,190 C422,182 412,178 398,178 L162,178 C148,178 138,182 130,190 L104,222 C86,248 68,266 42,264 '
             'C8,262 -8,232 0,184 L16,112 C32,62 62,38 118,38 Z')
    if playstation:
        s += body(shell, '#f2f3f5', '#d3d5da', '#9b9ea6', '#a9acb3')
        # dark centre panel and touch pad
        s += '<path d="M176,60 H384 C394,60 400,66 400,76 V156 C400,170 392,176 380,176 H180 C168,176 160,170 160,156 V76 C160,66 166,60 176,60 Z" fill="#1c1d21"/>'
        s += '<rect x="208" y="44" width="144" height="66" rx="9" fill="url(#wellRim)"/>'
        s += '<rect x="210" y="46" width="140" height="62" rx="8" fill="url(#padSurface)"/>'
        s += '<rect x="210" y="46" width="140" height="62" rx="8" fill="url(#reflect)"/>'
        s += glow(280, 112, 30, '#4b8bff', 0.35)
        s += small(190, 52, 10, 18) + small(370, 52, 10, 18)
        s += '<circle cx="280" cy="163" r="8" fill="#0c0d0f" stroke="#55585f" stroke-width="1"/>'
    else:
        s += body(shell, '#4a4e57', '#2b2e34', '#16171b')
        s += '<circle cx="280" cy="70" r="13" fill="url(#wellRim)"/>'
        s += '<circle cx="280" cy="70" r="11" fill="url(#capDark)"/>'
        s += glow(280, 70, 9, '#e8eef8', 0.35)
        s += small(230, 102, 14, 14) + small(330, 102, 14, 14)
    s += stick(sX, sY, 18) + stick(365, 190, 18)
    s += dpad(dX, dY)
    s += button(430, 120) + button(465, 87) + button(500, 120) + button(465, 153, 18)
    s += back_panel(60, 264, 440, 64, 'MANTÉN LB / L1 · HOLD', ((130, 302), (230, 302), (330, 302), (430, 302)), paddle=False, top=True)
    return s


def naga():
    s = ''
    shell = ('M280,6 C350,6 376,40 382,96 C386,130 384,160 390,196 C398,250 380,322 290,326 '
             'C196,330 168,270 170,214 C172,170 178,130 178,96 C182,40 210,6 280,6 Z')
    s += body(shell, '#4a4e57', '#2a2d33', '#141518')
    # main buttons seam and wheel
    s += '<path d="M214,40 C240,34 320,34 346,40" fill="none" stroke="#08090a" stroke-width="2"/>'
    s += '<rect x="272" y="10" width="16" height="30" rx="7" fill="url(#wellFill)"/>'
    s += '<rect x="274" y="12" width="12" height="26" rx="6" fill="#2c2e33" stroke="#4c4f56" stroke-width="0.8"/>'
    # thumb panel with backlight
    s += '<rect x="200" y="56" width="160" height="208" rx="20" fill="url(#wellRim)"/>'
    s += '<rect x="203" y="59" width="154" height="202" rx="18" fill="#08090a"/>'
    s += glow(280, 155, 70, '#36d16b', 0.16)
    for r in range(4):
        for c in range(3):
            x, y = 235 + c * 45, 88 + r * 45
            s += f'<rect x="{x-20}" y="{y-20}" width="40" height="40" rx="9" fill="#36d16b" opacity="0.18" filter="url(#blur3)"/>'
            s += f'<g filter="url(#soft)"><rect x="{x-19}" y="{y-19}" width="38" height="38" rx="8" fill="url(#capDark)"/></g>'
            s += f'<rect x="{x-19}" y="{y-19}" width="38" height="38" rx="8" fill="none" stroke="url(#capRim)" stroke-width="1.2"/>'
    s += '<path d="M226,292 Q280,310 334,292" fill="none" stroke="#36d16b" stroke-opacity="0.6" stroke-width="2.5" stroke-linecap="round" filter="url(#blur3)"/>'
    return s


ART = {'Deck': deck, 'SteamController': steam_controller,
       'Xbox': lambda: gamepad(False), 'PlayStation': lambda: gamepad(True), 'Naga': naga}


def main(out):
    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport={'width': W, 'height': H}, device_scale_factor=PX / W)
        for name, fn in ART.items():
            page.set_content(f'<html><body style="margin:0;background:transparent">{svg(fn())}</body></html>')
            png = f'/tmp/pad_{name}.png'
            page.screenshot(path=png, omit_background=True, clip={'x': 0, 'y': 0, 'width': W, 'height': H})
            im = Image.open(png).convert('RGBA').resize((PX, PX), Image.LANCZOS)
            im.save(f'{out}/Pad{name}.tga', compression='tga_rle')
            im.crop((0, 0, PX, int(PX * 330 / 560))).save(f'/tmp/prev_{name}.png')
            print(name)
        browser.close()


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'Media')
