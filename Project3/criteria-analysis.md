Criteria Analysis – Video Games Lakehouse Project
Project Overview

This project builds a lakehouse architecture on Google Cloud Platform for real-world video game data. Raw datasets from multiple providers are ingested into Google Cloud Storage, converted into Parquet, organized into a structured lakehouse layout, and loaded into BigQuery for analytics. The system supports multiple logical entities, heterogeneous data formats, anomaly analysis, and schema evolution.

The lakehouse contains data related to:

Computer Games

Steam Store Games

Stream Games

Nintendo Games

Metacritic Scores

Most Played Games

Video Game Reviews

Video Game Sales

These datasets are stored in a raw layer (initial-load) and transformed into a curated lakehouse layer (computer_games-lakehouse) using Parquet and BigQuery.

Criterion 1 – Real-World Data with Consistency

Status: Satisfied

All datasets originate from real-world public sources including Steam, Metacritic, Nintendo listings, sales datasets, and gameplay statistics. No synthetic data was generated.

Consistency is enforced by:

Preserving original identifiers (game titles, AppIDs)

Maintaining functional dependencies within tables (e.g., Name → metrics)

Converting all datasets to Parquet before ingestion into BigQuery

Ensuring schema consistency during loading

Examples:

Steam AppID uniquely identifies games across Steam datasets

Game names remain consistent across popularity, metadata, and review tables

Criterion 2 – Multiple Data Sources (≥ 4 Providers)

Status: Satisfied

This project uses more than four independent providers:

Steam Store datasets

Metacritic Games Dataset

Nintendo Games Dataset

Stream Games Dataset

Video Game Reviews dataset

Video Game Sales dataset

Most Played Games dataset

This exceeds the minimum requirement of four distinct providers.

Criterion 3 – Multiple Logical Entities

Status: Satisfied

The lakehouse is composed of many logical entities, each represented as separate datasets/tables:

Steam Games

Popular Steam Games

Steam Descriptions

Steam Media

Steam Requirements

Steam Support Info

Steam Tags

Nintendo Games

Metacritic Scores

Video Game Reviews

Video Game Sales

Most Played Games

Each entity represents a distinct real-world concept and is modeled independently.

Criterion 4 – Raw Layer Contains Incorrect or Suboptimal Data Types

Status: Satisfied

In the raw layer:

Dates are stored as strings

Numeric values appear as strings

Mixed object columns exist

JSON fields are ingested without normalization

Examples:

Steam JSON files contain nested structures

Review datasets contain free-form text

Popular Steam Games initially store numeric metrics as strings

These issues are intentionally preserved in the raw layer and corrected later during transformation.

Criterion 5 – At Least One Unstructured Data Source

Status: Satisfied

This project includes a highly unstructured dataset in the form of video game reviews. These reviews consist of long-form, free-text user-generated content with no fixed structure, varying length, informal language, and inconsistent formatting. Originally in a semi-structured format, we converted this file to .txt(unstructured) and a csv file using a python script.

Path: video-gamez/initial-load/Video Game Reviews/initial-load_Video Game Reviews_reviews_Video_Games_5.txt

The Video Game Reviews dataset contains natural language fields such as summary and review_text, which represent raw human-written opinions and feedback. This data is inherently unstructured and requires downstream processing and feature extraction (e.g., sentiment-related metrics and text statistics) before being stored in Parquet and loaded into the lakehouse. These serve as our newly derived attributes.

Because the reviews are purely text-based and originate from real-world user submissions, they clearly satisfy the requirement for at least one unstructured data source in the lakehouse architecture.

Criterion 6 – Six Types of Anomalies

All six anomaly types are present and documented:

1. Missing Values

Null prices

Missing review text

Absent system requirements

2. Duplicate Records

Duplicate game titles across providers

Repeated AppIDs in Steam datasets

3. Type Mismatches

Numbers stored as strings

Boolean fields encoded as text

Dates stored as VARCHAR

4. Outliers

Extremely high peak CCU values

Unrealistic ownership estimates

Abnormally large review counts

5. Structural Anomalies

Nested JSON structures

Inconsistent column layouts between Steam datasets

Variable schemas across providers

6. Semantic Inconsistencies

Same game with different naming conventions

Platform differences (Windows/Mac/Linux)

Conflicting genre labels

All anomalies are retained in the raw layer and addressed downstream.

Criterion 7 – Raw → Curated Transformation

Status: Satisfied

Transformation steps include:

CSV/JSON → Parquet conversion

Object columns cast to string for Parquet compatibility

Files organized into lakehouse folders

BigQuery ingestion from Parquet

Raw data lives in:

gs://video-gamez/initial-load/


Curated lakehouse data lives in:

gs://video-gamez/computer_games-lakehouse/

Criterion 8 – Lakehouse Storage Architecture

Status: Satisfied

The lakehouse is implemented using:

Google Cloud Storage

Parquet files

Folder-based entity separation

BigQuery external/internal tables

Each dataset has its own directory:

Steam Store games

Nintendo Games

Metacritic

Reviews

Sales

Popular Steam Games

This follows lakehouse best practices.

Criterion 9 – BigQuery Integration

Status: Satisfied

All curated Parquet datasets are loaded into BigQuery tables:

Dataset:

video_games_db


Tables include:

steam_games

populat_steam_games

metacritic_scores

nintendo_games

video_game_reviews

vgchartz_sales

BigQuery is used for schema inspection, querying, and validation.

Criterion 10 – Documentation and Reproducibility

Status: Satisfied

The project includes:

Jupyter notebook for ingestion

GCS lakehouse structure

BigQuery tables

This criteria-analysis.md file


All steps are reproducible via the notebook.
