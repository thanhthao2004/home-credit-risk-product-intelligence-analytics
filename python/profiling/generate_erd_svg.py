"""Generate a high-resolution vector SVG Relational ERD for docs/erd/01_relational_erd.svg."""

from pathlib import Path
from xml.sax.saxutils import escape

OUT_PATH = Path("docs/erd/01_relational_erd.svg")

ENTITIES = [
    {
        "id": "app",
        "title": "core.application",
        "subtitle": "Root · 1,526,659 rows · Grain: 1 application",
        "x": 540,
        "y": 40,
        "w": 360,
        "accent": "#1d4ed8",
        "cols": [
            ("PK", "case_id", "BIGINT"),
            ("", "date_decision", "DATE"),
            ("", "decision_month", "INTEGER"),
            ("", "decision_year / quarter", "INTEGER"),
            ("", "decision_week_num", "INTEGER"),
            ("", "target (0/1)", "SMALLINT"),
            ("", "is_default", "BOOLEAN"),
        ],
    },
    {
        "id": "static",
        "title": "core.application_static",
        "subtitle": "1:1 · 1,526,659 rows · Internal profile & DPD/inst",
        "x": 40,
        "y": 40,
        "w": 390,
        "accent": "#0f766e",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("", "credit_type / disbursement_type", "VARCHAR"),
            ("", "credit_amount / monthly_annuity", "DOUBLE"),
            ("", "effective_interest_rate / price", "DOUBLE"),
            ("", "current_debt / total_debt", "DOUBLE"),
            ("", "max_dpd_tolerance / max_dpd_12m", "DOUBLE"),
            ("", "num_installments / pct_late_1d", "DOUBLE"),
            ("", "last_prev_app_status / rejects_9m", "MIXED"),
        ],
    },
    {
        "id": "cb_sum",
        "title": "core.application_cb_summary",
        "subtitle": "1:0..1 · 1,500,476 rows (98.28%) · External CB & tax",
        "x": 1010,
        "y": 40,
        "w": 390,
        "accent": "#0f766e",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("", "cb_birth_date", "DATE"),
            ("", "cb_education / marital_status", "VARCHAR"),
            ("", "cb_contracts_sum", "DOUBLE"),
            ("", "cb_queries_30d / 90d / 360d", "DOUBLE"),
            ("", "tax_deductions_count / sum", "DOUBLE"),
            ("", "cb_risk_assessment_band", "VARCHAR"),
            ("", "cb_rejections_3y / cancels_3y", "DOUBLE"),
        ],
    },
    {
        "id": "person",
        "title": "core.person",
        "subtitle": "1:1..N · 2,973,991 rows (100%) · ng1=0 primary",
        "x": 40,
        "y": 330,
        "w": 390,
        "accent": "#4338ca",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "is_primary_applicant", "BOOLEAN"),
            ("", "role_code / relationship_to_client", "VARCHAR"),
            ("", "birth_date / sex / family_state", "MIXED"),
            ("", "income_type / main_occupation_income", "MIXED"),
            ("", "employment_length_band / industry", "VARCHAR"),
            ("", "housing_type / education_code", "VARCHAR"),
        ],
    },
    {
        "id": "prev",
        "title": "core.previous_application",
        "subtitle": "1:0..N · 6,525,979 rows (80.01%) · Prior HC loans",
        "x": 525,
        "y": 330,
        "w": 390,
        "accent": "#4338ca",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "creation_date / approval_date", "DATE"),
            ("", "status_code / credit_type", "VARCHAR"),
            ("", "credit_amount / monthly_annuity", "DOUBLE"),
            ("", "current_debt / outstanding_debt", "DOUBLE"),
            ("", "actual_dpd / max_dpd_tolerance", "DOUBLE"),
            ("", "reject_reason / cancel_reason", "VARCHAR"),
        ],
    },
    {
        "id": "cba",
        "title": "core.credit_bureau_a_record",
        "subtitle": "1:0..N · 15,940,537 rows (90.80%) · Parallel CB-A",
        "x": 1010,
        "y": 330,
        "w": 390,
        "accent": "#7c2d12",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "refresh_date", "DATE"),
            ("", "active_contract_status / institution", "VARCHAR"),
            ("", "active_total / outstand / overdue", "DOUBLE"),
            ("", "active_dpd_max / closed_dpd_max", "DOUBLE"),
            ("", "closed_contract_status / total_amt", "MIXED"),
            ("", "total_active / closed_outstand_debt", "DOUBLE"),
        ],
    },
    {
        "id": "cbb",
        "title": "core.credit_bureau_b_record",
        "subtitle": "1:0..N · 85,791 rows (2.39%) · CB-B contracts",
        "x": 40,
        "y": 640,
        "w": 320,
        "accent": "#9a3412",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "contract_date / maturity_date", "DATE"),
            ("", "contract_status / purpose_code", "VARCHAR"),
            ("", "credit_amount / debt_value", "DOUBLE"),
            ("", "debt_past_due_value / dpd_max", "DOUBLE"),
        ],
    },
    {
        "id": "dep",
        "title": "core.deposit_account",
        "subtitle": "1:0..N · 145,086 rows (6.89%)",
        "x": 395,
        "y": 640,
        "w": 310,
        "accent": "#0369a1",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "deposit_amount", "DOUBLE"),
            ("", "opening_date", "DATE"),
            ("", "contract_end_date", "DATE"),
        ],
    },
    {
        "id": "deb",
        "title": "core.debit_card",
        "subtitle": "1:0..N · 157,302 rows (7.32%)",
        "x": 740,
        "y": 640,
        "w": 310,
        "accent": "#0369a1",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "opening_date", "DATE"),
            ("", "avg_balance_180d", "DOUBLE"),
            ("", "turnover_180d / turnover_30d", "DOUBLE"),
        ],
    },
    {
        "id": "other",
        "title": "core.other_product",
        "subtitle": "1:0..1 · 51,109 rows (3.35%)",
        "x": 1085,
        "y": 640,
        "w": 315,
        "accent": "#0369a1",
        "cols": [
            ("PK,FK", "case_id", "BIGINT"),
            ("PK", "num_group1", "BIGINT"),
            ("", "debit_incoming / outgoing_amount", "DOUBLE"),
            ("", "deposit_balance", "DOUBLE"),
            ("", "deposit_incoming / outgoing_amount", "DOUBLE"),
        ],
    },
]


def box_height(ent: dict) -> int:
    return 54 + len(ent["cols"]) * 22 + 12


def render_svg() -> str:
    W, H = 1440, 885
    by_id = {e["id"]: e for e in ENTITIES}
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" style="font-family: -apple-system, BlinkMacSystemFont, Segoe UI, Roboto, Helvetica, Arial, sans-serif; background: #f8fafc;">',
        "<defs>",
        '<filter id="shadow" x="-5%" y="-5%" width="110%" height="110%"><feDropShadow dx="0" dy="2" stdDeviation="3" flood-color="#0f172a" flood-opacity="0.08"/></filter>',
        "</defs>",
        '<text x="40" y="24" font-size="14" font-weight="700" fill="#0f172a">Credit Risk &amp; Product Intelligence Platform — Relational ERD (DuckDB core schema · Verified Cardinality)</text>',
        '<text x="1400" y="24" text-anchor="end" font-size="12" fill="#475569">All FK relationships validated: 0 orphans · 0 duplicate PKs</text>',
    ]

    # Relationship orthogonal connectors (drawn behind boxes)
    def line(x1, y1, x2, y2, label, lx, ly):
        parts.append(
            f'<path d="M {x1} {y1} L {x2} {y2}" stroke="#64748b" stroke-width="1.8" fill="none"/>'
        )
        parts.append(
            f'<rect x="{lx - 26}" y="{ly - 10}" width="52" height="18" rx="4" fill="#e2e8f0" stroke="#94a3b8" stroke-width="0.8"/>'
        )
        parts.append(
            f'<text x="{lx}" y="{ly + 3}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#1e293b">{escape(label)}</text>'
        )

    def poly(pts, label, lx, ly):
        d = "M " + " L ".join(f"{x} {y}" for x, y in pts)
        parts.append(f'<path d="{d}" stroke="#64748b" stroke-width="1.8" fill="none"/>')
        parts.append(
            f'<rect x="{lx - 28}" y="{ly - 10}" width="56" height="18" rx="4" fill="#e2e8f0" stroke="#94a3b8" stroke-width="0.8"/>'
        )
        parts.append(
            f'<text x="{lx}" y="{ly + 3}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#1e293b">{escape(label)}</text>'
        )

    app = by_id["app"]
    app_cx = app["x"] + app["w"] // 2
    app_by = app["y"] + box_height(app)

    # app <-> static (horizontal left)
    line(app["x"], 135, by_id["static"]["x"] + by_id["static"]["w"], 135, "1 : 1", 485, 135)
    # app <-> cb_sum (horizontal right)
    line(app["x"] + app["w"], 135, by_id["cb_sum"]["x"], 135, "1 : 0..1", 955, 135)

    # Bus line below app at y=292 connecting to middle and bottom rows
    bus_y = 290
    parts.append(f'<line x1="{app_cx}" y1="{app_by}" x2="{app_cx}" y2="{bus_y}" stroke="#64748b" stroke-width="2"/>')
    # Middle row connectors (person, prev, cba)
    poly([(app_cx, bus_y), (235, bus_y), (235, 330)], "1 : 1..N", 235, 310)
    poly([(app_cx, bus_y), (720, bus_y), (720, 330)], "1 : 0..N", 720, 310)
    poly([(app_cx, bus_y), (1205, bus_y), (1205, 330)], "1 : 0..N", 1205, 310)

    # Bottom row bus at y=602 routed cleanly via vertical trunk at x=475 and x=965
    bot_bus_y = 602
    parts.append(f'<path d="M 475 {bus_y} L 475 {bot_bus_y}" stroke="#64748b" stroke-width="1.8" fill="none"/>')
    poly([(475, bot_bus_y), (200, bot_bus_y), (200, 640)], "1 : 0..N", 200, 620)
    poly([(475, bot_bus_y), (550, bot_bus_y), (550, 640)], "1 : 0..N", 550, 620)
    poly([(475, bot_bus_y), (895, bot_bus_y), (895, 640)], "1 : 0..N", 895, 620)
    poly([(475, bot_bus_y), (1242, bot_bus_y), (1242, 640)], "1 : 0..1", 1242, 620)

    # Draw entities
    for ent in ENTITIES:
        x, y, w = ent["x"], ent["y"], ent["w"]
        h = box_height(ent)
        parts.append(f'<g filter="url(#shadow)">')
        parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="#ffffff" stroke="#cbd5e1" stroke-width="1.2"/>')
        parts.append(f'<path d="M {x} {y+8} Q {x} {y} {x+8} {y} L {x+w-8} {y} Q {x+w} {y} {x+w} {y+8} L {x+w} {y+50} L {x} {y+50} Z" fill="{ent["accent"]}"/>')
        parts.append(f'<text x="{x+14}" y="{y+22}" font-size="13.5" font-weight="700" fill="#ffffff">{escape(ent["title"])}</text>')
        parts.append(f'<text x="{x+14}" y="{y+40}" font-size="10.5" fill="#e2e8f0">{escape(ent["subtitle"])}</text>')

        cy = y + 68
        for badge, cname, ctype in ent["cols"]:
            if badge:
                bg = "#fef3c7" if "PK" in badge else "#e0e7ff"
                fg = "#92400e" if "PK" in badge else "#3730a3"
                parts.append(f'<rect x="{x+10}" y="{cy-11}" width="40" height="15" rx="3" fill="{bg}"/>')
                parts.append(f'<text x="{x+30}" y="{cy}" text-anchor="middle" font-size="9.5" font-weight="700" fill="{fg}">{escape(badge)}</text>')
            parts.append(f'<text x="{x+58}" y="{cy}" font-size="11.5" fill="#1e293b">{escape(cname)}</text>')
            parts.append(f'<text x="{x+w-12}" y="{cy}" text-anchor="end" font-size="10.5" font-family="ui-monospace, SFMono-Regular, Menlo, monospace" fill="#64748b">{escape(ctype)}</text>')
            cy += 22
        parts.append("</g>")

    parts.append("</svg>")
    return "\n".join(parts)


OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
OUT_PATH.write_text(render_svg(), encoding="utf-8")
print(f"Wrote {OUT_PATH}")
