#!/usr/bin/env python3
import os, sys, tarfile, tempfile, shutil
from pathlib import Path, PurePosixPath

def extract(archive, destination):
    dest = Path(destination)
    if os.path.lexists(dest):
        raise ValueError('destination exists')
    stage = Path(tempfile.mkdtemp(prefix='.panel-', dir=dest.parent))
    try:
        with tarfile.open(archive, 'r:gz') as tar:
            total = 0
            for i, member in enumerate(tar):
                path = PurePosixPath(member.name)
                if path.is_absolute() or '..' in path.parts or not (member.isdir() or member.isfile()):
                    raise ValueError('unsafe archive member')
                total += member.size
                if i >= 100000 or total > 2 * 1024**3:
                    raise ValueError('archive limit exceeded')
                target = stage.joinpath(*path.parts)
                if member.isdir():
                    target.mkdir(parents=True, exist_ok=True)
                else:
                    target.parent.mkdir(parents=True, exist_ok=True)
                    with tar.extractfile(member) as src, target.open('xb') as out:
                        shutil.copyfileobj(src, out)
                    target.chmod(0o644)
        if not (stage / 'artisan').is_file() or not (stage / 'composer.json').is_file():
            raise ValueError('not a Panel archive')
        # Parent directory must be administrator-controlled.
        if os.path.lexists(dest):
            raise ValueError('destination exists')
        stage.rename(dest)
    finally:
        if stage.exists():
            shutil.rmtree(stage)

if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit('Usage: panel-extract.py ARCHIVE DESTINATION')
    extract(*sys.argv[1:])
