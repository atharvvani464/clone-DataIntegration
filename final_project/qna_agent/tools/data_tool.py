from __future__ import annotations

import json
from pathlib import Path
from typing import Dict, List

import pandas as pd

from ..utils import ensure_output_dir, unique_preserve_order


def suggest_sql(question: str, selected_tables: List[Dict[str, object]]) -> str:
    table_names = [item["table"] for item in selected_tables if "table" in item]
    table_names = unique_preserve_order([str(name) for name in table_names])

    if not table_names:
        return "-- No relevant tables identified."

    question_lower = question.lower()
    if "top" in question_lower or "highest" in question_lower:
        first = table_names[0]
        return (
            f"SELECT *\n"
            f"FROM `dataintegration-484521.dbt_video_games_mrt.{first}`\n"
            f"LIMIT 20"
        )

    if "count" in question_lower or "how many" in question_lower:
        first = table_names[0]
        return (
            "SELECT COUNT(*) AS row_count\n"
            f"FROM `dataintegration-484521.dbt_video_games_mrt.{first}`"
        )

    first = table_names[0]
    return (
        f"SELECT *\n"
        f"FROM `dataintegration-484521.dbt_video_games_mrt.{first}`\n"
        f"LIMIT 50"
    )


def build_summary_dataset(selected_tables: List[Dict[str, object]]) -> pd.DataFrame:
    rows = []
    for item in selected_tables:
        rows.append(
            {
                "table": item.get("table"),
                "schema": item.get("schema"),
                "row_count": int(item.get("row_count", 0) or 0),
                "score": float(item.get("score", 0.0) or 0.0),
                "description": item.get("description", ""),
            }
        )

    if not rows:
        rows = [{"table": "none", "schema": "n/a", "row_count": 0, "score": 0.0, "description": ""}]

    return pd.DataFrame(rows)


def write_dataset(df: pd.DataFrame, filename: str = "dataset.parquet") -> str:
    output_dir = ensure_output_dir()
    target = output_dir / filename
    df.to_parquet(target, index=False)
    return str(target)


def read_dataset(path: str | Path) -> pd.DataFrame:
    return pd.read_parquet(path)


def write_pipeline_result(payload: Dict[str, object], filename: str = "pipeline_result.json") -> str:
    output_dir = ensure_output_dir()
    target = output_dir / filename
    target.write_text(json.dumps(payload, indent=2))
    return str(target)
