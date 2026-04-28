from __future__ import annotations

try:
    from google.adk.agents.llm_agent import LlmAgent
    from google.adk.agents.sequential_agent import SequentialAgent
except Exception:  # pragma: no cover
    LlmAgent = None
    SequentialAgent = None

from .tools.data_tool import build_summary_dataset, suggest_sql, write_dataset
from .tools.metadata_tool import build_lake_index, query_metadata
from .tools.vis_tool import make_vega_spec, write_vega_spec


if LlmAgent and SequentialAgent:
    metadata_agent = LlmAgent(
        name="metadata_agent",
        model="gemini-2.5-pro",
        description="Finds the best-fitting dbt lake tables for a user question.",
        instruction=(
            "You are a metadata routing agent for the local video games lake. "
            "1) Call build_lake_index once at the start. "
            "2) Call query_metadata with the user question. "
            "3) Return the top relevant table names with a short rationale."
        ),
        tools=[build_lake_index, query_metadata],
    )

    mart_agent = LlmAgent(
        name="mart_agent",
        model="gemini-2.5-pro",
        description="Builds a concise dataset and SQL suggestion from selected lake tables.",
        instruction=(
            "You are a data shaping agent. "
            "1) Use suggest_sql for a SQL draft. "
            "2) Use build_summary_dataset to build a compact table-level result. "
            "3) Persist with write_dataset."
        ),
        tools=[suggest_sql, build_summary_dataset, write_dataset],
    )

    vis_agent = LlmAgent(
        name="vis_agent",
        model="gemini-2.5-pro",
        description="Generates and stores a Vega-Lite view of pipeline output.",
        instruction=(
            "Create a vega-lite spec using make_vega_spec and persist with write_vega_spec."
        ),
        tools=[make_vega_spec, write_vega_spec],
    )

    root_agent = SequentialAgent(
        name="root_agent",
        description="Local-lake Q&A pipeline agent for the DataIntegration video games lake.",
        sub_agents=[metadata_agent, mart_agent, vis_agent],
    )
else:
    root_agent = None
