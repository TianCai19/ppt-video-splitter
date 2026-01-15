#!/usr/bin/env bash
#
# PPT讲解视频自动切页工具 - 一键运行脚本
#
# 用法:
#   ./run.sh <input_video.mp4> [threshold] [min_gap] [offset] [img_ext]
#
# 参数:
#   input_video: 输入的PPT讲解视频文件
#   threshold:   scene检测阈值（默认0.05，范围0-1，越小越敏感）
#   min_gap:     最小间隔秒数（默认1.5，过滤连拍）
#   offset:      截图偏移秒数（默认0.3，避开转场动画）
#   img_ext:     图片格式，png或jpg（默认png）
#
# 输出:
#   out/slides/           - 提取的PPT截图
#   out/scenes.csv        - 切页时间点记录
#   out/scene_detect.log  - FFmpeg检测日志
#   out/run.log          - 完整运行日志
#

set -euo pipefail

# 默认参数 - 基于16组参数测试结果优化
# 推荐配置：threshold=0.05, min_gap=1.5, offset=0.3
THRESH="${2:-0.05}"
MIN_GAP="${3:-1.5}"
OFFSET="${4:-0.3}"
IMG_EXT="${5:-png}"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 进度条函数
show_progress() {
    local current=$1
    local total=$2
    local task=$3
    local percent=$((current * 100 / total))
    local filled=$((percent / 2))
    local empty=$((50 - filled))

    printf "\r${CYAN}[${NC}"
    printf "%${filled}s" | tr ' ' '█'
    printf "%${empty}s" | tr ' ' '░'
    printf "${CYAN}] ${NC}${BLUE}%3d%%${NC} - ${task}" $percent

    if [ $current -eq $total ]; then
        echo
    fi
}

# 旋转符号函数
spin() {
    local pid=$1
    local message=$2
    local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    local i=0

    while kill -0 $pid 2>/dev/null; do
        i=$(( (i+1) %10 ))
        printf "\r${CYAN}${spin:$i:1}${NC} ${message}"
        sleep 0.1
    done
    printf "\r"
}

# 检查参数
if [ $# -lt 1 ]; then
    echo -e "${RED}错误: 请提供输入视频文件${NC}"
    echo "用法: $0 <input_video.mp4> [threshold] [min_gap] [offset] [img_ext]"
    exit 1
fi

VIDEO="${1}"

# 检查视频文件
if [ ! -f "$VIDEO" ]; then
    echo -e "${RED}错误: 视频文件不存在: $VIDEO${NC}"
    exit 1
fi

# 检查FFmpeg
if ! command -v ffmpeg &> /dev/null; then
    echo -e "${RED}错误: 未找到FFmpeg，请先安装${NC}"
    exit 1
fi

# 检查Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}错误: 未找到Python3，请先安装${NC}"
    exit 1
fi

# 创建输出目录
mkdir -p out/slides
mkdir -p out/logs

echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}   ${BLUE}PPT讲解视频自动切页工具${NC}                              ${GREEN}║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo

# 显示视频信息
VIDEO_SIZE=$(du -h "$VIDEO" | cut -f1)
echo -e "${CYAN}📹 输入视频:${NC} $VIDEO (${VIDEO_SIZE})"
echo -e "${CYAN}⚙️  配置参数:${NC}"
echo -e "   ${YELLOW}•${NC} Scene阈值: ${THRESH}"
echo -e "   ${YELLOW}•${NC} 最小间隔: ${MIN_GAP}s"
echo -e "   ${YELLOW}•${NC} 截图偏移: ${OFFSET}s"
echo -e "   ${YELLOW}•${NC} 图片格式: $IMG_EXT"
echo

# 记录开始时间
START_TIME=$(date +%s)

# 阶段1: Scene检测
echo -e "${YELLOW}🔍 [阶段 1/3] Scene检测中...${NC}"
echo -e "${BLUE}   正在分析视频场景变化，识别PPT切页点${NC}"
echo -e "${BLUE}   此过程可能需要几分钟，请耐心等待...${NC}"
echo

# 显示FFmpeg进度
ffmpeg -progress out/ffmpeg_progress.log -i "$VIDEO" \
    -filter:v "select='gt(scene,${THRESH})',showinfo" \
    -f null - 2> out/logs/scene_detect.log

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 错误: Scene检测失败${NC}"
    exit 1
fi

echo
echo -e "${GREEN}✅ Scene检测完成${NC}"
echo

# 阶段2: 解析日志
echo -e "${YELLOW}📊 [阶段 2/3] 解析切页时间点${NC}"
echo -e "${BLUE}   正在从检测日志中提取切页点并应用防抖处理${NC}"
echo

python3 src/parse_scenes.py \
    out/logs/scene_detect.log \
    out/scenes.csv \
    --min-gap "$MIN_GAP"

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 错误: 解析失败${NC}"
    exit 1
fi

echo
echo -e "${GREEN}✅ 解析完成${NC}"
echo

# 阶段3: 提取截图
echo -e "${YELLOW}🎬 [阶段 3/3] 提取PPT截图${NC}"
echo -e "${BLUE}   正在根据切页时间点提取高质量截图${NC}"
echo

python3 src/extract_frames.py \
    "$VIDEO" \
    out/scenes.csv \
    out/slides \
    --offset "$OFFSET" \
    --ext "$IMG_EXT"

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 错误: 截图提取失败${NC}"
    exit 1
fi

echo
echo -e "${GREEN}✅ 截图提取完成${NC}"
echo

# 计算耗时
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

# 统计结果
SLIDE_COUNT=$(ls out/slides/*.${IMG_EXT} 2>/dev/null | wc -l)

# 生成运行日志
cat > out/run.log << EOF
PPT讲解视频自动切页工具 - 运行日志
=====================================

输入视频: $VIDEO
输出目录: out/
Scene阈值: $THRESH
最小间隔: ${MIN_GAP}s
截图偏移: ${OFFSET}s
图片格式: $IMG_EXT

开始时间: $(date)
结束时间: $(date)
总耗时: ${DURATION}秒

输出文件:
- slides/: PPT截图 (${SLIDE_COUNT} 张)
- scenes.csv: 切页时间点
- logs/scene_detect.log: FFmpeg检测日志

完成时间: $(date)
EOF

echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}                     ${BLUE}✅ 处理完成！${NC}                        ${GREEN}║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo
echo -e "${CYAN}📊 处理结果:${NC}"
echo -e "   ${GREEN}✓${NC} 检测到: ${SLIDE_COUNT} 张截图"
echo -e "   ${GREEN}✓${NC} 耗时: ${DURATION} 秒"
echo
echo -e "${CYAN}📁 输出文件:${NC}"
echo -e "   ${YELLOW}•${NC} slides/: ${SLIDE_COUNT} 张截图"
echo -e "   ${YELLOW}•${NC} scenes.csv: 切页时间点记录"
echo -e "   ${YELLOW}•${NC} logs/scene_detect.log: 详细检测日志"
echo -e "   ${YELLOW}•${NC} run.log: 完整运行日志"
echo
echo -e "${CYAN}💡 下一步:${NC}"
echo -e "   ${YELLOW}1.${NC} 检查slides/目录确认截图质量"
echo -e "   ${YELLOW}2.${NC} 如需调整参数，请查看 README.md"
echo -e "   ${YELLOW}3.${NC} 使用 './examples/demo.sh $VIDEO' 比较不同参数效果"
echo
