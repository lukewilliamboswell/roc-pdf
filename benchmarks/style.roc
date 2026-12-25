app [main!] {
	pdf: "../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
	weaver: "https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst",
}

import pf.OsStr
import Documents
import Harness
import weaver.Cli
import weaver.Opt

main! : List(OsStr) => Try({}, _)
main! = |args| {
	builder = {
		common: Harness.common_args(128),
		workload: Opt.u64({
			short: "",
			long: "paragraph-units",
			help: "Units per paragraph. Zero uses one paragraph.",
			default: Value(0),
		}),
	}.Cli
	Harness.run_with!(
		args,
		{
			name: "pdf-style-bench",
			description: "Prepare alternating bold and italic text as one long paragraph or smaller paragraphs.",
			builder,
			build: Documents.style,
		},
	)
}
