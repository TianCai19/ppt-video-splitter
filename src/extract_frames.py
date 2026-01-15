#!/usr/bin/env python3
"""
根据切页时间点提取PPT截图

用法:
    python extract_frames.py <video> <scenes_csv> <out_dir> [offset_sec] [img_ext]

参数:
    video: 输入视频文件路径
    scenes_csv: 切页时间点CSV文件路径
    out_dir: 输出目录
    offset_sec: 截图偏移秒数（默认0.4）
    img_ext: 图片格式，png或jpg（默认png）
"""

import csv
import os
import subprocess
import sys
import argparse
from pathlib import Path
import time


def run_ffmpeg(cmd):
    """
    执行FFmpeg命令

    Args:
        cmd: 命令列表

    Raises:
        subprocess.CalledProcessError: FFmpeg执行失败
    """
    try:
        # 不隐藏banner，显示进度
        result = subprocess.run(cmd, check=True, capture_output=True, text=True)
        if result.stdout:
            print(f"  {result.stdout.strip()}")
    except subprocess.CalledProcessError as e:
        print(f"FFmpeg错误: {e}", file=sys.stderr)
        if e.stderr:
            print(f"错误详情: {e.stderr.decode()}", file=sys.stderr)
        sys.exit(1)


def load_cut_points(csv_path: str):
    """
    从CSV文件加载切页时间点

    Args:
        csv_path: CSV文件路径

    Returns:
        list[float]: 时间戳列表

    Raises:
        FileNotFoundError: CSV文件不存在
        ValueError: CSV格式错误
    """
    times = []
    try:
        with open(csv_path, "r", encoding="utf-8") as f:
            r = csv.DictReader(f)
            for row in r:
                times.append(float(row["cut_time_sec"]))
    except FileNotFoundError:
        print(f"错误: 找不到CSV文件 {csv_path}", file=sys.stderr)
        sys.exit(1)
    except KeyError:
        print(f"错误: CSV文件缺少 'cut_time_sec' 列", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"错误: 读取CSV文件失败 - {e}", file=sys.stderr)
        sys.exit(1)

    return times


def extract_frames(video, cut_times, out_dir, offset_sec, img_ext):
    """
    根据时间点提取截图

    Args:
        video: 视频文件路径
        cut_times: 时间戳列表
        out_dir: 输出目录
        offset_sec: 偏移秒数
        img_ext: 图片格式
    """
    Path(out_dir).mkdir(parents=True, exist_ok=True)

    # 强制包含第一页（0秒）
    all_times = sorted(set([0.0] + cut_times))
    total = len(all_times)

    print(f"\n🔄 开始提取截图")
    print(f"  📊 总计: {total} 张截图")
    print(f"  📁 输出目录: {out_dir}")
    print(f"  🖼️  图片格式: {img_ext}")
    print(f"  ⏱️  偏移量: {offset_sec}秒")
    print()

    start_time = time.time()

    for i, t in enumerate(all_times, start=1):
        # 应用偏移量，避免截到转场动画
        tc = max(0.0, t + offset_sec)

        out_path = os.path.join(out_dir, f"{i:04d}.{img_ext}")

        # 构建FFmpeg命令
        # -ss放在-i前面更快，如果发现偶尔偏帧可改到-i后面
        cmd = [
            "ffmpeg",
            "-y",
            "-ss", f"{tc:.3f}",
            "-i", video,
            "-frames:v", "1",
            "-q:v", "2",  # 高质量JPEG（仅对jpg有效，png忽略）
            out_path
        ]

        # 计算进度
        percent = int((i / total) * 100)
        bar_len = 30
        filled_len = int(bar_len * i / total)
        bar = '█' * filled_len + '░' * (bar_len - filled_len)

        # 显示进度条
        elapsed = time.time() - start_time
        eta = (elapsed / i) * (total - i) if i > 0 else 0

        print(f"\r  ⏳ [{bar}] {percent}% ({i}/{total}) - ETA: {eta:.1f}s", end="", flush=True)

        run_ffmpeg(cmd)

        # 显示详细信息（换行）
        print(f"\r  ✅ [{bar}] 100% ({i}/{total}) - 已完成")
        print(f"      📸 截图 {i:04d}: t={tc:.3f}s -> {os.path.basename(out_path)}")

    elapsed = time.time() - start_time
    print(f"\n✨ 完成！共提取 {total} 张截图，耗时 {elapsed:.1f}秒")


def main():
    parser = argparse.ArgumentParser(
        description="根据切页时间点提取PPT截图"
    )
    parser.add_argument("video", help="输入视频文件路径")
    parser.add_argument("scenes_csv", help="切页时间点CSV文件路径")
    parser.add_argument("out_dir", help="输出目录")
    parser.add_argument(
        "--offset",
        type=float,
        default=0.4,
        help="截图偏移秒数（默认0.4）"
    )
    parser.add_argument(
        "--ext",
        choices=["png", "jpg"],
        default="png",
        help="图片格式，png或jpg（默认png）"
    )

    args = parser.parse_args()

    # 检查视频文件
    if not os.path.exists(args.video):
        print(f"错误: 视频文件不存在 {args.video}", file=sys.stderr)
        sys.exit(1)

    # 加载切页点
    cut_times = load_cut_points(args.scenes_csv)

    # 提取截图
    extract_frames(args.video, cut_times, args.out_dir, args.offset, args.ext)


if __name__ == "__main__":
    main()
