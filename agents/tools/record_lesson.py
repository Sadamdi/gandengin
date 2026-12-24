"""Tambah pelajaran ke agents/knowledge/lessons.md.

Pakai: python agents/tools/record_lesson.py "isi pelajaran" --tag flutter
"""

import argparse
from datetime import date
from pathlib import Path

LESSONS = Path(__file__).resolve().parent.parent / "knowledge" / "lessons.md"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("text")
    parser.add_argument("--tag", default="umum")
    args = parser.parse_args()

    text = args.text.strip()
    if not text:
        parser.error("isi pelajaran kosong")
    title = text.splitlines()[0].split(". ")[0][:80]
    entry = f"\n## [{args.tag}] {title}\n{text}\n(dicatat {date.today().isoformat()})\n"
    with LESSONS.open("a", encoding="utf-8", newline="\n") as file:
        file.write(entry)


if __name__ == "__main__":
    main()
