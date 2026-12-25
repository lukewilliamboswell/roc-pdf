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
		workload: Cli.map(
			{
				detail_every: Opt.u64({
					short: "",
					long: "detail-every",
					help: "Add a table and drawing every N pages. Zero omits both.",
					default: Value(4),
				}),
				generated_contents: Cli.map(
					Opt.flag({
						short: "",
						long: "generated-contents",
						help: "Prepend a table of contents linking to named headings.",
					}),
					|enabled| if (enabled) Contents else NoContents,
				),
				flow_references: Cli.map(
					Opt.flag({
						short: "",
						long: "flow-references",
						help: "Link each station to the next station's page.",
					}),
					|enabled| if (enabled) FlowReferences else NoReferences,
				),
				index_targets: Opt.u64({
					short: "",
					long: "index-targets-per-term",
					help: "Group this many station links per term. Zero omits the index.",
					default: Value(0),
				}),
			}.Cli,
			|values| Documents.Stress.(values),
		),
	}.Cli
	Harness.run_with!(
		args,
		{
			name: "pdf-stress-bench",
			description: "Generate a report with one authored unit per page and collect or drain its bytes.",
			builder,
			build: Documents.stress,
		},
	)
}
