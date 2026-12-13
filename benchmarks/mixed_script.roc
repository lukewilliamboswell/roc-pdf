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
	defaults = Documents.mixed_script_options()?
	builder = Cli.map(Harness.common_args(64), |common| { common, workload: {} })
	Harness.run_configured!(
		args,
		{
			name: "pdf-mixed-script-bench",
			description: "Shape one paragraph with alternating Latin and Han scripts.",
			builder,
			defaults,
			max_units: 65536,
			build: |sample, _workload| Documents.mixed_script(sample),
		},
	)
}
