# Global Security Risk Analysis

This project analyzes cross-country terrorism data from the Vision of Humanity Global Terrorism Index. The goal is to answer a set of descriptive questions about terrorism patterns across countries and continents, with a focus on ranking changes over time, regional comparisons, and incident-level patterns in 2022.

This project is part of my effort to build a reproducible portfolio in R for future predoc and master’s applications. It follows a structured workflow with separate scripts for data ingestion, cleaning, analysis, and visualization.

## Data Source

The main data comes from Vision of Humanity's public release data:

- Global Terrorism Index public release data
- Countries and continents reference data

Source:
https://www.visionofhumanity.org/public-release-data/

## Project Structure

```text
Global_security_risk_analysis/
│
├── data/
│   ├── raw/          # Original source data
│   ├── interim/      # Intermediate datasets created during cleaning
│   └── cleaned/      # Final analysis-ready datasets
│
├── scripts/
│   ├── 01_ingest.R   # Load raw files and save interim datasets
│   ├── 02_clean.R    # Clean and reshape data into panel format
│   ├── 03_analysis.R # Answer analysis questions and create summary tables
│   └── 04_viz.R      # Create and save visualizations
│
├── outputs/
│   ├── figs/         # Saved figures
│   ├── logs/         # Script logs
│   └── tabs/         # Saved tables
│
├── reports/
│   └── report.qmd    # Quarto report
│
├── README.md
├── .gitignore
├── MAKEFILE
└── quarto.yml


