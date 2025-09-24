#!/bin/bash

# Moonshot AI Kimi-VL-A3B-Thinking-2506 model test script (Clean Code Version)
# Usage: bash clean_code/judge_moonshotai_Kimi-VL-A3B-Thinking-2506.sh [--retry-failed]

# Load environment variables from .env file
if [ -f .env ]; then
    source .env
    echo "✅ 已加载 .env 环境变量"
    echo "📝 当前环境变量:"
    echo "OPENAI_API_KEY=${OPENAI_API_KEY:-(未设置)}"
    echo "ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-(未设置)}"
    echo "MOONSHOT_API_KEY=${MOONSHOT_API_KEY:-(未设置)}"
else
    echo "⚠️ .env 文件不存在"
fi

# Parse command line arguments
RETRY_FAILED=""
if [[ "$1" == "--retry-failed" ]]; then
    RETRY_FAILED="--retry-failed"
    echo "🔄 启用重试失败记录模式"
fi

echo "🚀 开始测试 Moonshot AI Kimi-VL-A3B-Thinking-2506 模型..."
echo "⏰ 开始时间: $(date)"

# Create directory structure for results
mkdir -p clean_code/results/logs
mkdir -p clean_code/results/moonshotai_Kimi-VL-A3B-Thinking-2506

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

# Test moonshotai_Kimi-VL-A3B-Thinking-2506 with output
echo "🔄 开始测试 moonshotai_Kimi-VL-A3B-Thinking-2506 (with output)..."
python clean_code/eval_hf_data.py --judge-model moonshotai_Kimi-VL-A3B-Thinking-2506 --workers 16 $RETRY_FAILED 2>&1 | tee clean_code/results/logs/moonshotai_Kimi-VL-A3B-Thinking-2506_with_output_$(date +%Y%m%d_%H%M%S).log

# Test moonshotai_Kimi-VL-A3B-Thinking-2506 without output
echo "🔄 开始测试 moonshotai_Kimi-VL-A3B-Thinking-2506 (without output)..."
python clean_code/eval_hf_data.py --judge-model moonshotai_Kimi-VL-A3B-Thinking-2506 --workers 16 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/logs/moonshotai_Kimi-VL-A3B-Thinking-2506_without_output_$(date +%Y%m%d_%H%M%S).log

# Show results summary
echo ""
echo "📊 结果文件位置:"
echo "   Moonshot AI Kimi-VL-A3B-Thinking-2506:"
echo "     - With output: clean_code/results/train-judge_moonshotai_Kimi-VL-A3B-Thinking-2506_with_output.jsonl"
echo "     - Without output: clean_code/results/train-judge_moonshotai_Kimi-VL-A3B-Thinking-2506_without_output.jsonl"
echo "   - Progress files: clean_code/results/hf_evaluation_progress_moonshotai_Kimi-VL-A3B-Thinking-2506_*.json"
echo "   - Logs: clean_code/results/logs/"

echo ""
echo "✅ Moonshot AI Kimi-VL-A3B-Thinking-2506 模型测试完成!"
echo "⏰ 结束时间: $(date)"

# Usage examples:
# bash clean_code/judge_moonshotai_Kimi-VL-A3B-Thinking-2506.sh
# bash clean_code/judge_moonshotai_Kimi-VL-A3B-Thinking-2506.sh --retry-failed