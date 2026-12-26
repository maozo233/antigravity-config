#!/usr/bin/env python3
"""Pull kuidream/kele-ai-skills upstream, strip grokbot prompts, and wire codex-worker review."""

from __future__ import annotations

import argparse
import datetime as dt
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

UPSTREAM_URL = "https://github.com/kuidream/kele-ai-skills.git"
MANAGED_SKILLS = ("kele", "dune-init")


def run_git(args: list[str], cwd: Path | None = None) -> str:
    proc = subprocess.run(
        ["git", *args],
        cwd=str(cwd) if cwd else None,
        capture_output=True,
        text=True,
        check=True,
    )
    return proc.stdout.strip()


def remove_line_matching(text: str, pattern: str, label: str, required: bool = True) -> str:
    new_text, count = re.subn(pattern, "", text, flags=re.MULTILINE)
    if required and count == 0:
        raise RuntimeError(f"Expected upstream pattern not found ({label}); review upstream diff manually.")
    return new_text


def patch_kele(skills_dir: Path) -> None:
    kele_dir = skills_dir / "kele"
    refs_dir = kele_dir / "references"

    # 1. Remove grokbot sandbox prompt reference completely
    sandbox_file = refs_dir / "sandbox-prompt.md"
    if sandbox_file.exists():
        sandbox_file.unlink()
        print("[PATCH] Removed skills/kele/references/sandbox-prompt.md")

    # 2. Strip grokbot paragraphs from skills/kele/SKILL.md and wire codex-worker review
    skill_md = kele_dir / "SKILL.md"
    text = skill_md.read_text(encoding="utf-8")
    text = remove_line_matching(
        text,
        r"(?:\r?\n)*^上面三条在改过代码或交出计划之后，收尾只额外打开 `references/sandbox-prompt\.md`。[^\r\n]*$",
        "SKILL.md sandbox-prompt bypass note",
    )
    text = remove_line_matching(
        text,
        r"(?:\r?\n)*^用户要给刚刚的任务、上一轮或当前对话里已经做过的事，单独生成给 grokbot 的测试提示词。[^\r\n]*$",
        "SKILL.md standalone grokbot bypass",
    )
    text = remove_line_matching(
        text,
        r"(?:\r?\n)*^本轮改过代码，或本轮交出了计划：这不是第 7 步。[^\r\n]*$",
        "SKILL.md trailing grokbot prompt",
    )
    text = remove_line_matching(
        text,
        r"只有用户这次明确要求审查时，才做一次单模型或轻量审查。",
        "SKILL.md step 4 review clause",
        required=False,
    )
    if "codex-worker" not in text:
        old_clause = "默认不跑 `interrogate`，也不并行拉起多个模型。"
        new_clause = (
            "默认不跑 `interrogate`，也不并行拉起多个模型。"
            "只有用户这次明确要求审查时，才优先委派 `codex-worker`（遵循当前 `codex-cli-bridge` 档位）做一次只读审查，不可用时回退单模型轻量审查。"
        )
        if old_clause not in text:
            raise RuntimeError("Expected step 4 testing clause not found in skills/kele/SKILL.md.")
        text = text.replace(old_clause, new_clause, 1)
    text = re.sub(r"\n{3,}", "\n\n", text).rstrip() + "\n"
    skill_md.write_text(text, encoding="utf-8", newline="\n")
    print("[PATCH] Cleaned grokbot refs & wired codex-worker in skills/kele/SKILL.md")

    # 3. Strip grokbot paragraph from skills/kele/references/plan.md
    plan_md = refs_dir / "plan.md"
    plan_text = plan_md.read_text(encoding="utf-8")
    plan_text = remove_line_matching(
        plan_text,
        r"(?:\r?\n)*^计划写完后，回复最末尾按 `references/sandbox-prompt\.md` 交一段给 grokbot 的提示词。[^\r\n]*$",
        "plan.md grokbot trailing note",
    )
    plan_text = re.sub(r"\n{3,}", "\n\n", plan_text).rstrip() + "\n"
    plan_md.write_text(plan_text, encoding="utf-8", newline="\n")
    print("[PATCH] Cleaned grokbot ref in skills/kele/references/plan.md")

    # 3b. Strip sandbox-prompt references from skills/kele/references/spec-audit.md
    spec_audit_md = refs_dir / "spec-audit.md"
    spec_text = spec_audit_md.read_text(encoding="utf-8")
    spec_text = remove_line_matching(
        spec_text,
        r"交出计划后的收尾提示词只打开 `references/sandbox-prompt\.md`。",
        "spec-audit.md intro sandbox-prompt sentence",
    )
    spec_text = remove_line_matching(
        spec_text,
        r"(?:\r?\n)*^- 交出修复计划时，计划正文结束后按 `references/sandbox-prompt\.md` 输出提示词。[^\r\n]*$",
        "spec-audit.md bullet sandbox-prompt line",
    )
    spec_text = re.sub(r"\n{3,}", "\n\n", spec_text).rstrip() + "\n"
    spec_audit_md.write_text(spec_text, encoding="utf-8", newline="\n")
    print("[PATCH] Cleaned sandbox-prompt refs in skills/kele/references/spec-audit.md")

    # 4. Wire codex-worker review guidance in skills/kele/references/testing.md
    testing_md = refs_dir / "testing.md"
    testing_text = testing_md.read_text(encoding="utf-8")
    target = "用户这次明确要求审查时，可以做一次单模型或轻量审查。"
    replacement = (
        "用户这次明确要求审查时，优先通过 `invoke_subagent` 委派 `codex-worker`（遵循当前 `codex-cli-bridge` 档位与思考深度）执行一次只读审查；"
        "`codex-worker` 未启用或受限时回退单模型轻量审查。"
    )
    if target not in testing_text:
        raise RuntimeError("Expected review clause not found in skills/kele/references/testing.md.")
    testing_text = testing_text.replace(target, replacement, 1)
    testing_md.write_text(testing_text, encoding="utf-8", newline="\n")
    print("[PATCH] Wired codex-worker review in skills/kele/references/testing.md")

    # 5. Strip gstack and poteto-mode from skills/kele/scripts/sync_upstream.py
    sync_up = kele_dir / "scripts" / "sync_upstream.py"
    up_text = sync_up.read_text(encoding="utf-8")
    up_text = remove_line_matching(up_text, r'^GSTACK_URL\s*=[^\r\n]*\r?\n', "sync_upstream GSTACK_URL")
    up_text = remove_line_matching(up_text, r'^GSTACK_SKILLS\s*=[^\r\n]*\r?\n', "sync_upstream GSTACK_SKILLS")
    up_text = remove_line_matching(up_text, r'^[ \t]*"poteto-mode",\r?\n', "sync_upstream poteto-mode entry")
    up_text = remove_line_matching(up_text, r'^[ \t]*parser\.add_argument\("--with-gstack"[^\r\n]*\r?\n', "sync_upstream --with-gstack arg")
    up_text = remove_line_matching(up_text, r'^[ \t]*if args\.with_gstack:\r?\n[ \t]*selected\.add\("gstack"\)\r?\n', "sync_upstream with_gstack branch")
    up_text = remove_line_matching(up_text, r'^[ \t]*if "gstack" in selected:\r?\n[ \t]*if not sync_gstack\(\):\r?\n[ \t]*failures\.append\("gstack"\)\r?\n', "sync_upstream sync_gstack call")
    up_text = remove_line_matching(up_text, r'^[ \t]*"gstack":\s*"gstack",\r?\n', "sync_upstream gstack alias")
    up_text = remove_line_matching(up_text, r'def sync_gstack\(\) -> bool:[\s\S]*?(?=\ndef )', "sync_upstream sync_gstack def")
    up_text = up_text.replace("all、mattpocock、pstack、gstack", "all、mattpocock、pstack")
    sync_up.write_text(up_text, encoding="utf-8", newline="\n")
    print("[PATCH] Stripped gstack & poteto-mode from skills/kele/scripts/sync_upstream.py")

    # 6. Strict post-check: zero grokbot / sandbox-prompt / gstack leaks allowed
    leaks: list[str] = []
    for skill_name in MANAGED_SKILLS:
        for path in (skills_dir / skill_name).rglob("*"):
            if not path.is_file():
                continue
            try:
                content = path.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            if re.search(r"grokbot|sandbox-prompt|gstack", content, flags=re.IGNORECASE):
                leaks.append(str(path.relative_to(skills_dir)))
    if leaks:
        raise RuntimeError(f"Found leftover grokbot/sandbox-prompt/gstack references in: {', '.join(leaks)}")
    print("[VERIFY] Zero grokbot/sandbox-prompt/gstack references remain.")


def main() -> int:
    parser = argparse.ArgumentParser(description="Sync kele & dune-init from kuidream/kele-ai-skills and apply local patches.")
    parser.add_argument("--source", type=Path, default=None, help="Optional local clone path instead of cloning from GitHub.")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    skills_dir = repo_root / "skills"
    skills_dir.mkdir(parents=True, exist_ok=True)

    temp_dir: Path | None = None
    try:
        if args.source is not None:
            upstream_root = args.source.resolve()
        else:
            temp_dir = Path(tempfile.mkdtemp(prefix="kele-upstream-"))
            print(f"[INFO] Cloning {UPSTREAM_URL} ...")
            run_git(["clone", "--depth", "1", UPSTREAM_URL, str(temp_dir)])
            upstream_root = temp_dir

        rev = run_git(["rev-parse", "HEAD"], cwd=upstream_root)
        rev_date = run_git(["show", "-s", "--format=%ci", "HEAD"], cwd=upstream_root)

        for skill_name in MANAGED_SKILLS:
            src = upstream_root / "skills" / skill_name
            dst = skills_dir / skill_name
            if not src.is_dir():
                raise RuntimeError(f"Upstream skill directory missing: {src}")
            if dst.exists():
                shutil.rmtree(dst)
            shutil.copytree(src, dst)
            print(f"[SYNC] Copied skills/{skill_name}")

        patch_kele(skills_dir)

        rev_file = skills_dir / "kele" / ".upstream-rev"
        synced_at = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        rev_file.write_text(
            f"upstream: {UPSTREAM_URL}\ncommit: {rev}\ncommit_date: {rev_date}\nsynced_at: {synced_at}\n",
            encoding="utf-8",
            newline="\n",
        )
        print(f"[OK] Updated kele & dune-init to upstream {rev[:7]}. Run 'git diff' to inspect.")
        return 0
    finally:
        if temp_dir and temp_dir.exists():
            shutil.rmtree(temp_dir, ignore_errors=True)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"[ERROR] {exc}", file=sys.stderr)
        raise SystemExit(1)
