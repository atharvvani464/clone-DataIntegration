from __future__ import annotations

import json

import streamlit as st

try:
    from .utils import ensure_output_dir
except ImportError:
    from final_project.qna_agent.utils import ensure_output_dir


def load_vega_spec() -> dict:
    path = ensure_output_dir() / "vega_spec.json"
    return json.loads(path.read_text())


st.set_page_config(page_title="Video Games Q&A Agent", page_icon="🎮", layout="wide")
st.title("🎮 Video Games Lake Q&A Agent")
st.subheader("Latest AI-assisted table relevance visualization")

try:
    st.vega_lite_chart(load_vega_spec(), theme="streamlit", use_container_width=True)
except Exception as exc:
    st.error(f"Could not load generated vega spec: {exc}")
