# PPT讲解视频切页工具 - Makefile

# 默认视频文件
VIDEO ?= input.mp4

# 默认参数 - 基于实际测试优化
THRESH ?= 0.05
MIN_GAP ?= 1.5
OFFSET ?= 0.3
IMG_EXT ?= png

.PHONY: help test clean demo batch install-deps

# 默认目标
help:
	@echo "PPT讲解视频切页工具"
	@echo "==================="
	@echo
	@echo "可用命令:"
	@echo "  make run VIDEO=<file>      - 使用默认参数运行"
	@echo "  make test                  - 运行基础测试"
	@echo "  make demo VIDEO=<file>    - 运行参数演示"
	@echo "  make batch DIR=<dir>      - 批量处理视频"
	@echo "  make clean                - 清理输出目录"
	@echo "  make install-deps         - 安装Python依赖"
	@echo
	@echo "示例:"
	@echo "  make run VIDEO=lecture.mp4"
	@echo "  make run VIDEO=lecture.mp4 THRESH=0.4 MIN_GAP=2.5"

# 运行切页工具
run:
	@if [ -z "$(VIDEO)" ]; then \
		echo "错误: 请指定视频文件 VIDEO=<file>"; \
		exit 1; \
	fi
	./run.sh "$(VIDEO)" $(THRESH) $(MIN_GAP) $(OFFSET) $(IMG_EXT)

# 运行测试
test:
	@echo "运行基础测试..."
	@python3 tests/test_basic.py

# 运行演示
demo:
	@if [ -z "$(VIDEO)" ]; then \
		echo "错误: 请指定视频文件 VIDEO=<file>"; \
		exit 1; \
	fi
	@./examples/demo.sh "$(VIDEO)"

# 批量处理
batch:
	@./examples/batch_process.sh $(DIR) $(OUTPUT_DIR) $(THRESH) $(MIN_GAP) $(OFFSET) $(IMG_EXT)

# 清理输出
clean:
	@echo "清理输出目录..."
	@rm -rf out/
	@rm -rf out_*/
	@echo "清理完成"

# 安装依赖
install-deps:
	@echo "安装Python依赖..."
	@pip3 install pyyaml pillow pandas tqdm 2>/dev/null || true
	@echo "依赖安装完成"

# 检查环境
check:
	@echo "检查环境..."
	@which ffmpeg > /dev/null && echo "✓ FFmpeg 已安装" || echo "✗ FFmpeg 未安装"
	@which python3 > /dev/null && echo "✓ Python3 已安装" || echo "✗ Python3 未安装"
	@python3 -c "import sys; print(f'✓ Python版本: {sys.version.split()[0]}')"

# 生成文档
docs:
	@echo "生成文档..."
	@echo "# PPT切页工具 - 使用说明" > USAGE.md
	@echo "" >> USAGE.md
	@echo "## 快速开始" >> USAGE.md
	@echo "" >> USAGE.md
	@echo "### 1. 准备视频" >> USAGE.md
	@echo "将PPT讲解视频放在项目根目录，命名为 \`input.mp4\`" >> USAGE.md
	@echo "" >> USAGE.md
	@echo "### 2. 运行切页" >> USAGE.md
	@echo "\`\`\`bash" >> USAGE.md
	@echo "make run VIDEO=input.mp4" >> USAGE.md
	@echo "\`\`\`" >> USAGE.md
	@echo "" >> USAGE.md
	@echo "### 3. 查看结果" >> USAGE.md
	@echo "\`\`\`bash" >> USAGE.md
	@echo "ls -lh out/slides/" >> USAGE.md
	@echo "\`\`\`" >> USAGE.md
	@echo "" >> USAGE.md
	@echo "## 参数调优" >> USAGE.md
	@echo "" >> USAGE.md
	@echo "| 参数 | 说明 | 默认值 | 建议范围 |" >> USAGE.md
	@echo "|------|------|--------|----------|" >> USAGE.md
	@echo "| threshold | Scene检测阈值 | 0.35 | 0.2-0.6 |" >> USAGE.md
	@echo "| min_gap | 最小间隔(秒) | 2.0 | 1.0-3.0 |" >> USAGE.md
	@echo "| offset | 截图偏移(秒) | 0.4 | 0.2-1.0 |" >> USAGE.md
	@echo "| img_ext | 图片格式 | png | png/jpg |" >> USAGE.md
	@echo "文档生成完成: USAGE.md"
