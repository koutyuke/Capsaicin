"""treefmt の変更検出を一時コピー上で実行し、作業ツリーを変更しない。

String Catalog は Xcode が書き出す形を正とし、整形の代わりに stale のキーがないことを確かめる。
"""

import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


def copy_worktree(root, temporary):
    files = subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
        cwd=root,
    )
    names = sorted(set(files.split(b"\0")) - {b""})
    relatives = []
    for name in names:
        relative = Path(os.fsdecode(name))
        source = root / relative
        if source.is_file():
            destination = temporary / relative
            destination.parent.mkdir(parents=True, exist_ok=True)
            # 絶対パスの symlink 経由でも元のファイルを変更させない。
            shutil.copy2(source, destination)
            relatives.append(relative)
    return relatives


def copy_index(root, temporary):
    empty_tree = subprocess.check_output(
        ["git", "hash-object", "-t", "tree", "--stdin"], cwd=root, input=b""
    ).strip()
    # 空のツリーからの追加を列挙し、git add -N で名前だけ登録したファイルは除く。
    records = subprocess.check_output(
        [
            "git",
            "diff",
            "--cached",
            "--raw",
            "--no-abbrev",
            "--no-renames",
            "--diff-filter=A",
            "--ita-invisible-in-index",
            "-z",
            empty_tree,
            "--",
        ],
        cwd=root,
    ).split(b"\0")[:-1]
    files = {}
    for record, name in zip(records[::2], records[1::2], strict=True):
        _, mode, _, object_id, _ = record.split()
        if mode in (b"100644", b"100755"):
            files[Path(os.fsdecode(name))] = object_id

    # checkout 時の改行変換やフィルターを通さず、インデックスの blob を読む。
    blobs = io.BytesIO(
        subprocess.check_output(
            ["git", "cat-file", "--batch"],
            cwd=root,
            input=b"".join(object_id + b"\n" for object_id in files.values()),
        )
    )
    for relative in files:
        _, _, size = blobs.readline().split()
        destination = temporary / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(blobs.read(int(size)))
        blobs.read(1)
    return files


def check_format(root, *, staged=False):
    root = Path(root).resolve()
    (root / ".build").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(
        prefix="fmt-check-", dir=root / ".build"
    ) as directory:
        temporary = Path(directory)
        relatives = (
            copy_index(root, temporary) if staged else copy_worktree(root, temporary)
        )
        stale = stale_strings(temporary, relatives)
        if stale:
            print(
                "Stale String Catalog keys found; set extractionState to manual "
                "for keys looked up dynamically, or remove unused keys.",
                file=sys.stderr,
            )
            print("\n".join(f"  {key}" for key in stale), file=sys.stderr)
        returncode = subprocess.run(
            ["treefmt", "--ci", "--walk", "filesystem"], cwd=temporary, check=False
        ).returncode
    return returncode or int(bool(stale))


def stale_strings(root, relatives):
    """Xcode が使われていないと判断して stale を付けたキーを「ファイル: キー」で返す。"""
    found = []
    for relative in relatives:
        if relative.suffix == ".xcstrings" and (root / relative).is_file():
            catalog = json.loads((root / relative).read_text(encoding="utf-8"))
            found += [
                f"{relative}: {key}"
                for key, entry in catalog["strings"].items()
                if entry.get("extractionState") == "stale"
            ]
    return found


if __name__ == "__main__":
    raise SystemExit(
        check_format(
            Path(__file__).resolve().parents[1],
            staged=os.environ.get("CAPSAICIN_FMT_CHECK_INDEX") == "1",
        )
    )
