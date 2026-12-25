app [main!] {
	pdf: "../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
	weaver: "https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst",
}

import pf.OsStr
import Documents
import Harness

main! : List(OsStr) => Try({}, _)
main! = |args| Harness.run!(
	args,
	{
		name: "pdf-jpeg-bench",
		description: "Prepare and emit one tagged figure per unit, all sharing an encoded JPEG.",
		default_units: 32,
		build: Documents.jpeg,
	},
)
