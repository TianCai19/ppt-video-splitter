#!/usr/bin/env bash
#
# PPT讲解视频切页工具 - 演示脚本
#
# 这个脚本展示如何使用不同的参数处理同一视频
#

set -euo pipefail

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}PPT讲解视频切页工具 - 参数演示${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# 检查是否有测试视频
VIDEO="${1:-}"
if [ -z "$VIDEO" ]; then
    echo -e "${YELLOW}注意: 未提供视频文件${NC}"
    echo "请将PPT讲解视频放在当前目录，然后运行："
    echo "  ./examples/demo.sh your_video.mp4"
    echo
    echo "或者修改此脚本中的VIDEO变量"
    exit 1
fi

if [ ! -f "$VIDEO" ]; then
    echo -e "${YELLOW}错误: 视频文件不存在: $VIDEO${NC}"
    exit 1
fi

echo "使用视频: $VIDEO"
echo

# 演示1: 默认参数
echo -e "${GREEN}[演示1] 默认参数${NC}"
echo "命令: ./run.sh $VIDEO"
echo "说明: 使用推荐的默认参数"
echo
./run.sh "$VIDEO" 2>&1 | head -20
echo
echo "输出目录: out/"
echo "截图数量: $(ls -1 out/slides/*.png 2>/dev/null | wc -l)"
echo
read -p "按回车继续下一个演示..."
echo
echo

# 演示2: 高阈值 (适合有动画干扰的情况)
echo -e "${GREEN}[演示2] 高阈值模式${NC}"
echo "命令: ./run.sh $VIDEO 0.50 2.5 0.6 png"
echo "说明: 提高阈值减少误检，适用于有动画/鼠标干扰的视频"
echo
./run.sh "$VIDEO" 0.50 2.5 0.6 png 2>&1 | head -20
echo
echo "输出目录: out_high_threshold/"
mv out out_high_threshold
echo "截图数量: $(ls -1 out_high_threshold/slides/*.png 2>/dev/null | wc -l)"
echo
read -p "按回车继续下一个演示..."
echo
echo

# 演示3: 低阈值 (适合快速切换)
echo -e "${GREEN}[演示3] 低阈值模式${NC}"
echo "命令: ./run.sh $VIDEO 0.25 1.5 0.3 png"
echo "说明: 降低阈值捕捉快速切换，适用于快节奏PPT"
echo
./run.sh "$VIDEO" 0.25 1.5 0.3 png 2>&1 | head -20
echo
echo "输出目录: out_low_threshold/"
mv out out_low_threshold
echo "截图数量: $(ls -1 out_low_threshold/slides/*.png 2>/dev/null | wc -l)"
echo
read -p "按回车继续..."
echo
echo

# 演示4: JPEG格式 (减小文件大小)
echo -e "${GREEN}[演示4] JPEG格式${NC}"
echo "命令: ./run.sh $VIDEO 0.35 2.0 0.4 jpg"
echo "说明: 使用JPEG格式，文件更小但质量略低"
echo
./run.sh "$VIDEO" 0.35 2.0 0.4 jpg 2>&1 | head -20
echo
echo "输出目录: out_jpeg/"
mv out out_jpeg
echo "截图数量: $(ls -1 out_jpeg/slides/*.jpg 2>/dev/null | wc -l)"
echo
read -p "按回车查看比较结果..."
echo
echo

# 比较结果
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}结果比较${NC}"
echo -e "${BLUE}========================================${NC}"
echo

for dir in out_high_threshold out_low_threshold out_jpeg; do
    if [ -d "$dir" ]; then
        count=$(ls -1 "$dir/slides"/*.* 2>/dev/null | wc -l)
        size=$(du -sh "$dir" 2>/dev/null | cut -f1)
        echo -e "${YELLOW}$dir${NC}:"
        echo "  截图数量: $count"
        echo "  目录大小: $size"
        echo
    fi
done

echo -e "${BLUE}建议:${NC}"
echo "1. 对比不同参数下的截图质量"
echo "2. 选择最适合您视频的参数"
echo "3. 将参数保存到配置文件以便复用"
echo
echo -e "${GREEN}演示完成!${NC}"
