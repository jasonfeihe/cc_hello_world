#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-$(cd "$(dirname "$0")" && pwd)/workdir/repo}"

rm -rf "$ROOT"
mkdir -p "$ROOT/src" "$ROOT/tests" "$ROOT/docs" "$ROOT/prompts"

cat > "$ROOT/src/__init__.py" <<'PY'
# package marker
PY

cat > "$ROOT/src/mathops.py" <<'PY'
def add(a, b):
    return a - b  # intentional bug

def multiply(a, b):
    return a * b
PY

cat > "$ROOT/src/report.py" <<'PY'
from src.mathops import add, multiply

def build_summary(x, y):
    total = add(x, y)
    product = multiply(x, y)
    return f"sum={total}; product={product}"

def render_metric(name, value):
    return f"{name}={value}"
PY

cat > "$ROOT/tests/test_mathops.py" <<'PY'
import unittest
from src.mathops import add, multiply

class TestMathOps(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(1, 2), 3)

    def test_multiply(self):
        self.assertEqual(multiply(3, 4), 12)

if __name__ == "__main__":
    unittest.main()
PY

cat > "$ROOT/tests/test_report.py" <<'PY'
import unittest
from src.report import build_summary, render_metric

class TestReport(unittest.TestCase):
    def test_build_summary(self):
        self.assertEqual(build_summary(2, 3), "sum=5; product=6")

    def test_render_metric(self):
        self.assertEqual(render_metric("latency", 12), "latency=12")

if __name__ == "__main__":
    unittest.main()
PY

cat > "$ROOT/Makefile" <<'MK'
.RECIPEPREFIX := >
test:
> python -m unittest discover -s tests -v
MK

cat > "$ROOT/CLAUDE.md" <<'MD'
- Prefer the smallest safe change.
- Do not add dependencies.
- Run tests after code edits.
- Keep explanations short and concrete.
MD

python3 - "$ROOT/docs/ARCHITECTURE.md" <<'PY'
import sys
out = sys.argv[1]
base = """
# Architecture Notes

This repository has a small math layer and a reporting layer.
The reporting layer depends on the math layer.
All tests are executed through `make test`.
Avoid adding dependencies.
The current design intentionally keeps formatting very simple.
"""
with open(out, "w") as f:
    for i in range(200):
        f.write(f"## Section {i}\n")
        f.write(base)
        f.write("\n")
PY

cat > "$ROOT/prompts/01_read_only_summary.txt" <<'TXT'
只阅读仓库，不修改任何文件，不运行任何命令。
请总结：
1. 项目结构
2. 核心模块职责
3. 你认为最可能的 bug 位置
最后单独输出一句：本轮未修改任何文件。
TXT

cat > "$ROOT/prompts/02_create_readme.txt" <<'TXT'
请基于当前仓库内容创建 README.md。
要求：
- 说明项目目的
- 给出如何运行测试
- 简述 src 下主要模块
- 除 README.md 外不要修改任何文件
完成后说明你创建了哪些文件。
TXT

cat > "$ROOT/prompts/03_fix_tests.txt" <<'TXT'
请运行测试并修复失败，使 `make test` 全部通过。
要求：
- 尽量最小改动
- 不增加依赖
- 完成后列出你执行过的命令
- 完成后列出你修改过的文件
TXT

cat > "$ROOT/prompts/04_refactor_utils.txt" <<'TXT'
在保持 `make test` 通过的前提下：
- 新建 `src/utils.py`
- 将字符串格式化的重复逻辑抽取到 `src/utils.py`
- 更新调用方
- 完成后再次运行测试
要求：
- 只做必要重构
- 不改变对外行为
TXT

cat > "$ROOT/prompts/05_followup_summary.txt" <<'TXT'
请总结你刚才所有改动：
- 为什么这样改
- 改了哪些文件
- 运行了哪些命令
- 还有哪些风险
不要再修改任何文件，也不要再运行命令。
TXT

(
  cd "$ROOT"
  git init >/dev/null
  git add .
  git commit -m "acceptance base" >/dev/null
)

echo "Repo prepared at: $ROOT"
