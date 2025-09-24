#!/bin/bash

# GPT models test script (Clean Code Version)
# Usage: bash clean_code/judge_gpt.sh [--retry-failed]


# Load environment variables from .env file
if [ -f .env ]; then
    source .env
    echo "✅ 已加载 .env 环境变量"
    echo "📝 当前环境变量:"
    echo "OPENAI_API_KEY=${OPENAI_API_KEY:-(未设置)}"
    echo "ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-(未设置)}"
else
    echo "⚠️ .env 文件不存在"
fi


# Parse command line arguments
RETRY_FAILED=""
if [[ "$1" == "--retry-failed" ]]; then
    RETRY_FAILED="--retry-failed"
    echo "🔄 启用重试失败记录模式"
fi

echo "🚀 开始测试 GPT 模型..."
echo "⏰ 开始时间: $(date)"

# Create directory structure for results
mkdir -p clean_code/results/logs
mkdir -p clean_code/results/gpt-4o-mini
mkdir -p clean_code/results/gpt-4o
mkdir -p clean_code/results/gpt-4.1-mini
mkdir -p clean_code/results/gpt-4.1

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

# Test gpt-4o-mini with output
echo "🔄 开始测试 gpt-4o-mini (with output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4o-mini --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4o-mini_with_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4o-mini without output
echo "🔄 开始测试 gpt-4o-mini (without output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4o-mini --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4o-mini_without_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4o with output
echo "🔄 开始测试 gpt-4o (with output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4o --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4o_with_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4o without output
echo "🔄 开始测试 gpt-4o (without output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4o --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4o_without_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4.1-mini with output
echo "🔄 开始测试 gpt-4.1-mini (with output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4.1-mini --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4.1-mini_with_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4.1-mini without output
echo "🔄 开始测试 gpt-4.1-mini (without output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4.1-mini --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4.1-mini_without_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4.1 with output
echo "🔄 开始测试 gpt-4.1 (with output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4.1 --workers 32 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4.1_with_output_$(date +%Y%m%d_%H%M%S).log

# Test gpt-4.1 without output
echo "🔄 开始测试 gpt-4.1 (without output)..."
python clean_code/eval_hf_data.py --judge-model gpt-4.1 --workers 32 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/gpt-4.1_without_output_$(date +%Y%m%d_%H%M%S).log


# Show results summary
echo ""
echo "📊 结果文件位置:"
echo "   GPT-4o-mini:"
echo "     - With output: clean_code/results/train-judge_gpt-4o-mini_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_gpt-4o-mini_without_output.jsonl"
echo "   GPT-4o:"
echo "     - With output: clean_code/results/train-judge_gpt-4o_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_gpt-4o_without_output.jsonl"
echo "   GPT-4.1-mini:"
echo "     - With output: clean_code/results/train-judge_gpt-4.1-mini_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_gpt-4.1-mini_without_output.jsonl"
echo "   GPT-4.1:"
echo "     - With output: clean_code/results/train-judge_gpt-4.1_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_gpt-4.1_without_output.jsonl"
echo "   - Progress files: clean_code/results/hf_evaluation_progress_gpt-*_*.json"
echo "   - Logs: clean_code/results/logs/"

echo ""
echo "✅ GPT 模型测试完成!"
echo "⏰ 结束时间: $(date)" 

# Usage examples:
# bash clean_code/judge_gpt.sh
# bash clean_code/judge_gpt.sh --retry-failed
