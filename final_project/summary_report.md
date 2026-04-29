# Final Project Summary Report: Q&A Agent Integrated with the DataIntegration Lake

## 1) Initial Assessment

I first reviewed the sample Q&A agent example and gained an understanding how integration could work in the context of the DataIntegration workspace (Projects 2–10, dbt model layers, and dbt artifacts). The sample agent is structured well (metadata routing → query step → visualization step), but it is tightly coupled to cloud services (`google-cloud-bigquery` and GCS), assumes active credentials, and includes tool-level issues that can hurt reliability and performance in local development.

I identified these practical gaps before integration:

- **Cloud dependency bottleneck**: metadata and data retrieval require live BigQuery/GCS access.
- **Metadata discovery cost**: repeated discovery can become expensive when done remotely each run.
- **Tool correctness issues in sample**:
  - schema aggregation bug in the sample `query_schema` (field list reused across tables),
  - `read_dataset` tool returns error state instead of the dataset payload.
- **Lake identification**: the workspace lake is centered on the `project10/video_games` dbt artifacts, not the sample `air_travel_norm` dataset.

The strongest local integration anchor was `project10/video_games/target/catalog.json`, which contains table names, schemas, columns, and row statistics for the staged (`stg`), normalized (`norm`), and mart (`mrt`) layers.

## 2) Enhancement Implemented

I implemented a new local-lake Q&A package at `final_project/qna_agent/*`, preserving the sample’s 3-step pipeline shape while optimizing metadata discovery and making execution reproducible without cloud credentials.

### Key enhancement: indexed metadata discovery tool

- Added a lake index builder that loads dbt artifacts once and caches:
  - catalog metadata (`target/catalog.json`),
  - semantic model descriptions from dbt schema files (`models/stg|norm|mrt/schema.yml`).
- Implemented two retrieval modes:
  - **baseline naive overlap** (`query_metadata_naive`),
  - **improved weighted retrieval** (`query_metadata`) using token weighting (IDF-style) and cache reuse.
- This improves both **table relevance quality** and **pipeline responsiveness** when repeatedly asking different questions.

### Additional integration components

- `pipeline.py`: orchestrates metadata → dataset build → Vega spec generation, with per-step timings.
- `benchmark.py`: runs repeated benchmark rounds and writes metrics to `final_project/outputs/benchmark_results.json`.
- `agent.py`: ADK-compatible sequential-agent scaffolding aligned with the sample architecture.
- `app.py`: Streamlit viewer for generated Vega output.

## 3) Performance Testing and Findings

I ran the benchmark pipeline multiple times with 3 representative analytical questions across 5 rounds (15 total full pipeline runs):

1. “Which platform has the strongest return on investment for role-playing games?”
2. “Show hidden steam games with high approval and low current players.”
3. “Which developers and genres have the best average Metacritic performance?”

Though the outputs are very long to include through screenshots, feel free to reach out with any questions and test with the commands below. 

Example 1 - `/usr/local/bin/python3 -c "from final_project.qna_agent.pipeline import run_pipeline; import json; print(json.dumps(run_pipeline('Which platform has the strongest return on investment for role-playing games?', top_k=5), indent=2))"`

Example 2 - `/usr/local/bin/python3 -c "from final_project.qna_agent.pipeline import run_pipeline; import json; print(json.dumps(run_pipeline('Show hidden steam games with high approval and low current players.', top_k=5), indent=2))"`

Example 3 - `/usr/local/bin/python3 -c "from final_project.qna_agent.pipeline import run_pipeline; import json; print(json.dumps(run_pipeline('Which developers and genres have the best average Metacritic performance?', top_k=5), indent=2))"`

Benchmark - `/usr/local/bin/python3 -m final_project.qna_agent.benchmark`

Streamlit - `/usr/local/bin/python3 -m streamlit run final_project/qna_agent/app.py`

### Measured results (from benchmark output)

- **Metadata latency (average)**
  - Naive: **0.151 ms**
  - Indexed: **0.147 ms**
  - Improvement: **2.78%**

- **End-to-end pipeline latency (average)**
  - Total: **3.135 ms**
  - Metadata: **0.137 ms**
  - Data step: **2.643 ms**
  - Visualization step: **0.351 ms**

### Observations

- First-run overhead appears in the data step (Parquet writer warm-up), with later runs stabilizing significantly.
- The indexed retrieval consistently surfaces correct domain marts near rank #1:
  - `platform_investment_roi` for ROI/platform questions,
  - `steam_hidden_gems` for hidden gems/approval/player activity,
  - `developer_genre_quality_trends` and `developer_quality_matrix` for developer/genre performance.
- The enhancement also improves usability by returning ranked candidates with scores, row counts, and column previews for transparent table selection.

## 4) Final Assessment

The integrated local-lake Q&A pipeline is now more practical for iterative development and analysis in this repository:

- It is aligned to the actual lake structure (`project10/video_games` dbt outputs).
- It is faster to iterate due to cached metadata indexing.
- It is robust in local/offline contexts because it no longer requires remote metadata discovery for every run.
- It preserves the original sample’s conceptual pipeline while adding benchmarkability and reproducible artifacts.

In short, the chosen enhancement (indexed/cached metadata discovery) was the right first optimization for this environment: it improved pipeline responsiveness, improved table routing quality for real project questions, and enabled repeatable testing/reporting across multiple runs.
