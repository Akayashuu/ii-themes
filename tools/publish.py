import filecmp
import os
import shutil
import sys
from pathlib import Path

ARRIVING = ".ii-themes-arriving"


def files_of(folder):
    found = set()
    for home, folders, files in os.walk(folder):
        links = [name for name in folders if Path(home, name).is_symlink()]
        found.update(Path(home, name).relative_to(folder) for name in [*files, *links])
    return found


def same(left, right):
    if left.is_symlink() or right.is_symlink():
        return left.is_symlink() and right.is_symlink() and left.readlink() == right.readlink()
    return right.is_file() and filecmp.cmp(left, right, shallow=False)


def bring(source, target):
    arriving = target.with_name(f".{target.name}{ARRIVING}")
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy(source, arriving, follow_symlinks=False)
    return arriving, target


def drop_empty_folders(removed, shell):
    for folder in sorted({parent for path in removed for parent in path.parents if parent.parts}, reverse=True):
        if (shell / folder).is_dir() and not any((shell / folder).iterdir()):
            (shell / folder).rmdir()


def publish(staging, shell, known):
    staged = files_of(staging)
    changed = sorted(path for path in staged if not same(staging / path, shell / path))
    removed = known - staged
    swaps = []
    try:
        for path in changed:
            swaps.append(bring(staging / path, shell / path))
        for arriving, target in swaps:
            arriving.replace(target)
        for path in removed:
            (shell / path).unlink(missing_ok=True)
    finally:
        for arriving, _ in swaps:
            arriving.unlink(missing_ok=True)
    drop_empty_folders(removed, shell)
    return len(changed) + len(removed)


def main():
    order, folder, *rest = sys.argv[1:]
    if order == "list":
        print("\n".join(sorted(map(str, files_of(Path(folder))))))
    else:
        shell, listing = map(Path, rest)
        print(publish(Path(folder), shell, set(map(Path, listing.read_text().splitlines()))))


if __name__ == "__main__":
    main()
