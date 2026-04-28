from __future__ import annotations

import json
from pathlib import Path
from typing import Dict

import pandas as pd

from ..utils import ensure_output_dir


def make_vega_spec(df: pd.DataFrame, question: str) -> Dict[str, object]:
    records = df.sort_values("score", ascending=False).head(15).to_dict(orient="records")
    return {
        "$schema": "https://vega.github.io/schema/vega-lite/v5.json",
        "description": f"Top candidate tables for: {question}",
        "title": "Lake Table Relevance + Row Volume",
        "data": {"values": records},
        "mark": "bar",
        "encoding": {
            "y": {"field": "table", "type": "nominal", "sort": "-x", "title": "Table"},
            "x": {"field": "score", "type": "quantitative", "title": "Relevance Score"},
            "color": {
                "field": "row_count",
                "type": "quantitative",
                "title": "Row Count",
            },
            "tooltip": [
                {"field": "table", "type": "nominal"},
                {"field": "schema", "type": "nominal"},
                {"field": "score", "type": "quantitative"},
                {"field": "row_count", "type": "quantitative"},
                {"field": "description", "type": "nominal"},
            ],
        },
    }


def write_vega_spec(spec: Dict[str, object], filename: str = "vega_spec.json") -> str:
    output_dir = ensure_output_dir()
    target = output_dir / filename
    target.write_text(json.dumps(spec, indent=2))
    return str(target)


def read_vega_spec(path: str | Path) -> Dict[str, object]:
    return json.loads(Path(path).read_text())
