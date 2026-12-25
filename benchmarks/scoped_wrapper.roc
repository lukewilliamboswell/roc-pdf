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
import pdf.Pdf
import pdf.RocFont

main! : List(OsStr) => Try({}, _)
main! = |args| {
	depth = Opt.u64({
		short: "",
		long: "scope-depth",
		help: "Inherited wrappers between the colored scope and the body.",
		default: Value(0),
	})
	builder = { common: Harness.common_args(64), workload: depth }.Cli
	Harness.run_with!(
		args,
		{
			name: "pdf-scoped-wrapper-bench",
			description: "Prepare identical paragraphs below a configurable chain of inherited scopes.",
			builder,
			defaults: Pdf.Options.{ fonts: Families(RocFont.families), profile: Standard },
			max_units: 4096,
			build: Documents.scoped_wrapper,
		},
	)
}
