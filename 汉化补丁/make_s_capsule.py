# -*- coding: utf-8 -*-
"""基于原项目 S 胶囊 mark 生成 Search-ZH 图标：蓝底 + 白胶囊 + 反 S 居左。

素材来源：driceroland/Search 的 Icon/icon.swift（MIT 许可，Drice 的
Subtract.svg path）。对本脚本同目录的 icon_变体生成.swift 传入
SELECT_DIR=flipS：只把内嵌的 S 子路径自身水平镜像（正 S -> 反 S），
S 保留在白色胶囊左端、胶囊不动；底色改饱和蓝、胶囊改白色。

用法（在任意位置）：
    python3 汉化补丁/make_s_capsule.py
产物写在本脚本所在目录的上一级：
    Search-ZH-icon.png / Search-ZH-icon.icns
"""
import subprocess, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
BASE = os.path.dirname(HERE)                       # 源码包根目录
SWIFT = os.path.join(HERE, 'icon_变体生成.swift')
OUT = os.path.join(HERE, 's_capsule.iconset')

shutil.rmtree(OUT, ignore_errors=True)
env = dict(os.environ)
env['SELECT_DIR'] = 'flipS'                        # 只镜像S本身、留在胶囊左端
subprocess.run(['swift', SWIFT, OUT], env=env, check=True,
               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

ICNS = os.path.join(BASE, 'Search-ZH-icon.icns')
subprocess.run(['iconutil', '-c', 'icns', OUT, '-o', ICNS], check=True)
shutil.copy(os.path.join(OUT, 'icon_512x512@2x.png'),
            os.path.join(BASE, 'Search-ZH-icon.png'))
print('生成:', ICNS)
