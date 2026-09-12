#!/usr/bin/env python3
"""Claude Code status line: dir | vcs on the left; model | context | usage on the right."""

import json
import os
import re
import subprocess
import sys

RESET = "\033[0m"
DIM = "\033[2m"
CYAN = "\033[36m"
BLUE = "\033[34m"
MAGENTA = "\033[35m"
GREEN = "\033[32m"
YELLOW = "\033[33m"
RED = "\033[31m"


def run(cmd, cwd):
    try:
        r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=2)
        return r.stdout.strip() if r.returncode == 0 else None
    except (OSError, subprocess.TimeoutExpired):
        return None


MARGIN = 4
ANSI = re.compile(r"\033\[[0-9;]*m")


def visible_len(s):
    return len(ANSI.sub("", s))


def pct_color(p):
    return RED if p >= 80 else YELLOW if p >= 50 else GREEN


def bar(p, width=5):
    """Small bar using eighth blocks, e.g. ███▍░."""
    p = max(0.0, min(100.0, float(p)))
    eighths = round(p / 100 * width * 8)
    full, part = divmod(eighths, 8)
    s = "█" * full + (" ▏▎▍▌▋▊▉"[part] if part else "")
    return pct_color(p) + s + DIM + "░" * (width - len(s)) + RESET


def pie(p):
    """One-character pie: ○ ◔ ◑ ◕ ●."""
    for limit, glyph in ((10, "○"), (40, "◔"), (65, "◑"), (90, "◕")):
        if p < limit:
            return glyph
    return "●"


def tokens(n):
    return (
        f"{n / 1_000_000:.1f}M".replace(".0M", "M")
        if n >= 1_000_000
        else f"{round(n / 1000)}k"
    )


def jj_info(cwd):
    if run(["jj", "root", "--ignore-working-copy"], cwd) is None:
        return None
    tpl = (
        'change_id.shortest(8) ++ "\\t" ++ bookmarks.join(",") ++ "\\t"'
        ' ++ if(empty, "", "*") ++ if(conflict, "!", "")'
    )
    out = run(["jj", "log", "-r", "@", "--no-graph", "--color=never", "-T", tpl], cwd)
    if out is None:
        return None
    change, bookmarks, flags = (out.split("\t") + ["", ""])[:3]
    if not bookmarks:
        near = run(
            [
                "jj",
                "log",
                "-r",
                "latest(heads(::@- & bookmarks()))",
                "--no-graph",
                "--ignore-working-copy",
                "--color=never",
                "-T",
                'bookmarks.join(",")',
            ],
            cwd,
        )
        bookmarks = f"{near}+" if near else ""
    label = f"{bookmarks} {change}" if bookmarks else change
    return f"{MAGENTA}jj:{label}{RESET}{RED}{flags}{RESET}"


def git_info(cwd):
    branch = run(["git", "branch", "--show-current"], cwd)
    if branch is None:
        return None
    if not branch:
        branch = run(["git", "rev-parse", "--short", "HEAD"], cwd) or "?"
    dirty = run(["git", "status", "--porcelain", "--untracked-files=no"], cwd)
    flag = "*" if dirty else ""
    return f"{BLUE}git:{branch}{RESET}{RED}{flag}{RESET}"


def main():
    data = json.load(sys.stdin)
    left, right = [], []

    cwd = (
        (data.get("workspace") or {}).get("current_dir")
        or data.get("cwd")
        or os.getcwd()
    )
    home = os.path.expanduser("~")
    shown = "~" + cwd[len(home) :] if cwd == home or cwd.startswith(home + "/") else cwd
    left.append(shown)

    vcs = jj_info(cwd) or git_info(cwd)
    if vcs:
        left.append(vcs)

    model = (data.get("model") or {}).get("display_name")
    if model:
        effort = (data.get("effort") or {}).get("level")
        suffix = f" {DIM}({effort}){RESET}" if effort else ""
        right.append(f"{CYAN}{model}{RESET}{suffix}")

    cw = data.get("context_window") or {}
    ctx = cw.get("used_percentage")
    if ctx is not None:
        p = float(ctx)
        size = cw.get("context_window_size") or 200_000
        used = round(p / 100 * size)
        c = pct_color(p)
        right.append(
            f"{DIM}ctx{RESET} {c}{pie(p)} {tokens(used)}{RESET}{DIM}/{tokens(size)}{RESET}"
        )

    limits = data.get("rate_limits") or {}
    usage = []
    for key, name, with_bar in (("five_hour", "5h", True), ("seven_day", "7d", False)):
        p = (limits.get(key) or {}).get("used_percentage")
        if p is not None:
            b = f"{bar(p)} " if with_bar else ""
            usage.append(f"{DIM}{name}{RESET} {b}{pct_color(p)}{p:.0f}%{RESET}")
    if usage:
        right.append(" ".join(usage))

    sep = f" {DIM}|{RESET} "
    lhs, rhs = sep.join(left), sep.join(right)
    # Claude Code sets COLUMNS; leave a margin for its own padding.
    try:
        cols = int(os.environ.get("COLUMNS", "0")) - MARGIN
    except ValueError:
        cols = 0
    gap = cols - visible_len(lhs) - visible_len(rhs)
    print(lhs + " " * gap + rhs if gap >= 2 else lhs + sep + rhs)


if __name__ == "__main__":
    main()
