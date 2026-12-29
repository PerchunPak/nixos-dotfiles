import colorsys
import re
import sys
import xml.etree.ElementTree as ET

source, out, name = sys.argv[1:4]
ACCENT = "#cba6f7"
SELECTION = "#885cc4"
NS = "http://www.w3.org/2000/svg"
for prefix, uri in {
    "": NS,
    "xlink": "http://www.w3.org/1999/xlink",
    "inkscape": "http://www.inkscape.org/namespaces/inkscape",
    "sodipodi": "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd",
}.items():
    ET.register_namespace(prefix, uri)

SIDES = ["", "-top", "-bottom", "-left", "-right", "-topleft", "-topright", "-bottomleft", "-bottomright"]
text = open(f"{source}.svg").read()
for old in ("#315bef", "#5294e2", "#144fb8", "#a0b4f8"):
    text = re.sub(old, ACCENT, text, flags=re.I)


def purple(match):
    r, g, b = (int(match[0][i : i + 2], 16) / 255 for i in (1, 3, 5))
    h, sat, v = colorsys.rgb_to_hsv(r, g, b)
    if not (200 <= h * 360 <= 285 and sat > 0.36 and v > 0.3):
        return match[0]
    return "#%02x%02x%02x" % tuple(round(255 * c) for c in colorsys.hsv_to_rgb(264 / 360, 0.52, max(v, 0.86)))


text = re.sub(r"#[0-9a-fA-F]{6}\b", purple, text)
root = ET.fromstring(text)
parents = {c: p for p in root.iter() for c in p}
ids = {}
for e in root.iter():
    ids.setdefault(e.get("id"), []).append(e)
offset = [4000.0]


def drop(name):
    for e in ids.pop(name, []):
        if e in parents and e in list(parents[e]):
            parents[e].remove(e)


def add(name, x, y, w, h, body):
    g = ET.SubElement(root, f"{{{NS}}}g", {"id": name})
    ET.SubElement(g, f"{{{NS}}}rect", {"x": f"{x}", "y": f"{y}", "width": f"{w}", "height": f"{h}", "fill": "#000", "fill-opacity": "0"})
    for tag, attrs in body:
        ET.SubElement(g, f"{{{NS}}}{tag}", {k: str(v) for k, v in attrs.items()})


def panel(element, state, radius, fill, alpha, rim=0.0, rim_color="#ffffff", size=None, line=1.0):
    f = size or radius
    m = 24
    X, Y = 100.0, offset[0]
    offset[0] += 2 * f + m + 40
    base = f"{element}-{state}"
    for s in SIDES:
        drop(base + s)
    F = {"fill": fill, "fill-opacity": alpha}
    S = {"fill": rim_color, "fill-opacity": rim}
    r, l = radius, line

    def corner(cx, cy, sx, sy):
        def p(a, b):
            return f"{cx + sx * a} {cy + sy * b}"

        sweep = 1 if sx * sy > 0 else 0
        d = f"M {p(0, f)} L {p(0, r)} A {r} {r} 0 0 {sweep} {p(r, 0)} L {p(f, 0)} L {p(f, f)} Z"
        q = r - l
        ring = f"M {p(0, f)} L {p(0, r)} A {r} {r} 0 0 {sweep} {p(r, 0)} L {p(f, 0)} L {p(f, l)} L {p(r, l)} A {q} {q} 0 0 {1 - sweep} {p(l, r)} L {p(l, f)} Z"
        return [("path", {"d": d, **F})] + ([("path", {"d": ring, **S})] if rim else [])

    far = f + m
    add(base + "-topleft", X, Y, f, f, corner(X, Y, 1, 1))
    add(base + "-topright", X + far, Y, f, f, corner(X + far + f, Y, -1, 1))
    add(base + "-bottomleft", X, Y + far, f, f, corner(X, Y + far + f, 1, -1))
    add(base + "-bottomright", X + far, Y + far, f, f, corner(X + far + f, Y + far + f, -1, -1))

    def box(x, y, w, h, rx, ry, rw, rh):
        return [("rect", {"x": x, "y": y, "width": w, "height": h, **F})] + ([("rect", {"x": rx, "y": ry, "width": rw, "height": rh, **S})] if rim else [])

    add(base + "-top", X + f, Y, m, f, box(X + f, Y, m, f, X + f, Y, m, l))
    add(base + "-bottom", X + f, Y + far, m, f, box(X + f, Y + far, m, f, X + f, Y + far + f - l, m, l))
    add(base + "-left", X, Y + f, f, m, box(X, Y + f, f, m, X, Y + f, l, m))
    add(base + "-right", X + far, Y + f, f, m, box(X + far, Y + f, f, m, X + far + f - l, Y + f, l, m))
    add(base, X + f, Y + f, m, m, [("rect", {"x": X + f, "y": Y + f, "width": m, "height": m, **F})])


def clear(element, states):
    for st in states:
        for s in SIDES:
            drop(f"{element}-{st}{s}")


def flat(name, color, alpha):
    X, Y = 100.0, offset[0]
    offset[0] += 60
    drop(name)
    add(name, X, Y, 30, 30, [("rect", {"x": X, "y": Y, "width": 30, "height": 30, "fill": color, "fill-opacity": alpha})])


W = "#ffffff"
CHEVRONS = {"up": "M 3 10.5 L 8 5.5 L 13 10.5", "down": "M 3 5.5 L 8 10.5 L 13 5.5", "left": "M 10.5 3 L 5.5 8 L 10.5 13", "right": "M 5.5 3 L 10.5 8 L 5.5 13"}
STATES = {"normal": 0.75, "focused": 1, "pressed": 1, "toggled": 1, "disabled": 0.3}


def chevron(name, direction, alpha):
    X, Y = 100.0, offset[0]
    offset[0] += 40
    drop(name)
    line = {"fill": "none", "stroke": W, "stroke-opacity": alpha, "stroke-width": 1.8, "stroke-linecap": "round", "stroke-linejoin": "round"}
    add(name, X, Y, 16, 16, [("path", {"d": CHEVRONS[direction], "transform": f"translate({X} {Y})", **line})])


for state, alpha in STATES.items():
    for direction in CHEVRONS:
        for element in ("arrow", "tarrow", "flat-arrow"):
            chevron(f"{element}-{direction}-{state}", direction, alpha)
    for element in ("tree", "arrow"):
        chevron(f"{element}-plus-{state}", "right", alpha)
        chevron(f"{element}-minus-{state}", "down", alpha)

flat("window-normal", "#1b1b1f", 1)
flat("window-normal-inactive", "#1b1b1f", 1)
flat("dialog-normal", "#1b1b1f", 1)
flat("dialog-normal-inactive", "#1b1b1f", 1)
for state in ("normal", "normal-inactive"):
    panel("toolbar", state, 6, W, 0)
flat("header-separator", W, 0)
clear("menubar", ["normal"])
clear("dock", ["normal", "focused"])

for state, a, rim in (
    ("normal", 0.10, 0.12),
    ("normal-inactive", 0.07, 0.08),
    ("focused", 0.18, 0.16),
    ("pressed", 0.28, 0.2),
    ("toggled", 0.28, 0.2),
    ("toggled-inactive", 0.2, 0.12),
):
    panel("tbutton", state, 15, W, a, rim)
for state, a, rim in (("normal", 0.12, 0.1), ("focused", 0.2, 0.14), ("pressed", 0.3, 0.16)):
    panel("button", state, 14, W, a, rim)
    panel("combo", state, 14, W, a, rim)
panel("button", "default", 14, ACCENT, 0.5, 0.2)
panel("button", "default-inactive", 14, ACCENT, 0.3, 0.12)
panel("button", "toggled", 14, ACCENT, 0.5, 0.2)
panel("button", "toggled-inactive", 14, ACCENT, 0.3, 0.12)
panel("combo", "toggled", 14, W, 0.3, 0.16)

panel("lineedit", "normal", 9, W, 0.07, 0.1)
panel("lineedit", "focused", 9, W, 0.09, 0.8, ACCENT)
panel("tlineedit", "normal", 15, W, 0.08, 0.1)
panel("tlineedit", "focused", 15, W, 0.1, 0.8, ACCENT)

panel("menu", "normal", 14, W, 0.05, 0.16)
panel("tooltip", "normal", 10, "#26262c", 1, 0.16)
panel("menuitem", "normal", 8, W, 0.16)
panel("menuitem", "focused", 8, W, 0.16)
panel("menuitem", "pressed", 8, W, 0.22)
panel("menuitem", "toggled", 8, W, 0.16)
for state in ("pressed", "toggled"):
    panel("menubaritem", state, 7, W, 0.16)

panel("itemview", "focused", 9, W, 0.07)
panel("itemview", "toggled", 9, W, 0.15)
panel("itemview", "pressed", 9, W, 0.2)

panel("common", "normal", 8, W, 0, 0.09)
panel("tframe", "normal", 10, W, 0.03, 0.09)
panel("tab", "normal", 12, W, 0)
panel("tab", "focused", 12, W, 0.1)
panel("tab", "toggled", 12, W, 0.18, 0.12)
panel("tab", "toggled-inactive", 12, W, 0.12, 0.08)
for state, a in (("normal", 0), ("focused", 0.06), ("pressed", 0.12), ("toggled", 0.1)):
    panel("header", state, 4, W, a)


def frame(n):
    return {f"frame.{s}": n for s in ("top", "bottom", "left", "right")}


CONF = {
    "%General": {
        "author": "salko-ua, based on WhiteSur by vinceliuice",
        "comment": "Dark glass with a purple accent",
        "shadowless_popup": "true",
        "blurring": "false",
        "popup_blurring": "false",
        "group_toolbar_buttons": "true",
        "reduce_window_opacity": 28,
        "reduce_menu_opacity": 0,
        "menu_blur_radius": 0,
        "tooltip_blur_radius": 0,
        "toolbar_icon_size": 22,
        "tree_branch_line": "false",
        "joined_inactive_tabs": "false",
        "toolbar_interior_spacing": 4,
        "layout_spacing": 6,
        "layout_margin": 8,
        "alt_mnemonic": "true",
    },
    "GeneralColors": {
        "window.color": "#1b1b1fCC",
        "inactive.window.color": "#1b1b1fCC",
        "base.color": "#222227B0",
        "inactive.base.color": "#222227B0",
        "alt.base.color": "#ffffff00",
        "inactive.alt.base.color": "#ffffff00",
        "button.color": "#4a4a52",
        "highlight.color": SELECTION,
        "inactive.highlight.color": SELECTION,
        "highlight.text.color": "#ffffff",
        "inactive.highlight.text.color": "#ffffff",
        "text.color": "#f2f2f5",
        "window.text.color": "#f2f2f5",
        "button.text.color": "#f2f2f5",
        "inactive.text.color": "#d8d8de",
        "inactive.window.text.color": "#d8d8de",
        "disabled.text.color": "#a2a2ac",
        "tooltip.base.color": "#26262c",
        "tooltip.text.color": "#f2f2f5",
        "link.color": ACCENT,
        "link.visited.color": "#b4befe",
    },
    "Toolbar": {"frame": "true", "interior": "false", **frame(6)},
    "MenuBar": {"frame": "false", "interior": "false"},
    "Dock": {"frame": "false", "interior": "false"},
    "Menu": {**frame(14), "frame.element": "menu"},
    "MenuItem": {**frame(4), "text.margin.left": 6, "text.margin.right": 6, "text.margin.top": 2, "text.margin.bottom": 2, "text.normal.color": "#f2f2f5", "min_height": 28},
    "ItemView": {**frame(6), "frame.expansion": 0, "min_height": 28},
    "LineEdit": {**frame(4), "min_height": 30},
    "PanelButtonCommand": {"frame.expansion": 60, "min_height": 30, "text.margin.left": 8, "text.margin.right": 8},
    "PanelButtonTool": {"min_height": 32, "min_width": 38},
    "MenuBarItem": {"min_height": 24},
    "CheckBox": {"min_height": 22},
    "RadioButton": {"min_height": 22},
    "Tab": {**frame(4), "frame.expansion": 60, **{f"frame.expanded.{s}": 12 for s in ("top", "bottom", "left", "right")}, "text.margin.left": 8, "text.margin.right": 8, "min_height": 28},
    "ToolbarButton": {"frame.expansion": 60},
    "ToolbarLineEdit": {"frame.expansion": 60},
    "ToolTip": {**frame(6), "text.margin.top": 4, "text.margin.bottom": 4, "text.margin.left": 6, "text.margin.right": 6},
}

ET.ElementTree(root).write(f"{out}/{name}.svg", encoding="utf-8", xml_declaration=True)

conf = open(f"{source}.kvconfig").read()
for section, values in CONF.items():
    head = f"[{section}]"
    i = conf.index(head)
    j = conf.find("\n[", i)
    j = len(conf) if j < 0 else j + 1
    block = conf[i:j]
    for k, v in values.items():
        line = f"{k}={v}"
        block, n = re.subn(rf"(?m)^{re.escape(k)}=.*$", line, block)
        if not n:
            block = block.replace(head, f"{head}\n{line}", 1)
    conf = conf[:i] + block + conf[j:]
open(f"{out}/{name}.kvconfig", "w").write(conf)
