"""Profile downloaded raw Parquet files in data/raw/ for schema, grain, keys, and cardinality."""

import csv
from pathlib import Path
import duckdb

RAW_DIR = Path("data/raw")
FEAT_DEF_PATH = Path("data/downloads/feature_definitions.csv")


def load_feature_defs() -> dict[str, str]:
    defs: dict[str, str] = {}
    if FEAT_DEF_PATH.exists():
        with FEAT_DEF_PATH.open(newline="", encoding="utf-8") as f:
            for row in csv.DictReader(f):
                defs[row["Variable"]] = row["Description"]
    return defs


def main() -> None:
    con = duckdb.connect(":memory:")
    feat_defs = load_feature_defs()

    parquet_files = sorted(RAW_DIR.glob("*.parquet"))
    print(f"Found {len(parquet_files)} parquet files in {RAW_DIR}\n")

    print("=== FILE-LEVEL SUMMARY ===")
    for p in parquet_files:
        cols = con.execute(f"DESCRIBE SELECT * FROM read_parquet('{p}')").fetchall()
        col_names = [c[0] for c in cols]
        cnt = con.execute(f"SELECT COUNT(*) FROM read_parquet('{p}')").fetchone()[0]
        dist_case = con.execute(
            f"SELECT COUNT(DISTINCT case_id) FROM read_parquet('{p}')"
        ).fetchone()[0]
        has_ng1 = "num_group1" in col_names
        has_ng2 = "num_group2" in col_names
        extra = ""
        if has_ng1:
            dist_pk = con.execute(
                f"SELECT COUNT(*) FROM (SELECT DISTINCT case_id, num_group1 FROM read_parquet('{p}'))"
            ).fetchone()[0]
            min_ng1, max_ng1 = con.execute(
                f"SELECT MIN(num_group1), MAX(num_group1) FROM read_parquet('{p}')"
            ).fetchone()
            extra = f" | distinct(case_id,num_group1)={dist_pk:,} | ng1=[{min_ng1},{max_ng1}]"
        print(
            f"{p.name:38s} | rows={cnt:10,d} | cols={len(cols):3d} | distinct_case_id={dist_case:9,d}{extra}"
        )

    # Check partitioned logical entities
    logical_groups = {
        "train_base": ["train_base.parquet"],
        "train_static_0": ["train_static_0_0.parquet", "train_static_0_1.parquet"],
        "train_static_cb_0": ["train_static_cb_0.parquet"],
        "train_person_1": ["train_person_1.parquet"],
        "train_applprev_1": ["train_applprev_1_0.parquet", "train_applprev_1_1.parquet"],
        "train_credit_bureau_a_1": [
            "train_credit_bureau_a_1_0.parquet",
            "train_credit_bureau_a_1_1.parquet",
            "train_credit_bureau_a_1_2.parquet",
            "train_credit_bureau_a_1_3.parquet",
        ],
        "train_credit_bureau_b_1": ["train_credit_bureau_b_1.parquet"],
        "train_deposit_1": ["train_deposit_1.parquet"],
        "train_debitcard_1": ["train_debitcard_1.parquet"],
        "train_other_1": ["train_other_1.parquet"],
    }

    print("\n=== LOGICAL ENTITY PARTITION & CARDINALITY CHECK ===")
    base_glob = str(RAW_DIR / "train_base.parquet")
    for entity, files in logical_groups.items():
        paths = [str(RAW_DIR / f) for f in files]
        # Schema consistency check across partitions
        schemas = [
            [(c[0], c[1]) for c in con.execute(f"DESCRIBE SELECT * FROM read_parquet('{p}')").fetchall()]
            for p in paths
        ]
        schema_match = all(s == schemas[0] for s in schemas)
        union_sql = " UNION ALL ".join([f"SELECT * FROM read_parquet('{p}')" for p in paths])
        if len(paths) > 1 and not schema_match:
            print(f"WARNING: {entity} partitions have differing schemas! Checking union_by_name...")
            union_sql = f"SELECT * FROM read_parquet({paths}, union_by_name=true)"

        total_rows, dist_cases = con.execute(
            f"SELECT COUNT(*), COUNT(DISTINCT case_id) FROM ({union_sql}) t"
        ).fetchone()
        orphans = con.execute(
            f"""
            SELECT COUNT(*) FROM (SELECT DISTINCT case_id FROM ({union_sql}) t) a
            LEFT JOIN read_parquet('{base_glob}') b USING (case_id)
            WHERE b.case_id IS NULL
            """
        ).fetchone()[0]
        coverage = con.execute(
            f"""
            SELECT COUNT(DISTINCT a.case_id) * 100.0 / (SELECT COUNT(*) FROM read_parquet('{base_glob}'))
            FROM ({union_sql}) a
            INNER JOIN read_parquet('{base_glob}') b USING (case_id)
            """
        ).fetchone()[0]
        has_ng1 = any(c[0] == "num_group1" for c in schemas[0])
        dup_info = ""
        if has_ng1:
            dup_pk = con.execute(
                f"SELECT COUNT(*) - COUNT(*) FILTER (WHERE c = 1) FROM (SELECT COUNT(*) c FROM ({union_sql}) t GROUP BY case_id, num_group1)"
            ).fetchone()[0]
            max_per_case = con.execute(
                f"SELECT MAX(c), ROUND(AVG(c), 2) FROM (SELECT COUNT(*) c FROM ({union_sql}) t GROUP BY case_id)"
            ).fetchone()
            dup_info = f" | dup(case_id,ng1)={dup_pk} | rows_per_case(max={max_per_case[0]}, avg={max_per_case[1]})"
        else:
            dup_pk = total_rows - dist_cases
            dup_info = f" | dup(case_id)={dup_pk}"
        print(
            f"{entity:25s} | schema_match={str(schema_match):5s} | rows={total_rows:10,d} | dist_cases={dist_cases:9,d} | base_cov={coverage:6.2f}% | orphans={orphans}{dup_info}"
        )

    print("\n=== COLUMN INVENTORY PER LOGICAL ENTITY ===")
    for entity, files in logical_groups.items():
        p0 = RAW_DIR / files[0]
        cols = con.execute(f"DESCRIBE SELECT * FROM read_parquet('{p0}')").fetchall()
        print(f"\n--- {entity} ({len(cols)} cols) ---")
        for name, dtype, *_ in cols:
            desc = feat_defs.get(name, "(key / base metadata)" if name in {"case_id", "date_decision", "MONTH", "WEEK_NUM", "target", "num_group1", "num_group2"} else "(no description)")
            print(f"  {name:40s} | {dtype:12s} | {desc}")


if __name__ == "__main__":
    main()
