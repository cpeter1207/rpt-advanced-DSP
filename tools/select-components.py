"""Select the component checks affected by a pull request."""
import json
from pathlib import Path
import subprocess
import sys

components = {p.name for p in Path("components").iterdir() if p.is_dir()}
paths = subprocess.check_output(["git", "diff", "--no-renames", "--name-only", "-z", *sys.argv[1:]])
selected = set()
for path in paths.decode().split("\0"):
    if not path:
        continue
    parts = Path(path).parts
    if len(parts) < 3 or parts[0] != "components" or parts[1] not in components:
        selected.update(components)
    else:
        selected.add(parts[1])
print(json.dumps(sorted(selected)))
