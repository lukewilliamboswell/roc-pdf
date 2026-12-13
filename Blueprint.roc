# Fixture allocations depend on the compiler in .roc-version. CI also
# tests the candidate archive with the latest numbered Roc on PATH.
app [config] { pf: platform "https://github.com/lukewilliamboswell/roc-blueprint/releases/download/0.15.0/5giAmGTfXJEHeG1gewGLv1fCGsF8cWowLJLkk7qij9di.tar.zst" }

import pf.Config
import pf.Recipes
import pf.System

config = [
	Name("roc-pdf"),
	Systems(["x86_64-linux", "aarch64-darwin"]),
	Environment("package", [Expect(["roc", "python3", "bash", "tar", "git"])]),
	Environment("dev", [Extend("package"), Programs([Fetch("zig", zig)])]),
	Environment(
		"docs",
		[
			Extend("package"),
			Programs([
				Fetch("rg", ripgrep),
				Fetch("roc-docs", Recipes.file("https://github.com/lukewilliamboswell/roc-automation/releases/download/tools-0.14.0/roc-docs-{system}")),
			]),
			Expect(["realpath", "sh"]),
		],
	),
	Environment(
		"release-test",
		[
			Programs([Fetch("release-package", Recipes.file("https://github.com/lukewilliamboswell/roc-automation/releases/download/tools-0.14.0/release-package-{system}"))]),
			Expect(["roc", "git", "unzip"]),
		],
	),
	Environment("policy", [Programs([Fetch("roc-policy", Recipes.file("https://github.com/lukewilliamboswell/roc-automation/releases/download/tools-0.14.0/roc-policy-{system}"))])]),
	Shell("default", [Use("dev")]),
	Task("test", [Use("dev"), Run(["python3", "scripts/test.py"])]),
	Task("fuzz", [Use("dev"), Run(["python3", "scripts/fuzz.py", "--mode", "smoke"])]),
	Task("fuzz-campaign", [Use("dev"), Run(["python3", "scripts/fuzz.py", "--mode", "campaign"])]),
	Task("fuzz-accept", [Use("dev"), Run(["python3", "scripts/fuzz.py", "--accept-baselines"])]),
	Task("bench-smoke", [Use("package"), Run(["bash", "scripts/bench_smoke.sh"])]),
	Task("bench-check", [Use("package"), Run(["bash", "scripts/bench_smoke.sh", "--check"])]),
	Task("gallery", [Use("package"), Run(["python3", "scripts/check_gallery.py"])]),
	Task("bundle", [Use("package"), Run(["bash", "scripts/bundle.sh"])]),
	Task("bundle-consumer", [Use("dev"), Run(["python3", "scripts/test_bundle_consumer.py"])]),
	Task("docs", [Use("docs"), Run(["bash", "scripts/docs.sh"])]),
	Task("docs-path", [Use("docs"), Run(["sh", "-c", "realpath \"$(command -v roc-docs)\""])]),
	Task("examples-archive", [Use("package"), Run(["python3", "scripts/examples_archive.py"])]),
	Task("sbom", [Use("package"), Run(["python3", "scripts/sbom.py"])]),
	Task("release-test", [Use("release-test"), Run(["release-package"])]),
	Task("policy", [Use("policy"), Run(["roc-policy", "check", "--root", "."])]),
	Workflow(
		"check",
		[
			RunTask("policy", []),
			RunTask("test", []),
			RunTask("fuzz", []),
			RunTask("bench-smoke", []),
			RunTask("bundle-consumer", []),
			RunTask("gallery", []),
		],
	),
]

zig : System -> Config.Download
zig = |system| {
	base = "https://ziglang.org/download/0.16.0"
	match system {
		"x86_64-linux" => Mirrored(Archive("https://pkg.hexops.org/zig/zig-x86_64-linux-0.16.0.tar.xz", TarXz, "zig-x86_64-linux-0.16.0/zig"), ["${base}/zig-x86_64-linux-0.16.0.tar.xz"])
		"aarch64-darwin" => Mirrored(Archive("https://pkg.hexops.org/zig/zig-aarch64-macos-0.16.0.tar.xz", TarXz, "zig-aarch64-macos-0.16.0/zig"), ["${base}/zig-aarch64-macos-0.16.0.tar.xz"])
		_ => Unavailable
	}
}

ripgrep : System -> Config.Download
ripgrep = |system| {
	base = "https://github.com/BurntSushi/ripgrep/releases/download/15.2.0"
	match system {
		"x86_64-linux" => Archive("${base}/ripgrep-15.2.0-x86_64-unknown-linux-musl.tar.gz", TarGz, "ripgrep-15.2.0-x86_64-unknown-linux-musl/rg")
		"aarch64-darwin" => Archive("${base}/ripgrep-15.2.0-aarch64-apple-darwin.tar.gz", TarGz, "ripgrep-15.2.0-aarch64-apple-darwin/rg")
		_ => Unavailable
	}
}

repository_policy = {
	schema_version: 2,
	roots: [
		"package",
		"examples",
		"tests",
		"fuzz",
		"benchmarks",
		"docs",
		"README.md",
	],
	rules: [
		{ id: "package/compiler", kind: NoCompilerPin, include: ["**/*.roc"] },
		{ id: "package/spelling", kind: Spelling, include: ["**/*.roc", "**/*.adoc", "**/*.md"] },
	],
	overrides: [
		{
			rule: "package/spelling",
			reason: "PDF Flate filters and DecodeParms, and the OpenType loca table",
			changes: { accepted_words: { add: ["flate", "parms", "loca"] } },
			include: ["**/*.roc", "**/*.adoc"],
		},
		{
			rule: "package/spelling",
			reason: "Hexadecimal byte in the published bundle SHA-256",
			changes: { accepted_words: { add: ["ba"] } },
			include: ["docs/releases/0.2.0.adoc"],
		},
	],
}
