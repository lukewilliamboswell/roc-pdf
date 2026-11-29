app [target] {
	pdf: "../package/main.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.9.0-rc1/47WEERg4Tv2vSQ2YZhenqkxy2TEE38sJpfUkX1UgsRR8.tar.zst",
}

# Sized workloads over the sample documents of the command-line benchmarks.
# Each case authors its document outside the measurement, then prepares and
# emits it. See docs/contributor-benchmarks.adoc#benchmark-workloads.

import star.Bench
import star.Star
import pdf.Document
import pdf.Pdf
import Documents

## Prepare and emit `document` with `options`.
generate : Document, Pdf.Options -> List(U8)
generate = |document, options| match Pdf.prepare(document, options) {
	Ok(prepared) => match Pdf.to_bytes_prepared(prepared) {
		Ok(bytes) => bytes
		Err(error) => crash "emission failed: ${Str.inspect(error)}"
	}
	Err(error) => crash "preparation failed: ${Str.inspect(error)}"
}

## Prepare `document` with `options` and stop before emission.
prepare : Document, Pdf.Options -> Pdf.Prepared
prepare = |document, options| match Pdf.prepare(document, options) {
	Ok(prepared) => prepared
	Err(error) => crash "preparation failed: ${Str.inspect(error)}"
}

defaults : Pdf.Options
defaults = Pdf.Options.default

target = Star.suite([
	Bench.workload({
		name: "flow",
		cases: [16, 32, 64, 128, 256],
		setup: |units| Documents.flow(units, 0),
		run: |document| generate(document, defaults),
	}),
	Bench.workload({
		name: "flow prepare",
		cases: [16, 32, 64, 128, 256],
		setup: |units| Documents.flow(units, 0),
		run: |document| prepare(document, defaults),
	}),
	Bench.workload({
		name: "wide table",
		cases: [1024, 4096, 16384, 65535],
		setup: |units| Documents.wide_table(units, 0),
		run: |document| generate(document, Documents.wide_table_options),
	}),
	Bench.workload({
		name: "shared jpeg",
		cases: [4, 8, 16, 32, 64],
		setup: |units| Documents.jpeg(units, 0),
		run: |document| generate(document, defaults),
	}),
	Bench.workload({
		name: "mixed script paragraph",
		cases: [512, 1024, 2048, 4096, 8192],
		setup: |units| {
			default_options = match Documents.mixed_script_options() {
				Ok(options) => options
				Err(error) => crash "font registration failed: ${Str.inspect(error)}"
			}
			# Every Latin or Han character starts a script run.
			options = { ..default_options, budgets: { ..default_options.budgets, max_source_script_runs: 4 * units } }
			{ document: Documents.mixed_script(units, 0), options }
		},
		run: |{ document, options }| generate(document, options),
	}),
	Bench.workload({
		name: "source block",
		cases: [256, 512, 1024, 2048, 4096],
		setup: |units| Documents.source(units, 0, { lines_per_block: 0, highlight: Bool.True }),
		run: |document| generate(document, defaults),
	}),
	Bench.workload({
		name: "styled paragraph",
		cases: [32, 64, 128, 256, 512],
		setup: |units| Documents.style(units, 0, 0),
		run: |document| generate(document, defaults),
	}),
	Bench.workload({
		name: "maintenance report",
		cases: [128],
		setup: |units| Documents.flow(units, 0),
		run: |document| generate(document, defaults),
	}),
])
