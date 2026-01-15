# 快速开始指南

## 🚀 5分钟上手

### 第1步: 检查环境

```bash
make check
```

如果没有FFmpeg，请先安装：
- macOS: `brew install ffmpeg`
- Ubuntu: `sudo apt install ffmpeg`
- Windows: 从 https://ffmpeg.org 下载

### 第2步: 准备视频

将您的PPT讲解视频放在项目根目录，命名为 `input.mp4`

### 第3步: 运行切页

```bash
# 使用默认参数
make run VIDEO=input.mp4

# 或使用run.sh直接运行
./run.sh input.mp4
```

### 第4步: 查看结果

```bash
ls -lh out/slides/
```

## 📖 常用命令

| 任务 | 命令 | 示例 |
|------|------|------|
| 默认切页 | `make run VIDEO=<file>` | `make run VIDEO=lecture.mp4` |
| 自定义参数 | `./run.sh <video> <thresh> <gap> <offset> <ext>` | `./run.sh video.mp4 0.05 1.5 0.3 png` |
| 参数演示 | `make demo VIDEO=<file>` | `make demo VIDEO=lecture.mp4` |
| 批量处理 | `make batch DIR=<dir>` | `make batch DIR=./videos` |
| 运行测试 | `make test` | - |
| 清理输出 | `make clean` | - |
| 安装依赖 | `make install-deps` | - |

## ⚙️ 参数说明

| 参数 | 含义 | 默认值 | 调优建议 |
|------|------|--------|----------|
| thresh | Scene检测阈值 (0-1) | 0.05 | 误检↑→提高, 漏检↓→降低 |
| gap | 最小间隔(秒) | 1.5 | 连拍↑→提高, 漏切换↓→降低 |
| offset | 截图偏移(秒) | 0.3 | 截到转场↑→提高, 延迟↓→降低 |
| ext | 图片格式 | png | png质量高但文件大, jpg反之 |

## 🎯 调参流程

### 场景1: 截到转场动画
```bash
# 提高偏移量，避开转场
./run.sh input.mp4 0.05 1.5 0.6 png
```

### 场景2: 连续误检
```bash
# 提高阈值和间隔
./run.sh input.mp4 0.08 2.5 0.4 png
```

### 场景3: 漏检切页点
```bash
# 降低阈值和间隔
./run.sh input.mp4 0.03 1.0 0.3 png
```

## 📁 输出说明

```
out/
├── slides/          # PPT截图 (0001.png, 0002.png, ...)
├── scenes.csv       # 切页时间点记录
├── logs/
│   └── scene_detect.log  # FFmpeg检测日志
└── run.log          # 完整运行日志
```

## 🔍 故障排除

### Q: 报错"未找到FFmpeg"
**A**: 安装FFmpeg并确保在PATH中

### Q: 生成的截图很少
**A**: 可能是阈值太高，尝试降低到0.25

### Q: 生成的截图很多且有连拍
**A**: 可能是阈值太低或间隔太小，提高到0.45和3.0

### Q: 第一页没有保存
**A**: 程序自动添加0秒为第一页，检查slides/0001.png

## 📞 获取帮助

- 查看详细文档: `cat README.md`
- 运行参数演示: `make demo VIDEO=your_video.mp4`
- 查看日志: `cat out/run.log`
- 手动检查检测结果: `cat out/scenes.csv`

## 💡 小贴士

1. **先用短片段测试** - 选取2-3分钟测试参数
2. **记录最佳参数** - 为后续视频复用
3. **对比多组参数** - 使用demo.sh比较效果
4. **检查质量优先** - 数量不是唯一标准，质量更重要
5. **保留原始日志** - 便于调试和优化

---

更多详细信息请查看 `README.md`
