#!/usr/bin/env python3
"""
配置文件加载器

支持从YAML/JSON文件加载配置，并提供默认值
"""

import json
import os
import sys
from pathlib import Path
from typing import Any, Dict


def load_config(config_path: str) -> Dict[str, Any]:
    """
    加载配置文件 (支持YAML/JSON)

    Args:
        config_path: 配置文件路径

    Returns:
        配置字典
    """
    if not os.path.exists(config_path):
        print(f"警告: 配置文件不存在: {config_path}", file=sys.stderr)
        return get_default_config()

    ext = Path(config_path).suffix.lower()

    try:
        with open(config_path, 'r', encoding='utf-8') as f:
            if ext in ['.yaml', '.yml']:
                try:
                    import yaml
                    return yaml.safe_load(f) or {}
                except ImportError:
                    print("错误: 需要安装PyYAML才能读取YAML文件", file=sys.stderr)
                    print("  pip install pyyaml", file=sys.stderr)
                    return get_default_config()
            elif ext == '.json':
                return json.load(f)
            else:
                print(f"错误: 不支持的文件格式: {ext}", file=sys.stderr)
                return get_default_config()
    except Exception as e:
        print(f"错误: 读取配置文件失败 - {e}", file=sys.stderr)
        return get_default_config()


def get_default_config() -> Dict[str, Any]:
    """
    获取默认配置

    Returns:
        默认配置字典
    """
    return {
        'video': {
            'input': 'input.mp4',
            'output_dir': 'out'
        },
        'scene_detection': {
            'threshold': 0.35,
            'min_gap': 2.0,
            'offset': 0.4
        },
        'output': {
            'image_format': 'png',
            'quality': 2
        },
        'advanced': {
            'force_first_page': True,
            'save_raw_log': True,
            'show_progress': True,
            'threads': 1
        }
    }


def parse_args_with_config(config: Dict[str, Any], args: list) -> Dict[str, Any]:
    """
    解析命令行参数，并合并配置

    Args:
        config: 配置文件内容
        args: 命令行参数 [video, threshold, min_gap, offset, img_ext]

    Returns:
        解析后的参数字典
    """
    result = {
        'video': config['video']['input'],
        'threshold': config['scene_detection']['threshold'],
        'min_gap': config['scene_detection']['min_gap'],
        'offset': config['scene_detection']['offset'],
        'img_ext': config['output']['image_format'],
        'output_dir': config['video']['output_dir']
    }

    # 解析命令行参数
    if len(args) >= 1:
        result['video'] = args[0]
    if len(args) >= 2:
        result['threshold'] = float(args[1])
    if len(args) >= 3:
        result['min_gap'] = float(args[2])
    if len(args) >= 4:
        result['offset'] = float(args[3])
    if len(args) >= 5:
        result['img_ext'] = args[4]

    return result


if __name__ == "__main__":
    # 示例用法
    import argparse

    parser = argparse.ArgumentParser(description="配置文件加载器")
    parser.add_argument("--config", "-c", default="config.yaml", help="配置文件路径")
    parser.add_argument("args", nargs="*", help="命令行参数")

    config_path = parser.parse_args().config
    config = load_config(config_path)

    print("当前配置:")
    print(json.dumps(config, indent=2, ensure_ascii=False))
