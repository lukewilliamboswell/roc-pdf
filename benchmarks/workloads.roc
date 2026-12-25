app [target] {
	pdf: "../package/main.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.10.0/HvZo5etN2kJru2755g1baLos2sRtLGWk4YAsX8k6Lokp.tar.zst",
}

import star.Bench
import star.Star
import star.Target
import pdf.Document
import pdf.Pdf
import pdf.RocFont
import Documents

# Keep setup out of the measured region. Star holds the input and the
# result until after Bench.stop!, then checks one output per case.
target = Star.suite([
	workload({ name: "flow", subject: Flow, cases: flow_sizes }),
	workload({ name: "flow prepare", subject: Flow, cases: flow_sizes, operation: Prepare }),
	workload({ name: "flow emit", subject: Flow, cases: flow_sizes, operation: Emit }),
	workload({ name: "wide table", subject: WideTable, cases: [1024, 4096, 16384, 65535] }),
	workload({ name: "shared jpeg", subject: Jpeg, cases: figure_sizes }),
	workload({ name: "jpeg share chunks", subject: Jpeg, cases: figure_sizes, operation: Drain(ShareUnchangedResources) }),
	workload({ name: "jpeg own chunks", subject: Jpeg, cases: figure_sizes, operation: Drain(OwnChunks) }),
	workload({ name: "shared raster", subject: SharedRaster, cases: figure_sizes }),
	workload({ name: "distinct rasters", subject: DistinctRasters, cases: figure_sizes }),
	workload({ name: "mixed script paragraph", subject: MixedScript, cases: [512, 1024, 2048, 4096, 8192] }),
	workload({ name: "source block", subject: Source, cases: [256, 512, 1024, 2048, 4096] }),
	workload({ name: "styled paragraph", subject: Styled, cases: [32, 64, 128, 256, 512] }),
	workload({ name: "running header", subject: Header, cases: [2, 4, 8, 16, 32] }),
	workload({ name: "inherited scopes", subject: Scopes, cases: [16, 32, 64, 128, 256] }),
	workload({ name: "page references", subject: References, cases: figure_sizes }),
	workload({ name: "maintenance report", subject: Maintenance, cases: figure_sizes }),
	Bench.workload({
		name: "drawing authoring",
		cases: [128.U64, 256, 512, 1024, 2048],
		setup: |depth| depth,
		run: |depth| { depth, commands: Documents.drawing_commands(depth) },
		measure: Bench.output(
			|{ depth, commands }| {
				if commands != depth + 1 {
					crash "drawing authoring lost a translation or rectangle"
				}
				{ units: depth, work: commands.to_str() }
			},
		),
		max_growth: Linear,
	}),
])

flow_sizes : List(U64)
flow_sizes = [16, 32, 64, 128, 256]

figure_sizes : List(U64)
figure_sizes = [4, 8, 16, 32, 64]

Subject : [Flow, WideTable, Jpeg, SharedRaster, DistinctRasters, MixedScript, Source, Styled, Header, Scopes, References, Maintenance]

Operation : [Generate, Prepare, Emit, Drain(Pdf.ChunkRetention)]

Workload := {
	name : Str,
	subject : Subject,
	cases : List(U64),
	operation : Operation ?? Generate,
}

Job : { subject : Subject, units : U64, document : Document, options : Pdf.Options }

Output : [Bytes(List(U8)), Plan(Pdf.Prepared), Drained({ bytes : U64, chunks : U64, retention : Pdf.ChunkRetention })]

workload : Workload -> Target
workload = |{ name, cases, subject, operation }| {
	# Sorting destination and resource indexes costs at most O(n log n).
	max_growth = match subject {
		References | Maintenance | DistinctRasters => NLogN
		_ => Linear
	}
	match operation {
		Emit => Bench.workload({
			name,
			cases,
			max_growth,
			setup: |units| {
				job = author(subject, units)
				{ job, prepared: prepare(job) }
			},
			run: |{ job, prepared }| { job, output: Bytes(emit(prepared)) },
			measure: Bench.output(verify),
		})
		_ => Bench.workload({
			name,
			cases,
			max_growth,
			setup: |units| author(subject, units),
			run: |job| {
				prepared = prepare(job)
				output = match operation {
					Prepare => Plan(prepared)
					Generate => Bytes(emit(prepared))
					Drain(retention) => Drained(drain(prepared, retention))
					Emit => crash "workload: emission requires a prepared input"
				}
				{ job, output }
			},
			measure: Bench.output(verify),
		})
	}
}

author : Subject, U64 -> Job
author = |subject, units| {
	if units == 0 {
		crash "author: choose a positive workload size"
	}
	sample = Documents.Sample.{ units }
	options : Pdf.Options
	options = match subject {
		WideTable => Documents.wide_table_options
		Header => Documents.furniture_options
		Scopes => { fonts: Families(RocFont.families), profile: Standard }
		MixedScript => {
			defaults = Documents.mixed_script_options() ?? crash "author: fixture font registration failed"
			{ ..defaults, budgets: { ..defaults.budgets, max_source_script_runs: 4 * units } }
		}
		_ => Pdf.Options.{ fonts: Families(RocFont.families) }
	}
	document = match subject {
		Flow => Documents.flow(sample)
		WideTable if units > Documents.filler_width => crash "author: a span can cover at most 65535 tracks"
		WideTable => Documents.wide_table(sample)
		Jpeg => Documents.jpeg(sample)
		SharedRaster => Documents.graphics(sample, 1)
		DistinctRasters => Documents.graphics(sample, units)
		MixedScript => Documents.mixed_script(sample)
		Source => Documents.source(sample, { lines_per_block: 0, highlight: True })
		Styled => Documents.style(sample, 0)
		Header => Documents.furniture(sample, 256)
		Scopes => Documents.scoped_wrapper(sample, 12)
		References => Documents.stress(sample, { detail_every: 0, flow_references: FlowReferences })
		Maintenance => Documents.stress(sample, { generated_contents: Contents, index_targets: 4 })
	}
	{ subject, units, document, options }
}

prepare : Job -> Pdf.Prepared
prepare = |job| match Pdf.prepare(job.document, job.options) {
	Ok(prepared) => prepared
	Err(error) => crash "prepare: rejected benchmark document ${Str.inspect(error)}"
}

emit : Pdf.Prepared -> List(U8)
emit = |prepared| match Pdf.to_bytes_prepared(prepared) {
	Ok(bytes) => bytes
	Err(error) => crash "emit: rejected prepared document ${Str.inspect(error)}"
}

drain : Pdf.Prepared, Pdf.ChunkRetention -> { bytes : U64, chunks : U64, retention : Pdf.ChunkRetention }
drain = |prepared, retention| {
	var $encoder = Pdf.to_chunks_prepared(prepared, retention) ?? crash "drain: rejected prepared document"
	var $bytes = 0.U64
	var $chunks = 0.U64
	while True {
		match Pdf.next_chunk($encoder) {
			Done => return { bytes: $bytes, chunks: $chunks, retention }
			Emit(chunk, next) => {
				$bytes = $bytes + chunk.len()
				$chunks = $chunks + 1
				$encoder = next
			}
		}
	}
}

# Star asks for the axis outside the measurement on the first warm-up.
# Report facts and every byte are checked there without charging any
# benchmark for inspection. Only units is numeric so it drives every fit.
verify : { job : Job, output : Output } -> { units : U64, work : Str }
verify = |{ job, output }| {
	{ subject, units, document, options } = job
	{ prepared, report } = match Pdf.prepare_with_report(document, Pdf.ReportProps.{ options }) {
		Ok(result) => result
		Err(error) => crash "verify: report preparation failed ${Str.inspect(error)}"
	}
	facts = report.facts
	pages = facts.pages.len()
	blocks = facts.blocks.len()
	count = |role| facts.blocks.count_if(|block| block.role == role)
	expected = match subject {
		Flow => blocks == 8 + units * 5 and count("H1") == 2
		WideTable => pages == 1 and blocks == 13
		Jpeg | SharedRaster | DistinctRasters => count("Figure") == units and count("Caption") == units
		MixedScript => facts.coverage.count_if(|run| run.script == "Hani") == units
		Source => count("Code") == units
		Styled => count("P") == 1 and facts.coverage.len() >= 2 * units
		Header => pages == units and count("P") == units
		Scopes => count("P") == units
		References => pages == units and reference_count(facts) == units
		Maintenance => pages >= units + 2 and count("Figure") == (units + 3) // 4 and reference_count(facts) == 2 * units
	}
	if !expected {
		crash "verify: ${Str.inspect(subject)} at ${units.to_str()} units produced ${pages.to_str()} pages, ${blocks.to_str()} blocks, ${facts.coverage.len().to_str()} coverage ranges and ${reference_count(facts).to_str()} references"
	}
	bytes = emit(prepared)
	if !bytes.starts_with("%PDF-2.0".to_utf8()) or !bytes.ends_with("%%EOF\n".to_utf8()) {
		crash "verify: missing PDF 2.0 header or end marker"
	}
	matches = match output {
		Bytes(actual) => actual == bytes
		Plan(actual) => emit(actual) == bytes
		Drained(actual) => {
			var $encoder = Pdf.to_chunks_prepared(prepared, actual.retention) ?? crash "verify: rejected chunk policy"
			var $start = 0.U64
			var $seen = 0.U64
			while $start < bytes.len() {
				match Pdf.next_chunk($encoder) {
					Done => crash "verify: truncated PDF"
					Emit(chunk, next) => {
						if chunk.is_empty() or chunk != bytes.sublist({ start: $start, len: chunk.len() }) {
							crash "verify: chunk differs from buffered PDF"
						}
						$start = $start + chunk.len()
						$seen = $seen + 1
						$encoder = next
					}
				}
			}
			match Pdf.next_chunk($encoder) {
				Done => actual.bytes == bytes.len() and actual.chunks == $seen
				Emit(_, _) => False
			}
		}
	}
	if !matches {
		crash "verify: measured delivery disagrees with the reporting path"
	}
	# FNV-1a distinguishes same-length changes. The fixture suite checks
	# exact PDF bytes independently.
	var $hash = 14695981039346656037.U64
	for byte in bytes {
		$hash = $hash.bitwise_xor(byte.to_u64()).times_wrap(1099511628211)
	}
	{ units, work: "${pages.to_str()}/${blocks.to_str()}/${bytes.len().to_str()}/${$hash.to_str()}" }
}

reference_count : Pdf.ReportFacts -> U64
reference_count = |facts| facts.outcomes.count_if(
	|outcome| match outcome {
		PageReferenceResolved(_) => True
		_ => False
	},
)
