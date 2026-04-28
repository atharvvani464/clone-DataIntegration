from __future__ import annotations

import time
from typing import Dict, List

from .tools.data_tool import (
    build_summary_dataset,
    suggest_sql,
    write_dataset,
    write_pipeline_result,
)
from .tools.metadata_tool import build_lake_index, query_metadata
from .tools.vis_tool import make_vega_spec, write_vega_spec


def run_pipeline(question: str, top_k: int = 5) -> Dict[str, object]:
    pipeline_start = time.perf_counter()

    t0 = time.perf_counter()
    build_info = build_lake_index()
    selected_tables: List[Dict[str, object]] = query_metadata(question, top_k=top_k)
    metadata_ms = (time.perf_counter() - t0) * 1000

    t1 = time.perf_counter()
    sql_suggestion = suggest_sql(question, selected_tables)
    dataset = build_summary_dataset(selected_tables)
    dataset_path = write_dataset(dataset)
    data_ms = (time.perf_counter() - t1) * 1000

    t2 = time.perf_counter()
    spec = make_vega_spec(dataset, question)
    vega_path = write_vega_spec(spec)
    vis_ms = (time.perf_counter() - t2) * 1000

    total_ms = (time.perf_counter() - pipeline_start) * 1000
    payload: Dict[str, object] = {
        "question": question,
        "build_info": build_info,
        "selected_tables": selected_tables,
        "sql_suggestion": sql_suggestion,
        "artifacts": {
            "dataset_path": dataset_path,
            "vega_spec_path": vega_path,
        },
        "timing_ms": {
            "metadata": round(metadata_ms, 2),
            "data": round(data_ms, 2),
            "visualization": round(vis_ms, 2),
            "total": round(total_ms, 2),
        },
    }

    write_pipeline_result(payload)
    return payload
