"""Describe the reviewed source bundle inputs for roc-automation's sbom-sidecars."""

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

PROJECT = "https://github.com/lukewilliamboswell/roc-pdf"
# The compiler resolves these bundles separately from Blueprint's build tools.
# Keep their independent archive digests and licenses in sync with vendor/README.md.
DEPENDENCIES = {
    "https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst":
        ("ef6d916b1629440ef0dab40e8416014dac227aeb60c2ecf19f2a28ecddf6d77d", "Apache-2.0"),
    "https://github.com/lukewilliamboswell/roc-font/releases/download/0.3.0/2ofTgesjS6payq9QQBJF3azSxoDW4EEjmvLVYDC8xJN8.tar.zst":
        ("7f007de06031413bb02f1fb33b50f1c3d80fe29611827e1976899fbfca95fdcc", "UPL-1.0"),
    "https://github.com/roc-lang/unicode/releases/download/4.4.0/9qGDBYdjWTJFMhauxdUMpWHDQuzRd4E4E2dtBDHNffnS.tar.zst":
        ("73a7d30b8e93e08bab73b9f548df3416bda3a06c6358ba020e12c2d4d5eaddbc", "UPL-1.0"),
}
ASSETS = {"RocPdfSans-Regular.ttf": "OFL-1.1", "sRGB2014.icc": "LicenseRef-ICC"}
PROGRAMS = ("zig", "rg", "roc-docs", "release-package", "roc-policy")
TASKS = ("test", "fuzz", "fuzz-campaign", "fuzz-accept", "bench-smoke", "bench-check", "gallery",
         "bundle", "bundle-consumer", "docs", "docs-path", "examples-archive", "release-test", "policy", "sbom")


def composition(bundle):
    compiler = Path(".roc-version").read_text().strip()
    repository = "nightlies" if compiler.startswith("nightly-") else "roc"
    components = []
    relationships = []

    def add(name, version, identity, license_id, kind, relation, basis, *,
            download="NOASSERTION", digest="", license_url="", scope=""):
        components.append({
            "id": name, "name": name, "version": version, "producer": "NOASSERTION",
            "license": license_id, "license_url": license_url, "kind": kind,
            "identity": identity, "download": download, "sha256": digest,
            "modified": "", "target": "", "origin": "reviewed", "package_url": "",
            "attribution": "NOASSERTION", "copyright": "NOASSERTION", "source_refs": [],
        })
        relationships.append({"from": "Subject", "to": name, "relation": relation, "scope": scope, "basis": basis})

    add("roc", compiler, f"https://github.com/roc-lang/{repository}/releases/tag/{compiler}",
        "UPL-1.0", "application", "dependsOn", "roc bundle produced the source archive", scope="build")
    tree = subprocess.check_output(["roc", "deps", "package/main.roc"], text=True)
    dependencies = [re.sub(r"^[ ├│└─]+", "", line) for line in tree.splitlines()[1:]]
    if sorted(dependencies) != sorted(DEPENDENCIES):
        raise ValueError(f"review the Roc dependency closure for the SBOM: {dependencies}")
    for url, (digest, license_id) in DEPENDENCIES.items():
        repo, release = url.split("/releases/download/")
        version = release.split("/")[0]
        add(repo.split("/")[-1], version, f"{repo}/releases/tag/{version}", license_id,
            "library", "dependsOn", "Roc resolves the package URL in main.roc", download=url, digest=digest)

    # The shared action enumerates and hashes every remaining .roc member.
    members = subprocess.check_output(["tar", "--zstd", "-tf", bundle], text=True).splitlines()
    if sorted(name for name in members if not name.endswith(".roc")) != sorted(ASSETS):
        raise ValueError("review the binary assets in the source bundle for the SBOM")
    assets = {asset["path"]: asset for asset in json.loads(Path("assets/provenance.json").read_text())["assets"]}
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    for name, license_id in ASSETS.items():
        asset = assets[f"package/{name}"]
        data = subprocess.check_output(["tar", "--zstd", "-xOf", bundle, name])
        if hashlib.sha256(data).hexdigest() != asset["sha256"]:
            raise ValueError(f"{name} differs from reviewed asset provenance")
        url = f"{PROJECT}/blob/{revision}/package/{name}"
        notice = f"{PROJECT}/blob/{revision}/{asset['attribution']}"
        add(name, asset["sha256"], url, license_id, "file", "contains", "Imported as bytes in the source bundle",
            digest=asset["sha256"], license_url=notice if license_id.startswith("LicenseRef-") else "")

    return {
        "profile": "blueprint-spdx-3.0-v2", "components": components, "relationships": relationships,
        "coverage": [
            {"scope": "source", "component": "Subject", "aspect": "assembly", "status": "complete",
             "reason": "Every source archive member is enumerated by SHA-256", "contact": f"{PROJECT}/issues"},
            {"scope": "roc-packages", "component": "Subject", "aspect": "dependencies", "status": "complete",
             "reason": "All Roc package URLs and the build compiler are listed", "contact": f"{PROJECT}/issues"},
        ],
        "inputs": [
            {"input": f"program:{tool}:{system}", "component": "", "reason": "Development tool outside the source bundle"}
            for tool in PROGRAMS for system in ("x86_64-linux", "aarch64-darwin")
        ] + [
            {"input": f"task:{task}", "component": "", "reason": "Automation task contributes no source files"}
            for task in TASKS
        ],
        "imported_documents": [], "unavailable_sboms": [],
    }


if __name__ == "__main__":
    bundle, output = sys.argv[1:]
    Path(output).parent.mkdir(parents=True, exist_ok=True)
    Path(output).write_text(json.dumps(composition(bundle), indent=2) + "\n")
