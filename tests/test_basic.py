#!/usr/bin/env python3
"""
基础功能测试脚本

运行方式:
    python3 tests/test_basic.py
"""

import sys
import os
import tempfile
import shutil
from pathlib import Path

# 添加src到路径
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'src'))

from parse_scenes import parse_pts_times, debounce
from extract_frames import load_cut_points


def test_parse_pts_times():
    """测试时间戳解析功能"""
    print("测试: parse_pts_times()")

    # 创建临时日志文件
    log_content = """
    [Parsed select0 for stream 0] n:0    pts:1800  pts_time:0.2
    [Parsed select0 for stream 0] n:1    pts:3600  pts_time:0.4
    [Parsed select0 for stream 0] n:2    pts:5400  pts_time:0.6
    """

    with tempfile.NamedTemporaryFile(mode='w', suffix='.log', delete=False) as f:
        f.write(log_content)
        log_path = f.name

    try:
        times = parse_pts_times(log_path)
        assert len(times) == 3, f"期望3个时间点，实际得到{len(times)}个"
        assert times == [0.2, 0.4, 0.6], f"时间点不匹配: {times}"
        print("  ✓ 时间戳解析正确")
    finally:
        os.unlink(log_path)


def test_debounce():
    """测试防抖功能"""
    print("测试: debounce()")

    # 场景1: 连续时间点
    times = [1.0, 1.5, 2.0, 2.5, 5.0, 6.0]
    result = debounce(times, min_gap_sec=2.0)
    assert result == [1.0, 5.0], f"防抖失败: {result}"
    print("  ✓ 防抖功能正确")

    # 场景2: 空列表
    result = debounce([], min_gap_sec=2.0)
    assert result == [], f"空列表处理失败: {result}"
    print("  ✓ 空列表处理正确")

    # 场景3: 单个时间点
    result = debounce([3.0], min_gap_sec=2.0)
    assert result == [3.0], f"单时间点处理失败: {result}"
    print("  ✓ 单时间点处理正确")


def test_load_cut_points():
    """测试切页点加载功能"""
    print("测试: load_cut_points()")

    # 创建临时CSV文件
    csv_content = """index,cut_time_sec
1,0.000
2,2.500
3,5.200
"""

    with tempfile.NamedTemporaryFile(mode='w', suffix='.csv', delete=False) as f:
        f.write(csv_content)
        csv_path = f.name

    try:
        times = load_cut_points(csv_path)
        assert len(times) == 3, f"期望3个时间点，实际得到{len(times)}个"
        assert times == [0.0, 2.5, 5.2], f"时间点不匹配: {times}"
        print("  ✓ 切页点加载正确")
    finally:
        os.unlink(csv_path)


def test_file_structure():
    """测试文件结构"""
    print("测试: 文件结构")

    required_files = [
        'run.sh',
        'src/parse_scenes.py',
        'src/extract_frames.py',
        'README.md',
        'requirements.txt',
        '.gitignore'
    ]

    for file_path in required_files:
        full_path = Path(file_path)
        assert full_path.exists(), f"缺少文件: {file_path}"
        print(f"  ✓ {file_path} 存在")


def test_script_permissions():
    """测试脚本执行权限"""
    print("测试: 脚本执行权限")

    run_sh = Path('run.sh')
    if run_sh.exists():
        assert os.access(run_sh, os.X_OK), "run.sh没有执行权限"
        print("  ✓ run.sh有执行权限")

    for py_file in Path('src').glob('*.py'):
        # Python脚本不需要执行权限
        print(f"  ✓ {py_file.name} 存在")


def test_dependencies():
    """测试依赖"""
    print("测试: 依赖检查")

    # 检查Python版本
    version = sys.version_info
    assert version.major >= 3 and version.minor >= 9, \
        f"Python版本过低: {version.major}.{version.minor}, 需要3.9+"
    print(f"  ✓ Python版本: {version.major}.{version.minor}")

    # 检查可选依赖
    try:
        import yaml
        print("  ✓ PyYAML 可用")
    except ImportError:
        print("  ⚠ PyYAML 不可用 (可选)")

    try:
        import PIL
        print("  ✓ Pillow 可用")
    except ImportError:
        print("  ⚠ Pillow 不可用 (可选)")


def main():
    """运行所有测试"""
    print("=" * 50)
    print("PPT讲解视频切页工具 - 基础功能测试")
    print("=" * 50)
    print()

    tests = [
        test_file_structure,
        test_script_permissions,
        test_parse_pts_times,
        test_debounce,
        test_load_cut_points,
        test_dependencies,
    ]

    failed = 0
    for test_func in tests:
        try:
            test_func()
        except Exception as e:
            print(f"  ✗ 测试失败: {e}")
            failed += 1
        print()

    print("=" * 50)
    if failed == 0:
        print("✅ 所有测试通过!")
    else:
        print(f"❌ {failed} 个测试失败")
    print("=" * 50)

    return failed


if __name__ == "__main__":
    sys.exit(main())
