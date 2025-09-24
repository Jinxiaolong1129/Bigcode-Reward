# BigCodeArena Analysis Suite

A comprehensive analysis toolkit for evaluating judge models and computing ELO ratings from BigCodeArena and RewardBench datasets.

## Overview

This repository contains scripts for downloading, processing, and analyzing judge model performance data from Hugging Face datasets. The suite provides tools for:

- **Dataset Management**: Download and preprocess BigCodeArena and judge results datasets
- **Judge Model Evaluation**: Run LLM-as-a-Judge evaluations on code comparison tasks
- **Performance Analysis**: Analyze judge model performance against human votes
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

### 2. Judge Model Evaluation Scripts

#### `eval_hf_data.py`
Main script for running LLM-as-a-Judge evaluations on BigCodeArena data.

**Key Features:**
- **Multi-model Support**: Supports various judge models including GPT-4, Claude, and locally deployed models
- **Execution Mode Options**: Evaluate with or without execution results and screenshots
- **Multithreaded Processing**: Concurrent evaluation with configurable worker threads
- **Checkpoint Recovery**: Resume interrupted evaluations with progress tracking
- **Incremental Saving**: Results saved incrementally to prevent data loss
- **Content Truncation**: Smart content management for different model context limits

**Supported Judge Models:**
- **OpenAI Models**: `gpt-4o`, `gpt-4o-mini`, `gpt-4.1`, `gpt-4.1-mini`
- **Claude Models**: `sonnet35v2`, `sonnet37v1`, `sonnet4`, `haiku35v1`
- **Local SGLang Models**: `qwen2.5-vl-32b`, `qwen2.5-vl-72b`, `glm-4.5v`, `gemma-3-27b`, `OpenGVLab_InternVL3-38B`, `OpenGVLab_InternVL3-78B`, and more

**Usage:**
```bash
# Basic evaluation with execution results
python eval_hf_data.py --judge-model gpt-4o --workers 8

# Evaluation without execution results (code-only)
python eval_hf_data.py --judge-model sonnet35v2 --no-output --workers 4

# Resume failed evaluations
python eval_hf_data.py --judge-model gpt-4o --retry-failed

# Limit number of records for testing
python eval_hf_data.py --judge-model gpt-4o --max-records 100
```

**Output Structure:**
```
results/
├── {model_name}/
│   ├── with_execution/
│   │   ├── train-judge_{model}_with_execution.jsonl
│   │   └── jsonl_experiment_progress_{model}_with_execution.json
│   └── without_execution/
│       ├── train-judge_{model}_without_execution.jsonl
│       └── jsonl_experiment_progress_{model}_without_execution.json
└── logs/
    └── {model}_{mode}_{timestamp}.log
```

#### `code_arena_judger.py`
Core judger implementation providing the LLM-as-a-Judge functionality.

**Key Features:**
- **Unified Prompt System**: Consistent evaluation prompts across all models
- **Image Processing**: Screenshot compression and base64 encoding for visual models
- **Context Window Management**: Automatic content truncation based on model limits
- **Thread-Safe Operations**: Concurrent evaluation support with rate limiting
- **JSON Response Parsing**: Structured judgment extraction with fallback mechanisms
- **Error Recovery**: Robust error handling and retry mechanisms

#### Judge Execution Scripts (`scripts/judge/`)

Automated batch evaluation scripts for different model families:

##### `judge_gpt.sh`
Evaluates all GPT models (gpt-4o, gpt-4o-mini, gpt-4.1, gpt-4.1-mini) in both execution modes.

```bash
# Run all GPT model evaluations
bash scripts/judge/judge_gpt.sh

# Retry failed evaluations
bash scripts/judge/judge_gpt.sh --retry-failed
```

##### `judge_claude.sh`
Evaluates all Claude models (sonnet35v2, sonnet37v1, sonnet4) in both execution modes.

```bash
# Run all Claude model evaluations
bash scripts/judge/judge_claude.sh

# Retry failed evaluations
bash scripts/judge/judge_claude.sh --retry-failed
```

##### Other Judge Scripts
- `judge_qwen2.5-vl-32b.sh` / `judge_qwen2.5-vl-72b.sh`: Qwen vision-language models
- `judge_glm-4.5v.sh`: GLM multimodal model
- `judge_gemma-3-27b.sh`: Google Gemma model
- `judge_OpenGVLab_InternVL3-38B.sh` / `judge_OpenGVLab_InternVL3-78B.sh`: InternVL models
- `judge_XiaomiMiMo_MiMo-VL-7B-RL.sh`: Xiaomi MiMo vision-language model
- `judge_moonshotai_Kimi-VL-A3B-Thinking-2506.sh`: Moonshot Kimi model

### 3. Analysis Scripts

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
# Core dependencies
pip install datasets numpy pandas scikit-learn scipy matplotlib seaborn tqdm

# LLM API dependencies
pip install litellm openai anthropic

# Image processing (for screenshot handling)
pip install Pillow

# Optional: For local model deployment
pip install sglang
```

### Environment Setup
1. **API Keys**: Set up API keys for the models you want to use
2. **Local Models**: For SGLang models, ensure local deployment is running on `localhost:30000`
3. **AWS Credentials**: Required for Claude models via Bedrock

### Directory Structure
The scripts will create the following directory structure:
```
clean_code/
├── data/
│   ├── rewardbench/           # BigCodeArena dataset (human votes)
│   └── judge_results_dataset/ # Judge model results
├── results/                   # Judge evaluation results
│   ├── {model_name}/
│   │   ├── with_execution/    # Results including execution outputs
│   │   └── without_execution/ # Code-only evaluation results
│   └── logs/                  # Execution logs
├── scripts/
│   └── judge/                 # Judge execution scripts
├── prompts/                   # Judge prompt templates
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

2. **Set up environment variables:**
```bash
# Create .env file with API keys
echo "OPENAI_API_KEY=your_openai_key" > .env
echo "ANTHROPIC_API_KEY=your_anthropic_key" >> .env
echo "AWS_ACCESS_KEY_ID=your_aws_key" >> .env
echo "AWS_SECRET_ACCESS_KEY=your_aws_secret" >> .env
```

3. **Run judge evaluations:**
```bash
# Single model evaluation
python eval_hf_data.py --judge-model gpt-4o --workers 8

# Batch evaluation using scripts
bash scripts/judge/judge_gpt.sh
bash scripts/judge/judge_claude.sh

# Code-only evaluation (without execution results)
python eval_hf_data.py --judge-model sonnet35v2 --no-output --workers 4
```

4. **Run analysis:**
```bash
# Analyze judge model performance
python analyze_model_judge_results.py

# Compute ELO ratings and correlations
python analyze_elo.py
```

## Key Analysis Results

### Judge Model Evaluation Results
The evaluation system provides comprehensive metrics for comparing different judge models:

- **Performance Rankings**: Models ranked by accuracy, F1-score, Cohen's Kappa, and Matthews Correlation Coefficient
- **Execution Mode Impact**: Comparison of performance with and without execution context
- **Label Merging Analysis**: Shows improvement when merging tie/both_bad into uncertain category
- **Per-class Performance**: Detailed precision, recall, and F1-score for each vote type

### Judge Model Comparison Modes

#### With Execution Mode
- Includes code, execution outputs, and screenshots
- Provides comprehensive context for judgment
- Better performance on tasks requiring runtime verification
- Higher computational cost and token usage

#### Without Execution Mode (Code-Only)
- Evaluates based solely on code quality and correctness
- Faster evaluation with lower token usage
- Focus on static code analysis capabilities
- Useful for understanding pure code comprehension abilities

### ELO Rating Analysis
- **Human vs Model Correlations**: Ranking of judge models by alignment with human preferences
- **Inter-model Correlations**: Agreement patterns between different judge models
- **Mode Comparisons**: Correlation between with_execution and without_execution modes
- **Battle Statistics**: Win/tie/loss records for each model in head-to-head comparisons

## Data Sources

- **BigCodeArena Dataset**: `Bruce-Jin/BigCodeArena-with-screenshots` - Contains human voting data for code generation tasks
- **Judge Results Dataset**: `Bruce-Jin/judge-results-dataset` - Contains judge model predictions for the same tasks


## Judge Evaluation Workflow

### 1. Preparation
```bash
# Download the dataset
python download_bigcodearena_dataset.py

# Set up environment variables
source .env  # or create .env file with API keys
```

### 2. Single Model Evaluation
```bash
# Test with a small subset first
python eval_hf_data.py --judge-model gpt-4o --max-records 10 --workers 1

# Full evaluation with execution context
python eval_hf_data.py --judge-model gpt-4o --workers 8

# Code-only evaluation
python eval_hf_data.py --judge-model gpt-4o --no-output --workers 8
```

### 3. Batch Evaluation
```bash
# Evaluate all GPT models
bash scripts/judge/judge_gpt.sh

# Evaluate all Claude models  
bash scripts/judge/judge_claude.sh

# Evaluate specific local models
bash scripts/judge/judge_qwen2.5-vl-72b.sh
```

### 4. Resume Interrupted Evaluations
```bash
# Resume any failed evaluations
python eval_hf_data.py --judge-model gpt-4o --retry-failed
bash scripts/judge/judge_gpt.sh --retry-failed
```

### 5. Monitor Progress
- Check progress files: `results/{model}/{mode}/jsonl_experiment_progress_*.json`
- View logs: `results/logs/{model}_{mode}_{timestamp}.log`
- Monitor incremental results: `results/{model}/{mode}/train-judge_*.jsonl`


## License

This project is designed for research and evaluation purposes. Please cite the original datasets when using this code in publications.
