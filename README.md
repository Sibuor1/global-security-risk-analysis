# This project looks at data on terrorism from the vision of humanity.I became interested in this data in the wake of recent occurences in the middle east invovling,Israel,Iran and all the other parties
# The main goal is to analysis and answer questions on the topic of terrorism 
# The folder strcture is as follows:
## project structure
Global_security_risk_analysis/
│
├── data/
│ ├── raw/ # Original data (not tracked in Git)
│ ├── interim/ # Intermediate datasets
│ └── cleaned/ # Final analysis-ready data
│
├── scripts/
│ ├── 01_ingest.R
│ ├── 02_clean.R
│ ├── 03_analysis.R
│ └── 04_visualization.R
│
├── outputs/
│ ├── figures/
│ ├── tables/
│ └── logs/
│
├── reports/
│ └── report.qmd
│
├── README.md
├── .gitignore
└── _quarto.yml

The link to the dataset is "  https://www.visionofhumanity.org/public-release-data/"