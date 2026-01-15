#!/usr/bin/env bash
#
# 批量处理PPT讲解视频
#
# 用法:
#   ./examples/batch_process.sh [输入目录] [输出目录] [参数...]
#

set -euo pipefail

# 配置
INPUT_DIR="${1:-./input}"
OUTPUT_DIR="${2:-./batch_output}"
THRESH="${3:-0.35}"
MIN_GAP="${4:-2.0}"
OFFSET="${5:-0.4}"
IMG_EXT="${6:-png}"

# 颜色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}批量处理PPT讲解视频${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# 检查输入目录
if [ ! -d "$INPUT_DIR" ]; then
    echo -e "${RED}错误: 输入目录不存在: $INPUT_DIR${NC}"
    exit 1
fi

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

# 查找所有视频文件
VIDEO_FILES=($(find "$INPUT_DIR" -type f \( -iname "*.mp4" -o -iname "*.avi" -o -iname "*.mov" -o -iname "*.mkv" \)))

if [ ${#VIDEO_FILES[@]} -eq 0 ]; then
    echo -e "${YELLOW}在 $INPUT_DIR 中未找到视频文件${NC}"
    exit 0
fi

echo "输入目录: $INPUT_DIR"
echo "输出目录: $OUTPUT_DIR"
echo "视频文件数量: ${#VIDEO_FILES[@]}"
echo "参数: threshold=$THRESH, min_gap=$MIN_GAP, offset=$OFFSET, format=$IMG_EXT"
echo

# 创建日志文件
LOG_FILE="$OUTPUT_DIR/batch_process.log"
echo "开始时间: $(date)" > "$LOG_FILE"
echo "参数: threshold=$THRESH, min_gap=$MIN_GAP, offset=$OFFSET, format=$IMG_EXT" >> "$LOG_FILE"
echo >> "$LOG_FILE"

# 处理每个视频
SUCCESS=0
FAILED=0

for video in "${VIDEO_FILES[@]}"; do
    BASENAME=$(basename "$video" | sed 's/\.[^.]*$//')
    VIDEO_DIR="$OUTPUT_DIR/$BASENAME"

    echo -e "${YELLOW}[处理中] $BASENAME${NC}"
    echo "视频文件: $video" | tee -a "$LOG_FILE"
    echo "输出目录: $VIDEO_DIR" | tee -a "$LOG_FILE"

    # 创建视频专用输出目录
    mkdir -p "$VIDEO_DIR"

    # 运行切页工具
    if ./run.sh "$video" "$THRESH" "$MIN_GAP" "$OFFSET" "$IMG_EXT" > "$VIDEO_DIR/process.log" 2>&1; then
        # 移动输出文件到视频专用目录
        if [ -d "out" ]; then
            mv out/* "$VIDEO_DIR/" 2>/dev/null || true
            rmdir out 2>/dev/null || true
        fi

        SLIDE_COUNT=$(ls -1 "$VIDEO_DIR/slides"/*."$IMG_EXT" 2>/dev/null | wc -l)
        echo -e "${GREEN}✓ 成功! 生成 $SLIDE_COUNT 张截图${NC}"
        echo "状态: 成功, 截图数量: $SLIDE_COUNT" >> "$LOG_FILE"
        SUCCESS=$((SUCCESS + 1))
    else
        echo -e "${RED}✗ 失败!${NC}"
        echo "状态: 失败" >> "$LOG_FILE"
        FAILED=$((FAILED + 1))
    fi

    echo >> "$LOG_FILE"
    echo
done

# 生成总结报告
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}批量处理完成${NC}"
echo -e "${BLUE}========================================${NC}"
echo
echo "总计视频: ${#VIDEO_FILES[@]}"
echo -e "${GREEN}成功: $SUCCESS${NC}"
echo -e "${RED}失败: $FAILED${NC}"
echo
echo "详细日志: $LOG_FILE"
echo "输出目录: $OUTPUT_DIR"
echo

# 生成HTML报告
if command -v python3 &> /dev/null; then
    REPORT_FILE="$OUTPUT_DIR/report.html"
    cat > "$REPORT_FILE" << EOF
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>PPT切页工具 - 批量处理报告</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        h1 { color: #333; }
        .summary { background: #f5f5f5; padding: 15px; border-radius: 5px; }
        .success { color: green; }
        .failed { color: red; }
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
    </style>
</head>
<body>
    <h1>PPT切页工具 - 批量处理报告</h1>
    <div class="summary">
        <h2>处理摘要</h2>
        <p>处理时间: $(date)</p>
        <p>参数: threshold=$THRESH, min_gap=$MIN_GAP, offset=$OFFSET, format=$IMG_EXT</p>
        <p class="success">成功: $SUCCESS</p>
        <p class="failed">失败: $FAILED</p>
    </div>
    <h2>详细结果</h2>
    <table>
        <tr>
            <th>视频名称</th>
            <th>状态</th>
            <th>截图数量</th>
            <th>日志</th>
        </tr>
EOF

    for video in "${VIDEO_FILES[@]}"; do
        BASENAME=$(basename "$video" | sed 's/\.[^.]*$//')
        VIDEO_DIR="$OUTPUT_DIR/$BASENAME"
        SLIDE_COUNT=$(ls -1 "$VIDEO_DIR/slides"/*."$IMG_EXT" 2>/dev/null | wc -l)
        STATUS="失败"
        STATUS_CLASS="failed"

        if [ -f "$VIDEO_DIR/scenes.csv" ]; then
            STATUS="成功"
            STATUS_CLASS="success"
        fi

        cat >> "$REPORT_FILE" << EOF
        <tr>
            <td>$BASENAME</td>
            <td class="$STATUS_CLASS">$STATUS</td>
            <td>$SLIDE_COUNT</td>
            <td><a href="$BASENAME/process.log">查看日志</a></td>
        </tr>
EOF
    done

    cat >> "$REPORT_FILE" << EOF
    </table>
</body>
</html>
EOF

    echo "HTML报告: $REPORT_FILE"
fi

echo -e "${GREEN}批量处理完成!${NC}"
