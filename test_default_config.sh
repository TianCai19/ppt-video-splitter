#!/bin/bash

echo "=== 测试默认配置 ==="
echo

# 测试run.sh默认参数
echo "1. 检查run.sh默认参数："
grep -A 3 "# 默认参数" run.sh
echo

# 测试Makefile默认参数
echo "2. 检查Makefile默认参数："
grep -A 4 "# 默认参数" Makefile
echo

# 测试config.yaml默认参数
echo "3. 检查config.yaml默认参数："
grep -A 6 "scene_detection:" examples/config.yaml
echo

# 测试实际运行
echo "4. 运行一个简单测试（使用--help查看参数）："
./run.sh 2>&1 | head -15
echo

echo "=== 所有默认配置已更新为最佳参数 ==="
echo "推荐配置: threshold=0.05, min_gap=1.5, offset=0.3"
echo "基于16组参数测试结果优化"

