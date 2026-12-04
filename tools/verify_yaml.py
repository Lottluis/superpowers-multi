#!/usr/bin/env python3
"""用真正的 YAML 解析器校验技能的 frontmatter。

正则能过不代表 YAML 解析器能读出，quoted scalar 里一个没转义的双引号就会让整段 frontmatter 失效。
用法: python tools/verify_yaml.py [技能目录 ...]
"""
import os
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("需要 PyYAML：python -m pip install pyyaml")

MARKER = "运行环境（已适配 Windows）"
DEFAULT_ROOTS = [
    Path(os.environ.get("USERPROFILE", "")) / "Doubao" / "skills",
    Path(os.environ.get("USERPROFILE", "")) / ".workbuddy" / "skills",
    Path(os.environ.get("USERPROFILE", "")) / ".dsh" / "skills",
    Path(os.environ.get("USERPROFILE", "")) / ".agents" / "skills",
    Path(os.environ.get("USERPROFILE", "")) / ".codex" / "skills",
]


def split_frontmatter(text: str):
    if not text.startswith("---"):
        return None, text
    end = text.find("\n---", 3)
    if end == -1:
        return None, text
    fm = text[3:end].strip("\n")
    body = text[end + 4:]
    return fm, body


def main():
    roots = [Path(p) for p in sys.argv[1:]] or DEFAULT_ROOTS
    total = ok = 0
    problems = []

    for root in roots:
        if not root.is_dir():
            print(f"[跳过] 目录不存在: {root}")
            continue
        files = 0
        for d in sorted(p for p in root.iterdir() if p.is_dir() and not p.name.startswith(".")):
            f = d / "SKILL.md"
            if not f.is_file():
                continue
            raw = f.read_text(encoding="utf-8")
            if MARKER not in raw:
                continue
            files += 1
            total += 1
            fm, _ = split_frontmatter(raw)
            if fm is None:
                problems.append(f"{d.name}: 没有 frontmatter")
                continue
            try:
                data = yaml.safe_load(fm) or {}
            except yaml.YAMLError as e:
                problems.append(f"{d.name}: YAML 解析失败 -> {e}")
                continue
            name, desc = data.get("name"), data.get("description")
            errs = []
            if not isinstance(name, str) or name != d.name:
                errs.append(f"name={name!r} 与目录名不一致")
            if not isinstance(desc, str) or not desc.strip():
                errs.append("description 缺失或不是字符串")
            else:
                if "\n" in desc:
                    errs.append("description 含换行")
                if len(desc) > 535:
                    errs.append(f"description {len(desc)} 字符超过 535")
            if errs:
                problems.append(f"{d.name}: " + "; ".join(errs))
            else:
                ok += 1
        print(f"[{root}] 本包技能 {files} 个")

    print(f"\n合计 {total} 个技能文件，YAML 解析 + 字段校验通过 {ok} 个")
    if problems:
        print("问题:")
        for p in problems:
            print("  -", p)
        return 1
    print("全部通过")
    return 0


if __name__ == "__main__":
    sys.exit(main())
