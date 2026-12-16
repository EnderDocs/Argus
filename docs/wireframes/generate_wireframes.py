#!/usr/bin/env python3
"""Gerador dos wireframes do Argus (SVG 1440x900, tema escuro azul/laranja).

Uso:
    python3 generate_wireframes.py            # escreve apenas os .svg
    python3 generate_wireframes.py --png      # escreve .svg + .png (requer cairosvg)

Os ficheiros 01, 02 e 05 (catalogo, ficha de dataset, perfil) foram produzidos
antes deste script e nao sao regenerados aqui. O 03 (entrar / criar conta,
pagina unica) e os 06-21 sao gerados por este ficheiro.

Convencao de nomes: NN_<role>_<pagina>.svg/.png, com <role> em
{admin, contribuidor, investigador, moderador, visitante, generico}.

Convencao de preco: datasets gratuitos nao mostram a etiqueta "Gratis" — apenas
o botao/icone de download. O preco so aparece quando price > 0.
"""

import html
import math
import os
import sys

OUT_DIR = os.path.dirname(os.path.abspath(__file__))

# --------------------------------------------------------------------------
# Paleta e tipografia
# --------------------------------------------------------------------------
BG = "#0a0f1d"
PANEL = "#0f172a"
BORDER = "#1e293b"
TEXT = "#e2e8f0"
MUTED = "#94a3b8"
DIM = "#64748b"
BLUE = "#2563eb"
BLUE2 = "#3b82f6"
ORANGE = "#f97316"
ORANGE2 = "#fb923c"
GREEN = "#10b981"
RED = "#f87171"
INPUT_BG = "#0b1220"
INPUT_BORDER = "#334155"
FONT = "Inter, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif"
MONO = "'JetBrains Mono', 'SF Mono', Consolas, monospace"

NAV = ["Datasets", "Rankings", "Sobre"]


def esc(s):
    return html.escape(str(s), quote=True)


class S:
    """Acumulador de primitivas SVG."""

    def __init__(self, title):
        self.title = title
        self.p = []

    def add(self, x):
        self.p.append(x)

    def rect(self, x, y, w, h, fill="none", stroke="none", rx=0, sw=1, op=1, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ''
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
                 f'stroke="{stroke}" stroke-width="{sw}" opacity="{op}"{d}/>')

    def line(self, x1, y1, x2, y2, stroke=BORDER, sw=1, op=1, dash=None, cap=None):
        d = f' stroke-dasharray="{dash}"' if dash else ''
        c = f' stroke-linecap="{cap}"' if cap else ''
        self.add(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{stroke}" '
                 f'stroke-width="{sw}" opacity="{op}"{d}{c}/>')

    def circle(self, cx, cy, r, fill="none", stroke="none", sw=1, op=1):
        self.add(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{stroke}" '
                 f'stroke-width="{sw}" opacity="{op}"/>')

    def path(self, d, fill="none", stroke="none", sw=1, op=1, cap="round", join="round"):
        self.add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" '
                 f'opacity="{op}" stroke-linecap="{cap}" stroke-linejoin="{join}"/>')

    def text(self, x, y, s, size=12, fill=TEXT, weight=400, anchor="start",
             family=FONT, op=1, ls=None):
        l = f' letter-spacing="{ls}"' if ls else ''
        self.add(f'<text x="{x}" y="{y}" font-family="{family}" font-size="{size}" fill="{fill}" '
                 f'font-weight="{weight}" text-anchor="{anchor}" opacity="{op}"{l}>{esc(s)}</text>')

    def render(self):
        head = ('<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="900" '
                'viewBox="0 0 1440 900">\n')
        return head + f'<title>{esc(self.title)}</title>\n' + "\n".join(self.p) + "\n</svg>\n"


# --------------------------------------------------------------------------
# Helpers de layout
# --------------------------------------------------------------------------
def tw(s, size, weight=400):
    """Largura aproximada de texto (para dimensionar pills/botoes)."""
    f = 0.60 if weight >= 600 else 0.555
    return len(str(s)) * size * f


def clip(txt, maxw, size, weight=400):
    if tw(txt, size, weight) <= maxw:
        return txt
    out = txt
    while out and tw(out + "…", size, weight) > maxw:
        out = out[:-1]
    return out + "…"


def pill(s, x, y, label, color, h=22, size=10, weight=600):
    w = tw(label, size, weight) + 16
    s.rect(x, y, w, h, fill=color, stroke=color, rx=h / 2, op=0.14)
    s.rect(x, y, w, h, fill="none", stroke=color, rx=h / 2, op=0.45)
    s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill=color,
           weight=weight, anchor="middle")
    return w


def btn(s, x, y, w, h, label, kind="primary", size=11):
    if kind == "primary":
        s.rect(x, y, w, h, fill=ORANGE, rx=8)
        s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill="#ffffff",
               weight=600, anchor="middle")
    elif kind == "blue":
        s.rect(x, y, w, h, fill=BLUE, rx=8)
        s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill="#ffffff",
               weight=600, anchor="middle")
    elif kind == "ghost":
        s.rect(x, y, w, h, fill="none", stroke=INPUT_BORDER, rx=8)
        s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill=MUTED,
               weight=500, anchor="middle")
    elif kind == "danger":
        s.rect(x, y, w, h, fill=RED, stroke=RED, rx=8, op=0.14)
        s.rect(x, y, w, h, fill="none", stroke=RED, rx=8, op=0.45)
        s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill=RED,
               weight=600, anchor="middle")
    elif kind == "success":
        s.rect(x, y, w, h, fill=GREEN, stroke=GREEN, rx=8, op=0.14)
        s.rect(x, y, w, h, fill="none", stroke=GREEN, rx=8, op=0.45)
        s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill=GREEN,
               weight=600, anchor="middle")
    elif kind == "subtle":
        s.rect(x, y, w, h, fill=BORDER, rx=8)
        s.text(x + w / 2, y + h / 2 + size * 0.36, label, size=size, fill=MUTED,
               weight=500, anchor="middle")


def inputbox(s, x, y, w, h=40, placeholder="", label=None, value=None, mono=False, size=12):
    if label:
        s.text(x, y - 8, label, size=10.5, fill=DIM, weight=600, ls=0.4)
    s.rect(x, y, w, h, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    if value is not None:
        s.text(x + 12, y + h / 2 + size * 0.36, value, size=size, fill=TEXT,
               family=MONO if mono else FONT)
    elif placeholder:
        s.text(x + 12, y + h / 2 + size * 0.36, placeholder, size=size, fill=DIM)


def card(s, x, y, w, h, title=None, sub=None, pad=20):
    s.rect(x, y, w, h, fill=PANEL, stroke=BORDER, rx=12)
    if title:
        s.text(x + pad, y + 30, title, size=13.5, fill=TEXT, weight=600)
    if sub:
        s.text(x + pad, y + 48, sub, size=11, fill=DIM)


def statcard(s, x, y, w, h, label, value, delta=None, color=TEXT, dcolor=GREEN):
    s.rect(x, y, w, h, fill=PANEL, stroke=BORDER, rx=10)
    s.text(x + 16, y + 26, label, size=10.5, fill=DIM, weight=600, ls=0.4)
    s.text(x + 16, y + 58, value, size=22, fill=color, weight=700)
    if delta:
        s.text(x + w - 16, y + 58, delta, size=10, fill=dcolor, weight=600, anchor="end")


def avatar(s, cx, cy, r, initials, color=BLUE):
    s.circle(cx, cy, r, fill=color, op=0.9)
    s.circle(cx, cy, r, fill="none", stroke="#ffffff", op=0.25)
    s.text(cx, cy + r * 0.36, initials, size=r * 0.85, fill="#ffffff", weight=700,
           anchor="middle")


def icon(s, name, x, y, color=MUTED, sz=16):
    c = color
    if name == "grid":
        for dx in (0, 7):
            for dy in (0, 7):
                s.rect(x + dx, y + dy, 6, 6, fill="none", stroke=c, sw=1.4, rx=1.5)
    elif name == "box":
        s.path(f"M{x+1} {y+4} L{x+8} {y+1} L{x+15} {y+4} L{x+8} {y+7} Z", stroke=c, sw=1.4)
        s.path(f"M{x+1} {y+4} L{x+1} {y+12} L{x+8} {y+15} L{x+8} {y+7}", stroke=c, sw=1.4)
        s.path(f"M{x+15} {y+4} L{x+15} {y+12} L{x+8} {y+15}", stroke=c, sw=1.4)
    elif name == "mail":
        s.rect(x + 1, y + 3, 14, 10, fill="none", stroke=c, sw=1.4, rx=2)
        s.path(f"M{x+2} {y+5} L{x+8} {y+9.5} L{x+14} {y+5}", stroke=c, sw=1.4)
    elif name == "key":
        s.circle(x + 5, y + 6, 3.2, fill="none", stroke=c, sw=1.4)
        s.line(x + 7.4, y + 8.4, x + 14, y + 15, stroke=c, sw=1.4)
        s.line(x + 11, y + 12, x + 13, y + 10, stroke=c, sw=1.4)
    elif name == "chart":
        s.line(x + 1, y + 15, x + 15, y + 15, stroke=c, sw=1.4)
        s.rect(x + 2, y + 9, 2.6, 5, fill=c, rx=1)
        s.rect(x + 6.7, y + 5, 2.6, 9, fill=c, rx=1)
        s.rect(x + 11.4, y + 7, 2.6, 7, fill=c, rx=1)
    elif name == "users":
        s.circle(x + 6, y + 6, 3, fill="none", stroke=c, sw=1.4)
        s.path(f"M{x+1} {y+15} A5 5 0 0 1 {x+11} {y+15}", stroke=c, sw=1.4)
        s.path(f"M{x+11} {y+4} A3 3 0 0 1 {x+11} {y+9}", stroke=c, sw=1.4)
        s.path(f"M{x+12} {y+11} A4.5 4.5 0 0 1 {x+15} {y+15}", stroke=c, sw=1.4)
    elif name == "flag":
        s.line(x + 3, y + 1, x + 3, y + 15, stroke=c, sw=1.4)
        s.path(f"M{x+3} {y+2} L{x+13} {y+5} L{x+3} {y+8} Z", stroke=c, sw=1.4)
    elif name == "shield":
        s.path(f"M{x+8} {y+1} L{x+14} {y+3.5} L{x+14} {y+8} C{x+14} {y+12} {x+8} {y+15} "
               f"{x+8} {y+15} C{x+8} {y+15} {x+2} {y+12} {x+2} {y+8} L{x+2} {y+3.5} Z",
               stroke=c, sw=1.4)
    elif name == "download":
        s.line(x + 8, y + 1, x + 8, y + 10, stroke=c, sw=1.4)
        s.path(f"M{x+4} {y+7} L{x+8} {y+11} L{x+12} {y+7}", stroke=c, sw=1.4)
        s.path(f"M{x+2} {y+13} L{x+14} {y+13}", stroke=c, sw=1.4)
    elif name == "star":
        s.path(f"M{x+8} {y+1.5} L{x+9.9} {y+6} L{x+14.5} {y+6.4} L{x+11} {y+9.4} "
               f"L{x+12.1} {y+14} L{x+8} {y+11.5} L{x+3.9} {y+14} L{x+5} {y+9.4} "
               f"L{x+1.5} {y+6.4} L{x+6.1} {y+6} Z", stroke=c, sw=1.3)
    elif name == "gear":
        s.circle(x + 8, y + 8, 3.2, fill="none", stroke=c, sw=1.4)
        for k in range(8):
            a = math.pi / 4 * k
            s.line(x + 8 + 4.6 * math.cos(a), y + 8 + 4.6 * math.sin(a),
                   x + 8 + 6.6 * math.cos(a), y + 8 + 6.6 * math.sin(a), stroke=c, sw=1.4)
    elif name == "file":
        s.path(f"M{x+3} {y+1} L{x+10} {y+1} L{x+13} {y+4} L{x+13} {y+15} L{x+3} {y+15} Z",
               stroke=c, sw=1.4)
        s.path(f"M{x+10} {y+1} L{x+10} {y+4} L{x+13} {y+4}", stroke=c, sw=1.4)
    elif name == "check":
        s.path(f"M{x+2} {y+8} L{x+6} {y+12} L{x+14} {y+3}", stroke=c, sw=1.8)
    elif name == "alert":
        s.path(f"M{x+8} {y+1} L{x+15} {y+14} L{x+1} {y+14} Z", stroke=c, sw=1.4)
        s.line(x + 8, y + 6, x + 8, y + 10, stroke=c, sw=1.4)
        s.circle(x + 8, y + 12, 0.8, fill=c)
    elif name == "search":
        s.circle(x + 6.5, y + 6.5, 4.8, fill="none", stroke=c, sw=1.6)
        s.line(x + 10.2, y + 10.2, x + 14.5, y + 14.5, stroke=c, sw=1.6)
    elif name == "bell":
        s.path(f"M{x+3} {y+12} L{x+3} {y+7} A5 5 0 0 1 {x+13} {y+7} L{x+13} {y+12} Z",
               stroke=c, sw=1.4)
        s.path(f"M{x+6.5} {y+13.5} A1.6 1.6 0 0 0 {x+9.5} {y+13.5}", stroke=c, sw=1.4)
    elif name == "plus":
        s.line(x + 8, y + 2, x + 8, y + 14, stroke=c, sw=1.8)
        s.line(x + 2, y + 8, x + 14, y + 8, stroke=c, sw=1.8)
    elif name == "dots":
        for dy in (3, 8, 13):
            s.circle(x + 8, y + dy, 1.2, fill=c)
    elif name == "clock":
        s.circle(x + 8, y + 8, 6.5, fill="none", stroke=c, sw=1.4)
        s.path(f"M{x+8} {y+4} L{x+8} {y+8} L{x+11} {y+10}", stroke=c, sw=1.4)
    elif name == "eye":
        s.path(f"M{x+1} {y+8} C{x+4} {y+3} {x+12} {y+3} {x+15} {y+8} "
               f"C{x+12} {y+13} {x+4} {y+13} {x+1} {y+8} Z", stroke=c, sw=1.4)
        s.circle(x + 8, y + 8, 2.2, fill="none", stroke=c, sw=1.4)
    elif name == "lock":
        s.rect(x + 3, y + 7, 10, 8, fill="none", stroke=c, sw=1.4, rx=2)
        s.path(f"M{x+5.5} {y+7} L{x+5.5} {y+4.5} A2.5 2.5 0 0 1 {x+10.5} {y+4.5} "
               f"L{x+10.5} {y+7}", stroke=c, sw=1.4)
    elif name == "tag":
        s.path(f"M{x+2} {y+2} L{x+9} {y+2} L{x+14} {y+7} L{x+8} {y+13} L{x+2} {y+7} Z",
               stroke=c, sw=1.4)
        s.circle(x + 5.5, y + 5.5, 1.2, fill=c)
    elif name == "send":
        s.path(f"M{x+1} {y+8} L{x+15} {y+2} L{x+11} {y+15} L{x+8} {y+9} Z", stroke=c, sw=1.4)
    elif name == "attach":
        s.path(f"M{x+11} {y+4} L{x+5} {y+10} A3 3 0 0 0 {x+9} {y+14} L{x+14} {y+9} "
               f"A2.5 2.5 0 0 0 {x+10.5} {y+5.5} L{x+6} {y+10}", stroke=c, sw=1.4)


def topbar(s, nav, active, cta=None, search=True, initials="AS", guest=False,
           icons=("bell", "chart"), account_entry=True):
    s.rect(0, 0, 1440, 60, fill=PANEL)
    s.line(0, 60, 1440, 60, BORDER)
    s.rect(20, 16, 28, 28, fill=BLUE, rx=8)
    s.circle(34, 30, 2.56, fill="#ffffff")
    s.line(38.16, 30, 40.72, 30, stroke="#ffffff", sw=1.5)
    s.line(34, 34.16, 34, 36.72, stroke="#ffffff", sw=1.5)
    s.line(29.84, 30, 27.28, 30, stroke="#ffffff", sw=1.5)
    s.line(34, 25.84, 34, 23.28, stroke="#ffffff", sw=1.5)
    s.text(58, 36, "Argus", size=17, weight=700)
    pill(s, 112, 20, "ModSI", ORANGE2, h=18, size=9)
    x = 190
    if search:
        s.rect(190, 14, 420, 32, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
        icon(s, "search", 200, 22, DIM, 16)
        s.text(224, 35, "Pesquisar datasets, tags, utilizadores…", size=12, fill=DIM)
        s.rect(562, 20, 38, 20, fill=BORDER, rx=4)
        s.text(581, 34, "Ctrl K", size=9, fill=DIM, anchor="middle", family=MONO)
        x = 640
    for item in nav:
        col = TEXT if item == active else MUTED
        wt = 600 if item == active else 500
        s.text(x, 35, item, size=13, fill=col, weight=wt)
        x += tw(item, 13, wt) + 32
    if guest:
        btn(s, 1176, 14, 84, 32, "Entrar", "ghost")
        btn(s, 1272, 14, 116, 32, "Criar conta", "primary")
        return
    if cta:
        w = tw(cta, 11, 600) + 28
        btn(s, 1010 - w, 16, w, 28, cta, "primary")
    ix = 1030
    for ic in icons:
        icon(s, ic, ix, 22, MUTED, 16)
        ix += 35
    if account_entry:
        avatar(s, 1392, 30, 16, initials)
        s.path("M1421.6 26.0 L1426.4 30.0 L1421.6 34.0", stroke=MUTED, sw=1.8)


def sidebar(s, sections, active):
    existing_items = [name for _, items in sections for name, _, _ in items]
    if "Analytics" in existing_items and "Reports" in existing_items and "Utilizadores" in existing_items:
        sections = [("CONTA", [("Visão geral", "grid", None), ("Utilizadores & permissões", "users", None),
                               ("Tags", "tag", None), ("Auditoria", "file", None),
                               ("Reports", "flag", 7), ("Certificações", "check", 5),
                               ("Pagamentos", "key", 4), ("Perfil", "users", None)])]
    elif active in ("Reports", "Certificações", "Pagamentos"):
        sections = [("CONTA", [("Visão geral", "grid", None), ("Reports", "flag", 7),
                               ("Certificações", "check", 5), ("Pagamentos", "key", 4),
                               ("Perfil", "users", None)])]
    elif active == "Biblioteca" or (active == "Perfil" and "Biblioteca" in existing_items):
        sections = [("CONTA", [("Biblioteca", "download", 12), ("Mensagens", "mail", 1),
                               ("Perfil", "users", None)])]
    elif "Os meus datasets" in existing_items:
        sections = [("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                               ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                               ("Perfil", "users", None)])]
    elif active in ("Utilizadores", "Utilizadores & permissões", "Tags", "Auditoria"):
        sections = [("CONTA", [("Visão geral", "grid", None), ("Utilizadores & permissões", "users", None),
                               ("Tags", "tag", None), ("Auditoria", "file", None),
                               ("Definições", "gear", None)])]
    s.rect(0, 60, 232, 840, fill=PANEL)
    s.line(232, 60, 232, 900, BORDER)
    y = 60
    for label, items in sections:
        y += 34
        s.text(20, y, label, size=10, fill=DIM, weight=700, ls=1.2)
        y += 10
        for name, ic, badge in items:
            on = name == active
            if on:
                s.rect(12, y, 208, 36, fill=BLUE, rx=8, op=0.16)
                s.rect(12, y, 3, 36, fill=ORANGE, rx=1.5)
            icon(s, ic, 24, y + 10, ORANGE2 if on else DIM, 16)
            s.text(48, y + 23, name, size=12.5, fill=TEXT if on else MUTED,
                   weight=600 if on else 500)
            if badge:
                bw = tw(str(badge), 9, 600) + 14
                s.rect(196 - bw, y + 9, bw, 18, fill=ORANGE2, rx=9, op=0.14)
                s.rect(196 - bw, y + 9, bw, 18, fill="none", stroke=ORANGE2, rx=9, op=0.45)
                s.text(196 - bw / 2, y + 21.5, str(badge), size=9, fill=ORANGE2,
                       weight=600, anchor="middle")
            y += 40
        y += 14


def footer(s, num, name, role):
    s.text(720, 886, f"{num} · {name} — {role}", size=10, fill=DIM, anchor="middle")


def page_title(s, title, sub, y=104):
    s.text(264, y, title, size=26, weight=700)
    s.text(264, y + 22, sub, size=12.5, fill=MUTED)


def hline(s, y, x0=264, x1=1408, op=0.7):
    s.line(x0, y, x1, y, BORDER, 1, op)


def area_chart(s, x, y, w, h, values, color=BLUE2):
    for i in range(5):
        yy = y + h * i / 4
        s.line(x, yy, x + w, yy, BORDER, 1, 0.6)
    n = len(values)
    mx = max(values)
    pts = [(x + w * i / (n - 1), y + h - (v / mx) * h * 0.92) for i, v in enumerate(values)]
    d = "M" + " L".join(f"{px:.1f} {py:.1f}" for px, py in pts)
    s.path(d + f" L{x+w} {y+h} L{x} {y+h} Z", fill=color, op=0.12)
    s.path(d, stroke=color, sw=2)
    for px, py in pts:
        s.circle(px, py, 2.2, fill=color)


def bar_chart(s, x, y, w, h, values, labels, color=BLUE2):
    n = len(values)
    mx = max(values)
    bw = w / n * 0.5
    step = w / n
    for i, v in enumerate(values):
        bh = (v / mx) * h * 0.9
        bx = x + step * i + (step - bw) / 2
        s.rect(bx, y + h - bh, bw, bh, fill=color, rx=3, op=0.75)
        s.text(bx + bw / 2, y + h + 16, labels[i], size=9, fill=DIM, anchor="middle")


def checkbox(s, x, y, checked=False, size=14):
    if checked:
        s.rect(x, y, size, size, fill=BLUE, rx=3)
        icon(s, "check", x - 1, y - 1, "#ffffff", 16)
    else:
        s.rect(x, y, size, size, fill="none", stroke=INPUT_BORDER, rx=3)


def toggle(s, x, y, on=True, w=34, h=18):
    s.rect(x, y, w, h, fill=BLUE if on else BORDER, rx=h / 2, op=0.9 if on else 1)
    s.circle(x + (w - h / 2 - 2) if on else x + h / 2 + 2, y + h / 2, h / 2 - 2,
             fill="#ffffff", op=0.9)


def tabs(s, x, y, items, active_idx=0):
    cx = x
    for i, (label, count) in enumerate(items):
        on = i == active_idx
        txt = f"{label} {count}" if count is not None else label
        s.text(cx, y, txt, size=12.5, fill=TEXT if on else MUTED, weight=600 if on else 500)
        w = tw(txt, 12.5, 600 if on else 500)
        if on:
            s.rect(cx, y + 10, w, 2, fill=ORANGE, rx=1)
        cx += w + 28
    s.line(x, y + 12, 1408, y + 12, BORDER, 1, 0.8)


def rating_label(v):
    if v <= -0.34:
        return "MAU", RED
    if v < 0.34:
        return "NEUTRA", MUTED
    return "BOM", GREEN


def fmt_rating(v):
    return f"{v:.2f}".replace(".", ",")


def rating(s, x, y, value, size=10, h=20):
    """Avaliação qualitativa + quantitativa na escala -1 (mau) a +1 (bom)."""
    lab, col = rating_label(value)
    return pill(s, x, y, f"{lab} · {fmt_rating(value)}", col, h, size)


def _lerp(c1, c2, t):
    a = tuple(int(c1[i:i + 2], 16) for i in (1, 3, 5))
    b = tuple(int(c2[i:i + 2], 16) for i in (1, 3, 5))
    return "#%02x%02x%02x" % tuple(round(a[k] + (b[k] - a[k]) * t) for k in range(3))


def rating_gauge(s, x, y, w, value, h=10):
    """Gauge MAU -> NEUTRA -> BOM com marcador na posição do valor (-1..+1)."""
    n = 80
    for i in range(n):
        t = i / (n - 1)
        col = _lerp(RED, ORANGE2, t * 2) if t < 0.5 else _lerp(ORANGE2, GREEN, (t - 0.5) * 2)
        s.rect(x + w * i / n, y, w / n + 0.6, h, fill=col, op=0.85)
    mx = x + w * (value + 1) / 2
    s.path(f"M{mx} {y - 8} L{mx - 5.5} {y - 1} L{mx + 5.5} {y - 1} Z", fill=TEXT)
    s.circle(mx, y + h / 2, 7.5, fill=PANEL, stroke=TEXT, sw=2.5)


# --------------------------------------------------------------------------
# 03 - Entrar / Criar conta (pagina unica: esquerda = criar conta, direita = entrar)
# --------------------------------------------------------------------------
def logo(s, x, y, size=40):
    s.rect(x, y, size, size, fill=BLUE, rx=size * 0.275)
    cx, cy = x + size / 2, y + size / 2
    r = size * 0.096
    s.circle(cx, cy, r, fill="#ffffff")
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        s.line(cx + dx * r * 1.6, cy + dy * r * 1.6,
               cx + dx * r * 2.6, cy + dy * r * 2.6, stroke="#ffffff", sw=1.5)
    s.text(x + size + 12, y + size * 0.7, "Argus", size=22, weight=700)


def gh_mark(s, x, y, color=TEXT, sz=16):
    cx, cy = x + sz / 2, y + sz / 2
    r = sz * 0.40
    s.circle(cx, cy + sz * 0.05, r, fill=color)
    s.path(f"M{cx - r * 0.88:.2f} {cy - r * 0.45:.2f} L{cx - r * 0.98:.2f} {cy - r * 1.30:.2f} "
           f"L{cx - r * 0.20:.2f} {cy - r * 0.92:.2f} Z", fill=color)
    s.path(f"M{cx + r * 0.88:.2f} {cy - r * 0.45:.2f} L{cx + r * 0.98:.2f} {cy - r * 1.30:.2f} "
           f"L{cx + r * 0.20:.2f} {cy - r * 0.92:.2f} Z", fill=color)


def google_mark(s, x, y, sz=16):
    cx, cy = x + sz / 2, y + sz / 2
    r = sz * 0.38
    sw = sz * 0.17

    def arc(a1, a2, col):
        p1 = (cx + r * math.cos(math.radians(a1)), cy + r * math.sin(math.radians(a1)))
        p2 = (cx + r * math.cos(math.radians(a2)), cy + r * math.sin(math.radians(a2)))
        s.path(f"M{p1[0]:.2f} {p1[1]:.2f} A{r:.2f} {r:.2f} 0 0 1 {p2[0]:.2f} {p2[1]:.2f}",
               stroke=col, sw=sw)

    arc(180, 270, "#ea4335")
    arc(270, 352, "#4285f4")
    arc(18, 90, "#34a853")
    arc(90, 180, "#fbbc05")
    s.line(cx, cy, cx + r + sw * 0.4, cy, stroke="#4285f4", sw=sw)


def social_btn(s, x, y, w, h, label, kind):
    s.rect(x, y, w, h, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    total = 16 + 10 + tw(label, 12, 500)
    gx = x + (w - total) / 2
    if kind == "github":
        gh_mark(s, gx, y + h / 2 - 8, TEXT, 16)
    else:
        google_mark(s, gx, y + h / 2 - 8, 16)
    s.text(gx + 26, y + h / 2 + 4.2, label, size=12, fill=TEXT, weight=500)


def or_divider(s, x, y, w, label="ou com e-mail"):
    gap = tw(label, 11, 400) + 26
    mid = x + w / 2
    s.line(x, y, mid - gap / 2, y, BORDER)
    s.line(mid + gap / 2, y, x + w, y, BORDER)
    s.text(mid, y + 4, label, size=11, fill=DIM, anchor="middle")


def p03():
    s = S("03 Entrar / Criar conta")
    s.rect(0, 0, 1440, 900, fill=BG)
    s.rect(0, 0, 720, 900, fill=PANEL)
    s.line(720, 0, 720, 900, BORDER)

    # ---------------- esquerda: criar conta ----------------
    logo(s, 60, 44)
    s.text(60, 150, "Criar conta", size=26, weight=700)
    s.text(60, 174, "Leva menos de um minuto.", size=12.5, fill=MUTED)
    social_btn(s, 60, 200, 288, 42, "Continuar com GitHub", "github")
    social_btn(s, 372, 200, 288, 42, "Continuar com Google", "google")
    or_divider(s, 60, 272, 600)

    inputbox(s, 60, 310, 600, 40, label="NOME COMPLETO", value="Ana Silva")
    inputbox(s, 60, 378, 600, 40, label="E-MAIL", value="ana.silva@isep.pt")
    inputbox(s, 60, 446, 600, 40, label="AFILIAÇÃO / EQUIPA", value="ISEP/LSA")
    inputbox(s, 60, 514, 600, 40, label="PASSWORD", value="••••••••••••")
    for i in range(4):
        s.rect(60 + i * 153, 562, 141, 4, fill=GREEN if i < 3 else BORDER, rx=2)
    s.text(60, 578, "Forte · 12 caracteres", size=10, fill=GREEN)
    inputbox(s, 60, 610, 600, 40, label="CONFIRMAR PASSWORD", value="••••••••••••")

    checkbox(s, 60, 668, True)
    s.text(82, 680, "Aceito os Termos e a Política de Privacidade", size=12, fill=MUTED)
    checkbox(s, 60, 694, False)
    s.text(82, 706, "Quero receber novidades (opcional)", size=12, fill=MUTED)
    btn(s, 60, 724, 600, 46, "Criar conta", "primary", 13.5)
    s.text(360, 800, "Já tens conta?", size=12, fill=MUTED, anchor="middle")
    s.text(360 + tw("Já tens conta? ", 12, 400) + 4, 800, "Entrar", size=12,
           fill=ORANGE, weight=700)

    # ---------------- direita: entrar ----------------
    logo(s, 780, 44)
    s.text(780, 150, "Entrar", size=26, weight=700)
    s.text(780, 174, "Bem-vindo de volta. Introduz os teus dados.", size=12.5, fill=MUTED)
    social_btn(s, 780, 200, 288, 42, "Continuar com GitHub", "github")
    social_btn(s, 1092, 200, 288, 42, "Continuar com Google", "google")
    or_divider(s, 780, 272, 600)

    inputbox(s, 780, 310, 600, 40, label="E-MAIL", value="ana.silva@isep.pt")
    inputbox(s, 780, 378, 600, 40, label="PASSWORD", value="••••••••••••")
    checkbox(s, 780, 438, True)
    s.text(802, 450, "Manter sessão iniciada", size=12, fill=MUTED)
    s.text(1380, 450, "Esqueceste-te da password?", size=11.5, fill=BLUE2, anchor="end")
    btn(s, 780, 474, 600, 46, "Entrar", "primary", 13.5)

    s.rect(780, 580, 600, 120, fill=PANEL, stroke=BORDER, rx=12)
    s.text(800, 610, "O TEU PAPEL INICIAL", size=10, fill=DIM, weight=700, ls=1)
    s.rect(800, 624, 30, 30, fill=BLUE, rx=8, op=0.16)
    icon(s, "users", 807, 631, BLUE2, 16)
    s.text(842, 636, "Investigador", size=13, fill=TEXT, weight=650)
    s.text(842, 654, "Podes pesquisar, descarregar e avaliar datasets.", size=11, fill=MUTED)
    s.text(842, 672, "Pede ao admin para te tornar Contribuidor.", size=11, fill=DIM)

    s.text(1080, 840, "Ao entrar aceitas os Termos e a Política de Privacidade.",
           size=10, fill=DIM, anchor="middle")
    footer(s, "03", "Entrar / Criar conta", "Visitante")
    return s


# --------------------------------------------------------------------------
# 06 - Dashboard do contribuidor
# --------------------------------------------------------------------------
def p06():
    s = S("06 Dashboard do contribuidor")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", cta="+ Submeter", initials="MC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                   ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                   ("Perfil", "users", None)]),
    ], "Visão geral")

    page_title(s, "Dashboard do contribuidor", "Resumo da atividade dos teus datasets · últimos 30 dias")
    btn(s, 1180, 88, 108, 34, "Ver catálogo", "ghost")
    btn(s, 1298, 88, 110, 34, "+ Submeter", "primary")

    cards = [("Datasets publicados", "4", "+1 este mês", TEXT, GREEN),
             ("Downloads totais", "1 284", "+18,2%", TEXT, GREEN),
             ("Pedidos pendentes", "3", "2 novos", ORANGE2, ORANGE2),
             ("Avaliação média", "0,34", "9 reviews", TEXT, GREEN)]
    for i, (lab, val, d, c, dc) in enumerate(cards):
        statcard(s, 264 + i * 290, 152, 274, 78, lab, val, d, c, dc)

    card(s, 264, 250, 740, 250, "Downloads nos últimos 30 dias", "Comparação com o período anterior")
    s.rect(1200, 268, 8, 8, fill=BLUE2, rx=2)
    s.text(1214, 276, "Atual", size=10, fill=DIM)
    s.rect(1262, 268, 8, 8, fill=ORANGE2, rx=2, op=0.6)
    s.text(1276, 276, "Anterior", size=10, fill=DIM)
    area_chart(s, 288, 316, 692, 158, [12, 18, 15, 24, 22, 30, 28, 36, 33, 44, 41, 52, 48, 58])

    card(s, 1020, 250, 388, 260, "Pedidos de acesso pendentes", "Decide os pedidos a datasets privados gratuitos")
    s.text(1388, 276, "Ver todos", size=10.5, fill=BLUE2, weight=600, anchor="end")
    reqs = [("JP", "João Pinto", "Corredor ISEP — LiDAR 2026", "há 2 h"),
            ("RS", "Rita Silva", "Armazém — Navegação ROS2", "há 5 h"),
            ("TM", "Tomás Melo", "Drone — Voo indoor", "ontem")]
    y = 312
    for ini, name, ds, when in reqs:
        s.rect(1036, y, 356, 58, fill=INPUT_BG, stroke=BORDER, rx=8)
        avatar(s, 1058, y + 29, 14, ini, BLUE)
        s.text(1082, y + 24, name, size=11.5, fill=TEXT, weight=600)
        s.text(1082, y + 40, clip(ds, 190, 10), size=10, fill=DIM)
        s.text(1376, y + 24, when, size=9.5, fill=DIM, anchor="end")
        btn(s, 1290, y + 30, 50, 20, "Ver", "ghost", 9)
        btn(s, 1346, y + 30, 46, 20, "OK", "success", 9)
        y += 66

    footer(s, "06", "Dashboard do contribuidor", "contribuidor")
    return s


def p06_datasets():
    s = S("22 Os meus datasets do contribuidor")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", cta="+ Submeter", initials="MC", account_entry=False)
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                   ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                   ("Perfil", "users", None)]),
    ], "Os meus datasets")
    page_title(s, "Os meus datasets", "Gere os datasets que submeteste")
    card(s, 264, 152, 1144, 688, "Os meus datasets", "4 datasets · todos publicados")
    s.rect(1180, 170, 130, 28, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    icon(s, "search", 1188, 176, DIM, 14)
    s.text(1208, 188, "Filtrar…", size=10.5, fill=DIM)
    btn(s, 1322, 170, 86, 28, "Ordenar", "ghost", 10)

    cols = [(284, "DATASET"), (620, "VISIBILIDADE"), (740, "ESTADO"), (860, "DOWNLOADS"),
            (980, "AVALIAÇÃO"), (1090, "ATUALIZADO"), (1370, "AÇÕES")]
    for cx, lab in cols:
        s.text(cx, 228, lab, size=9.5, fill=DIM, weight=700, ls=0.8,
               anchor="end" if lab == "AÇÕES" else "start")
    hline(s, 238)

    rows = [("Corredor ISEP — LiDAR 2026", "público", "publicado", "842", 0.67, "há 2 dias", "v1.2 · 12 sensores"),
            ("Armazém — Navegação ROS2", "público", "publicado", "318", 0.50, "há 6 dias", "v1.0 · 8 sensores"),
            ("Braço UR5 — Pick & Place", "privado", "publicado", "96", 0.20, "há 2 sem.", "v2.1 · 6 sensores · 45,00 €"),
            ("Drone — Voo indoor", "privado", "publicado", "28", 0.00, "há 3 sem.", "v1.0 · 5 sensores")]
    y = 252
    for name, vis, st, dl, rt, up, meta in rows:
        icon(s, "box", 284, y + 6, BLUE2, 16)
        s.text(308, y + 18, clip(name, 280, 12), size=12, fill=TEXT, weight=600)
        s.text(308, y + 34, meta, size=9.5, fill=DIM)
        pill(s, 620, y + 8, vis, BLUE2 if vis == "público" else MUTED, 20, 9.5)
        pill(s, 740, y + 8, st, GREEN if st == "publicado" else ORANGE2, 20, 9.5)
        s.text(860, y + 22, dl, size=11.5, fill=TEXT)
        rating(s, 980, y + 12, rt)
        s.text(1090, y + 22, up, size=10.5, fill=MUTED)
        icon(s, "eye", 1290, y + 12, MUTED, 16)
        icon(s, "gear", 1326, y + 12, MUTED, 16)
        icon(s, "dots", 1362, y + 12, MUTED, 16)
        hline(s, y + 48, 284, 1388, 0.5)
        y += 56

    footer(s, "22", "Os meus datasets", "contribuidor")
    return s


# --------------------------------------------------------------------------
# 07 - Submeter dataset
# --------------------------------------------------------------------------
def p07():
    s = S("07 Submeter dataset")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", cta="+ Submeter", initials="MC", account_entry=False)
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                   ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                   ("Perfil", "users", None)]),
    ], "Os meus datasets")

    page_title(s, "Submeter dataset", "Preenche os metadados, associa sensores e carrega o ficheiro CSV")

    steps = ["Informação", "Sensores", "Ficheiro", "Publicação"]
    x = 264
    for i, lab in enumerate(steps):
        on = i == 0
        s.circle(x + 14, 170, 14, fill=BLUE if on else "none",
                 stroke=BLUE if on else INPUT_BORDER, sw=1.5)
        s.text(x + 14, 174.5, str(i + 1), size=11, fill="#ffffff" if on else DIM,
               weight=700, anchor="middle")
        s.text(x + 36, 174, lab, size=12, fill=TEXT if on else MUTED,
               weight=600 if on else 500)
        if i < 3:
            s.line(x + 32 + tw(lab, 12, 600), 170, x + 150, 170, BORDER, 1.5, 0.9, dash="4 4")
        x += 178

    card(s, 264, 200, 760, 668)
    s.text(288, 226, "INFORMAÇÃO GERAL", size=10, fill=DIM, weight=700, ls=1.2)
    inputbox(s, 288, 248, 340, 40, label="Nome do dataset", value="Corredor ISEP — LiDAR 2026")
    inputbox(s, 648, 248, 340, 40, label="Versão (dataset_version)", value="v1.2")
    s.text(288, 306, "Descrição", size=10.5, fill=DIM, weight=600, ls=0.4)
    s.rect(288, 314, 700, 60, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(300, 334, "Aquisições LiDAR 2D num corredor interior de 40 m, com 3 trajetórias", size=11.5, fill=TEXT)
    s.text(300, 352, "repetidas e ground truth de odometria. Inclui pontos de referência…", size=11.5, fill=TEXT)
    s.text(300, 368, "0 / 1000", size=9.5, fill=DIM)

    s.text(288, 404, "Visibilidade", size=10.5, fill=DIM, weight=600, ls=0.4)
    s.rect(288, 412, 220, 40, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.rect(292, 416, 106, 32, fill=BLUE, rx=6, op=0.9)
    s.text(345, 436, "Público", size=11, fill="#ffffff", weight=600, anchor="middle")
    s.text(452, 436, "Privado", size=11, fill=MUTED, weight=500, anchor="middle")
    s.rect(528, 412, 200, 40, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8, op=0.45)
    s.text(528, 404, "Preço (€)", size=10.5, fill=DIM, weight=600, ls=0.4, op=0.5)
    s.text(540, 436, "0,00", size=12, fill=DIM, op=0.6)
    s.text(540, 466, "Só para datasets privados", size=9, fill=DIM, op=0.8)
    inputbox(s, 748, 412, 240, 40, label="Sample rate (Hz)", value="10,000")

    hline(s, 288, 472, 1000)
    s.text(288, 490, "DISPOSITIVO E AQUISIÇÃO", size=10, fill=DIM, weight=700, ls=1.2)
    inputbox(s, 288, 522, 340, 40, label="Modelo do dispositivo", value="RPLIDAR A2M8")
    s.text(648, 514, "Conexão", size=10.5, fill=DIM, weight=600, ls=0.4)
    s.rect(648, 522, 340, 40, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.rect(652, 526, 166, 32, fill=BLUE, rx=6, op=0.9)
    s.text(735, 546, "Wired", size=11, fill="#ffffff", weight=600, anchor="middle")
    s.text(902, 546, "Wireless", size=11, fill=MUTED, weight=500, anchor="middle")

    hline(s, 288, 582, 1000)
    s.text(288, 600, "SENSORES", size=10, fill=DIM, weight=700, ls=1.2)
    btn(s, 900, 588, 100, 24, "+ Adicionar", "ghost", 9.5)
    s.text(288, 626, "Modelo", size=9.5, fill=DIM, weight=600)
    s.text(540, 626, "Posição", size=9.5, fill=DIM, weight=600)
    s.text(752, 626, "Detalhes", size=9.5, fill=DIM, weight=600)
    sensors = [("RPLIDAR A2M8", "topo / frontal", "360°, 12 m"),
               ("Intel RealSense D435", "frontal", "RGB-D 30 fps"),
               ("MPU-6050", "centro", "IMU 6 eixos")]
    y = 634
    for m, p, d in sensors:
        s.rect(288, y, 240, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
        s.text(298, y + 21, m, size=10.5, fill=TEXT)
        s.rect(540, y, 200, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
        s.text(550, y + 21, p, size=10.5, fill=TEXT)
        s.rect(752, y, 196, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
        s.text(762, y + 21, d, size=10.5, fill=TEXT)
        icon(s, "dots", 962, y + 9, DIM, 16)
        y += 38

    hline(s, 288, 760, 1000)
    s.text(288, 778, "FICHEIRO DE DADOS", size=10, fill=DIM, weight=700, ls=1.2)
    s.rect(288, 786, 700, 44, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8, dash="5 4")
    icon(s, "file", 304, 800, BLUE2, 16)
    s.text(330, 813, "corredor_isep_lidar_v1.2.csv", size=11.5, fill=TEXT, weight=600)
    s.text(560, 813, "24,8 MB · validado", size=10, fill=GREEN)
    s.text(968, 813, "Substituir", size=10, fill=BLUE2, weight=600, anchor="end")

    card(s, 1044, 200, 364, 210, "Checklist de publicação", "Obrigatório para publicar")
    checks = [("Metadados completos", True), ("Pelo menos 1 sensor", True),
              ("Ficheiro CSV validado", True), ("Pelo menos 1 tag", False),
              ("Descrição com 100+ caracteres", False)]
    y = 268
    for lab, ok in checks:
        checkbox(s, 1064, y, ok)
        s.text(1088, y + 11, lab, size=11, fill=TEXT if ok else MUTED)
        y += 30

    card(s, 1044, 430, 364, 170, "Tags", "Ajudam os investigadores a encontrar o dataset")
    tags = ["lidar", "indoor", "ros2", "odometria", "2d"]
    x, y = 1064, 484
    for t in tags:
        w = pill(s, x, y, t, BLUE2, 22, 9.5)
        x += w + 8
        if x > 1330:
            x, y = 1064, y + 30
    s.rect(1064, 546, 324, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    s.text(1076, 567, "Adicionar tag…", size=10.5, fill=DIM)
    s.text(1376, 567, "Enter", size=9, fill=DIM, anchor="end", family=MONO)

    card(s, 1044, 620, 364, 140, "Visibilidade do dataset", None)
    s.text(1064, 668, "Público — visível no catálogo e nos rankings.", size=10.5, fill=MUTED)
    s.text(1064, 686, "Privado — apenas por pedido de acesso.", size=10.5, fill=MUTED)
    toggle(s, 1064, 704, False)
    s.text(1108, 717, "Aceitar pedidos de acesso", size=10.5, fill=DIM, op=0.6)
    s.text(1108, 733, "Só se aplica a datasets privados", size=9, fill=DIM, op=0.8)

    btn(s, 1044, 780, 170, 40, "Guardar rascunho", "ghost")
    btn(s, 1224, 780, 184, 40, "Publicar dataset", "primary")

    footer(s, "07", "Submeter dataset", "contribuidor")
    return s


# --------------------------------------------------------------------------
# 08 - Mensagens
# --------------------------------------------------------------------------
def p08():
    s = S("08 Mensagens")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", cta="+ Submeter", initials="MC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                   ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                   ("Perfil", "users", None)]),
        ("GESTÃO", [("Estatísticas", "chart", None), ("Definições", "gear", None)]),
    ], "Mensagens")

    page_title(s, "Mensagens", "Conversas diretas entre utilizadores · o dataset é apenas contexto")

    card(s, 264, 140, 300, 700)
    s.rect(280, 156, 268, 32, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    icon(s, "search", 288, 164, DIM, 14)
    s.text(308, 176, "Pesquisar conversas…", size=10.5, fill=DIM)
    convs = [("JP", "João Pinto", "Corredor ISEP — LiDAR 2026", "Consegues enviar a versão 1.2?", "2 h", 2, True),
             ("RS", "Rita Silva", "Armazém — Navegação ROS2", "Obrigado, já recebi o acesso.", "5 h", 0, False),
             ("TM", "Tomás Melo", "Braço UR5 — Pick & Place", "O CSV tem 3 colunas em falta…", "ontem", 1, False),
             ("AC", "Ana Costa", "Drone — Voo indoor", "Qual é a sample rate real?", "2 d", 0, False),
             ("LM", "Luís Matos", "Corredor ISEP — LiDAR 2026", "Podemos usar em aula?", "4 d", 0, False)]
    y = 200
    for ini, name, ds, snip, when, unread, active in convs:
        if active:
            s.rect(272, y, 284, 68, fill=BLUE, rx=8, op=0.14)
            s.rect(272, y, 3, 68, fill=ORANGE, rx=1.5)
        avatar(s, 296, y + 26, 14, ini, BLUE)
        s.text(320, y + 22, name, size=11.5, fill=TEXT, weight=600)
        s.text(552, y + 22, when, size=9, fill=DIM, anchor="end")
        s.text(320, y + 38, clip(ds, 200, 9.5), size=9.5, fill=BLUE2)
        s.text(320, y + 54, clip(snip, 210, 10), size=10, fill=MUTED)
        if unread:
            s.circle(548, y + 50, 8, fill=ORANGE)
            s.text(548, y + 53.5, str(unread), size=9, fill="#ffffff", weight=700, anchor="middle")
        y += 74

    card(s, 600, 140, 520, 700)
    avatar(s, 624, 172, 16, "JP", BLUE)
    s.text(650, 168, "João Pinto", size=13, fill=TEXT, weight=600)
    s.text(650, 186, "Investigador · ISEP", size=10, fill=DIM)
    s.rect(940, 158, 132, 26, fill=INPUT_BG, stroke=INPUT_BORDER, rx=13)
    s.text(1006, 175, "Contexto: dataset", size=9.5, fill=MUTED, anchor="middle")
    icon(s, "dots", 1084, 164, MUTED, 16)
    hline(s, 200, 600, 1120)

    s.text(860, 224, "Hoje", size=9.5, fill=DIM, anchor="middle")
    msgs = [(True, 236, 360, 56, ["Boa tarde! Estou a usar o dataset no meu", "trabalho de tese. Consegues enviar a v1.2?"]),
            (False, 306, 340, 48, ["Claro, já está publicada no catálogo."]),
            (True, 368, 380, 72, ["Obrigado! Reparei que os timestamps do", "ficheiro lidar_02.csv parecem duplicados", "nos primeiros 200 registos."]),
            (False, 454, 340, 56, ["Vou verificar. Entretanto usa o lidar_01,", "esse está correto."]),
            (True, 524, 360, 48, ["Perfeito, muito obrigado pela ajuda!"]),
            (False, 586, 320, 48, ["De nada. Se precisares de mais dados diz."])]
    for incoming, y, w, h, lines in msgs:
        if incoming:
            avatar(s, 616, y + 14, 12, "JP", BLUE)
            s.rect(636, y, w, h, fill=INPUT_BG, stroke=BORDER, rx=10)
            for i, ln in enumerate(lines):
                s.text(650, y + 22 + i * 16, ln, size=10.5, fill=TEXT)
        else:
            s.rect(1104 - w, y, w, h, fill=BLUE, stroke=BLUE2, rx=10, op=0.18)
            s.rect(1104 - w, y, w, h, fill="none", stroke=BLUE2, rx=10, op=0.4)
            for i, ln in enumerate(lines):
                s.text(1104 - w + 14, y + 22 + i * 16, ln, size=10.5, fill=TEXT)

    hline(s, 760, 600, 1120)
    s.rect(616, 776, 400, 40, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(628, 800, "Escrever resposta…", size=11, fill=DIM)
    icon(s, "attach", 1030, 788, MUTED, 16)
    btn(s, 1052, 776, 52, 40, "Enviar", "primary", 10)

    card(s, 1140, 140, 268, 700, "Dataset em contexto", None)
    s.rect(1156, 180, 236, 96, fill=BLUE, rx=8, op=0.18)
    s.rect(1156, 180, 236, 96, fill="none", stroke=BLUE2, rx=8, op=0.35)
    icon(s, "box", 1266, 218, BLUE2, 20)
    s.text(1164, 300, "Corredor ISEP — LiDAR 2026", size=11.5, fill=TEXT, weight=600)
    s.text(1164, 318, "Miguel Costa · v1.2", size=10, fill=DIM)
    s.text(1164, 344, "Público · Certificado", size=10, fill=GREEN)
    s.text(1164, 372, "842 downloads · BOM 0,67", size=10, fill=MUTED)
    hline(s, 1156, 392, 1392)
    s.text(1156, 416, "TAGS", size=9.5, fill=DIM, weight=700, ls=1)
    x, y = 1156, 428
    for t in ["lidar", "indoor", "ros2"]:
        w = pill(s, x, y, t, BLUE2, 20, 9)
        x += w + 6
    btn(s, 1156, 470, 236, 34, "Ver ficha do dataset", "ghost", 10.5)
    btn(s, 1156, 512, 236, 34, "Mudar dataset em contexto", "ghost", 10.5)
    s.text(1156, 560, "A conversa é user-user. O dataset é só", size=9.5, fill=DIM)
    s.text(1156, 574, "contexto e pode ser trocado a qualquer", size=9.5, fill=DIM)
    s.text(1156, 588, "momento, sem criar nova conversa.", size=9.5, fill=DIM)
    hline(s, 1156, 610, 1392)
    s.text(1156, 634, "AÇÕES", size=9.5, fill=DIM, weight=700, ls=1)
    s.text(1156, 660, "Silenciar conversa", size=10.5, fill=MUTED)
    s.text(1156, 684, "Marcar como não lida", size=10.5, fill=MUTED)
    s.text(1156, 708, "Reportar utilizador", size=10.5, fill=RED)
    hline(s, 1156, 734, 1392)
    s.text(1156, 758, "PEDIDO DE ACESSO (CONTEXTO)", size=9.5, fill=DIM, weight=700, ls=1)
    s.text(1156, 782, "João Pinto pediu acesso a este dataset", size=9.5, fill=MUTED)
    btn(s, 1156, 794, 236, 34, "Aprovar acesso", "success", 10.5)

    footer(s, "08", "Mensagens", "contribuidor")
    return s


# --------------------------------------------------------------------------
# 09 - Pedidos de acesso
# --------------------------------------------------------------------------
def p09():
    s = S("09 Pedidos de acesso")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", cta="+ Submeter", initials="MC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                   ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                   ("Perfil", "users", None)]),
    ], "Pedidos de acesso")

    page_title(s, "Pedidos de acesso", "Aprova ou rejeita pedidos aos teus datasets privados gratuitos")
    tabs(s, 264, 152, [("Pendentes", 3), ("Aprovados", 12), ("Rejeitados", 2), ("Todos", 17)])

    s.rect(264, 186, 300, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    icon(s, "search", 274, 195, DIM, 14)
    s.text(296, 208, "Pesquisar investigador…", size=10.5, fill=DIM)
    s.rect(580, 186, 220, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(592, 208, "Todos os datasets", size=10.5, fill=MUTED)
    s.path("M776 200 L780 204 L784 200", stroke=DIM, sw=1.4)
    s.rect(816, 186, 180, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(828, 208, "Mais recentes", size=10.5, fill=MUTED)
    s.path("M972 200 L976 204 L980 200", stroke=DIM, sw=1.4)
    s.text(1392, 208, "3 pedidos por decidir", size=10.5, fill=ORANGE2, weight=600, anchor="end")

    card(s, 264, 240, 1144, 500)
    cols = [(284, "INVESTIGADOR"), (500, "DATASET"), (700, "JUSTIFICAÇÃO"),
            (1010, "PEDIDO"), (1110, "ESTADO"), (1370, "AÇÕES")]
    for cx, lab in cols:
        s.text(cx, 272, lab, size=9.5, fill=DIM, weight=700, ls=0.8,
               anchor="end" if lab == "AÇÕES" else "start")
    hline(s, 282)

    rows = [("JP", "João Pinto", "joao.pinto@isep.ipp.pt", "Corredor ISEP — LiDAR 2026",
             "Uso em tese de mestrado sobre SLAM em corredores.", "há 2 h", "pendente"),
            ("RS", "Rita Silva", "rita.silva@fe.up.pt", "Armazém — Navegação ROS2",
             "Comparação de algoritmos de navegação em armazém.", "há 5 h", "pendente"),
            ("TM", "Tomás Melo", "t.melo@ist.utl.pt", "Drone — Voo indoor",
             "Voo indoor para validação de controlador de atitude.", "ontem", "pendente"),
            ("AC", "Ana Costa", "ana.costa@isep.ipp.pt", "Corredor ISEP — LiDAR 2026",
             "Aulas de Robótica Móvel (unidade curricular).", "há 3 d", "aprovado"),
            ("LM", "Luís Matos", "luis.matos@uminho.pt", "Armazém — Navegação ROS2",
             "Benchmark de planeamento de trajetórias.", "há 6 d", "aprovado"),
            ("PS", "Pedro Sousa", "pedro.sousa@isep.ipp.pt", "Drone — Voo indoor",
             "Validação de algoritmos de controlo de voo.", "há 8 d", "aprovado"),
            ("CS", "Carla Santos", "carla.santos@ipp.pt", "Corredor ISEP — LiDAR 2026",
             "Estudo comparativo de sensores LiDAR.", "há 12 d", "rejeitado")]
    y = 296
    for ini, name, mail, ds, just, when, st in rows:
        avatar(s, 298, y + 22, 15, ini, BLUE)
        s.text(322, y + 18, name, size=11.5, fill=TEXT, weight=600)
        s.text(322, y + 34, clip(mail, 160, 9.5), size=9.5, fill=DIM)
        s.text(500, y + 18, clip(ds, 180, 11), size=11, fill=BLUE2, weight=500)
        s.text(500, y + 34, "privado · gratuito", size=9.5, fill=DIM)
        s.text(700, y + 18, clip(just, 290, 10.5), size=10.5, fill=MUTED)
        s.text(1010, y + 22, when, size=10, fill=MUTED)
        pill(s, 1110, y + 12, st, {"pendente": ORANGE2, "aprovado": GREEN,
                                   "rejeitado": RED}[st], 20, 9.5)
        if st == "pendente":
            btn(s, 1250, y + 10, 62, 24, "Aprovar", "success", 9.5)
            btn(s, 1318, y + 10, 62, 24, "Rejeitar", "danger", 9.5)
        else:
            btn(s, 1250, y + 10, 130, 24, "Ver decisão", "ghost", 9.5)
        hline(s, y + 52, 284, 1388, 0.5)
        y += 60

    s.text(720, 764, "A mostrar 7 de 17 pedidos", size=10, fill=DIM, anchor="middle")
    for i in range(3):
        s.rect(660 + i * 30, 780, 24, 24, fill=BLUE if i == 0 else "none",
               stroke="none" if i == 0 else INPUT_BORDER, rx=6)
        s.text(672 + i * 30, 796, str(i + 1), size=10, fill="#ffffff" if i == 0 else MUTED,
               anchor="middle", weight=600)

    card(s, 264, 820, 1144, 52)
    icon(s, "alert", 284, 838, ORANGE2, 16)
    s.text(310, 846, "Datasets públicos não geram pedidos de acesso — o download é direto.", size=10.5, fill=MUTED)
    s.text(310, 862, "Pedidos a datasets pagos são validados pelo moderador após comprovativo.", size=10.5, fill=MUTED)
    s.text(1388, 854, "Saber mais", size=10.5, fill=BLUE2, weight=600, anchor="end")

    footer(s, "09", "Pedidos de acesso", "contribuidor")
    return s


# --------------------------------------------------------------------------
# 10 - Painel de administração
# --------------------------------------------------------------------------
def p10():
    s = S("10 Painel de administração")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AD")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Utilizadores & permissões", "users", None),
                   ("Tags", "tag", None), ("Auditoria", "file", None),
                   ("Definições", "gear", None)]),
    ], "Visão geral")

    page_title(s, "Painel de administração", "Estado global da plataforma Argus")
    s.rect(1180, 88, 120, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(1192, 110, "Últimos 30 dias", size=10.5, fill=MUTED)
    s.path("M1284 102 L1288 106 L1292 102", stroke=DIM, sw=1.4)
    btn(s, 1310, 88, 98, 34, "Exportar", "ghost")

    kpis = [("Utilizadores", "1 248", "+32", TEXT, GREEN),
            ("Datasets", "386", "+12", TEXT, GREEN),
            ("Downloads", "24 512", "+8,4%", TEXT, GREEN),
            ("Reports abertos", "7", "+3", ORANGE2, ORANGE2),
            ("Certificações", "5", "pendentes", ORANGE2, ORANGE2)]
    for i, (lab, val, d, c, dc) in enumerate(kpis):
        statcard(s, 264 + i * 231, 150, 217, 78, lab, val, d, c, dc)

    card(s, 264, 248, 740, 240, "Crescimento de utilizadores", "Registos por mês · 12 meses")
    area_chart(s, 288, 300, 692, 160, [18, 24, 22, 34, 30, 42, 46, 40, 55, 62, 58, 74])

    card(s, 1020, 248, 388, 240, "Distribuição por role",
         "1 248 contas · 1 576 atribuições (roles acumuláveis)")
    roles = [("Investigador", 1248, BLUE2), ("Contribuidor", 296, ORANGE2),
             ("Moderador", 24, GREEN), ("Admin", 8, RED)]
    y = 320
    for lab, val, col in roles:
        s.text(1036, y, lab, size=10.5, fill=MUTED)
        s.text(1388, y, str(val), size=10.5, fill=TEXT, weight=600, anchor="end")
        s.rect(1036, y + 8, 352, 8, fill=BORDER, rx=4)
        s.rect(1036, y + 8, max(6, 352 * val / 1248), 8, fill=col, rx=4, op=0.85)
        y += 42
    s.text(1036, 470, "Um utilizador pode acumular roles (ex.: investigador + contribuidor).", size=9, fill=DIM)

    card(s, 264, 508, 740, 330, "Fila de moderação", "Itens que precisam de decisão")
    s.text(988, 534, "Ver tudo", size=10.5, fill=BLUE2, weight=600, anchor="end")
    queue = [("flag", "Report #R-1042", "Dataset com ficheiro corrompido", "aberto", RED, "há 20 min"),
             ("check", "Certificação #C-318", "Corredor ISEP — LiDAR 2026", "pendente", ORANGE2, "há 1 h"),
             ("key", "Pagamento #P-207", "Armazém — Navegação ROS2 · 45,00 €", "em validação", ORANGE2, "há 3 h"),
             ("flag", "Report #R-1041", "Utilizador com comportamento abusivo", "em análise", BLUE2, "ontem"),
             ("check", "Certificação #C-317", "Braço UR5 — Pick & Place", "pendente", ORANGE2, "ontem")]
    y = 572
    for ic, title, sub, st, col, when in queue:
        s.rect(284, y, 700, 44, fill=INPUT_BG, stroke=BORDER, rx=8)
        icon(s, ic, 300, y + 14, col, 16)
        s.text(326, y + 19, title, size=11, fill=TEXT, weight=600)
        s.text(326, y + 35, clip(sub, 360, 10), size=10, fill=DIM)
        pill(s, 800, y + 12, st, col, 20, 9)
        s.text(968, y + 26, when, size=9.5, fill=DIM, anchor="end")
        y += 52

    card(s, 1020, 508, 388, 330, "Ações rápidas", None)
    actions = [("users", "Gerir utilizadores"), ("shield", "Gerir permissões"),
               ("flag", "Moderar reports"), ("check", "Validar certificações"),
               ("key", "Validar pagamentos")]
    y = 552
    for ic, lab in actions:
        s.rect(1036, y, 356, 40, fill=INPUT_BG, stroke=BORDER, rx=8)
        icon(s, ic, 1052, y + 12, BLUE2, 16)
        s.text(1078, y + 25, lab, size=11, fill=TEXT)
        s.path(f"M1360 {y+16} L1366 {y+20} L1360 {y+24}", stroke=DIM, sw=1.6)
        y += 48
    hline(s, 1036, 800, 1392)
    s.text(1036, 824, "Armazenamento", size=10, fill=DIM, weight=600)
    s.text(1388, 824, "62% de 500 GB", size=10, fill=MUTED, anchor="end")
    s.rect(1036, 830, 352, 6, fill=BORDER, rx=3)
    s.rect(1036, 830, 218, 6, fill=ORANGE2, rx=3, op=0.85)

    footer(s, "10", "Painel de administração", "admin")
    return s


# --------------------------------------------------------------------------
# 11 - Utilizadores & permissões
# --------------------------------------------------------------------------
def p11():
    s = S("11 Utilizadores e permissões")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AD")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Utilizadores & permissões", "users", None),
                   ("Tags", "tag", None), ("Auditoria", "file", None),
                   ("Definições", "gear", None)]),
    ], "Utilizadores & permissões")

    page_title(s, "Utilizadores & permissões", "1 248 contas · 296 contribuidores · 24 moderadores")
    btn(s, 1278, 88, 130, 34, "+ Convidar", "primary")

    s.rect(264, 150, 300, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    icon(s, "search", 274, 159, DIM, 14)
    s.text(296, 172, "Nome, email ou afiliação…", size=10.5, fill=DIM)
    chips = [("Todos", True), ("Investigador", False), ("Contribuidor", False),
             ("Moderador", False), ("Admin", False)]
    x = 580
    for lab, on in chips:
        w = tw(lab, 10, 600) + 22
        s.rect(x, 154, w, 26, fill=BLUE if on else "none", stroke="none" if on else INPUT_BORDER,
               rx=13, op=0.9 if on else 1)
        s.text(x + w / 2, 171, lab, size=10, fill="#ffffff" if on else MUTED,
               weight=600 if on else 500, anchor="middle")
        x += w + 8
    s.rect(1180, 150, 120, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(1192, 172, "Flags: todas", size=10.5, fill=MUTED)
    s.path("M1284 164 L1288 168 L1292 164", stroke=DIM, sw=1.4)
    btn(s, 1310, 150, 98, 34, "Filtros", "ghost")

    card(s, 264, 200, 1144, 500)
    cols = [(284, "UTILIZADOR"), (560, "ROLE"), (760, "FLAGS"), (960, "AFILIAÇÃO"),
            (1130, "REGISTO"), (1370, "AÇÕES")]
    for cx, lab in cols:
        s.text(cx, 232, lab, size=9.5, fill=DIM, weight=700, ls=0.8,
               anchor="end" if lab == "AÇÕES" else "start")
    hline(s, 242)

    users = [("MC", "Miguel Costa", "miguel.costa@isep.ipp.pt", ["contribuidor"], ["verificado"],
              "ISEP", "12/09/2025"),
             ("JP", "João Pinto", "joao.pinto@isep.ipp.pt", ["investigador"], [],
              "ISEP", "03/10/2025"),
             ("RS", "Rita Silva", "rita.silva@fe.up.pt", ["investigador"], ["sinalizado"],
              "FEUP", "18/10/2025"),
             ("TM", "Tomás Melo", "t.melo@ist.utl.pt", ["contribuidor"], ["verificado"],
              "IST", "02/11/2025"),
             ("AC", "Ana Costa", "ana.costa@isep.ipp.pt", ["contribuidor", "moderador"], ["verificado"],
              "ISEP", "21/11/2025"),
             ("LM", "Luís Matos", "luis.matos@uminho.pt", ["investigador"], ["suspenso"],
              "UMinho", "05/12/2025"),
             ("PS", "Pedro Sousa", "pedro.sousa@isep.ipp.pt", ["admin"], ["verificado"],
              "ISEP", "01/09/2025"),
             ("CS", "Carla Santos", "carla.santos@ipp.pt", ["investigador"], ["banido"],
              "IPP", "14/12/2025")]
    y = 256
    for ini, name, mail, roles, flags, team, reg in users:
        avatar(s, 298, y + 20, 15, ini, BLUE)
        s.text(322, y + 17, name, size=11.5, fill=TEXT, weight=600)
        s.text(322, y + 33, clip(mail, 210, 9.5), size=9.5, fill=DIM)
        x = 560
        for r in roles:
            col = {"investigador": BLUE2, "contribuidor": ORANGE2,
                   "moderador": GREEN, "admin": RED}[r]
            x += pill(s, x, y + 10, r, col, 20, 9) + 6
        x = 760
        if flags:
            for f in flags:
                col = {"verificado": GREEN, "sinalizado": ORANGE2,
                       "suspenso": ORANGE2, "banido": RED}[f]
                x += pill(s, x, y + 10, f, col, 20, 9) + 6
        else:
            s.text(760, y + 24, "—", size=10.5, fill=DIM)
        s.text(960, y + 24, team, size=10.5, fill=MUTED)
        s.text(1130, y + 24, reg, size=10, fill=MUTED)
        icon(s, "shield", 1250, y + 12, MUTED, 16)
        icon(s, "gear", 1286, y + 12, MUTED, 16)
        icon(s, "dots", 1322, y + 12, MUTED, 16)
        hline(s, y + 44, 284, 1388, 0.5)
        y += 52

    s.text(720, 724, "A mostrar 8 de 1 248 utilizadores", size=10, fill=DIM, anchor="middle")
    for i in range(4):
        s.rect(660 + i * 30, 740, 24, 24, fill=BLUE if i == 0 else "none",
               stroke="none" if i == 0 else INPUT_BORDER, rx=6)
        s.text(672 + i * 30, 756, str(i + 1), size=10, fill="#ffffff" if i == 0 else MUTED,
               anchor="middle", weight=600)

    card(s, 264, 790, 1144, 52)
    icon(s, "shield", 284, 808, BLUE2, 16)
    s.text(310, 816, "Roles são acumuláveis e só o admin os atribui ou revoga (ex.: dar Contribuidor a um Investigador).", size=10.5, fill=MUTED)
    s.text(310, 832, "Ações sensíveis (banir, promover a admin) ficam registadas com autor e data.", size=10.5, fill=MUTED)

    footer(s, "11", "Utilizadores & permissões", "admin")
    return s


# --------------------------------------------------------------------------
# 12 - Moderação de reports
# --------------------------------------------------------------------------
def p12():
    s = S("12 Moderação de reports")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Reports", "flag", 7),
                   ("Certificações", "check", 5), ("Pagamentos", "key", 4),
                   ("Perfil", "users", None)]),
    ], "Reports")

    page_title(s, "Moderação de reports", "Denúncias de datasets e sinalizações de utilizadores")
    tabs(s, 264, 152, [("Abertos", 7), ("Em análise", 3), ("Resolvidos", 24), ("Rejeitados", 5)])

    card(s, 264, 186, 520, 654)
    s.rect(280, 202, 488, 32, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    icon(s, "search", 288, 210, DIM, 14)
    s.text(308, 222, "Pesquisar report, dataset ou utilizador…", size=10.5, fill=DIM)

    reports = [("R-1042", "ficheiro_corrompido", "Corredor ISEP — LiDAR 2026", "dataset",
                "João Pinto", "há 20 min", "aberto", True),
               ("R-1041", "comportamento", "Rita Silva", "user",
                "Miguel Costa", "há 2 h", "aberto", False),
               ("R-1040", "metadados_incorretos", "Armazém — Navegação ROS2", "dataset",
                "Tomás Melo", "há 5 h", "aberto", False),
               ("R-1039", "privacidade", "Drone — Voo indoor", "dataset",
                "Ana Costa", "ontem", "em_analise", False),
               ("R-1038", "dados_falsos", "Braço UR5 — Pick & Place", "dataset",
                "Luís Matos", "ontem", "aberto", False)]
    y = 248
    for rid, cat, target, kind, rep, when, st, active in reports:
        if active:
            s.rect(272, y, 504, 104, fill=BLUE, rx=8, op=0.14)
            s.rect(272, y, 3, 104, fill=ORANGE, rx=1.5)
        s.text(288, y + 20, rid, size=10, fill=DIM, weight=600, family=MONO)
        s.text(512, y + 20, when, size=9.5, fill=DIM, anchor="end")
        col = {"ficheiro_corrompido": RED, "comportamento": RED,
               "metadados_incorretos": ORANGE2, "privacidade": ORANGE2,
               "dados_falsos": ORANGE2}[cat]
        pill(s, 288, y + 30, cat, col, 20, 9)
        icon(s, "box" if kind == "dataset" else "users", 288, y + 62, BLUE2, 14)
        s.text(310, y + 74, clip(target, 300, 11), size=11, fill=TEXT, weight=600)
        s.text(288, y + 94, f"reportado por {rep}", size=9.5, fill=DIM)
        y += 112

    card(s, 804, 186, 604, 654)
    s.text(824, 216, "Report #R-1042", size=15, fill=TEXT, weight=700)
    pill(s, 960, 202, "ficheiro_corrompido", RED, 22, 9.5)
    pill(s, 1116, 202, "aberto", ORANGE2, 22, 9.5)
    s.text(1388, 216, "há 20 min", size=10, fill=DIM, anchor="end")

    s.text(824, 250, "DESCRIÇÃO", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(824, 260, 564, 76, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.text(838, 282, "O ficheiro lidar_02.csv falha ao abrir — aparenta estar truncado a meio.", size=10.5, fill=TEXT)
    s.text(838, 300, "Já tentei descarregar duas vezes e o erro mantém-se. O lidar_01 está ok.", size=10.5, fill=TEXT)
    s.text(838, 322, "Anexo: screenshot do erro (erro_lidar_02.png)", size=10, fill=BLUE2)

    s.text(824, 362, "ALVO", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(824, 372, 564, 76, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.rect(838, 384, 52, 52, fill=BLUE, rx=6, op=0.18)
    icon(s, "box", 856, 402, BLUE2, 16)
    s.text(904, 398, "Corredor ISEP — LiDAR 2026", size=11.5, fill=TEXT, weight=600)
    s.text(904, 416, "Miguel Costa · v1.2 · público · certificado", size=10, fill=DIM)
    s.text(904, 434, "842 downloads · BOM 0,67 · 3 reports anteriores", size=10, fill=ORANGE2)
    s.text(1376, 398, "Ver ficha", size=10, fill=BLUE2, weight=600, anchor="end")

    s.text(824, 478, "HISTÓRICO DO ALVO", size=9.5, fill=DIM, weight=700, ls=1)
    hist = [("R-0987", "metadados_incorretos", "resolvido", "12/11/2025"),
            ("R-0912", "ficheiro_corrompido", "resolvido", "03/10/2025")]
    y = 490
    for rid, cat, st, d in hist:
        s.rect(824, y, 564, 34, fill=INPUT_BG, stroke=BORDER, rx=6)
        s.text(838, y + 21, rid, size=10, fill=MUTED, family=MONO)
        s.text(900, y + 21, cat, size=10, fill=MUTED)
        pill(s, 1120, y + 7, st, GREEN, 20, 9)
        s.text(1376, y + 21, d, size=9.5, fill=DIM, anchor="end")
        y += 40

    s.text(824, 604, "DECISÃO", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(824, 614, 564, 62, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(838, 636, "Nota de resolução (visível ao autor do report)…", size=10.5, fill=DIM)
    checkbox(s, 824, 690, False)
    s.text(848, 701, "Sinalizar utilizador para suspensão (flag 'sinalizado')", size=10.5, fill=MUTED)
    checkbox(s, 824, 714, False)
    s.text(848, 725, "Esconder dataset até correção", size=10.5, fill=MUTED)

    btn(s, 824, 748, 120, 36, "Em análise", "ghost", 10.5)
    btn(s, 954, 748, 110, 36, "Rejeitar", "danger", 10.5)
    btn(s, 1074, 748, 160, 36, "Pedir correções", "ghost", 10.5)
    btn(s, 1244, 748, 144, 36, "Resolver", "success", 10.5)
    s.text(824, 806, "Suspender utilizadores é competência do admin (A3). O moderador apenas sinaliza.", size=9.5, fill=DIM)

    footer(s, "12", "Moderação de reports", "moderador")
    return s


# --------------------------------------------------------------------------
# 13 - Certificações
# --------------------------------------------------------------------------
def p13():
    s = S("13 Certificações")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Reports", "flag", 7),
                   ("Certificações", "check", 5), ("Pagamentos", "key", 4),
                   ("Perfil", "users", None)]),
    ], "Certificações")

    page_title(s, "Certificações", "Valida a evidência de recolha antes de certificar um dataset")
    tabs(s, 264, 152, [("Pendentes", 5), ("Aprovadas", 18), ("Rejeitadas", 3)])

    card(s, 264, 186, 460, 654)
    s.rect(280, 202, 428, 32, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    icon(s, "search", 288, 210, DIM, 14)
    s.text(308, 222, "Pesquisar dataset ou contribuidor…", size=10.5, fill=DIM)

    items = [("C-318", "Corredor ISEP — LiDAR 2026", "Miguel Costa", "12 sensores · v1.2", "há 1 h", True),
             ("C-317", "Braço UR5 — Pick & Place", "Tomás Melo", "6 sensores · v2.1", "ontem", False),
             ("C-316", "Armazém — Navegação ROS2", "Miguel Costa", "8 sensores · v1.0", "há 2 d", False),
             ("C-315", "Drone — Voo indoor", "Ana Costa", "5 sensores · v1.0", "há 4 d", False),
             ("C-314", "Sala 1 — Navegação visual", "Rita Silva", "20 sensores · v1.3", "há 6 d", False)]
    y = 248
    for cid, ds, owner, meta, when, active in items:
        if active:
            s.rect(272, y, 444, 92, fill=BLUE, rx=8, op=0.14)
            s.rect(272, y, 3, 92, fill=ORANGE, rx=1.5)
        s.text(288, y + 20, cid, size=10, fill=DIM, weight=600, family=MONO)
        s.text(512, y + 20, when, size=9.5, fill=DIM, anchor="end")
        s.text(288, y + 42, clip(ds, 300, 11.5), size=11.5, fill=TEXT, weight=600)
        s.text(288, y + 60, f"{owner} · {meta}", size=9.5, fill=DIM)
        pill(s, 288, y + 68, "pendente", ORANGE2, 20, 9)
        y += 100

    card(s, 744, 186, 664, 654)
    s.text(764, 216, "Certificação #C-318", size=15, fill=TEXT, weight=700)
    pill(s, 940, 202, "pendente", ORANGE2, 22, 9.5)
    s.text(1388, 216, "Pedido há 1 h", size=10, fill=DIM, anchor="end")
    s.text(764, 240, "Corredor ISEP — LiDAR 2026 · Miguel Costa", size=11, fill=BLUE2)

    s.text(764, 272, "DESCRIÇÃO DO ROBOT", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(764, 282, 624, 56, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.text(778, 304, "TurtleBot3 Burger com RPLIDAR A2M8 montado no topo e IMU no centro.", size=10.5, fill=TEXT)
    s.text(778, 322, "Firmware original, sem modificações mecânicas.", size=10.5, fill=TEXT)

    s.text(764, 360, "DESCRIÇÃO DO AMBIENTE", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(764, 370, 624, 56, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.text(778, 392, "Corredor interior do edifício H do ISEP, 40 m, iluminação artificial", size=10.5, fill=TEXT)
    s.text(778, 410, "constante, piso vinílico, sem obstáculos móveis durante a recolha.", size=10.5, fill=TEXT)

    s.text(764, 448, "EVIDÊNCIA", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(764, 458, 300, 120, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.rect(776, 470, 276, 78, fill=BLUE, rx=6, op=0.12)
    icon(s, "file", 900, 496, BLUE2, 20)
    s.text(914, 512, "foto_setup.jpg", size=10, fill=MUTED)
    s.text(776, 566, "foto_setup.jpg · 2,4 MB", size=9.5, fill=DIM)
    s.rect(1076, 458, 312, 120, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.rect(1088, 470, 288, 78, fill=BLUE, rx=6, op=0.12)
    icon(s, "file", 1216, 496, BLUE2, 20)
    s.text(1230, 512, "calibracao.pdf", size=10, fill=MUTED)
    s.text(1088, 566, "calibracao.pdf · 840 KB", size=9.5, fill=DIM)

    s.text(764, 604, "CRITÉRIOS DE VALIDAÇÃO", size=9.5, fill=DIM, weight=700, ls=1)
    s.text(764, 620, "Os três primeiros são obrigatórios; a calibração é altamente recomendada.", size=9, fill=DIM)
    crit = [("Robot identificado e compatível", True), ("Ambiente descrito com detalhe", True),
            ("Evidência fotográfica presente", True),
            ("Calibração dos sensores documentada (altamente recomendado)", False)]
    y = 632
    for lab, ok in crit:
        checkbox(s, 764, y, ok)
        s.text(788, y + 11, lab, size=10.5, fill=TEXT if ok else MUTED)
        y += 26

    s.text(764, 746, "NOTA DE DECISÃO", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(764, 756, 624, 36, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(778, 779, "Justificação para o contribuidor…", size=10.5, fill=DIM)

    btn(s, 764, 806, 130, 34, "Rejeitar", "danger", 10.5)
    btn(s, 904, 806, 150, 34, "Pedir correções", "ghost", 10.5)
    btn(s, 1238, 806, 150, 34, "Certificar", "success", 10.5)

    footer(s, "13", "Certificações", "moderador")
    return s


# --------------------------------------------------------------------------
# 14 - Rankings e métricas
# --------------------------------------------------------------------------
def p14():
    s = S("14 Rankings e métricas")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Rankings", initials="JP")

    s.text(40, 104, "Rankings & métricas", size=26, weight=700)
    s.text(40, 126, "Datasets e contribuidores com melhor desempenho na plataforma", size=12.5, fill=MUTED)
    s.rect(1240, 88, 160, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(1252, 110, "Últimos 30 dias", size=10.5, fill=MUTED)
    s.path("M1384 102 L1388 106 L1392 102", stroke=DIM, sw=1.4)

    tabs(s, 40, 152, [("Mais descarregados", None), ("Melhor avaliados", None),
                      ("Contribuidores", None), ("Certificados", None)])

    podium = [("#2", "Armazém — Navegação ROS2", "Miguel Costa", "318", 0.50, 40, False),
              ("#1", "Corredor ISEP — LiDAR 2026", "Miguel Costa", "842", 0.67, 536, True),
              ("#3", "Braço UR5 — Pick & Place", "Tomás Melo", "96", 0.20, 1032, False)]
    for rank, name, owner, dl, rt, x, top in podium:
        s.rect(x, 190, 368, 130, fill=PANEL, stroke=ORANGE2 if top else BORDER, rx=12,
               sw=1.5 if top else 1)
        if top:
            s.rect(x, 190, 368, 3, fill=ORANGE, rx=1.5)
        s.text(x + 20, 224, rank, size=20, fill=ORANGE2 if top else MUTED, weight=700)
        lab, col = rating_label(rt)
        rw = tw(f"{lab} · {fmt_rating(rt)}", 9.5, 600) + 16
        rating(s, x + 368 - 20 - rw, 208, rt, 9.5, 20)
        s.text(x + 20, 252, clip(name, 320, 13), size=13, fill=TEXT, weight=600)
        s.text(x + 20, 270, owner, size=10.5, fill=DIM)
        s.text(x + 20, 300, dl, size=18, fill=TEXT, weight=700)
        s.text(x + 20 + tw(dl, 18, 700) + 6, 300, "downloads", size=10, fill=DIM)

    card(s, 40, 350, 1000, 480, "Top 10 datasets", "Por número de downloads · últimos 30 dias")
    cols = [(60, "POS"), (110, "DATASET"), (470, "CONTRIBUIDOR"), (660, "DOWNLOADS"),
            (790, "AVALIAÇÃO"), (890, "PREÇO"), (960, "ESTADO")]
    for cx, lab in cols:
        s.text(cx, 414, lab, size=9.5, fill=DIM, weight=700, ls=0.8)
    hline(s, 60, 424, 1020)

    rows = [("1", "Corredor ISEP — LiDAR 2026", "Miguel Costa", "842", 0.67, "—", "certificado"),
            ("2", "Armazém — Navegação ROS2", "Miguel Costa", "318", 0.50, "—", "certificado"),
            ("3", "Braço UR5 — Pick & Place", "Tomás Melo", "96", 0.20, "45,00 €", "privado"),
            ("4", "Drone — Voo indoor", "Ana Costa", "28", 0.00, "—", "privado"),
            ("5", "Sala 1 — Navegação visual", "Rita Silva", "61", -0.10, "20,00 €", "privado"),
            ("6", "Oficina — Manipulação 2D", "Tomás Melo", "48", 0.40, "—", "certificado"),
            ("7", "Exterior — GPS + IMU", "Luís Matos", "39", -0.40, "—", "público"),
            ("8", "Laboratório — Pick & Place", "Ana Costa", "27", 0.10, "15,00 €", "privado")]
    y = 438
    for pos, name, owner, dl, rt, price, st in rows:
        s.text(60, y + 20, pos, size=11, fill=ORANGE2 if pos in ("1", "2", "3") else MUTED,
               weight=700)
        icon(s, "box", 110, y + 8, BLUE2, 16)
        s.text(134, y + 20, clip(name, 300, 11.5), size=11.5, fill=TEXT, weight=600)
        s.text(470, y + 20, owner, size=10.5, fill=MUTED)
        s.text(660, y + 20, dl, size=11, fill=TEXT, weight=600)
        rating(s, 790, y + 10, rt, 9.5, 20)
        s.text(890, y + 20, price, size=10.5, fill=TEXT if price != "—" else DIM)
        pill(s, 960, y + 8, st, {"certificado": GREEN, "público": BLUE2,
                                  "privado": MUTED}[st], 20, 9)
        hline(s, 60, y + 40, 1020, 0.5)
        y += 48

    card(s, 1060, 350, 348, 230, "Como calculamos", None)
    notes = ["Downloads únicos por utilizador e dataset.",
             "Avaliação média das reviews visíveis (-1 a +1).",
             "Desempate por certificação ativa.",
             "Período configurável (7/30/90 dias)."]
    y = 396
    for n in notes:
        s.circle(1076, y - 4, 2.5, fill=ORANGE2)
        s.text(1088, y, clip(n, 300, 10.5), size=10.5, fill=MUTED)
        y += 26

    card(s, 1060, 600, 348, 230, "Avaliação global", "Média das reviews visíveis")
    s.text(1080, 692, "0,34", size=34, fill=TEXT, weight=700)
    s.text(1080 + tw("0,34", 34, 700) + 10, 692, "/ 1,00", size=13, fill=DIM)
    rating_gauge(s, 1080, 708, 308, 0.34)
    s.text(1080, 740, "386 datasets · 1 284 reviews", size=10.5, fill=MUTED)
    s.text(1080, 760, "62% dos datasets certificados", size=10.5, fill=MUTED)
    btn(s, 1080, 776, 308, 34, "Ver relatório completo", "ghost", 10.5)

    footer(s, "14", "Rankings & métricas", "público / investigador")
    return s


# --------------------------------------------------------------------------
# 15 - Validação de pagamentos
# --------------------------------------------------------------------------
def p15():
    s = S("15 Validação de pagamentos")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Reports", "flag", 7),
                   ("Certificações", "check", 5), ("Pagamentos", "key", 4),
                   ("Perfil", "users", None)]),
    ], "Pagamentos")

    page_title(s, "Validação de pagamentos", "Confirma os comprovativos dos pedidos a datasets pagos")
    tabs(s, 264, 152, [("Em validação", 4), ("Aprovados", 31), ("Rejeitados", 2)])

    card(s, 264, 186, 760, 654)
    cols = [(284, "INVESTIGADOR"), (470, "DATASET"), (700, "VALOR"),
            (790, "COMPROVATIVO"), (900, "PEDIDO"), (1004, "AÇÕES")]
    for cx, lab in cols:
        s.text(cx, 218, lab, size=9.5, fill=DIM, weight=700, ls=0.8,
               anchor="end" if lab == "AÇÕES" else "start")
    hline(s, 228, 284, 1004)

    rows = [("JP", "João Pinto", "Braço UR5 — Pick & Place", "45,00 €", "comprovativo.pdf", "há 3 h", True),
            ("RS", "Rita Silva", "Sala 1 — Navegação visual", "20,00 €", "mbway.png", "há 6 h", False),
            ("LM", "Luís Matos", "Laboratório — Pick & Place", "15,00 €", "transferencia.pdf", "ontem", False),
            ("AC", "Ana Costa", "Braço UR5 — Pick & Place", "45,00 €", "recibo.jpg", "há 2 d", False)]
    y = 244
    for ini, name, ds, val, proof, when, active in rows:
        if active:
            s.rect(272, y, 744, 96, fill=BLUE, rx=8, op=0.14)
            s.rect(272, y, 3, 96, fill=ORANGE, rx=1.5)
        avatar(s, 298, y + 26, 15, ini, BLUE)
        s.text(322, y + 22, name, size=11.5, fill=TEXT, weight=600)
        s.text(322, y + 38, "investigador", size=9.5, fill=DIM)
        s.text(470, y + 22, clip(ds, 210, 11), size=11, fill=BLUE2, weight=500)
        s.text(470, y + 38, "acesso pago · 1 utilizador", size=9.5, fill=DIM)
        s.text(700, y + 26, val, size=12, fill=TEXT, weight=700)
        icon(s, "file", 790, y + 18, MUTED, 14)
        s.text(810, y + 30, clip(proof, 78, 10), size=10, fill=MUTED)
        s.text(920, y + 30, when, size=10, fill=MUTED)
        btn(s, 872, y + 56, 62, 24, "Validar", "success", 9.5)
        btn(s, 940, y + 56, 64, 24, "Rejeitar", "danger", 9.5)
        hline(s, y + 88, 284, 1004, 0.5)
        y += 104

    s.text(644, 700, "A mostrar 4 de 4 pedidos em validação", size=10, fill=DIM, anchor="middle")

    card(s, 1044, 186, 364, 654, "Comprovativo", "Pedido #P-207 · João Pinto")
    s.rect(1064, 244, 324, 210, fill=INPUT_BG, stroke=BORDER, rx=8)
    s.rect(1076, 256, 300, 186, fill=BLUE, rx=6, op=0.10)
    icon(s, "file", 1216, 330, BLUE2, 24)
    s.text(1226, 354, "comprovativo.pdf", size=10.5, fill=MUTED)
    s.text(1226, 372, "1 página · 240 KB", size=9.5, fill=DIM)
    btn(s, 1064, 466, 156, 32, "Abrir original", "ghost", 10)
    btn(s, 1232, 466, 156, 32, "Descarregar", "ghost", 10)

    hline(s, 1064, 518, 1388)
    s.text(1064, 544, "DADOS DO PEDIDO", size=9.5, fill=DIM, weight=700, ls=1)
    info = [("Dataset", "Braço UR5 — Pick & Place"), ("Contribuidor", "Tomás Melo"),
            ("Valor", "45,00 €"), ("Método", "Transferência bancária"),
            ("Referência", "P-207-2026"), ("Submetido", "há 3 h")]
    y = 570
    for k, v in info:
        s.text(1064, y, k, size=10, fill=DIM)
        s.text(1388, y, clip(v, 190, 10), size=10, fill=TEXT, anchor="end")
        y += 24

    hline(s, 1064, 734, 1388)
    s.text(1064, 760, "NOTA DE DECISÃO (obrigatória)", size=9.5, fill=DIM, weight=700, ls=1)
    s.rect(1064, 770, 324, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(1076, 791, "Comentário de quem validou o acesso…", size=10.5, fill=DIM)
    btn(s, 1064, 814, 156, 34, "Rejeitar", "danger", 10.5)
    btn(s, 1232, 814, 156, 34, "Validar acesso", "success", 10.5)

    footer(s, "15", "Validação de pagamentos", "moderador")
    return s


# --------------------------------------------------------------------------
# 16 - Biblioteca do investigador
# --------------------------------------------------------------------------
def p16():
    s = S("16 Biblioteca do investigador")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="JP")
    sidebar(s, [
        ("CONTA", [("Biblioteca", "download", 12),
                   ("Mensagens", "mail", 1), ("Perfil", "users", None)]),
    ], "Biblioteca")

    page_title(s, "A minha biblioteca", "Datasets que descarregaste ou para os quais tens acesso")
    btn(s, 1268, 88, 140, 34, "Explorar catálogo", "ghost")

    cards = [("Downloads", "37", "+5 este mês", TEXT, GREEN),
             ("Datasets distintos", "12", "3 certificados", TEXT, GREEN),
             ("Acessos ativos", "3", "vitalícios", TEXT, GREEN),
             ("Total gasto", "65,00 €", "2 compras", TEXT, GREEN)]
    for i, (lab, val, d, c, dc) in enumerate(cards):
        statcard(s, 264 + i * 290, 152, 274, 78, lab, val, d, c, dc)

    card(s, 264, 250, 1144, 396, "Datasets na biblioteca", "12 datasets · ordenados por último download")
    s.rect(1180, 268, 130, 28, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    icon(s, "search", 1188, 274, DIM, 14)
    s.text(1208, 286, "Filtrar…", size=10.5, fill=DIM)
    btn(s, 1322, 268, 86, 28, "Ordenar", "ghost", 10)

    cols = [(284, "DATASET"), (600, "VERSÃO"), (700, "TIPO DE ACESSO"), (860, "DESCARREGADO"),
            (1010, "AVALIAÇÃO"), (1370, "AÇÕES")]
    for cx, lab in cols:
        s.text(cx, 322, lab, size=9.5, fill=DIM, weight=700, ls=0.8,
               anchor="end" if lab == "AÇÕES" else "start")
    hline(s, 332)

    rows = [("Corredor ISEP — LiDAR 2026", "Miguel Costa", "v1.2", "público", "há 2 h", 0.67, True),
            ("Armazém — Navegação ROS2", "Miguel Costa", "v1.0", "público", "há 1 d", 0.50, True),
            ("Braço UR5 — Pick & Place", "Tomás Melo", "v2.1", "comprado · 45,00 €", "há 3 d", 0.20, False),
            ("Drone — Voo indoor", "Ana Costa", "v1.0", "pedido aprovado", "há 6 d", 0.00, True),
            ("Sala 1 — Navegação visual", "Rita Silva", "v1.3", "comprado · 20,00 €", "há 9 d", -0.10, False)]
    y = 346
    for name, owner, ver, kind, when, rt, reviewed in rows:
        icon(s, "box", 284, y + 8, BLUE2, 16)
        s.text(308, y + 20, clip(name, 270, 11.5), size=11.5, fill=TEXT, weight=600)
        s.text(308, y + 36, owner, size=9.5, fill=DIM)
        s.text(600, y + 24, ver, size=10.5, fill=MUTED, family=MONO)
        col = GREEN if kind == "público" else ORANGE2
        pill(s, 700, y + 12, kind, col, 20, 9)
        s.text(860, y + 24, when, size=10.5, fill=MUTED)
        rating(s, 1010, y + 14, rt, 9.5, 20)
        btn(s, 1180, y + 10, 96, 26, "Descarregar", "ghost", 9.5)
        if reviewed:
            btn(s, 1284, y + 10, 104, 26, "A minha review", "subtle", 9.5)
        else:
            btn(s, 1284, y + 10, 104, 26, "Avaliar", "primary", 9.5)
        hline(s, y + 48, 284, 1388, 0.5)
        y += 56

    card(s, 264, 666, 740, 194, "Avaliações pendentes", "Datasets que descarregaste e ainda não avaliaste")
    pend = [("Braço UR5 — Pick & Place", "Tomás Melo", "há 3 d"),
            ("Sala 1 — Navegação visual", "Rita Silva", "há 9 d")]
    y = 730
    for name, owner, when in pend:
        s.rect(284, y, 700, 52, fill=INPUT_BG, stroke=BORDER, rx=8)
        icon(s, "star", 300, y + 18, ORANGE2, 16)
        s.text(326, y + 22, clip(name, 300, 11), size=11, fill=TEXT, weight=600)
        s.text(326, y + 38, f"{owner} · descarregado {when}", size=9.5, fill=DIM)
        btn(s, 900, y + 14, 68, 24, "Avaliar", "primary", 9.5)
        y += 60

    card(s, 1020, 666, 388, 194, "Acessos permanentes", None)
    s.rect(1036, 706, 356, 56, fill=INPUT_BG, stroke=BORDER, rx=8)
    icon(s, "check", 1052, 726, GREEN, 16)
    s.text(1078, 730, "Sala 1 — Navegação visual", size=10.5, fill=TEXT, weight=600)
    s.text(1078, 746, "Acesso aprovado · sem data de expiração", size=9.5, fill=GREEN)
    s.text(1036, 792, "Os acessos pagos são vitalícios — não expiram.", size=10, fill=DIM)
    s.text(1036, 810, "Não é necessário renovar nem voltar a pagar.", size=10, fill=DIM)

    footer(s, "16", "Biblioteca do investigador", "investigador")
    return s


# --------------------------------------------------------------------------
# 17 - Notificações
# --------------------------------------------------------------------------
def p17():
    s = S("17 Notificações")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", cta="+ Submeter", initials="MC")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Os meus datasets", "box", 4),
                   ("Mensagens", "mail", 2), ("Pedidos de acesso", "key", 3),
                   ("Perfil", "users", None)]),
    ], "Visão geral")

    page_title(s, "Notificações", "Tudo o que aconteceu nos teus datasets e pedidos")
    btn(s, 1180, 88, 108, 34, "Marcar lidas", "ghost")
    btn(s, 1298, 88, 110, 34, "Preferências", "ghost")

    tabs(s, 264, 152, [("Todas", 7), ("Não lidas", 4), ("Pedidos", 3),
                       ("Mensagens", 2), ("Sistema", 1)])

    card(s, 264, 186, 800, 654)
    groups = [("HOJE", [
        ("key", ORANGE2, "Novo pedido de acesso", "João Pinto pediu acesso a Corredor ISEP — LiDAR 2026", "há 2 h", True),
        ("mail", BLUE2, "Nova mensagem", "Rita Silva respondeu na conversa sobre Armazém — Navegação ROS2", "há 5 h", True),
        ("check", GREEN, "Certificação aprovada", "O dataset Corredor ISEP — LiDAR 2026 foi certificado", "há 8 h", True)]),
        ("ONTEM", [
        ("star", ORANGE2, "Nova avaliação", "Ana Costa avaliou Braço UR5 — Pick & Place como BOM", "ontem", True),
        ("flag", RED, "Report no teu dataset", "Ficheiro corrompido reportado em Corredor ISEP — LiDAR 2026", "ontem", False)]),
        ("ESTA SEMANA", [
        ("key", GREEN, "Pedido aprovado", "O teu pedido a Sala 1 — Navegação visual foi aprovado", "há 3 d", False),
        ("gear", MUTED, "Atualização da plataforma", "Novas regras de certificação entraram em vigor", "há 6 d", False)])]

    y = 210
    for label, items in groups:
        s.text(284, y, label, size=9.5, fill=DIM, weight=700, ls=1.2)
        y += 14
        for ic, col, title, body, when, unread in items:
            if unread:
                s.rect(272, y, 776, 56, fill=BLUE, rx=8, op=0.10)
            s.circle(292, y + 28, 14, fill=col, op=0.14)
            icon(s, ic, 284, y + 20, col, 16)
            s.text(320, y + 24, title, size=11.5, fill=TEXT, weight=600)
            s.text(320, y + 41, clip(body, 560, 10), size=10, fill=MUTED)
            s.text(1032, y + 24, when, size=9.5, fill=DIM, anchor="end")
            if unread:
                s.circle(1032, y + 40, 3.5, fill=ORANGE)
            hline(s, 284, y + 56, 1032, 0.4)
            y += 62
        y += 10

    card(s, 1084, 186, 324, 300, "Resumo", "Últimos 7 dias")
    summary = [("Pedidos de acesso", "3", ORANGE2), ("Mensagens", "2", BLUE2),
               ("Avaliações", "1", ORANGE2), ("Reports", "1", RED)]
    y = 258
    for lab, val, col in summary:
        s.text(1104, y, lab, size=10.5, fill=MUTED)
        s.text(1388, y, val, size=11, fill=col, weight=700, anchor="end")
        y += 30
    hline(s, 1104, 388, 1388)
    s.text(1104, 414, "4 notificações não lidas", size=10.5, fill=ORANGE2, weight=600)
    s.text(1104, 434, "Última atualização há 2 h", size=10, fill=DIM)

    card(s, 1084, 506, 324, 334, "Preferências de alerta", None)
    prefs = [("Novos pedidos de acesso", True), ("Novas mensagens", True),
             ("Avaliações nos meus datasets", True), ("Reports", True),
             ("Resumo semanal por email", False), ("Novidades da plataforma", False)]
    y = 552
    for lab, on in prefs:
        s.text(1104, y + 12, clip(lab, 220, 10.5), size=10.5, fill=TEXT if on else MUTED)
        toggle(s, 1354, y, on, 34, 18)
        y += 44

    footer(s, "17", "Notificações", "todos os roles")
    return s


# --------------------------------------------------------------------------
# 18 - Gestão de tags
# --------------------------------------------------------------------------
def p18():
    s = S("18 Gestão de tags")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AD")
    sidebar(s, [
        ("CONTA", [("Visão geral", "grid", None), ("Utilizadores & permissões", "users", None),
                   ("Tags", "tag", None), ("Auditoria", "file", None),
                   ("Definições", "gear", None)]),
    ], "Tags")

    page_title(s, "Gestão de tags", "Tabela tags + dataset_tags · taxonomia aberta, curada pelo admin")
    btn(s, 1298, 88, 110, 34, "+ Nova tag", "primary")

    cards = [("Tags ativas", "148", "+6 este mês", TEXT, GREEN),
             ("Sem uso", "12", "candidatas a remoção", ORANGE2, ORANGE2),
             ("Associações", "1 942", "dataset_tags", TEXT, GREEN),
             ("Média por dataset", "5,0", "recomendado 3–8", TEXT, GREEN)]
    for i, (lab, val, d, c, dc) in enumerate(cards):
        statcard(s, 264 + i * 290, 152, 274, 78, lab, val, d, c, dc)

    card(s, 264, 250, 760, 590, "Tags", "Ordenadas por número de datasets")
    s.rect(284, 268, 300, 30, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    icon(s, "search", 292, 275, DIM, 14)
    s.text(312, 287, "Pesquisar tag…", size=10.5, fill=DIM)
    s.rect(600, 268, 200, 30, fill=INPUT_BG, stroke=INPUT_BORDER, rx=6)
    s.text(612, 287, "Todas as tags", size=10.5, fill=MUTED)
    s.path("M780 280 L784 284 L788 280", stroke=DIM, sw=1.4)
    btn(s, 940, 268, 64, 30, "Filtrar", "ghost", 10)

    cols = [(284, "TAG"), (520, "DATASETS"), (640, "CRIADA POR"), (800, "ESTADO"), (1004, "AÇÕES")]
    for cx, lab in cols:
        s.text(cx, 322, lab, size=9.5, fill=DIM, weight=700, ls=0.8,
               anchor="end" if lab == "AÇÕES" else "start")
    hline(s, 332, 284, 1004)

    rows = [("lidar", 42, "sistema", "ativa"), ("indoor", 38, "sistema", "ativa"),
            ("ros2", 31, "Miguel Costa", "ativa"), ("odometria", 27, "sistema", "ativa"),
            ("slam", 24, "João Pinto", "ativa"), ("rgbd", 19, "sistema", "ativa"),
            ("manipulacao", 16, "Tomás Melo", "ativa"), ("drone", 11, "Ana Costa", "ativa"),
            ("gps", 8, "Luís Matos", "ativa"), ("legacy_lidar", 0, "sistema", "sem uso")]
    y = 346
    for tag, count, author, st in rows:
        icon(s, "tag", 284, y + 8, BLUE2 if st == "ativa" else DIM, 16)
        s.text(308, y + 20, tag, size=11.5, fill=TEXT if st == "ativa" else MUTED, weight=600)
        s.text(520, y + 20, str(count), size=11, fill=TEXT if count else DIM, weight=600)
        s.text(640, y + 20, author, size=10.5, fill=MUTED)
        pill(s, 800, y + 8, st, GREEN if st == "ativa" else ORANGE2, 20, 9)
        icon(s, "gear", 950, y + 8, MUTED, 16)
        icon(s, "dots", 986, y + 8, MUTED, 16)
        hline(s, 284, y + 40, 1004, 0.5)
        y += 46

    s.text(644, 806, "A mostrar 10 de 148 tags", size=10, fill=DIM, anchor="middle")

    card(s, 1044, 250, 364, 300, "Nova tag", "Criação manual pelo admin")
    inputbox(s, 1064, 330, 324, 38, label="Nome da tag", placeholder="ex.: pointcloud")
    s.text(1064, 392, "Sinónimos", size=10.5, fill=DIM, weight=600, ls=0.4)
    s.rect(1064, 400, 324, 38, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(1076, 423, "Separados por vírgula…", size=10.5, fill=DIM)
    s.text(1064, 460, "Descrição", size=10.5, fill=DIM, weight=600, ls=0.4)
    s.rect(1064, 468, 324, 48, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    s.text(1076, 490, "Uso previsto desta tag…", size=10.5, fill=DIM)
    btn(s, 1064, 524, 324, 30, "Criar tag", "primary", 10.5)

    card(s, 1044, 570, 364, 270, "Sugestões automáticas", "Tags usadas em < 3 datasets")
    sugg = [("pointcloud", 2), ("imu", 2), ("warehouse", 1), ("ur5", 1)]
    y = 626
    for tag, n in sugg:
        s.rect(1064, y, 324, 40, fill=INPUT_BG, stroke=BORDER, rx=8)
        icon(s, "tag", 1078, y + 12, ORANGE2, 16)
        s.text(1102, y + 25, tag, size=10.5, fill=TEXT, weight=600)
        s.text(1240, y + 25, f"{n} datasets", size=9.5, fill=DIM)
        btn(s, 1300, y + 8, 76, 24, "Promover", "ghost", 9)
        y += 48
    s.text(1064, 822, "Promover fixa a tag na taxonomia oficial.", size=9.5, fill=DIM)

    footer(s, "18", "Gestão de tags", "admin")
    return s


# --------------------------------------------------------------------------
# 19 - Perfil público do contribuidor
# --------------------------------------------------------------------------
def p19():
    s = S("19 Perfil público do contribuidor")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="JP")

    s.rect(0, 60, 1440, 150, fill=PANEL)
    s.line(0, 210, 1440, 210, BORDER)
    avatar(s, 96, 150, 44, "MC", BLUE)
    s.text(160, 132, "Miguel Costa", size=24, weight=700)
    s.text(160, 156, "@miguel.costa · ISEP — Instituto Superior de Engenharia do Porto", size=12, fill=MUTED)
    pill(s, 160, 168, "contribuidor", ORANGE2, 22, 9.5)
    pill(s, 268, 168, "verificado", GREEN, 22, 9.5)
    pill(s, 356, 168, "moderador", GREEN, 22, 9.5)
    s.text(160, 200, "Robótica móvel, SLAM e aquisição de dados com LiDAR. 4 datasets publicados.", size=11, fill=DIM)

    btn(s, 1120, 120, 130, 36, "Enviar mensagem", "ghost", 10.5)
    s.text(1388, 176, "Membro desde set 2025", size=10, fill=DIM, anchor="end")

    stats = [("Datasets", "4"), ("Downloads", "1 284"), ("Avaliação média", "0,34"),
             ("Certificados", "2"), ("Reviews escritas", "9")]
    x = 40
    for lab, val in stats:
        s.text(x, 250, val, size=20, fill=TEXT, weight=700)
        s.text(x, 268, lab, size=10, fill=DIM)
        x += 200

    tabs(s, 40, 300, [("Datasets", 4), ("Reviews", 9), ("Certificações", 2), ("Sobre", None)])

    cards = [("Corredor ISEP — LiDAR 2026", "v1.2 · 12 sensores", "842", 0.67, True),
             ("Armazém — Navegação ROS2", "v1.0 · 8 sensores", "318", 0.50, True),
             ("Braço UR5 — Pick & Place", "v2.1 · 6 sensores", "96", 0.20, False),
             ("Drone — Voo indoor", "v1.0 · 5 sensores", "28", 0.00, False)]
    for i, (name, meta, dl, rt, cert) in enumerate(cards):
        x = 40 + (i % 2) * 500
        y = 340 + (i // 2) * 190
        s.rect(x, y, 480, 170, fill=PANEL, stroke=BORDER, rx=12)
        s.rect(x + 20, y + 20, 44, 44, fill=BLUE, rx=8, op=0.18)
        icon(s, "box", x + 34, y + 34, BLUE2, 16)
        s.text(x + 78, y + 40, clip(name, 300, 12.5), size=12.5, fill=TEXT, weight=600)
        s.text(x + 78, y + 58, meta, size=10, fill=DIM)
        if cert:
            pill(s, x + 78, y + 68, "certificado", GREEN, 20, 9)
        s.text(x + 20, y + 100, clip("Aquisições em ambiente controlado com ground truth de odometria.", 420, 10.5),
               size=10.5, fill=MUTED)
        icon(s, "download", x + 20, y + 122, DIM, 14)
        s.text(x + 40, y + 134, dl, size=10.5, fill=TEXT, weight=600)
        rating(s, x + 100, y + 124, rt, 9, 18)
        s.text(x + 460, y + 134, "Ver ficha", size=10, fill=BLUE2, weight=600, anchor="end")
        x2 = x + 20
        for t in ["lidar", "indoor"]:
            x2 += pill(s, x2, y + 144, t, BLUE2, 18, 8.5) + 6

    card(s, 1040, 340, 360, 360, "Reviews recentes", "9 avaliações escritas")
    revs = [("Corredor ISEP — LiDAR 2026", 0.67, "Dados muito limpos, timestamps", "consistentes em todas as runs."),
            ("Armazém — Navegação ROS2", 0.50, "Bom para benchmark, falta", "variedade de rotas."),
            ("Braço UR5 — Pick & Place", 0.20, "Logs completos mas o CSV", "tem 2 GB.")]
    y = 396
    for ds, rt, l1, l2 in revs:
        s.rect(1056, y, 328, 88, fill=INPUT_BG, stroke=BORDER, rx=8)
        s.text(1070, y + 22, clip(ds, 230, 10.5), size=10.5, fill=BLUE2, weight=600)
        rating(s, 1300, y + 12, rt, 8.5, 18)
        s.text(1070, y + 44, l1, size=10, fill=MUTED)
        s.text(1070, y + 60, l2, size=10, fill=MUTED)
        s.text(1070, y + 78, "há 3 semanas", size=9, fill=DIM)
        y += 96

    card(s, 1040, 716, 360, 144, "Certificações", None)
    s.rect(1056, 748, 328, 44, fill=INPUT_BG, stroke=BORDER, rx=8)
    icon(s, "check", 1070, 762, GREEN, 16)
    s.text(1094, 770, "Corredor ISEP — LiDAR 2026", size=10.5, fill=TEXT, weight=600)
    s.text(1094, 786, "Aprovada · 12/11/2025", size=9.5, fill=DIM)
    s.rect(1056, 800, 328, 44, fill=INPUT_BG, stroke=BORDER, rx=8)
    icon(s, "check", 1070, 814, GREEN, 16)
    s.text(1094, 822, "Armazém — Navegação ROS2", size=10.5, fill=TEXT, weight=600)
    s.text(1094, 838, "Aprovada · 03/10/2025", size=9.5, fill=DIM)

    footer(s, "19", "Perfil público do contribuidor", "visitante / investigador")
    return s


# --------------------------------------------------------------------------
# 20 - Estados vazios e erro
# --------------------------------------------------------------------------
def p20():
    s = S("20 Estados vazios e erro")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="JP")

    s.text(40, 104, "Estados vazios, erro e permissões", size=26, weight=700)
    s.text(40, 126, "Variações de ecrã para o mapa de navegação", size=12.5, fill=MUTED)

    # 404
    s.rect(40, 160, 660, 340, fill=PANEL, stroke=BORDER, rx=12)
    s.text(370, 236, "404", size=56, fill=BLUE, weight=700, anchor="middle", op=0.35)
    s.text(370, 282, "Página não encontrada", size=17, fill=TEXT, weight=700, anchor="middle")
    s.text(370, 306, "O dataset ou a página que procuras pode ter sido removido,", size=11, fill=MUTED, anchor="middle")
    s.text(370, 322, "despublicado ou nunca existiu.", size=11, fill=MUTED, anchor="middle")
    btn(s, 250, 348, 120, 36, "Ir para o catálogo", "primary", 10.5)
    btn(s, 382, 348, 120, 36, "Pesquisar", "ghost", 10.5)
    s.text(370, 424, "Código de erro: ARG-404 · ref. 8f2c1a", size=9.5, fill=DIM, anchor="middle", family=MONO)
    s.text(60, 186, "404 — recurso inexistente", size=10, fill=DIM, weight=700, ls=1)

    # sem resultados
    s.rect(740, 160, 660, 340, fill=PANEL, stroke=BORDER, rx=12)
    s.text(760, 186, "PESQUISA SEM RESULTADOS", size=10, fill=DIM, weight=700, ls=1)
    icon(s, "search", 1054, 226, DIM, 32)
    s.text(1070, 288, "Sem resultados para “lidar 3d outdoor”", size=15, fill=TEXT, weight=700, anchor="middle")
    s.text(1070, 312, "Tenta remover filtros ou usar termos mais gerais.", size=11, fill=MUTED, anchor="middle")
    s.rect(880, 336, 380, 34, fill=INPUT_BG, stroke=INPUT_BORDER, rx=8)
    icon(s, "search", 890, 344, DIM, 14)
    s.text(910, 358, "lidar 3d outdoor", size=11, fill=TEXT)
    s.text(1248, 358, "Limpar", size=10, fill=BLUE2, weight=600, anchor="end")
    s.text(1070, 400, "Sugestões:", size=10, fill=DIM, anchor="middle")
    x = 900
    for t in ["lidar", "outdoor", "3d"]:
        x += pill(s, x, 412, t, BLUE2, 22, 9.5) + 8
    s.text(1070, 462, "0 datasets · 0 utilizadores · 0 tags", size=9.5, fill=DIM, anchor="middle")

    # acesso negado
    s.rect(40, 520, 660, 340, fill=PANEL, stroke=BORDER, rx=12)
    s.text(60, 546, "ACESSO RESTRITO", size=10, fill=DIM, weight=700, ls=1)
    icon(s, "lock", 354, 586, ORANGE2, 32)
    s.text(370, 648, "Este dataset é privado", size=15, fill=TEXT, weight=700, anchor="middle")
    s.text(370, 672, "Precisas de um pedido de acesso aprovado pelo contribuidor.", size=11, fill=MUTED, anchor="middle")
    s.rect(120, 696, 500, 56, fill=INPUT_BG, stroke=BORDER, rx=8)
    icon(s, "box", 136, 712, BLUE2, 16)
    s.text(160, 720, "Braço UR5 — Pick & Place", size=11, fill=TEXT, weight=600)
    s.text(160, 736, "Tomás Melo · privado · 45,00 €", size=9.5, fill=DIM)
    btn(s, 250, 772, 240, 36, "Pedir acesso", "primary", 10.5)
    s.text(370, 830, "O teu pedido anterior foi rejeitado em 12/11/2025.", size=9.5, fill=DIM, anchor="middle")

    # conta suspensa
    s.rect(740, 520, 660, 340, fill=PANEL, stroke=BORDER, rx=12)
    s.text(760, 546, "CONTA SUSPENSA", size=10, fill=DIM, weight=700, ls=1)
    icon(s, "alert", 1054, 586, RED, 32)
    s.text(1070, 648, "A tua conta está suspensa", size=15, fill=TEXT, weight=700, anchor="middle")
    s.text(1070, 672, "Não podes submeter datasets nem enviar mensagens.", size=11, fill=MUTED, anchor="middle")
    s.rect(820, 696, 500, 56, fill=RED, stroke=RED, rx=8, op=0.10)
    s.rect(820, 696, 500, 56, fill="none", stroke=RED, rx=8, op=0.35)
    s.text(836, 718, "Motivo: violação das regras de conduta (report #R-1041)", size=10, fill=RED)
    s.text(836, 736, "Decidido por Ana Costa · 14/12/2025", size=9.5, fill=DIM)
    btn(s, 880, 772, 180, 36, "Contactar suporte", "ghost", 10.5)
    btn(s, 1072, 772, 180, 36, "Apelar decisão", "primary", 10.5)
    s.text(1070, 830, "Resposta típica em 3 dias úteis.", size=9.5, fill=DIM, anchor="middle")

    footer(s, "20", "Estados vazios e erro", "todos os roles")
    return s


# --------------------------------------------------------------------------
# 21 - Definições de conta
# --------------------------------------------------------------------------
def p21():
    s = S("21 Definições de conta")
    s.rect(0, 0, 1440, 900, fill=BG)
    topbar(s, NAV, "Datasets", initials="AD", account_entry=False)
    sidebar(s, [
        ("CONTA", [("Definições", "gear", None)]),
    ], "Definições")

    page_title(s, "Definições de conta", "Segurança, privacidade e preferências da conta")
    tabs(s, 264, 152, [("Perfil", None), ("Segurança", None), ("Privacidade", None),
                       ("Notificações", None), ("Sessões", None)], 1)

    card(s, 264, 186, 760, 310, "Alterar password", "Recomendado a cada 6 meses")
    inputbox(s, 288, 266, 340, 40, label="Password atual", placeholder="••••••••••")
    inputbox(s, 648, 266, 340, 40, label="Nova password", placeholder="••••••••••")
    s.rect(288, 330, 700, 6, fill=BORDER, rx=3)
    s.rect(288, 330, 520, 6, fill=GREEN, rx=3, op=0.85)
    s.text(288, 352, "Forte — 14 caracteres, maiúsculas, números e símbolos", size=9.5, fill=GREEN)
    inputbox(s, 288, 386, 340, 40, label="Confirmar nova password", placeholder="••••••••••")
    btn(s, 288, 442, 160, 34, "Guardar password", "primary", 10.5)
    s.text(464, 462, "Última alteração há 4 meses", size=9.5, fill=DIM)

    card(s, 264, 516, 760, 190, "Autenticação em dois passos", "Protege a conta mesmo com a password comprometida")
    s.rect(288, 574, 700, 56, fill=INPUT_BG, stroke=BORDER, rx=8)
    icon(s, "shield", 304, 592, GREEN, 16)
    s.text(330, 600, "Aplicação autenticadora (TOTP)", size=11, fill=TEXT, weight=600)
    s.text(330, 616, "Configurada em 02/11/2025 · códigos de recuperação gerados", size=9.5, fill=DIM)
    pill(s, 900, 590, "ativo", GREEN, 20, 9)
    btn(s, 288, 646, 150, 32, "Ver códigos", "ghost", 10)
    btn(s, 450, 646, 150, 32, "Desativar 2FA", "danger", 10)

    card(s, 264, 726, 760, 134, "Zona de perigo", None)
    s.text(288, 776, "Apagar a conta remove permanentemente reviews e mensagens.", size=10.5, fill=MUTED)
    s.text(288, 794, "Os datasets publicados não são apagados (RN-19). Para os remover,", size=10.5, fill=MUTED)
    s.text(288, 812, "contacta test@datasets.com diretamente.", size=10.5, fill=ORANGE2)
    btn(s, 288, 826, 170, 30, "Apagar conta", "danger", 10)

    card(s, 1044, 186, 364, 300, "Sessões ativas", "3 dispositivos")
    sessions = [("Este dispositivo", "Linux · Firefox · Porto", "agora", True),
                ("MacBook Pro", "macOS · Safari · Lisboa", "há 2 h", False),
                ("Telemóvel", "Android · Chrome · Porto", "há 1 d", False)]
    y = 244
    for dev, meta, when, cur in sessions:
        s.rect(1064, y, 324, 62, fill=INPUT_BG, stroke=BORDER, rx=8)
        icon(s, "lock" if cur else "gear", 1078, y + 22, GREEN if cur else DIM, 16)
        s.text(1102, y + 24, dev, size=10.5, fill=TEXT, weight=600)
        s.text(1102, y + 40, clip(meta, 200, 9.5), size=9.5, fill=DIM)
        s.text(1376, y + 24, when, size=9, fill=DIM, anchor="end")
        if not cur:
            s.text(1376, y + 44, "Terminar", size=9.5, fill=RED, weight=600, anchor="end")
        y += 70
    btn(s, 1064, 452, 324, 30, "Terminar todas as outras sessões", "ghost", 10)

    card(s, 1044, 506, 364, 200, "Privacidade do perfil", None)
    prefs = [("Perfil visível publicamente", True), ("Mostrar email na ficha", False),
             ("Mostrar downloads no perfil", True)]
    y = 556
    for lab, on in prefs:
        s.text(1064, y + 12, clip(lab, 240, 10.5), size=10.5, fill=TEXT if on else MUTED)
        toggle(s, 1354, y, on, 34, 18)
        y += 44

    card(s, 1044, 726, 364, 134, "Dados e exportação", None)
    s.text(1064, 776, "Exporta o teu histórico em CSV ou JSON.", size=10.5, fill=MUTED)
    btn(s, 1064, 796, 150, 32, "Exportar dados", "ghost", 10)
    btn(s, 1226, 796, 162, 32, "Pedir cópia RGPD", "ghost", 10)

    footer(s, "21", "Definições de conta", "investigador")
    return s


# Nome do ficheiro = NN_<role>_<pagina>, onde <role> e o perfil a que a pagina
# se destina: admin, contribuidor, investigador, moderador, visitante ou generico.
PAGES = [("03_visitante_login_signup", p03),
         ("06_contribuidor_dashboard_contribuidor", p06),
         ("22_contribuidor_os_meus_datasets", p06_datasets),
         ("07_contribuidor_submeter_dataset", p07),
         ("08_contribuidor_mensagens", p08),
         ("09_contribuidor_pedidos_acesso", p09),
         ("10_admin_dashboard", p10),
         ("11_admin_utilizadores_permissoes", p11),
         ("12_moderador_moderacao_reports", p12),
         ("13_moderador_certificacoes", p13),
         ("14_generico_rankings", p14),
         ("15_moderador_validacao_pagamentos", p15),
         ("16_investigador_biblioteca", p16),
         ("17_generico_notificacoes", p17),
         ("18_admin_gestao_tags", p18),
         ("19_generico_perfil_publico", p19),
         ("20_generico_estados_vazios", p20),
         ("21_investigador_definicoes_conta", p21)]


def main():
    make_png = "--png" in sys.argv
    for name, fn in PAGES:
        svg = fn().render()
        path = os.path.join(OUT_DIR, name + ".svg")
        with open(path, "w", encoding="utf-8") as f:
            f.write(svg)
        print("wrote", name + ".svg")
        if make_png:
            try:
                import cairosvg
            except ImportError:
                print("  (cairosvg nao instalado — .png ignorado)")
                make_png = False
                continue
            cairosvg.svg2png(url=path, write_to=os.path.join(OUT_DIR, name + ".png"),
                             output_width=1440, output_height=900)
            print("wrote", name + ".png")


if __name__ == "__main__":
    main()
