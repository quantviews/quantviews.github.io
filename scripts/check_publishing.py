"""Run with python -B scripts/check_publishing.py PATH_TO_CONTROL_CENTER after quarto render."""
from pathlib import Path
import hashlib
import sqlite3
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(sys.argv[1]).resolve()))
import publishing_sync as portal
from publishing import CONFIG

rows = []
for kind in portal.KINDS:
    for source in (root / kind).rglob("*"):
        path = source.relative_to(root)
        if source.suffix not in (".qmd", ".md") or any(p.startswith(("_", ".")) for p in path.parts):
            continue
        data = source.read_bytes()
        row = portal.parse(path.as_posix(), data.decode("utf-8-sig"))
        if row is None:
            continue
        if not (root / "_site" / path.with_suffix(".html")).is_file():
            raise ValueError(f"No rendered page for {row['url']}")
        if path.parts[:2] == ("notes", "research"):
            tags = row["categories"]
            if len(tags) < 2 or tags[0] != "Исследование" or tags[1] not in CONFIG["topics"]:
                raise ValueError(f"Check research categories in {path}")
        rows.append(dict(row, blob=hashlib.sha1(data).hexdigest()))

with tempfile.TemporaryDirectory() as folder:
    database = Path(folder) / "archive.sqlite3"
    for _ in range(2):
        count = portal.sync(database, lambda known: ("0" * 40, rows))
        if not rows or count != len(rows):
            raise RuntimeError("Publishing sync failed")
    from contextlib import closing
    with closing(sqlite3.connect(database)) as db:
        if db.execute("SELECT COUNT(*) FROM archive").fetchone()[0] != len(rows):
            raise ValueError("Duplicate archive URLs")
print(f"Verified {count} public materials across two imports")
