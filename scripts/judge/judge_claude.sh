#!/bin/bash

# Claude models test script (Clean Code Version)
# Usage: bash clean_code/judge_claude.sh [--retry-failed]

# Load environment variables from .env file
if [ -f .env ]; then
    source .env
    echo "✅ 已加载 .env 环境变量"
    echo "📝 当前环境变量:"
    echo "OPENAI_API_KEY=${OPENAI_API_KEY:-(未设置)}"
    echo "ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-(未设置)}"
    echo "AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID:-(未设置)}"
    echo "AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY:-(未设置)}"
    echo "AWS_SESSION_TOKEN=${AWS_SESSION_TOKEN:-(未设置)}"
    echo "ISENGARD_PRODUCTION_ACCOUNT=${ISENGARD_PRODUCTION_ACCOUNT:-(未设置)}"
else
    echo "⚠️ .env 文件不存在"
fi



# Parse command line arguments
RETRY_FAILED=""
if [[ "$1" == "--retry-failed" ]]; then
    RETRY_FAILED="--retry-failed"
    echo "🔄 启用重试失败记录模式"
fi

echo "🚀 开始测试 Claude 模型..."
echo "⏰ 开始时间: $(date)"

# Create directory structure for results
mkdir -p clean_code/results/logs
mkdir -p clean_code/results/sonnet35v2
mkdir -p clean_code/results/sonnet37v1
mkdir -p clean_code/results/sonnet4

echo "📁 目录结构创建完成"

# Check if HF data exists
if [ ! -f "clean_code/data/rewardbench/train.jsonl" ]; then
    echo "📥 数据文件不存在，开始下载..."
    python clean_code/download_bigcodearena_dataset.py
    if [ $? -ne 0 ]; then
        echo "❌ 数据下载失败，退出"
        exit 1
    fi
fi

# Test sonnet35v2 with output
echo "🔄 开始测试 sonnet35v2 (with output)..."
python clean_code/eval_hf_data.py --judge-model sonnet35v2 --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/sonnet35v2_with_output_$(date +%Y%m%d_%H%M%S).log

# Test sonnet35v2 without output
echo "🔄 开始测试 sonnet35v2 (without output)..."
python clean_code/eval_hf_data.py --judge-model sonnet35v2 --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/sonnet35v2_without_output_$(date +%Y%m%d_%H%M%S).log

# Test sonnet37v1 with output
echo "🔄 开始测试 sonnet37v1 (with output)..."
python clean_code/eval_hf_data.py --judge-model sonnet37v1 --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/sonnet37v1_with_output_$(date +%Y%m%d_%H%M%S).log

# Test sonnet37v1 without output
echo "🔄 开始测试 sonnet37v1 (without output)..."
python clean_code/eval_hf_data.py --judge-model sonnet37v1 --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/sonnet37v1_without_output_$(date +%Y%m%d_%H%M%S).log

# Test sonnet4 with output
echo "🔄 开始测试 sonnet4 (with output)..."
python clean_code/eval_hf_data.py --judge-model sonnet4 --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/sonnet4_with_output_$(date +%Y%m%d_%H%M%S).log

# Test sonnet4 without output
echo "🔄 开始测试 sonnet4 (without output)..."
python clean_code/eval_hf_data.py --judge-model sonnet4 --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/sonnet4_without_output_$(date +%Y%m%d_%H%M%S).log

# Show results summary
echo ""
echo "📊 结果文件位置:"
echo "   Sonnet 3.5 v2:"
echo "     - With output: clean_code/results/train-judge_sonnet35v2_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_sonnet35v2_without_output.jsonl"
echo "   Sonnet 3.7 v1:"
echo "     - With output: clean_code/results/train-judge_sonnet37v1_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_sonnet37v1_without_output.jsonl"
echo "   Sonnet 4:"
echo "     - With output: clean_code/results/train-judge_sonnet4_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_sonnet4_without_output.jsonl"
echo "   - Progress files: clean_code/results/hf_evaluation_progress_sonnet*_*.json"
echo "   - Logs: clean_code/results/logs/"

echo ""
echo "✅ Claude 模型测试完成!"
echo "⏰ 结束时间: $(date)"

# Usage examples:
# bash clean_code/judge_claude.sh
# bash clean_code/judge_claude.sh --retry-failed