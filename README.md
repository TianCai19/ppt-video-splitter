# PPT讲解视频自动切页工具

基于FFmpeg场景突变检测的PPT讲解视频自动切页工具，能够自动识别PPT换页时间点并导出高质量截图。

## ✨ 特性

- 🎯 **自动检测切页点**：基于FFmpeg的`scene`滤镜检测画面变化
- 🖼️ **高质量截图**：自动跳过转场动画，截取稳定画面
- 📊 **完整日志记录**：输出详细的切页时间点和处理日志
- ⚙️ **可调参数**：支持阈值、间隔、偏移量等参数调优
- 🚀 **一键运行**：提供便捷的Shell脚本
- 🔧 **易于扩展**：模块化设计，支持二次开发

## 📋 目录结构

```
ppt-video-splitter/
├── src/
│   ├── parse_scenes.py    # 解析FFmpeg日志，提取切页点
│   └── extract_frames.py  # 根据切页点提取截图
├── examples/              # 示例视频和测试文件
├── tests/                 # 测试脚本
├── run.sh                 # 一键运行脚本
├── requirements.txt       # Python依赖
└── README.md             # 本文档
```

## 🛠️ 环境要求

### 必需依赖

- **FFmpeg** 4.0+ (支持`select`和`showinfo`滤镜)
- **Python** 3.9+

### 验证安装

```bash
# 检查FFmpeg
ffmpeg -version

# 检查Python
python3 --version
```

## 🚀 快速开始

### 方式1: 一键运行 (推荐)

```bash
./run.sh input.mp4
```

### 方式2: 自定义参数

```bash
./run.sh input.mp4 [threshold] [min_gap] [offset] [img_ext]

参数说明:
  threshold:  scene检测阈值 (默认0.05, 范围0-1，越小越敏感)
  min_gap:    最小间隔秒数 (默认1.5，过滤连拍)
  offset:     截图偏移秒数 (默认0.3，避开转场)
  img_ext:    图片格式，png或jpg (默认png)

示例:
  ./run.sh lecture.mp4 0.05 1.5 0.3 png
  ./run.sh lecture.mp4 0.08 2.0 0.4 jpg  # 保守参数
```

### 方式3: 分步执行

```bash
# 1. Scene检测
ffmpeg -hide_banner -i input.mp4 \
  -filter:v "select='gt(scene,0.05)',showinfo" \
  -f null - 2> out/scene_detect.log

# 2. 解析切页点
python3 src/parse_scenes.py out/scene_detect.log out/scenes.csv --min-gap 1.5

# 3. 提取截图
python3 src/extract_frames.py input.mp4 out/scenes.csv out/slides --offset 0.3 --ext png
```

## 📊 输出说明

运行完成后，`out/`目录下将生成：

```
out/
├── slides/              # PPT截图 (0001.png, 0002.png, ...)
├── scenes.csv           # 切页时间点记录
│   ├── index            # 序号
│   └── cut_time_sec     # 时间点（秒）
├── logs/
│   └── scene_detect.log # FFmpeg检测日志
└── run.log             # 完整运行日志
```

## ⚙️ 参数调优指南

### 1. Scene阈值 (threshold)

- **作用**：控制场景变化的敏感度
- **推荐值**：
  - 纯PPT录屏：`0.30-0.40`
  - 有动画干扰：`0.40-0.55`
  - 快速切换：`0.20-0.35`

- **调整方法**：
  - 误检太多（鼠标移动/字幕变化触发）→ 提高阈值
  - 漏检（确实换页但未检测）→ 降低阈值

### 2. 最小间隔 (min_gap)

- **作用**：防止连续触发，去除动画干扰
- **推荐值**：`1.5-3.0`秒（默认2.0）
- **调整方法**：
  - 连拍过多→ 提高间隔
  - 漏掉快速切换→ 降低间隔

### 3. 截图偏移 (offset)

- **作用**：跳过转场动画，截取稳定画面
- **推荐值**：`0.2-1.0`秒（默认0.4）
- **调整方法**：
  - 截到转场动画→ 提高偏移
  - 截图延迟→ 降低偏移

### 4. 参数调优流程

1. **准备测试片段**：选取2-3分钟有代表性的视频片段
2. **初调阈值**：从0.35开始，根据结果调整
3. **优化间隔**：观察是否有连拍，调整min_gap
4. **微调偏移**：检查截图质量，调整offset
5. **全片测试**：参数确定后跑完整视频

## 📈 验收标准

### 定量指标

- ✅ **图片质量**：≥90%的截图清晰、稳定、正确
- ✅ **页数误差**：与人工标注对比，误差≤±10%
- ✅ **切页准确率**：≥85%的切页点准确

### 测试方法

1. **人工抽样**：随机检查20张截图
2. **时间验证**：对比场景切换时间点
3. **页数统计**：与原始PPT页数对比

## 🐛 常见问题

### Q1: 截到转场动画或模糊画面

**原因**：偏移量太小
**解决**：
```bash
# 提高偏移量到0.6-1.0
./run.sh input.mp4 0.35 2.0 0.8 png
```

### Q2: 连续检测到多个切页点

**原因**：PPT动画或鼠标移动触发误检
**解决**：
```bash
# 提高阈值或最小间隔
./run.sh input.mp4 0.45 3.0 0.4 png
```

### Q3: 漏检切页点

**原因**：阈值太高或最小间隔太大
**解决**：
```bash
# 降低阈值和间隔
./run.sh input.mp4 0.25 1.5 0.4 png
```

### Q4: 第一页没有保存

**原因**：程序会自动添加0秒为第一页，如果没有请检查
**解决**：
```bash
# 手动检查slides/0001.png是否存在
ls -la out/slides/
```

### Q5: FFmpeg报错

**常见原因**：
1. 视频文件损坏 → 重新录制或转换
2. 权限不足 → 检查文件权限
3. 磁盘空间不足 → 清理磁盘空间

## 🔧 高级用法

### 自定义输出路径

修改`run.sh`中的输出目录：

```bash
OUT_DIR="${6:-out}"  # 添加第六个参数
```

### 批量处理

```bash
#!/bin/bash
for video in *.mp4; do
    echo "处理: $video"
    ./run.sh "$video"
    mv out "out_$(basename "$video" .mp4)"
done
```

### 与OCR结合

```python
# 使用pytesseract提取截图文字
import pytesseract
from PIL import Image

img = Image.open("slides/0001.png")
text = pytesseract.image_to_string(img, lang='chi_sim+eng')
print(text)
```

## 📝 开发说明

### 核心算法

1. **Scene检测**：`select='gt(scene,THRESH)'`
   - 比较前后帧的直方图差异
   - 返回0-1之间的相似度分数

2. **防抖处理**：时间窗口过滤
   - 去除间隔小于min_gap的候选点
   - 保留最显著的切换点

3. **精确截图**：时间偏移
   - 在切换点后offset秒截取
   - 避开动画过渡阶段

### 扩展方向

- [ ] **OCR辅助**：识别页面内容辅助切页判断
- [ ] **AI增强**：使用深度学习检测PPT内容变化
- [ ] **批注检测**：过滤掉激光笔、鼠标高亮等干扰
- [ ] **自动命名**：根据PPT标题自动命名截图
- [ ] **视频合成**：将截图合成为PDF或PPTX

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🤝 贡献

欢迎提交Issue和Pull Request！

## 📞 联系方式

如有问题，请提交Issue或联系维护者。

---

**注意**：本工具基于场景突变检测，对于复杂动画场景可能需要手动调优参数。
