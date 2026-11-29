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
	builder = Cli.weave(
		Harness.common_args(128),
		Opt.u64({ short: "", long: "paragraph-units", help: "Units per paragraph. Zero uses one paragraph.", default: Value(0) }),
		|common, workload| { common, workload },
	)
	Harness.run_with!(
		args,
		{
			name: "pdf-style-bench",
			description: "Prepare alternating bold and italic text as one long paragraph or smaller paragraphs.",
		},
		builder,
		Documents.style,
	)
}
