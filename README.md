# BigCodeArena Analysis Suite

A comprehensive analysis toolkit for evaluating judge models and computing ELO ratings from BigCodeArena and RewardBench datasets.

## Overview

This repository contains scripts for downloading, processing, and analyzing judge model performance data from Hugging Face datasets. The suite provides tools for:

- **Dataset Management**: Download and preprocess BigCodeArena and judge results datasets
- **Judge Model Evaluation**: Analyze judge model performance against human votes
- **ELO Rating Computation**: Calculate ELO ratings and correlation analysis
- **Comprehensive Reporting**: Generate detailed analysis reports and visualizations

## Scripts Overview

### 1. Data Download Scripts

#### `download_bigcodearena_dataset.py`
Downloads the `Bruce-Jin/BigCodeArena-with-screenshots` dataset from Hugging Face Hub.

**Features:**
- Downloads complete BigCodeArena dataset with human voting data
- Filters out large binary fields (screenshots, execution outputs) to reduce file size
- Saves data as JSONL files in `clean_code/data/rewardbench/`
- Preserves core evaluation data including human votes and model comparisons

**Usage:**
```bash
python download_bigcodearena_dataset.py
```

#### `download_model_judge_results_dataset.py`
Downloads the `Bruce-Jin/judge-results-dataset` containing judge model evaluations.

**Features:**
- Downloads judge results for multiple models and execution modes
- Saves data as JSONL files in `clean_code/data/judge_results_dataset/`
- Preserves all judge model predictions and metadata

**Usage:**
```bash
python download_model_judge_results_dataset.py
```

### 2. Analysis Scripts

#### `analyze_model_judge_results.py`
Comprehensive evaluation of judge model performance against human votes.

**Key Features:**
- **Multi-class Classification Analysis**: Evaluates 4-class (vote_left, vote_right, vote_tie, vote_both_bad) and merged 3-class (vote_left, vote_right, vote_uncertain) performance
- **Performance Metrics**: Accuracy, Precision, Recall, F1-Score, Cohen's Kappa, Matthews Correlation Coefficient
- **Execution Mode Comparison**: Analyzes performance with and without execution context
- **Category-wise Analysis**: Breaks down performance by problem categories
- **Detailed Reporting**: Generates comprehensive text and JSON reports

**Key Metrics:**
- **Accuracy**: Overall correctness rate
- **Macro F1-Score**: Average F1-score across all classes (handles class imbalance)
- **Cohen's Kappa**: Agreement beyond chance level (>0.6 = substantial agreement)
- **Matthews Correlation Coefficient**: Balanced measure considering all confusion matrix elements

**Usage:**
```bash
python analyze_model_judge_results.py
```

**Output Files:**
- `judge_evaluation_report.txt`: Human-readable comprehensive report
- `judge_evaluation_report.json`: Complete JSON report with all metrics
- `merged_3class_summary.json`: Summary of merged 3-class evaluation results
- Individual model result files: `{model}_{execution_type}_results.json`

#### `analyze_elo.py`
Computes ELO ratings and correlation analysis for judge models and human votes.

**Key Features:**
- **ELO Rating Computation**: Uses online ELO algorithm with bootstrap confidence intervals
- **Correlation Analysis**: Spearman and Pearson correlations between different rating systems
- **Human vs Model Comparison**: Ranks judge models by correlation with human preferences
- **Mode Comparison**: Analyzes correlation between with_execution and without_execution modes
- **Visualization**: Generates correlation matrices and scatter plots
- **Battle Statistics**: Win/tie/loss statistics for each model

**ELO Parameters:**
- K-factor: 4 (learning rate)
- Scale: 400 (rating scale)
- Base: 10 (logistic base)
- Initial Rating: 1000

**Usage:**
```bash
python analyze_elo.py
```

**Output Files:**
- `elo_analysis_report.txt`: Human-readable ELO analysis report
- `elo_analysis_report.json`: Complete JSON report with all ELO data
- `human_votes_elo.json`: Human vote ELO ratings
- `{model}_elo.json`: Individual model ELO ratings
- `overall_correlation_matrix.png`: Correlation heatmap visualization
- `scatter_*.png`: Pairwise scatter plots between rating systems

## Installation

### Prerequisites
```bash
pip install datasets numpy pandas scikit-learn scipy matplotlib seaborn tqdm
```

### Directory Structure
The scripts will create the following directory structure:
```
clean_code/
├── data/
│   ├── rewardbench/           # BigCodeArena dataset (human votes)
│   └── judge_results_dataset/ # Judge model results
├── analysis_results_elo/      # ELO analysis outputs
└── analysis_results_model_judge/ # Judge evaluation outputs
```

## Quick Start

1. **Download datasets:**
```bash
# Download BigCodeArena dataset (human votes)
python download_bigcodearena_dataset.py

# Download judge results dataset
python download_model_judge_results_dataset.py
```

2. **Run analysis:**
```bash
# Analyze judge model performance
python analyze_model_judge_results.py

# Compute ELO ratings and correlations
python analyze_elo.py
```

## Key Analysis Results

### Judge Model Evaluation
- **Performance Rankings**: Models ranked by accuracy, F1-score, Cohen's Kappa, and Matthews Correlation Coefficient
- **Execution Mode Impact**: Comparison of performance with and without execution context
- **Label Merging Analysis**: Shows improvement when merging tie/both_bad into uncertain category
- **Per-class Performance**: Detailed precision, recall, and F1-score for each vote type

### ELO Rating Analysis
- **Human vs Model Correlations**: Ranking of judge models by alignment with human preferences
- **Inter-model Correlations**: Agreement patterns between different judge models
- **Mode Comparisons**: Correlation between with_execution and without_execution modes
- **Battle Statistics**: Win/tie/loss records for each model in head-to-head comparisons

## Data Sources

- **BigCodeArena Dataset**: `Bruce-Jin/BigCodeArena-with-screenshots` - Contains human voting data for code generation tasks
- **Judge Results Dataset**: `Bruce-Jin/judge-results-dataset` - Contains judge model predictions for the same tasks

## Output Interpretation

### Judge Model Metrics
- **Accuracy > 0.7**: Good performance
- **Cohen's Kappa > 0.6**: Substantial agreement with humans
- **Matthews Correlation Coefficient > 0.5**: Strong correlation

### ELO Ratings
- **Higher ELO**: Better performance in head-to-head comparisons
- **Confidence Intervals**: Bootstrap-based uncertainty estimates
- **Correlation > 0.7**: Strong agreement between rating systems

## Contributing

When adding new analysis features:
1. Follow the existing code structure and documentation style
2. Add comprehensive logging for debugging
3. Generate both JSON and human-readable text outputs
4. Include statistical significance testing where appropriate

## License

This project is designed for research and evaluation purposes. Please cite the original datasets when using this code in publications.
