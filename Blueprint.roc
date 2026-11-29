# Contributor tooling for roc-pdf. See docs/contributor-reference.adoc#contributor-blueprint.
#
# The package compiler is not fetched here. `.roc-version` stays its only pin:
# CI installs that nightly with the shared verified installer, contributors put it on PATH
# as `roc`, and the scripts refuse any other compiler. Zig is fetched by digest
# for the test platform and the separate roc-star host build, and ripgrep
# because the docs audit needs it and the CI runners do not ship it.
app [config] { pf: platform "https://github.com/lukewilliamboswell/roc-blueprint/releases/download/0.15.0-rc.1/FwWWY6PczB7QsUoWKgaLTuBGGajLjfA4MhaLD36sJxrN.tar.zst" }

import pf.Config
import pf.Recipes
import pf.System

config = [
	Name("roc-pdf"),
	Systems(["x86_64-linux", "aarch64-darwin"]),
	Environment("package", [Expect(["roc", "python3", "bash", "tar"])]),
	Environment("dev", [Extend("package"), Programs([Fetch("zig", zig)])]),
	Environment("roc-star", [Extend("package"), Programs([Fetch("zig-roc-star", zig_roc_star)]), Expect(["curl", "git"])]),
	Environment("docs", [Extend("package"), Programs([Fetch("rg", ripgrep), Fetch("roc-docs", Recipes.file("https://github.com/lukewilliamboswell/roc-automation/releases/download/tools-0.12.0/roc-docs-{system}"))]), Expect(["realpath", "sh"])]),
	Shell("default", [Use("dev")]),
	Task("setup-ci-roc-star", [Use("roc-star"), Run(["bash", "scripts/setup_ci_roc_star.sh"])]),
	Task("test", [Use("dev"), Run(["python3", "scripts/test.py"])]),
	Task("fuzz", [Use("dev"), Run(["python3", "scripts/fuzz.py", "--mode", "smoke"])]),
	Task("fuzz-campaign", [Use("dev"), Run(["python3", "scripts/fuzz.py", "--mode", "campaign"])]),
	Task("fuzz-accept", [Use("dev"), Run(["python3", "scripts/fuzz.py", "--accept-baselines"])]),
	Task("gallery", [Use("package"), Run(["python3", "scripts/check_gallery.py"])]),
	Task("bundle", [Use("package"), Run(["bash", "scripts/bundle.sh"])]),
	Task("bundle-consumer", [Use("dev"), Run(["python3", "scripts/test_bundle_consumer.py"])]),
	Task("docs", [Use("docs"), Run(["bash", "scripts/docs.sh"])]),
	Task("docs-path", [Use("docs"), Run(["sh", "-c", "realpath \"$(command -v roc-docs)\""])]),
	# Local package checks; GitHub adds docs, independent oracles and archives.
	Workflow("check", [RunTask("test", []), RunTask("fuzz", []), RunTask("bundle-consumer", []), RunTask("gallery", [])]),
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

zig_roc_star : System -> Config.Download
zig_roc_star = |system| {
	version = "0.17.1"
	machine = match system {
		"x86_64-linux" => "x86_64-linux"
		"aarch64-darwin" => "aarch64-macos"
		_ => return Unavailable
	}
	name = "zig-${machine}-${version}"
	Archive("https://ziglang.org/download/${version}/${name}.tar.xz", TarXz, "${name}/zig")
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
