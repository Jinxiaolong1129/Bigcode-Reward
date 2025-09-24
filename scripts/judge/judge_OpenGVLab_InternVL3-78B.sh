#!/bin/bash

# OpenGVLab InternVL3-78B model test script (Clean Code Version)
# Usage: bash clean_code/judge_OpenGVLab_InternVL3-78B.sh [--retry-failed]

# Load environment variables from .env file
if [ -f .env ]; then
    source .env
    echo "✅ 已加载 .env 环境变量"
    echo "📝 当前环境变量:"
    echo "OPENAI_API_KEY=${OPENAI_API_KEY:-(未设置)}"
    echo "ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-(未设置)}"
    echo "HUGGINGFACE_API_KEY=${HUGGINGFACE_API_KEY:-(未设置)}"
else
    echo "⚠️ .env 文件不存在"
fi

# Parse command line arguments
RETRY_FAILED=""
if [[ "$1" == "--retry-failed" ]]; then
    RETRY_FAILED="--retry-failed"
    echo "🔄 启用重试失败记录模式"
fi

echo "🚀 开始测试 OpenGVLab InternVL3-78B 模型..."
echo "⏰ 开始时间: $(date)"

# Create directory structure for results
mkdir -p clean_code/results/logs
mkdir -p clean_code/results/OpenGVLab_InternVL3-78B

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

# Test OpenGVLab_InternVL3-78B with output
echo "🔄 开始测试 OpenGVLab_InternVL3-78B (with output)..."
python clean_code/eval_hf_data.py --judge-model OpenGVLab_InternVL3-78B --workers 16 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/OpenGVLab_InternVL3-78B_with_output_$(date +%Y%m%d_%H%M%S).log

# Test OpenGVLab_InternVL3-78B without output (commented out as in original)
echo "🔄 开始测试 OpenGVLab_InternVL3-78B (without output)..."
echo "⚠️ Without output test is currently disabled for this model"
# python clean_code/eval_hf_data.py --judge-model OpenGVLab_InternVL3-78B --workers 16 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/OpenGVLab_InternVL3-78B_without_output_$(date +%Y%m%d_%H%M%S).log

# Show results summary
echo ""
echo "📊 结果文件位置:"
echo "   OpenGVLab InternVL3-78B:"
echo "     - With output: clean_code/results/train-judge_OpenGVLab_InternVL3-78B_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_OpenGVLab_InternVL3-78B_without_output.jsonl (disabled)"
echo "   - Progress files: clean_code/results/hf_evaluation_progress_OpenGVLab_InternVL3-78B_*.json"
echo "   - Logs: clean_code/results/logs/"

echo ""
echo "✅ OpenGVLab InternVL3-78B 模型测试完成!"
echo "⏰ 结束时间: $(date)"

# Usage examples:
# bash clean_code/judge_OpenGVLab_InternVL3-78B.sh
# bash clean_code/judge_OpenGVLab_InternVL3-78B.sh --retry-failed