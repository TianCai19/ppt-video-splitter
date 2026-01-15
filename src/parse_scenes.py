#!/usr/bin/env python3
"""
解析FFmpeg scene检测日志，提取切页时间点并做防抖处理

用法:
    python parse_scenes.py <log_path> <csv_path> [min_gap_sec]

参数:
    log_path: FFmpeg scene检测输出的日志文件路径
    csv_path: 输出的CSV文件路径
    min_gap_sec: 最小间隔秒数（默认2.0）
"""

import re
import csv
import sys
import argparse
from pathlib import Path


PTS_RE = re.compile(r"pts_time:([0-9]+(?:\.[0-9]+)?)")


def parse_pts_times(log_path: str):
    """
    从FFmpeg showinfo日志中提取所有pts_time时间戳

    Args:
        log_path: 日志文件路径

    Returns:
        list[float]: 时间戳列表（秒）
    """
    pts = []
    try:
        with open(log_path, "r", encoding="utf-8", errors="ignore") as f:
            for line in f:
                m = PTS_RE.search(line)
                if m:
                    pts.append(float(m.group(1)))
    except FileNotFoundError:
        print(f"错误: 找不到日志文件 {log_path}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"错误: 读取日志文件失败 - {e}", file=sys.stderr)
        sys.exit(1)

    return pts


def debounce(times, min_gap_sec: float):
    """
    防抖处理：去除间隔太短的时间点

    Args:
        times: 时间戳列表
        min_gap_sec: 最小间隔（秒）

    Returns:
        list[float]: 防抖后的时间戳列表
    """
    if not times:
        return []

    times = sorted(times)
    out = [times[0]]

    for t in times[1:]:
        if t - out[-1] >= min_gap_sec:
            out.append(t)

    return out


def save_to_csv(times, csv_path: str):
    """
    将时间戳保存为CSV格式

    Args:
        times: 时间戳列表
        csv_path: 输出CSV文件路径
    """
    try:
        Path(csv_path).parent.mkdir(parents=True, exist_ok=True)
        with open(csv_path, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(["index", "cut_time_sec"])
            for i, t in enumerate(times, start=1):
                w.writerow([i, f"{t:.3f}"])
    except Exception as e:
        print(f"错误: 保存CSV文件失败 - {e}", file=sys.stderr)
        sys.exit(1)


def main():
    parser = argparse.ArgumentParser(
        description="解析FFmpeg scene检测日志，提取切页时间点"
    )
    parser.add_argument("log_path", help="FFmpeg scene检测日志文件路径")
    parser.add_argument("csv_path", help="输出CSV文件路径")
    parser.add_argument(
        "--min-gap",
        type=float,
        default=2.0,
        help="最小间隔秒数（默认2.0）"
    )
    args = parser.parse_args()

    print(f"解析日志文件: {args.log_path}")
    print(f"最小间隔: {args.min_gap}秒")

    times = parse_pts_times(args.log_path)
    print(f"检测到 {len(times)} 个候选切页点")

    times = debounce(times, args.min_gap)
    print(f"防抖处理后剩余 {len(times)} 个切页点")

    save_to_csv(times, args.csv_path)
    print(f"已保存到: {args.csv_path}")


if __name__ == "__main__":
    main()
