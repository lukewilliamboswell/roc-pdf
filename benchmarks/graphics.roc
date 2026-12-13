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
	builder = {
		common: Harness.common_args(32),
		workload: Opt.u64({
			short: "",
			long: "rasters",
			help: "Distinct raster sources to cycle through. Zero uses one per figure.",
			default: Value(1),
		}),
	}.Cli
	Harness.run_with!(
		args,
		{
			name: "pdf-graphics-bench",
			description: "Prepare and emit one tagged raster and vector figure per unit, reusing a configurable set of raster sources.",
			builder,
			build: Documents.graphics,
		},
	)
}
