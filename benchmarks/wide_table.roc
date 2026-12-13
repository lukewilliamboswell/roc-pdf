app [main!] {
	pdf: "../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	weaver: "https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst",
}

import pf.OsStr
import Documents
import Harness
import weaver.Cli

main! : List(OsStr) => Try({}, _)
main! = |args| {
	builder = Cli.map(Harness.common_args(4096), |common| { common, workload: {} })
	Harness.run_configured!(
		args,
		{
			name: "pdf-wide-table-bench",
			description: "Hold a row and its total width fixed while varying the number of tracks under one spanning cell. Units are the number of fixed filler tracks.",
			builder,
			defaults: Documents.wide_table_options,
			max_units: Documents.filler_width,
			build: |sample, _workload| Documents.wide_table(sample),
		},
	)
}
