#!/bin/bash

# XiaomiMiMo_MiMo-VL-7B-RL model test script (Clean Code Version)
# Usage: bash clean_code/judge_XiaomiMiMo_MiMo-VL-7B-RL.sh [--retry-failed]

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

echo "🚀 开始测试 XiaomiMiMo_MiMo-VL-7B-RL 模型..."
echo "⏰ 开始时间: $(date)"

# Create directory structure for results
mkdir -p clean_code/results/logs
mkdir -p clean_code/results/XiaomiMiMo_MiMo-VL-7B-RL/with_execution
mkdir -p clean_code/results/XiaomiMiMo_MiMo-VL-7B-RL/without_execution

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


# Test XiaomiMiMo_MiMo-VL-7B-RL with execution
echo "🔄 开始测试 XiaomiMiMo_MiMo-VL-7B-RL (with execution)..."
python clean_code/eval_hf_data.py --judge-model XiaomiMiMo_MiMo-VL-7B-RL --workers 16 $RETRY_FAILED 2>&1 | tee clean_code/results/XiaomiMiMo_MiMo-VL-7B-RL/with_execution/execution_log_$(date +%Y%m%d_%H%M%S).log

# Test XiaomiMiMo_MiMo-VL-7B-RL without execution
echo "🔄 开始测试 XiaomiMiMo_MiMo-VL-7B-RL (without execution)..."
python clean_code/eval_hf_data.py --judge-model XiaomiMiMo_MiMo-VL-7B-RL --workers 16 --no-output $RETRY_FAILED 2>&1 | tee clean_code/results/XiaomiMiMo_MiMo-VL-7B-RL/without_execution/execution_log_$(date +%Y%m%d_%H%M%S).log

# Show results summary
echo ""
echo "📊 结果文件位置:"
echo "   - With execution: clean_code/results/XiaomiMiMo_MiMo-VL-7B-RL/with_execution/"
echo "   - Without execution: clean_code/results/XiaomiMiMo_MiMo-VL-7B-RL/without_execution/"
echo "   - Result files: train-judge_XiaomiMiMo_MiMo-VL-7B-RL_with_execution.jsonl / train-judge_XiaomiMiMo_MiMo-VL-7B-RL_without_execution.jsonl"
echo "   - Progress files: jsonl_experiment_progress_XiaomiMiMo_MiMo-VL-7B-RL_*.json"
echo "   - Execution logs: execution_log_*.log"

echo ""
echo "✅ XiaomiMiMo_MiMo-VL-7B-RL 模型测试完成!"
echo "⏰ 结束时间: $(date)" 

# Usage examples:
# bash clean_code/judge_XiaomiMiMo_MiMo-VL-7B-RL.sh
# bash clean_code/judge_XiaomiMiMo_MiMo-VL-7B-RL.sh --retry-failed
