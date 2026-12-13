app [main!] {
	pdf: "../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	weaver: "https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst",
}

import pf.OsStr
import Documents
import Harness

main! : List(OsStr) => Try({}, _)
main! = |args| Harness.run!(
	args,
	{
		name: "pdf-flow-bench",
		description: "Prepare and emit a tagged maintenance report with one rich paragraph and one ledger row per unit.",
		default_units: 128,
		build: Documents.flow,
	},
)
