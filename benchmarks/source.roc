app [main!] {
	pdf: "../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	weaver: "https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst",
}

import pf.OsStr
import Documents
import Harness
import weaver.Cli
import weaver.Opt

main! : List(OsStr) => Try({}, _)
main! = |args| {
	workload_args = {
		lines_per_block: Opt.u64({
			short: "",
			long: "lines-per-block",
			help: "Maximum source lines per block. Zero uses one block.",
			default: Value(4096),
		}),
		highlight: Opt.flag({
			short: "",
			long: "highlight",
			help: "Highlight a key on every authored line.",
		}),
	}.Cli
	builder = { common: Harness.common_args(256), workload: workload_args }.Cli
	Harness.run_with!(
		args,
		{
			name: "pdf-source-bench",
			description: "Paginate source blocks with explicit indentation and optional foreground ranges.",
			builder,
			build: Documents.source,
		},
	)
}
