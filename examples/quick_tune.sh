#!/usr/bin/env bash
#
# 快速参数调优脚本
#
# 自动测试多组参数，找到最佳配置
#

set -euo pipefail

VIDEO="${1:?请提供视频文件}"

# 颜色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}快速参数调优${NC}"
echo -e "${BLUE}========================================${NC}"
echo
echo "视频: $VIDEO"
echo

# 测试参数组合
THRESHOLDS=(0.05 0.10 0.15 0.20)
MIN_GAPS=(0.5 1.0 1.5 2.0)
OFFSET=0.3

echo "将测试以下参数组合:"
echo "  阈值: ${THRESHOLDS[@]}"
echo "  最小间隔: ${MIN_GAPS[@]}"
echo "  偏移量: ${OFFSET}"
echo

read -p "开始测试? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 0
fi

BEST_COUNT=0
BEST_PARAMS=""

for THRESH in "${THRESHOLDS[@]}"; do
    for GAP in "${MIN_GAPS[@]}"; do
        DIR="out_thresh_${THRESH}_gap_${GAP}"

        echo -e "${YELLOW}[测试中] threshold=$THRESH, min_gap=$GAP${NC}"

        # 运行
        if ./run.sh "$VIDEO" "$THRESH" "$GAP" "$OFFSET" png > /dev/null 2>&1; then
            COUNT=$(ls out/slides/*.png 2>/dev/null | wc -l)

            echo -e "  ${GREEN}✓${NC} 检测到 $COUNT 张截图"

            # 更新最佳参数
            if [ $COUNT -gt $BEST_COUNT ]; then
                BEST_COUNT=$COUNT
                BEST_PARAMS="threshold=$THRESH, min_gap=$GAP, offset=$OFFSET"
                echo -e "  ${BLUE}  → 新的最佳参数!${NC}"
            fi

            # 移动结果
            mv out "$DIR"
        else
            echo -e "  ${RED}✗${NC} 失败"
        fi
        echo
    done
done

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}调优结果${NC}"
echo -e "${BLUE}========================================${NC}"
echo
echo -e "最佳参数: ${BEST_PARAMS}"
echo -e "检测页数: ${BEST_COUNT} 张"
echo
echo "所有结果保存在以下目录:"
for DIR in out_thresh_*; do
    if [ -d "$DIR" ]; then
        COUNT=$(ls "$DIR/slides"/*.png 2>/dev/null | wc -l)
        echo "  $DIR: $COUNT 张截图"
    fi
done
echo
echo "建议使用最佳参数重新运行!"
