#!/usr/bin/env python3
"""Package the reviewed example cases for release-package and nightly CI."""

from __future__ import annotations

import argparse
import json
import tempfile
import zipfile
from pathlib import Path

from check_gallery import GALLERY, bundled_example


REPOSITORY = "lukewilliamboswell/roc-pdf"
FIXED_TIME = (2026, 1, 1, 0, 0, 0)
# Archive every public application, including examples without gallery images.
EXAMPLES = tuple(sorted(path.parent.name for path in GALLERY.glob("*/main.roc")))


def readme(tag: str, url: str) -> str:
    return (
        f"# roc-pdf {tag} examples\n\n"
        f"These runnable examples depend on the published package bundle\n{url}\n\n"
        "Run one from its directory, for example:\n\n"
        "    cd examples/tax-invoice && roc main.roc\n\n"
        "Each example writes its PDF to the current directory. `spec.json` records\n"
        "the expected output for roc-automation's nightly compatibility check.\n"
    )


# Keep expectations independent of the package under test. Most apps report
# the path they wrote. The remaining default commands have fixed output.
STDOUT = {
    "chunked-export": "Wrote chunked-export.pdf from 46 chunks (45578 bytes)\n",
    "field-guide": "",
    "operations-handbook": (
        "Post-rollback observation: First on page 4\n"
        "Post-rollback observation: Last on page 5\n"
        "Wrote operations-handbook.pdf\n"
    ),
    "pilot-findings": "",
}


def spec(tag: str, url: str) -> dict:
    return {
        "schema_version": 1,
        "release": tag,
        "dependencies": [url],
        "apps": [
            {
                "path": f"examples/{name}/main.roc",
                "cases": [
                    {
                        "name": "default",
                        "args": [],
                        "stdin": "",
                        "stdout": STDOUT.get(name, f"Wrote {name}.pdf\n"),
                        "stderr": "",
                        "exit_code": 0,
                    }
                ],
            }
            for name in EXAMPLES
        ],
    }


def add(archive: zipfile.ZipFile, name: str, data: bytes) -> None:
    info = zipfile.ZipInfo(name, FIXED_TIME)
    info.create_system = 3
    info.external_attr = 0o100644 << 16
    info.compress_type = zipfile.ZIP_DEFLATED
    archive.writestr(info, data)


def build(bundle: Path, tag: str, output_dir: Path) -> Path:
    url = f"https://github.com/{REPOSITORY}/releases/download/{tag}/{bundle.name}"
    root = f"roc-pdf-examples-{tag}"
    output_dir.mkdir(parents=True, exist_ok=True)
    path = output_dir / f"{root}.zip"
    with tempfile.TemporaryDirectory() as temporary:
        staged = Path(temporary)
        for name in EXAMPLES:
            bundled_example(GALLERY / name, staged / name, url)
        with zipfile.ZipFile(path, "w") as archive:
            add(archive, f"{root}/README.md", readme(tag, url).encode())
            add(archive, f"{root}/spec.json", (json.dumps(spec(tag, url), indent=2) + "\n").encode())
            for source in sorted(staged.rglob("*")):
                if source.is_file():
                    member = source.relative_to(staged).as_posix()
                    add(archive, f"{root}/examples/{member}", source.read_bytes())
    return path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bundle-path", type=Path, required=True)
    parser.add_argument("--tag", required=True)
    parser.add_argument("--output-dir", type=Path, required=True)
    args = parser.parse_args()
    bundle = args.bundle_path.resolve()
    if not bundle.is_file():
        raise SystemExit(f"bundle does not exist: {bundle}")
    path = build(bundle, args.tag, args.output_dir)
    print(f"Built {path}", flush=True)


if __name__ == "__main__":
    main()
