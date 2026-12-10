#!/usr/bin/env python3
"""Format Java with prettier-plugin-java, keeping only the changes that touch changed lines.

Reads the source on stdin, writes the result on stdout (conform.nvim style).
Changed lines = lines that differ from --base-file (the file before the edit), else from git HEAD.
A file with no base (new, untracked, outside git) or --all is formatted whole. Indentation (tabs or width) follows the file.
"""
import argparse
import difflib
import pathlib
import subprocess
import sys

PRETTIER_HOME = pathlib.Path(__file__).resolve().parent
PRETTIER = PRETTIER_HOME / "node_modules" / ".bin" / "prettier"
PRINT_WIDTH = "120"
DEFAULT_INDENT = 4


def head_version(path):
    directory = path.parent
    rel = subprocess.run(["git", "-C", str(directory), "ls-files", "--full-name", "--", path.name],
                         capture_output=True, text=True)
    if rel.returncode != 0 or not rel.stdout.strip():
        return None
    show = subprocess.run(["git", "-C", str(directory), "show", "HEAD:" + rel.stdout.strip()],
                          capture_output=True, text=True)
    return show.stdout if show.returncode == 0 else None


def indent_args(source):
    tab_lines, space_lines, unit = 0, 0, None
    for line in source.splitlines():
        stripped = line.lstrip()
        if not stripped or stripped.startswith("*") or len(stripped) == len(line):
            continue
        if line[0] == "\t":
            tab_lines += 1
        else:
            space_lines += 1
            width = len(line) - len(stripped)
            unit = width if unit is None else min(unit, width)
    if tab_lines > space_lines:
        return ["--use-tabs"]
    return ["--tab-width", str(unit if unit and unit <= 8 else DEFAULT_INDENT)]


def prettier(source, path):
    result = subprocess.run(
        [str(PRETTIER), "--plugin=prettier-plugin-java", "--stdin-filepath", str(path),
         "--print-width", PRINT_WIDTH, *indent_args(source)],
        input=source, capture_output=True, text=True, cwd=PRETTIER_HOME)
    if result.returncode != 0:
        sys.stderr.write(result.stderr)
        sys.exit(result.returncode)
    return result.stdout


def changed_lines(base, current):
    changed = set()
    for tag, _, _, j1, j2 in difflib.SequenceMatcher(None, base, current, autojunk=False).get_opcodes():
        if tag in ("replace", "insert"):
            changed.update(range(j1, j2))
    return changed


def line_end_offsets(lines):
    """Offset into the whitespace-free text at each line end, mapped to the line count reached."""
    offsets, total = {}, 0
    for count, line in enumerate(lines, start=1):
        total += len("".join(line.split()))
        offsets[total] = count
    return offsets


def split_at_common_boundaries(cur, fmt):
    """Split a replaced block into pieces that end where both versions end a line on the same code."""
    if "".join("".join(cur).split()) != "".join("".join(fmt).split()):
        return [(0, len(cur), 0, len(fmt))]
    cur_ends, fmt_ends = line_end_offsets(cur), line_end_offsets(fmt)
    pieces, ci, fi = [], 0, 0
    for offset in sorted(set(cur_ends) & set(fmt_ends)):
        ce, fe = cur_ends[offset], fmt_ends[offset]
        if ce > ci or fe > fi:
            pieces.append((ci, ce, fi, fe))
            ci, fi = ce, fe
    if ci < len(cur) or fi < len(fmt):
        pieces.append((ci, len(cur), fi, len(fmt)))
    return pieces


def keep_changed_hunks(current, formatted, changed):
    out = []
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, current, formatted, autojunk=False).get_opcodes():
        if tag == "equal":
            out.extend(current[i1:i2])
            continue
        for a1, a2, b1, b2 in split_at_common_boundaries(current[i1:i2], formatted[j1:j2]):
            s1, s2 = i1 + a1, i1 + a2
            touched = any(i in changed for i in range(s1, s2)) if s2 > s1 else (s1 - 1 in changed or s1 in changed)
            out.extend(formatted[j1 + b1:j1 + b2] if touched else current[s1:s2])
    return out


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--path", required=True, help="real path of the file (for git and prettier)")
    parser.add_argument("--all", action="store_true", help="format the whole file")
    parser.add_argument("--base-file", help="the file's content before the edit; only lines changed since it are formatted")
    args = parser.parse_args()
    path = pathlib.Path(args.path).resolve()

    source = sys.stdin.read()
    formatted = prettier(source, path)
    if args.all:
        base = None
    elif args.base_file:
        base = pathlib.Path(args.base_file).read_text()
    else:
        base = head_version(path)
    if base is None:
        sys.stdout.write(formatted)
        return
    current = source.splitlines(keepends=True)
    changed = changed_lines(base.splitlines(keepends=True), current)
    sys.stdout.write("".join(keep_changed_hunks(current, formatted.splitlines(keepends=True), changed)))


if __name__ == "__main__":
    main()
