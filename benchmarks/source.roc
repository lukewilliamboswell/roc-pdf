app [main!] {
	pdf: "../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	weaver: "https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst",
}

import Documents
import Harness
import weaver.Cli
import weaver.Opt

main! = |args| {
	workload_args = Cli.weave(
		Opt.u64({ short: "", long: "lines-per-block", help: "Maximum source lines per block. Zero uses one block.", default: Value(4096) }),
		Opt.flag({ short: "", long: "highlight", help: "Highlight a key on every authored line." }),
		|lines_per_block, highlight| { lines_per_block, highlight },
	)
	builder = Cli.weave(Harness.common_args(256), workload_args, |common, workload| { common, workload })
	Harness.run_with!(args, { name: "pdf-source-bench", description: "Paginate source blocks with explicit indentation and optional foreground ranges." }, builder, Documents.source)
}
