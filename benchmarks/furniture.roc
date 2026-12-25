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
		common: Harness.common_args(8),
		workload: Opt.number_single(
			{
				short: "",
				long: "slots",
				help: "Reserved-width scalar slots in the running header, from 1 to 1024.",
				default: Value(256),
			},
			parse_slots,
		),
	}.Cli
	Harness.run_with!(
		args,
		{
			name: "pdf-furniture-bench",
			description: "Repeat one running header per page with fixed-width, one-scalar fields. Units are the page count.",
			builder,
			defaults: Documents.furniture_options,
			max_units: 128,
			build: Documents.furniture,
		},
	)
}

parse_slots : Str -> Try(U64, [InvalidSlotCount])
parse_slots = |text| {
	slots = U64.from_str(text) ? |_| InvalidSlotCount
	if (slots == 0 or slots > 1024) Err(InvalidSlotCount) else Ok(slots)
}

## A running header reserves at least one slot and fits at most 1,024.
expect {
	first = parse_slots("1")?
	last = parse_slots("1024")?
	{ first, last } == { first: 1, last: 1024 }
}

## Invalid and out-of-range counts fail before document construction.
expect ["", "0", "1025", "-1"].all(|raw| parse_slots(raw) == Err(InvalidSlotCount))
