# 使用示例

## 示例1: 最简单的使用

假设您有一个名为 `lecture.mp4` 的PPT讲解视频：

```bash
# 1. 进入项目目录
cd ppt-video-splitter

# 2. 运行切页 (使用默认参数)
./run.sh lecture.mp4

# 3. 查看结果
ls -lh out/slides/
```

输出:
```
0001.png  0002.png  0003.png  ...  (每页一张截图)
```

## 示例2: 调整参数

如果默认参数效果不好，可以调整：

```bash
# 有动画干扰，提高阈值和间隔
./run.sh lecture.mp4 0.45 3.0 0.6 png

# 快速切换的PPT，降低阈值和间隔
./run.sh lecture.mp4 0.25 1.5 0.3 png

# 减小文件大小，使用JPEG
./run.sh lecture.mp4 0.35 2.0 0.4 jpg
```

## 示例3: 使用Makefile

更简洁的命令：

```bash
# 默认参数
make run VIDEO=lecture.mp4

# 自定义参数
make run VIDEO=lecture.mp4 THRESH=0.4 MIN_GAP=2.5 OFFSET=0.6
```

## 示例4: 参数演示

查看不同参数的效果：

```bash
./examples/demo.sh lecture.mp4
```

这会自动运行4组不同参数，并生成对比结果。

## 示例5: 批量处理

处理一个文件夹中的所有视频：

```bash
# 创建输入目录
mkdir -p ./input_videos

# 放入视频文件
cp video1.mp4 video2.mp4 video3.mp4 ./input_videos/

# 批量处理
./examples/batch_process.sh ./input_videos ./output

# 查看结果
ls -lh ./output/
```

## 示例6: 分步执行（用于调试）

如果需要细粒度控制或调试：

```bash
# 步骤1: Scene检测
ffmpeg -hide_banner -i lecture.mp4 \
  -filter:v "select='gt(scene,0.35)',showinfo" \
  -f null - 2> out/scene_detect.log

# 步骤2: 解析时间点
python3 src/parse_scenes.py out/scene_detect.log out/scenes.csv --min-gap 2.0

# 步骤3: 查看解析结果
cat out/scenes.csv

# 步骤4: 提取截图
python3 src/extract_frames.py lecture.mp4 out/scenes.csv out/slides --offset 0.4 --ext png

# 步骤5: 检查结果
ls -lh out/slides/
```

## 示例7: 使用配置文件

创建自定义配置：

```bash
# 复制示例配置
cp examples/config.yaml my_config.yaml

# 编辑配置 (可选)
# vim my_config.yaml

# 使用配置 (需要修改run.sh支持配置文件)
```

## 示例8: 测试脚本

检查工具是否正常工作：

```bash
# 运行基础测试
make test

# 或直接运行
python3 tests/test_basic.py
```

## 示例9: 清理输出

```bash
# 清理当前输出
make clean

# 或手动清理
rm -rf out/
```

## 示例10: 完整工作流

一个完整的PPT切页工作流：

```bash
# 1. 检查环境
make check

# 2. 准备视频
# 将 video.mp4 放在项目根目录

# 3. 运行默认参数
make run VIDEO=video.mp4

# 4. 检查结果
ls -lh out/slides/
# 看看截图数量和质量

# 5. 如果需要调整参数
./run.sh video.mp4 0.4 2.5 0.6 png

# 6. 比较结果
ls -lh out_high_threshold/slides/
```

## 实际测试结果示例

假设 `lecture.mp4` 有20页PPT：

### 默认参数 (0.35, 2.0, 0.4)
```
成功提取 19 张截图
耗时: 45秒
输出: out/slides/0001.png - 0019.png
```

### 高阈值 (0.45, 3.0, 0.6)
```
成功提取 18 张截图
耗时: 42秒
输出: out_high_threshold/slides/0001.png - 0018.png
特点: 过滤了动画干扰，切页更准确
```

### 低阈值 (0.25, 1.5, 0.3)
```
成功提取 22 张截图
耗时: 48秒
输出: out_low_threshold/slides/0001.png - 0022.png
特点: 捕捉了快速切换，但有少量误检
```

## 故障排除示例

### 问题1: 没有生成截图

检查:
```bash
# 1. 检查日志
cat out/run.log

# 2. 检查Scene检测
cat out/logs/scene_detect.log | grep pts_time

# 3. 手动测试FFmpeg
ffmpeg -i lecture.mp4 -ss 0 -frames:v 1 test.png
```

### 问题2: 截图模糊或截到转场

解决方案:
```bash
# 提高偏移量
./run.sh lecture.mp4 0.35 2.0 1.0 png
```

### 问题3: 第一页缺失

```bash
# 检查输出
ls -lh out/slides/

# 应该至少有0001.png
# 如果没有，强制设置第一页
python3 src/extract_frames.py lecture.mp4 out/scenes.csv out/slides --offset 0.4
```

## 性能优化建议

1. **使用SSD硬盘** - 提高IO性能
2. **关闭杀毒软件** - 避免扫描大量图片文件
3. **使用JPEG格式** - 减小输出文件大小
4. **调整分辨率** - 使用原始视频分辨率，不额外缩放
5. **并行处理** - 使用batch_process.sh批量处理

## 最佳实践

1. **先用短片段测试** - 选取3-5分钟测试参数
2. **记录最佳参数** - 为同类视频保存配置
3. **检查关键截图** - 人工抽查部分截图质量
4. **保留原始日志** - 便于后续分析和改进
5. **备份重要视频** - 处理前先备份原文件

---

更多示例和详细说明请查看 `README.md` 和 `QUICKSTART.md`
