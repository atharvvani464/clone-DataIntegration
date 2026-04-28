from __future__ import annotations

import json
import time
from statistics import mean
from typing import Dict, List

from .pipeline import run_pipeline
from .tools.metadata_tool import build_lake_index, query_metadata, query_metadata_naive
from .utils import ensure_output_dir


TEST_QUESTIONS = [
    "Which platform has the strongest return on investment for role-playing games?",
    "Show hidden steam games with high approval and low current players.",
    "Which developers and genres have the best average Metacritic performance?",
]


def _time_metadata_call(question: str, use_indexed: bool) -> float:
    t0 = time.perf_counter()
    if use_indexed:
        query_metadata(question, top_k=5)
    else:
        query_metadata_naive(question, top_k=5)
    return (time.perf_counter() - t0) * 1000


def run_benchmark(rounds: int = 3) -> Dict[str, object]:
    build_lake_index(force_reload=True)

    naive_runs: List[float] = []
    indexed_runs: List[float] = []
    pipeline_runs: List[Dict[str, object]] = []

    for _ in range(rounds):
        for question in TEST_QUESTIONS:
            naive_runs.append(_time_metadata_call(question, use_indexed=False))
            indexed_runs.append(_time_metadata_call(question, use_indexed=True))
            pipeline_runs.append(run_pipeline(question, top_k=5))

    result = {
        "rounds": rounds,
        "questions": TEST_QUESTIONS,
        "metadata_latency_ms": {
            "naive_avg": round(mean(naive_runs), 3),
            "indexed_avg": round(mean(indexed_runs), 3),
            "improvement_pct": round(
                ((mean(naive_runs) - mean(indexed_runs)) / max(mean(naive_runs), 1e-6)) * 100,
                2,
            ),
        },
        "pipeline_latency_ms": {
            "avg_total": round(mean(item["timing_ms"]["total"] for item in pipeline_runs), 3),
            "avg_metadata": round(mean(item["timing_ms"]["metadata"] for item in pipeline_runs), 3),
            "avg_data": round(mean(item["timing_ms"]["data"] for item in pipeline_runs), 3),
            "avg_visualization": round(mean(item["timing_ms"]["visualization"] for item in pipeline_runs), 3),
        },
        "sample_runs": pipeline_runs[:3],
    }

    out_path = ensure_output_dir() / "benchmark_results.json"
    out_path.write_text(json.dumps(result, indent=2))
    return result


if __name__ == "__main__":
    print(json.dumps(run_benchmark(rounds=3), indent=2))
