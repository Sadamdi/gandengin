"""Diagram tabel utama untuk lampiran proposal."""
F = "../../../frontend/assets/fonts/Figtree-%d.ttf"
W, LH = 236, 24
T = {
    "users": (442, 250, ["id", "name", "email", "password_hash", "expires_at"]),
    "sessions": (10, 20, ["token_hash", "user_id", "expires_at"]),
    "runs": (10, 190, ["id", "user_id", "kind", "status", "input", "result"]),
    "run_steps": (10, 450, ["run_id", "position", "tool", "status", "summary"]),
    "scripts": (442, 500, ["id", "user_id", "program_id", "scenes", "findings", "version"]),
    "own_programs": (442, 20, ["id", "user_id", "name", "category", "restrictions"]),
    "commissions": (874, 20, ["id", "user_id", "amount", "deducted", "status"]),
    "proposals": (874, 215, ["id", "user_id", "recipient_email", "subject", "body", "version"]),
    "approvals": (874, 432, ["id", "proposal_id", "content_hash", "preview", "status"]),
    "deliveries": (874, 626, ["id", "approval_id (unik)", "mode", "status"]),
}
h = lambda n: 38 + LH * len(T[n][2]) + 8
o = []
def garis(d): o.append(f'<path d="{d}" fill="none" stroke="#0d2a1f" stroke-width="2" marker-end="url(#n)"/>')
def y(n, f=0.5): return T[n][1] + h(n) * f
ux, uy = T["users"][0], T["users"][1]
garis(f"M{ux} {uy+40}H344V{y('sessions')}H{10+W}")
garis(f"M{ux} {uy+80}H{10+W}")
garis(f"M128 {190+h('runs')}V450")
garis(f"M560 {uy}V{20+h('own_programs')}")
garis(f"M560 {uy+h('users')}V500")
garis(f"M{ux+W} {uy+40}H776V{y('commissions')}H874")
garis(f"M{ux+W} {uy+80}H874")
garis(f"M992 {215+h('proposals')}V432")
o.append(f'<path d="M992 {432+h("approvals")}V626" stroke="#0d2a1f" stroke-width="2"/>')
for n, (x, t, k) in T.items():
    o.append(f'<rect x="{x}" y="{t}" width="{W}" height="{h(n)}" rx="8" fill="#fff" stroke="#0f6b4b" stroke-width="2"/>'
             f'<path d="M{x} {t+32}V{t+8}a8 8 0 0 1 8-8h{W-16}a8 8 0 0 1 8 8V{t+32}z" fill="#0f6b4b"/>'
             f'<text x="{x+14}" y="{t+22}" fill="#fff" font-weight="700" font-size="17">{n}</text>')
    o += [f'<text x="{x+14}" y="{t+56+i*LH}" font-size="16">{c}</text>' for i, c in enumerate(k)]
print(f'''<!DOCTYPE html><meta charset="utf-8"><style>
@font-face{{font-family:F;src:url('{F%500}');font-weight:500}}@font-face{{font-family:F;src:url('{F%700}');font-weight:700}}
*{{margin:0}}text{{font-family:F;font-weight:500;fill:#0d2a1f}}text[fill]{{fill:#fff;font-weight:700}}</style>
<svg width="1120" height="780" style="display:block"><defs><marker id="n" viewBox="0 0 12 12" refX="11" refY="6" markerWidth="8" markerHeight="8" orient="auto"><path d="M11 0L1 6L11 12M1 6H11" fill="none" stroke="#0d2a1f" stroke-width="1.6"/></marker></defs>{''.join(o)}</svg>''')
