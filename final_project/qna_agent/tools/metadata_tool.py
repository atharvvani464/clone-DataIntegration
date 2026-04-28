from __future__ import annotations

import json
import math
from dataclasses import dataclass
from typing import Dict, List, Tuple

import yaml

from ..utils import CATALOG_PATH, MRT_SCHEMA_PATH, NORM_SCHEMA_PATH, STG_SCHEMA_PATH, tokenize


@dataclass
class TableDoc:
    table_name: str
    schema: str
    database: str
    description: str
    row_count: int
    columns: List[str]
    doc_text: str


_CACHE: Dict[str, object] = {
    "loaded": False,
    "documents": {},
    "idf": {},
}


def _load_yaml_descriptions() -> Dict[str, str]:
    description_map: Dict[str, str] = {}
    for path in [NORM_SCHEMA_PATH, MRT_SCHEMA_PATH, STG_SCHEMA_PATH]:
        if not path.exists():
            continue
        payload = yaml.safe_load(path.read_text()) or {}
        for model in payload.get("models", []):
            name = model.get("name")
            desc = model.get("description")
            if name and desc:
                description_map[name] = desc
    return description_map


def _build_documents() -> Dict[str, TableDoc]:
    if not CATALOG_PATH.exists():
        raise FileNotFoundError(f"Catalog artifact not found: {CATALOG_PATH}")

    catalog = json.loads(CATALOG_PATH.read_text())
    descriptions = _load_yaml_descriptions()
    docs: Dict[str, TableDoc] = {}

    for node in catalog.get("nodes", {}).values():
        metadata = node.get("metadata", {})
        table_name = metadata.get("name")
        if not table_name:
            continue

        model_description = descriptions.get(table_name, "")
        columns = list((node.get("columns") or {}).keys())
        row_count = int(node.get("stats", {}).get("num_rows", {}).get("value", 0) or 0)
        schema = metadata.get("schema", "")
        database = metadata.get("database", "")

        doc_text = " ".join(
            [
                table_name,
                schema,
                model_description,
                " ".join(columns),
            ]
        )

        docs[table_name] = TableDoc(
            table_name=table_name,
            schema=schema,
            database=database,
            description=model_description,
            row_count=row_count,
            columns=columns,
            doc_text=doc_text,
        )

    return docs


def _compute_idf(documents: Dict[str, TableDoc]) -> Dict[str, float]:
    doc_frequency: Dict[str, int] = {}
    total_docs = max(len(documents), 1)

    for doc in documents.values():
        for token in set(tokenize(doc.doc_text)):
            doc_frequency[token] = doc_frequency.get(token, 0) + 1

    return {
        token: math.log((total_docs + 1) / (freq + 1)) + 1.0
        for token, freq in doc_frequency.items()
    }


def build_lake_index(force_reload: bool = False) -> Dict[str, object]:
    if _CACHE["loaded"] and not force_reload:
        docs: Dict[str, TableDoc] = _CACHE["documents"]  # type: ignore[assignment]
        return {
            "status": "cached",
            "table_count": len(docs),
            "catalog_path": str(CATALOG_PATH),
        }

    documents = _build_documents()
    idf = _compute_idf(documents)

    _CACHE["loaded"] = True
    _CACHE["documents"] = documents
    _CACHE["idf"] = idf

    return {
        "status": "rebuilt",
        "table_count": len(documents),
        "catalog_path": str(CATALOG_PATH),
    }


def _naive_score(question: str, doc: TableDoc) -> float:
    question_tokens = set(tokenize(question))
    doc_tokens = set(tokenize(doc.doc_text))
    overlap = len(question_tokens.intersection(doc_tokens))
    return float(overlap)


def query_metadata_naive(question: str, top_k: int = 5) -> List[Dict[str, object]]:
    build_lake_index()
    docs: Dict[str, TableDoc] = _CACHE["documents"]  # type: ignore[assignment]

    ranked = sorted(
        docs.values(),
        key=lambda doc: _naive_score(question, doc),
        reverse=True,
    )

    output: List[Dict[str, object]] = []
    for doc in ranked[:top_k]:
        output.append(
            {
                "table": doc.table_name,
                "schema": doc.schema,
                "database": doc.database,
                "description": doc.description,
                "row_count": doc.row_count,
                "columns": doc.columns[:12],
            }
        )
    return output


def query_metadata(question: str, top_k: int = 5) -> List[Dict[str, object]]:
    build_lake_index()
    docs: Dict[str, TableDoc] = _CACHE["documents"]  # type: ignore[assignment]
    idf: Dict[str, float] = _CACHE["idf"]  # type: ignore[assignment]

    question_tokens = tokenize(question)
    token_weights: Dict[str, float] = {}
    for token in question_tokens:
        token_weights[token] = token_weights.get(token, 0.0) + idf.get(token, 1.0)

    def score(doc: TableDoc) -> Tuple[float, int]:
        doc_tokens = set(tokenize(doc.doc_text))
        weighted_overlap = sum(
            weight for token, weight in token_weights.items() if token in doc_tokens
        )
        raw_overlap = len(set(question_tokens).intersection(doc_tokens))
        return weighted_overlap, raw_overlap

    ranked = sorted(docs.values(), key=score, reverse=True)

    output: List[Dict[str, object]] = []
    for doc in ranked[:top_k]:
        weighted_overlap, raw_overlap = score(doc)
        output.append(
            {
                "table": doc.table_name,
                "schema": doc.schema,
                "database": doc.database,
                "description": doc.description,
                "row_count": doc.row_count,
                "columns": doc.columns[:12],
                "score": round(weighted_overlap, 4),
                "token_overlap": raw_overlap,
            }
        )
    return output
