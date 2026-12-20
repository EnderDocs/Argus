#!/usr/bin/env python3
"""Gerador do mapa de navegação do website Argus (SVG 1600x1230).

Uso:
    python3 generate_navigation_map.py

Produz navigation_map.svg a partir das rotas definidas em frontend/src/App.tsx.
"""
import html

import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "navigation_map.svg")

BG = "#f8fafc"
PANEL = "#ffffff"
BORDER = "#cbd5e1"
CHROME = "#f1f5f9"
TEXT = "#0f172a"
SUBTEXT = "#334155"
MUTED = "#475569"
DIM = "#64748b"
BLUE = "#3b82f6"
BLUE_FILL = "#eff6ff"
BLUE_DARK = "#1d4ed8"
VIOLET = "#a855f7"
VIOLET_FILL = "#faf5ff"
VIOLET_DARK = "#7e22ce"
GREEN = "#10b981"
GREEN_FILL = "#ecfdf5"
GREEN_DARK = "#047857"
AMBER = "#f59e0b"
AMBER_FILL = "#fffbeb"
AMBER_DARK = "#b45309"
PURPLE = "#8b5cf6"
PURPLE_FILL = "#f5f3ff"
PURPLE_DARK = "#6d28d9"
RED = "#ef4444"
RED_FILL = "#fef2f2"
RED_DARK = "#b91c1c"
GRAY = "#94a3b8"
GRAY_FILL = "#f8fafc"
TEAL = "#0ea5e9"
TEAL_FILL = "#f0f9ff"
TEAL_DARK = "#0369a1"

FONT = "Inter, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif"
MONO = "'JetBrains Mono', 'SF Mono', Consolas, monospace"


def esc(s):
    return html.escape(str(s), quote=True)


def tw(s, size, weight=400, mono=False):
    if mono:
        return len(s) * size * 0.6
    f = 0.58 if weight >= 600 else 0.53
    return len(s) * size * f


def clip(s, maxw, size, weight=400, mono=False):
    if tw(s, size, weight, mono) <= maxw:
        return s
    out = s
    while out and tw(out + "…", size, weight, mono) > maxw:
        out = out[:-1]
    return out + "…"


class S:
    def __init__(self):
        self.p = []

    def add(self, x):
        self.p.append(x)

    def rect(self, x, y, w, h, fill="none", stroke="none", rx=0, sw=1, op=1, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ''
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" '
                 f'stroke="{stroke}" stroke-width="{sw}" opacity="{op}"{d}/>')

    def line(self, x1, y1, x2, y2, stroke=BORDER, sw=1, op=1, dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ''
        self.add(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{stroke}" '
                 f'stroke-width="{sw}" opacity="{op}"{d}/>')

    def path(self, d, fill="none", stroke="none", sw=1, op=1, dash=None, marker_end=None, marker_start=None):
        da = f' stroke-dasharray="{dash}"' if dash else ''
        me = f' marker-end="url(#{marker_end})"' if marker_end else ''
        ms = f' marker-start="url(#{marker_start})"' if marker_start else ''
        self.add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" '
                 f'opacity="{op}" stroke-linecap="round" stroke-linejoin="round"{da}{me}{ms}/>')

    def circle(self, cx, cy, r, fill="none", stroke="none", sw=1, op=1):
        self.add(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{stroke}" '
                 f'stroke-width="{sw}" opacity="{op}"/>')

    def text(self, x, y, s, size=12, fill=TEXT, weight=400, anchor="start",
             family=FONT, op=1, ls=None):
        l = f' letter-spacing="{ls}"' if ls else ''
        self.add(f'<text x="{x}" y="{y}" font-family="{family}" font-size="{size}" fill="{fill}" '
                 f'font-weight="{weight}" text-anchor="{anchor}" opacity="{op}"{l}>{esc(s)}</text>')

    def rot_text(self, x, y, s, size=8, fill=MUTED, weight=600):
        self.add(f'<text x="{x}" y="{y}" font-family="{FONT}" font-size="{size}" fill="{fill}" '
                 f'font-weight="{weight}" text-anchor="middle" transform="rotate(-90 {x} {y})">{esc(s)}</text>')

    def render(self):
        head = ('<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="1230" '
                'viewBox="0 0 1600 1230">\n'
                '<title>Argus — Mapa de Navegação do Website</title>\n'
                '<desc>Mapa de navegação da SPA Argus: barra superior, painel lateral, rotas públicas, autenticação, área autenticada, contribuidor, moderador e administrador.</desc>\n'
                '<defs>\n'
                '  <marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">\n'
                '    <path d="M 0 1 L 10 5 L 0 9 z" fill="#64748b"/>\n'
                '  </marker>\n'
                '  <marker id="arr-dash" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">\n'
                '    <path d="M 0 1 L 10 5 L 0 9 z" fill="#94a3b8"/>\n'
                '  </marker>\n'
                '</defs>\n')
        return head + "\n".join(self.p) + "\n</svg>\n"


def label(s, x, y, text, anchor="middle", size=8.5, color=MUTED, bg="#ffffff"):
    w = tw(text, size, 600) + 8
    if anchor == "middle":
        rx = x - w / 2
    elif anchor == "end":
        rx = x - w
    else:
        rx = x
    s.rect(rx, y - size + 1, w, size + 4, fill=bg, stroke="none", rx=2)
    s.text(x, y, text, size=size, fill=color, weight=600, anchor=anchor)


def node(s, x, y, w, h, title, route, note, color, fill,
         title_size=12, route_size=10, note_size=9, pad=14):
    s.rect(x, y, w, h, fill=fill, stroke=color, rx=8, sw=1.5)
    s.rect(x, y, 4, h, fill=color, rx=2)
    s.text(x + pad, y + 22, clip(title, w - pad - 8, title_size, 700), size=title_size, fill=TEXT, weight=700)
    s.text(x + pad, y + 40, clip(route, w - pad - 8, route_size, 400, mono=True), size=route_size, fill=MUTED, family=MONO)
    s.text(x + pad, y + 57, clip(note, w - pad - 8, note_size, 400), size=note_size, fill=DIM)


def zone(s, x, y, w, h, title, color):
    s.rect(x, y, w, h, fill=PANEL, stroke=color, rx=10, sw=1.5)
    s.text(x + 16, y + 24, title, size=11, fill=color, weight=700, ls=0.5)


def band(s, x, y, w, h, title):
    s.rect(x, y, w, h, fill=CHROME, stroke=BORDER, rx=10, sw=1.5)
    s.text(x + 16, y + 22, title, size=11, fill=SUBTEXT, weight=700, ls=0.5)


def chip(s, x, y, w, h, lab, target, color):
    s.rect(x, y, w, h, fill="#ffffff", stroke=BORDER, rx=6, sw=1)
    s.rect(x, y, 3, h, fill=color, rx=1.5)
    s.text(x + 10, y + 17, clip(lab, w - 16, 10, 700), size=10, fill=TEXT, weight=700)
    s.text(x + 10, y + 32, clip(target, w - 16, 8, 400, mono=True), size=8, fill=MUTED, family=MONO)


def group_pill(s, x, y, lab, color, fill):
    w = tw(lab, 8, 700) + 14
    s.rect(x, y, w, 20, fill=fill, stroke=color, rx=10, sw=1, op=0.9)
    s.text(x + w / 2, y + 13.5, lab, size=8, fill=color, weight=700, anchor="middle")
    return w


def legend_chip(s, x, y, lab, color, fill):
    w = tw(lab, 9, 600) + 16
    s.rect(x, y, w, 20, fill=fill, stroke=color, rx=10, sw=1)
    s.text(x + w / 2, y + 13.5, lab, size=9, fill=color, weight=600, anchor="middle")
    return w


def main():
    s = S()
    s.rect(0, 0, 1600, 1230, fill=BG)

    # Header
    s.text(40, 46, "Argus — Mapa de Navegação do Website", size=24, fill=TEXT, weight=700)
    s.text(40, 70, "Rotas da SPA (React Router) · barra superior, painel lateral e ligações entre páginas · ModSI — ISEP 2026/27",
           size=12.5, fill=MUTED)

    # Legend
    s.rect(980, 22, 580, 60, fill=PANEL, stroke=BORDER, rx=10, sw=1)
    x = 992
    for lab, col, fill in [
        ("Público", BLUE, BLUE_FILL),
        ("Autenticação", VIOLET, VIOLET_FILL),
        ("Investigador", GREEN, GREEN_FILL),
        ("Contribuidor", AMBER, AMBER_FILL),
        ("Moderador", PURPLE, PURPLE_FILL),
        ("Administrador", RED, RED_FILL),
        ("404", GRAY, GRAY_FILL),
    ]:
        x += legend_chip(s, x, 30, lab, col, fill) + 6
    s.line(992, 64, 1016, 64, stroke=MUTED, sw=1.6)
    s.text(1022, 67, "hierarquia / navegação", size=8.5, fill=MUTED)
    s.line(1150, 64, 1174, 64, stroke=GRAY, sw=1.4, dash="5 4")
    s.text(1180, 67, "ligação contextual", size=8.5, fill=MUTED)

    # Topbar band
    band(s, 37, 100, 1526, 140, "BARRA SUPERIOR — global (exceto /login)")
    x = 53
    y = 132
    items1 = [
        ("Marca Argus", "→ / · /admin · /contributor · /library", 210, BLUE),
        ("Pesquisa global", "→ /?q=… (Ctrl K)", 150, BLUE),
        ("Datasets", "→ /", 80, BLUE),
        ("Rankings", "→ /rankings", 90, BLUE),
        ("Sobre", "→ /about", 80, BLUE),
        ("PT/EN · Tema", "preferência local", 120, GRAY),
    ]
    for lab, target, w, col in items1:
        chip(s, x, y, w, 44, lab, target, col)
        x += w + 10
    s.text(850, 150, "A marca aponta para a área inicial do role:", size=8.5, fill=DIM, weight=600)
    s.text(850, 164, "/ (visitante) · /admin (admin/mod) · /contributor (contribuidor) · /library (investigador)",
           size=8.5, fill=DIM)

    y = 184
    gp = group_pill(s, 53, 196, "VISITANTE", BLUE_DARK, "#dbeafe")
    x = 53 + gp + 10
    for lab, target, w, col in [
        ("Entrar", "→ /login/", 80, BLUE),
        ("Criar conta", "→ /login/?mode=signup", 130, BLUE),
    ]:
        chip(s, x, y, w, 44, lab, target, col)
        x += w + 10
    gp2 = group_pill(s, x + 10, 196, "SESSÃO INICIADA", GREEN_DARK, "#dcfce7")
    x = x + 10 + gp2 + 10
    for lab, target, w, col in [
        ("+ Submeter", "→ /upload (contribuidor)", 140, AMBER),
        ("Notificações", "→ /notifications", 120, BLUE),
        ("Avatar", "→ /settings", 90, BLUE),
        ("Sair", "→ /accounts/logout/?next=/login/", 210, GRAY),
    ]:
        chip(s, x, y, w, 44, lab, target, col)
        x += w + 10
    s.text(1060, 200, "Ações de sessão: sino → /notifications · avatar → /settings", size=8.5, fill=DIM)
    s.text(1060, 214, "+ Submeter só para contribuidores · Sair termina a sessão Django", size=8.5, fill=DIM)

    # Sidebar band
    band(s, 37, 252, 1526, 160, "PAINEL LATERAL — sessão iniciada (oculto em /, /rankings, /about, /datasets/:id e /login)")
    x = 53
    y = 284
    items_s1 = [
        ("Visão geral", "→ /admin · /contributor", 150, BLUE),
        ("Os meus datasets", "→ /contributor/datasets", 150, AMBER),
        ("Os meus rascunhos", "→ /contributor/drafts", 150, AMBER),
        ("Pedidos de acesso", "→ /contributor/access-requests", 170, AMBER),
        ("Biblioteca", "→ /library", 110, GREEN),
        ("Mensagens", "→ /messages", 110, TEAL),
        ("Perfil / Definições", "→ /settings", 130, BLUE),
    ]
    for lab, target, w, col in items_s1:
        chip(s, x, y, w, 44, lab, target, col)
        x += w + 10
    s.text(1100, 304, "Cor do item = role que vê o item.", size=8.5, fill=DIM, weight=600)
    s.text(1100, 318, "Itens combinados conforme todos os roles.", size=8.5, fill=DIM)

    x = 53
    y = 336
    items_s2 = [
        ("Utilizadores & permissões", "→ /admin/users", 170, RED),
        ("Tags", "→ /admin/tags", 100, RED),
        ("Auditoria", "→ /admin/audit", 110, RED),
        ("Reports", "→ /moderation", 110, PURPLE),
        ("Certificações", "→ /moderation/certifications", 170, PURPLE),
        ("Pagamentos", "→ /moderation/payments", 150, PURPLE),
    ]
    for lab, target, w, col in items_s2:
        chip(s, x, y, w, 44, lab, target, col)
        x += w + 10
    s.text(930, 356, "Roles acumuláveis: um utilizador pode ter Contribuidor + Investigador, etc.", size=8.5, fill=DIM)
    s.text(53, 398, "O painel lateral não aparece nas páginas públicas do topo nem em /login.", size=8.5, fill=DIM)

    # Main map zones
    zone(s, 47, 426, 280, 660, "PÚBLICO / VISITANTE · sem sessão", BLUE_DARK)
    zone(s, 357, 426, 210, 660, "AUTENTICAÇÃO · gateway", VIOLET_DARK)
    zone(s, 597, 426, 240, 660, "AUTENTICADO · todos os roles", TEAL_DARK)
    zone(s, 867, 426, 270, 660, "CONTRIBUIDOR · role contribuidor", AMBER_DARK)
    zone(s, 1167, 426, 386, 660, "BACK-OFFICE · moderador + admin", SUBTEXT)

    # Public nodes
    px, pw = 63, 248
    node(s, px, 466, pw, 68, "Catálogo & Pesquisa", "/", "WF 01 · filtros, ordenação, paginação", BLUE, BLUE_FILL)
    node(s, px, 546, pw, 68, "Ficha do Dataset", "/datasets/:id", "WF 02 · preview, sensores, reviews, versões", BLUE, BLUE_FILL)
    node(s, px, 626, pw, 68, "Perfil Público", "/contributors/:id", "WF 19 · datasets, reviews, certificações", BLUE, BLUE_FILL)
    node(s, px, 706, pw, 68, "Rankings & Métricas", "/rankings", "WF 14 · downloads, avaliação, contribuidores", BLUE, BLUE_FILL)
    node(s, px, 786, pw, 68, "Sobre o Argus", "/about", "certificação vs avaliação da comunidade", BLUE, BLUE_FILL)
    node(s, px, 866, pw, 68, "404 — Página não encontrada", "*", "fallback para rotas inexistentes", GRAY, GRAY_FILL)

    s.rect(px, 950, pw, 110, fill="#f8fafc", stroke=BORDER, rx=8, sw=1)
    s.text(px + 10, 970, "Páginas públicas do topo", size=9.5, fill=SUBTEXT, weight=700)
    for i, line in enumerate([
        "/, /rankings, /about, /datasets/:id",
        "não mostram painel lateral.",
        "/contributors/:id mostra o painel",
        "lateral se houver sessão iniciada.",
        "/login não mostra topbar nem painel.",
    ]):
        s.text(px + 10, 988 + i * 15, line, size=8.5, fill=DIM)

    # Auth nodes
    ax, aw = 373, 178
    node(s, ax, 466, aw, 68, "Entrar / Criar Conta", "/login", "WF 03 · e-mail, OAuth", VIOLET, VIOLET_FILL,
         title_size=11.5, route_size=9.5, note_size=8.5, pad=12)

    s.rect(ax, 550, aw, 290, fill="#faf5ff", stroke="#e9d5ff", rx=8, sw=1)
    s.text(ax + 10, 570, "Fluxos de autenticação", size=9.5, fill=VIOLET_DARK, weight=700)
    rows = [
        ("Entrar (modo login)", "→ /login"),
        ("Criar conta (modo signup)", "→ /login/?mode=signup"),
        ("GitHub OAuth", "→ /accounts/github/login/"),
        ("Google OAuth", "→ /accounts/google/login/"),
        ("Recuperar password", "POST /api/v1/users/password-reset"),
        ("Sair", "→ /accounts/logout/?next=/login/"),
        ("Alterar password", "→ /accounts/password/change/"),
    ]
    ry = 580
    for i, (lab, target) in enumerate(rows):
        s.text(ax + 10, ry + 13, lab, size=8.5, fill=TEXT, weight=600)
        s.text(ax + 10, ry + 27, clip(target, aw - 20, 7.5, 400, mono=True), size=7.5, fill=MUTED, family=MONO)
        if i < len(rows) - 1:
            s.line(ax + 10, ry + 34, ax + aw - 10, ry + 34, stroke="#e9d5ff", sw=1)
        ry += 34

    s.rect(ax, 856, aw, 80, fill="#f8fafc", stroke=BORDER, rx=8, sw=1)
    s.text(ax + 10, 874, "Após login: next ou /", size=8.5, fill=SUBTEXT, weight=700)
    s.text(ax + 10, 890, "(LOGIN_REDIRECT_URL).", size=8.5, fill=DIM)
    s.text(ax + 10, 906, "Novo utilizador recebe papel", size=8.5, fill=DIM)
    s.text(ax + 10, 922, "investigador.", size=8.5, fill=DIM)

    node(s, ax, 952, aw, 60, "Django Admin", "/admin/", "fora da SPA", GRAY, GRAY_FILL,
         title_size=10.5, route_size=9, note_size=8, pad=12)

    # Authenticated nodes
    tx, tw_ = 613, 208
    node(s, tx, 466, tw_, 68, "Notificações", "/notifications", "WF 17 · UNION derivado de eventos", BLUE, BLUE_FILL)
    node(s, tx, 546, tw_, 68, "Definições de Conta", "/settings", "WF 21 · perfil, segurança, sessões", BLUE, BLUE_FILL)
    node(s, tx, 626, tw_, 68, "Mensagens", "/messages", "WF 08 · user-to-user + dataset contexto", AMBER, AMBER_FILL)
    node(s, tx, 706, tw_, 68, "Biblioteca", "/library", "WF 16 · downloads e acessos vitalícios", GREEN, GREEN_FILL)

    s.rect(tx, 790, tw_, 140, fill="#f8fafc", stroke=BORDER, rx=8, sw=1)
    s.text(tx + 10, 810, "Acesso por role", size=9.5, fill=SUBTEXT, weight=700)
    for i, line in enumerate([
        "Todos: /notifications, /settings",
        "Investigador: /library",
        "Investigador ou contribuidor: /messages",
        "Contribuidor: /contributor/*, /upload",
        "Moderador: /moderation/*",
        "Admin: /admin/*",
        "Roles acumuláveis (ex.: investigador + contribuidor).",
    ]):
        s.text(tx + 10, 828 + i * 15, line, size=8.5, fill=DIM)

    # Contributor nodes
    cx, cw = 883, 238
    node(s, cx, 466, cw, 68, "Visão geral", "/contributor", "WF 06 · KPIs, downloads, pedidos", AMBER, AMBER_FILL)
    node(s, cx, 546, cw, 68, "Os meus datasets", "/contributor/datasets", "WF 22 · estado, versões, nova versão", AMBER, AMBER_FILL)
    node(s, cx, 626, cw, 68, "Pedidos de acesso", "/contributor/access-requests", "WF 09 · aprovar/rejeitar com nota", AMBER, AMBER_FILL)
    node(s, cx, 706, cw, 68, "Submeter dataset", "/upload", "WF 07 · wizard 4 passos (CSV → Q)", AMBER, AMBER_FILL)
    node(s, cx, 786, cw, 68, "Nova versão", "/upload/:id", "apaga reviews e certificação anteriores", AMBER, AMBER_FILL)
    node(s, cx, 866, cw, 68, "Os meus rascunhos", "/contributor/drafts", "continuar ou eliminar rascunhos", AMBER, AMBER_FILL)
    node(s, cx, 946, cw, 68, "Continuar rascunho", "/upload/draft/:draftId", "retoma o passo guardado", AMBER, AMBER_FILL)

    # Back-office nodes
    bx, bw = 1183, 354
    node(s, bx, 466, bw, 68, "Painel de administração / Visão geral", "/admin", "WF 10 · admin: estado global · moderador: leitura", RED, RED_FILL)
    s.text(1183, 554, "MODERADOR", size=9, fill=PURPLE_DARK, weight=700, ls=0.5)
    s.text(1368, 554, "ADMINISTRADOR", size=9, fill=RED_DARK, weight=700, ls=0.5)
    mx, mw = 1183, 169
    node(s, mx, 566, mw, 68, "Reports", "/moderation", "WF 12 · resolver/despublicar", PURPLE, PURPLE_FILL,
         title_size=10, route_size=8.5, note_size=8, pad=10)
    node(s, mx, 646, mw, 68, "Certificações", "/moderation/certifications", "WF 13 · selo de dados reais", PURPLE, PURPLE_FILL,
         title_size=10, route_size=8.5, note_size=8, pad=10)
    node(s, mx, 726, mw, 68, "Pagamentos", "/moderation/payments", "WF 15 · validar comprovativo", PURPLE, PURPLE_FILL,
         title_size=10, route_size=8.5, note_size=8, pad=10)
    adx, adw = 1368, 169
    node(s, adx, 566, adw, 68, "Utilizadores & permissões", "/admin/users", "WF 11 · roles e flags", RED, RED_FILL,
         title_size=10, route_size=8.5, note_size=8, pad=10)
    node(s, adx, 646, adw, 68, "Gestão de tags", "/admin/tags", "WF 18 · taxonomia aberta", RED, RED_FILL,
         title_size=10, route_size=8.5, note_size=8, pad=10)
    node(s, adx, 726, adw, 68, "Registo de auditoria", "/admin/audit", "logs/YYYY_MM_DD.log", RED, RED_FILL,
         title_size=10, route_size=8.5, note_size=8, pad=10)

    s.rect(bx, 814, bw, 140, fill="#f8fafc", stroke=BORDER, rx=8, sw=1)
    s.text(bx + 10, 834, "Notas", size=9.5, fill=SUBTEXT, weight=700)
    for i, line in enumerate([
        "Roles acumuláveis: um utilizador pode ter, p.ex.,",
        "Contribuidor + Investigador.",
        "/admin: admin (gestão) e moderador (leitura).",
        "Ações sensíveis registadas em logs/YYYY_MM_DD.log.",
        "Django Admin (/admin/) fica fora da SPA.",
        "Moderador não suspende utilizadores: apenas sinaliza.",
    ]):
        s.text(bx + 10, 852 + i * 15, line, size=8.5, fill=DIM)

    # Edges
    # Public: / -> /datasets/:id
    s.path("M 187 534 L 187 546", stroke=MUTED, sw=1.6, marker_end="arr")
    # /datasets/:id -> /contributors/:id
    s.path("M 187 614 L 187 626", stroke=MUTED, sw=1.6, marker_end="arr")
    label(s, 195, 622, "owner", anchor="start", size=8)
    # Public topbar spine: / -> /rankings and /about
    s.path("M 63 534 L 55 534 L 55 820", stroke=MUTED, sw=1.6)
    s.path("M 55 740 L 63 740", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 55 820 L 63 820", stroke=MUTED, sw=1.6, marker_end="arr")
    # Public <-> Auth
    s.path("M 311 490 L 373 490", stroke=GRAY, sw=1.4, dash="5 4", marker_end="arr-dash", marker_start="arr-dash")
    label(s, 342, 482, "Entrar", size=8)
    s.path("M 311 520 L 373 520", stroke=GRAY, sw=1.4, dash="5 4", marker_end="arr-dash", marker_start="arr-dash")
    label(s, 342, 512, "next", size=8)
    # Auth -> Auth'd (login OK)
    s.path("M 551 500 L 575 500 L 575 740 L 613 740", stroke=GRAY, sw=1.4, dash="5 4", marker_end="arr-dash")
    s.rot_text(582, 630, "login OK (investigador)", size=8, fill=MUTED)
    # Auth -> auth panel
    s.path("M 462 534 L 462 550", stroke=MUTED, sw=1.6, marker_end="arr")
    label(s, 470, 544, "modos", anchor="start", size=8)
    # Auth'd: /notifications -> /settings
    s.path("M 717 534 L 717 546", stroke=MUTED, sw=1.6, marker_end="arr")
    label(s, 725, 542, "preferências", anchor="start", size=8)
    # Contributor spine: /contributor -> children
    s.path("M 883 534 L 875 534 L 875 740", stroke=MUTED, sw=1.6)
    s.path("M 875 580 L 883 580", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 875 660 L 883 660", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 875 740 L 883 740", stroke=MUTED, sw=1.6, marker_end="arr")
    # /upload -> /upload/:id
    s.path("M 1002 774 L 1002 786", stroke=MUTED, sw=1.6, marker_end="arr")
    label(s, 1010, 782, "owner", anchor="start", size=8)
    # /contributor/drafts -> /upload/draft/:draftId
    s.path("M 1002 934 L 1002 946", stroke=MUTED, sw=1.6, marker_end="arr")
    label(s, 1010, 942, "continuar", anchor="start", size=8)
    # Back-office spine: /admin -> moderator nodes
    s.path("M 1183 534 L 1175 534 L 1175 760", stroke=MUTED, sw=1.6)
    s.path("M 1175 600 L 1183 600", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 1175 680 L 1183 680", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 1175 760 L 1183 760", stroke=MUTED, sw=1.6, marker_end="arr")
    # Back-office spine: /admin -> admin nodes
    s.path("M 1368 534 L 1360 534 L 1360 760", stroke=MUTED, sw=1.6)
    s.path("M 1360 600 L 1368 600", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 1360 680 L 1368 680", stroke=MUTED, sw=1.6, marker_end="arr")
    s.path("M 1360 760 L 1368 760", stroke=MUTED, sw=1.6, marker_end="arr")

    # Contextual links panel
    s.rect(37, 1098, 1526, 90, fill=PANEL, stroke=BORDER, rx=10, sw=1.5)
    s.text(53, 1118, "LIGAÇÕES CONTEXTUAIS (além da barra superior e do painel lateral)", size=10.5, fill=SUBTEXT, weight=700, ls=0.4)
    ctx = [
        ("Ficha → Mensagens", "enviar mensagem ao contribuidor"),
        ("Ficha → Upload/:id", "publicar nova versão (owner)"),
        ("Notificações → Mensagens / Ficha", "abrir evento"),
        ("Biblioteca → Ficha", "descarregar / avaliar"),
        ("Upload → Ficha", "após publicar"),
        ("Moderação → Mensagens", "pedir correções"),
        ("Definições → Login", "eliminar conta"),
        ("Rotas desconhecidas → 404", "fallback"),
    ]
    for i, (lab, desc) in enumerate(ctx):
        col = i % 4
        row = i // 4
        x = 53 + col * 380
        y = 1128 + row * 28
        s.rect(x, y, 370, 24, fill="#f8fafc", stroke="#e2e8f0", rx=6, sw=1)
        s.text(x + 8, y + 16, lab, size=9, fill=TEXT, weight=700)
        s.text(x + 8 + tw(lab, 9, 700) + 8, y + 16, "· " + desc, size=8.5, fill=DIM)

    # Footer
    s.text(800, 1210, "Argus — Mapa de Navegação do Website · ModSI — ISEP 2026/27 · Rotas SPA (React Router) + autenticação Django/allauth",
           size=9, fill=DIM, anchor="middle")

    with open(OUT, "w", encoding="utf-8") as f:
        f.write(s.render())
    print("wrote", OUT)


if __name__ == "__main__":
    main()
