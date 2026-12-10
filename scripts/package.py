"""Build an install-only ZIP from an addon tree (stdlib only)."""
import argparse
from pathlib import Path
import zipfile


root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--source-root", type=Path, default=root, help="directory containing the ForeverRusse addon")
parser.add_argument("--output", type=Path, default=root / "dist" / "ForeverRusse-0.1.0-addon.zip")
args = parser.parse_args()
addon = args.source_root / "ForeverRusse"
if not (addon / "ForeverRusse.toc").is_file():
    parser.error(f"no ForeverRusse.toc in {addon}")

args.output.parent.mkdir(exist_ok=True, parents=True)
with zipfile.ZipFile(args.output, "w", zipfile.ZIP_DEFLATED) as archive:
    for file in sorted(addon.rglob("*")):
        if not file.is_file():
            continue
        addon_path = file.relative_to(addon)
        if file.suffix in {".lua", ".toc", ".xml", ".ttf", ".ogg"} or addon_path.match("Media/*-LICENSE.txt"):
            archive.write(file, file.relative_to(args.source_root))
print(args.output)
