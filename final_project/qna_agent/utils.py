from __future__ import annotations

import re
from pathlib import Path
from typing import Iterable, List


ROOT = Path(__file__).resolve().parents[2]
PROJECT10_PATH = ROOT / "project10" / "video_games"
CATALOG_PATH = PROJECT10_PATH / "target" / "catalog.json"
NORM_SCHEMA_PATH = PROJECT10_PATH / "models" / "norm" / "schema.yml"
MRT_SCHEMA_PATH = PROJECT10_PATH / "models" / "mrt" / "schema.yml"
STG_SCHEMA_PATH = PROJECT10_PATH / "models" / "stg" / "schema.yml"
OUTPUT_DIR = ROOT / "final_project" / "outputs"


def ensure_output_dir() -> Path:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    return OUTPUT_DIR


def tokenize(text: str) -> List[str]:
    return [
        token
        for token in re.split(r"[^a-zA-Z0-9_]+", text.lower())
        if token and len(token) > 1
    ]


def unique_preserve_order(values: Iterable[str]) -> List[str]:
    seen = set()
    ordered: List[str] = []
    for value in values:
        if value not in seen:
            ordered.append(value)
            seen.add(value)
    return ordered
