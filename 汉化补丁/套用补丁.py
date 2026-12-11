# -*- coding: utf-8 -*-
r"""把原始英文版 Search 源码直接汉化（内联中文，不经 L() 包装）。

用法：
    cd /path/to/Search-main
    python3 /path/to/汉化补丁/套用补丁.py .

说明：
- 只处理 SwiftUI 界面上下文的字符串字面量 + Command 命令显示名；
- 跳过含 \(...) 插值的字符串、JS/CSS 注入、代码标识符；
- 未收录在词典里的原文保持不变；可重复运行（已汉化的不会被重复处理）。
"""
import re, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from 翻译词典 import TRANS

ROOT = sys.argv[1] if len(sys.argv) > 1 else '.'
SRC = os.path.join(ROOT, 'Sources', 'Search')

CTX = (r'(?P<ctx>\b(?:Text|Label|Button|Menu|Section|Link|Tab|NSLocalizedString|'
       r'Pill|Toggle|Picker|CommandMenu|\.help|\.accessibilityLabel|\.accessibilityHint|'
       r'\.prompt|title|message|subtitle|placeholder)\s*(?:\([^\n"\)]{0,40})?)')
PAT = re.compile(CTX + r'\s*"(?P<body>(?:[^"\\\n]|\\.){1,120})"')
CMDPAT = re.compile(r'(Command\([^,]+,\s*)"((?:[^"\\]|\\.)*)"')

def qs(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

total, hits = 0, 0
for fn in sorted(os.listdir(SRC)):
    if not fn.endswith('.swift'):
        continue
    path = os.path.join(SRC, fn)
    s = open(path, encoding='utf-8').read()
    orig = s

    def repl(m):
        global hits
        body = m.group('body')
        if '\\(' in body or body not in TRANS:
            return m.group(0)
        whole = m.group(0)
        idx = whole.rfind('"' + body + '"')
        hits += 1
        return whole[:idx] + qs(TRANS[body]) + whole[idx + len(body) + 2:]

    s = PAT.sub(repl, s)

    def cmdrepl(m):
        global hits
        if m.group(2) in TRANS:
            hits += 1
            return m.group(1) + qs(TRANS[m.group(2)])
        return m.group(0)

    s = CMDPAT.sub(cmdrepl, s)
    if s != orig:
        open(path, 'w', encoding='utf-8').write(s)
        total += 1

print('已汉化文件数:', total, ' 替换处数:', hits)

# ---------------------------------------------------------------------------
# 禁用自动更新：原版启动时 + 每小时联网访问 officecommun.com 的更新源，
# 会把汉化覆盖掉并连原作者服务器。此处让自动检查入口不发请求、不建 Timer，
# 并把 feed 指向回环地址作双保险。手动检查走 checkByHand，不受影响。
# ---------------------------------------------------------------------------
updater = os.path.join(SRC, 'Updater.swift')
if os.path.exists(updater):
    u = open(updater, encoding='utf-8').read()
    before = u

    # 1) feed 指向回环地址（保留 overridden 测试分支）
    u = re.sub(
        r'        #if arch\(x86_64\)\n'
        r'        return URL\(string: "https://officecommun\.com/search/intel/appcast\.json"\)!\n'
        r'        #else\n'
        r'        return URL\(string: "https://officecommun\.com/search/appcast\.json"\)!\n'
        r'        #endif\n',
        '        // 本地汉化版：更新源指向回环地址，禁用对原作者服务器的自动连接。\n'
        '        return URL(string: "http://127.0.0.1:1/offline-appcast.json")!\n',
        u,
    )
    # 2) checkIfDue 不去建 Timer、不发检查
    u = re.sub(
        r'    func checkIfDue\(then say: @escaping \(String\) -> Void\) \{\n'
        r'        self\.say = say\n'
        r'        Swap\.sweep\(\)\n'
        r'(?:.{0,600}?)\n'
        r'        check \{ _ in \}\n'
        r'    \}',
        '    func checkIfDue(then say: @escaping (String) -> Void) {\n'
        '        // 本地汉化版：禁用自动更新，不建 Timer、不发出检查请求。\n'
        '        self.say = say\n'
        '        Swap.sweep()\n'
        '    }',
        u,
        count=1,
        flags=re.S,
    )
    if u != before:
        open(updater, 'w', encoding='utf-8').write(u)
        print('已禁用自动更新 (Updater.swift)')
    else:
        print('自动更新：已是禁用状态或未匹配到原版代码')

# ---------------------------------------------------------------------------
# 关闭 AI 在线登录：OpenRouter 登录的回跳地址指向原作者服务器。
# 禁用 start()，并把 callback 改到回环地址；手动粘贴 API Key 不受影响。
# ---------------------------------------------------------------------------
ai = os.path.join(SRC, 'AISignIn.swift')
if os.path.exists(ai):
    a = open(ai, encoding='utf-8').read()
    before = a
    a = re.sub(
        r'    static let callback = URL\(string: "https://officecommun\.com/search/ai/callback"\)!',
        '    // 本地汉化版：AI 在线登录已关闭，回跳地址不再指向原作者服务器。\n'
        '    static let callback = URL(string: "http://127.0.0.1:1/ai/callback")!',
        a,
    )
    a = re.sub(
        r'    static func start\(in browser: Browser\) \{.*?\n    \}\n\n    /// The callback',
        '    static func start(in browser: Browser) {\n'
        '        // 本地汉化版：已关闭经 OpenRouter 的在线登录，请手动粘贴 API Key。\n'
        '        ended?(false, "汉化版已关闭在线登录，请手动粘贴 API Key")\n'
        '    }\n\n    /// The callback',
        a, count=1, flags=re.S,
    )
    if a != before:
        open(ai, 'w', encoding='utf-8').write(a)
        print('已关闭 AI 在线登录 (AISignIn.swift)')
    else:
        print('AI 登录：已是关闭状态或未匹配到原版代码')

