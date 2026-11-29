import pdf.Document
import pdf.Font
import pdf.Image
import pdf.Layout
import pdf.Pdf
import pdf.RocFont
import pdf.Scene
import "../examples/business-report/drying-yard.jpg" as photo : List(U8)
import "../examples/ordered-han/fonts/ReceivingHan-Regular.ttf" as han_bytes : List(U8)

## The sample documents shared by the command-line benchmark apps and the
## `workloads.roc` suite. Each takes the workload size first; `iteration`
## only varies the document title.
Documents :: [].{

	## A tagged maintenance report with one rich paragraph and one ledger
	## row per unit.
	flow : U64, U64 -> Document
	flow = |units, iteration| Pdf.document({
		title: "Facilities maintenance report, run ${iteration.to_str()}",
		language: "en-AU",
		contents: [
			Pdf.title("Facilities maintenance report"),
			Pdf.section(notes(units)),
			Pdf.section([Pdf.heading(1, "Work order ledger"), ledger(units)]),
		],
	})

	## One row of fixed total width, with `units` fixed filler tracks beneath
	## one spanning cell. Prepare it with `wide_table_options`.
	wide_table : U64, U64 -> Document
	wide_table = |units, iteration| {
		var $columns = List.with_capacity(shared_tracks.len() + units)
		var $cells = List.with_capacity(shared_tracks.len() + 1)
		var $index = 0
		while $index < shared_tracks.len() {
			track = shared_tracks.get($index) ?? crash "shared track escaped"
			$columns = $columns.append({ width: Share(track.weight), align: Start })
			inlines = [Pdf.text(Str.repeat("M", track.glyphs))]
			cell = if ($index == 0) Pdf.header_cell(Row, inlines) else Pdf.cell(inlines)
			$cells = $cells.append(cell)
			$index = $index + 1
		}
		base = filler_width // units
		remainder = filler_width % units
		$index = 0
		while $index < units {
			width = base + (if ($index < remainder) 1 else 0)
			$columns = $columns.append({ width: Fixed(Layout.Unit.millipoints(width.to_i64_wrap())), align: Start })
			$index = $index + 1
		}
		$cells = $cells.append(Pdf.cell([]).spanning(units.to_u16_wrap()))
		Pdf.document({
			title: "Wide table, run ${iteration.to_str()}",
			language: "en-AU",
			contents: [
				Pdf.table({
					columns: $columns,
					header_rows: [],
					body_rows: [Pdf.row($cells)],
					footer_rows: [],
					caption: Pdf.no_caption,
					row_split: KeepRows,
				}),
			],
		})
	}

	## The most filler tracks `wide_table` divides its width between.
	filler_width : U64
	filler_width = 65535

	wide_table_options : Pdf.Options
	wide_table_options = {
		page_size: Custom({ width: 1264, height: 842 }),
		theme: {
			page_margin: { top: 36, right: 0.385, bottom: 36, left: 0 },
			body: { size: 0.1, leading: 2 },
			latin_shaping: NominalGlyphs,
			table: { cell_padding: 0, row_gap: 0, rule: NoRule },
		},
	}

	## One tagged figure per unit, all placing the same encoded JPEG.
	jpeg : U64, U64 -> Document
	jpeg = |units, iteration| {
		image = Image.Source.jpeg_srgb(photo, RequireDisplayReady)
		drawing = Scene.Drawing.empty.image({ image, placement: Layout.rect({ x: 0, y: 0, width: 240, height: 130 }) })
		var $blocks = [Pdf.title("Drying yard field guide")]
		var $index = 0
		while $index < units {
			$blocks = $blocks.append(
				Pdf.figure({
					drawing,
					alt: "Stacks of boards drying under a roof.",
					caption: Pdf.caption("Station ${($index + 1).to_str()}. Reference photograph."),
				}),
			)
			$index = $index + 1
		}
		Pdf.document({ title: "Drying yard inspection, run ${iteration.to_str()}", language: "en-AU", contents: $blocks })
	}

	## One paragraph of `units` alternating Latin and Han character pairs.
	## Prepare it with the options from `mixed_script_options`.
	mixed_script : U64, U64 -> Document
	mixed_script = |units, iteration| Pdf.document({
		title: "Receiving handover, run ${iteration.to_str()}",
		language: "en-AU",
		contents: [Pdf.paragraph(Str.repeat("A仓", units))],
	})

	## The packaged Latin face followed by the Han fixture face.
	mixed_script_options : () -> Try(Pdf.Options, [FontRejected(Font.ResourceError), InvalidPolicy(Font.PolicyError)])
	mixed_script_options = || {
		limits = Font.ValidationLimits.default
		latin = RocFont.register(Font.Registry.empty, limits) ? FontRejected
		han = latin.registry.register({ bytes: han_bytes, registration: { provision: BuiltIn, scripts: ["Hani"] }, limits }) ? FontRejected
		ordered = han.registry.with_policy([latin.body, han.face]) ? InvalidPolicy
		Ok(Pdf.Options.{ profile: Standard, fonts: Registered(ordered.registry), theme: { font_selection: Policy(ordered.policy) } })
	}

	## `units` tab-indented source lines in blocks of at most
	## `lines_per_block` lines (zero uses one block), optionally with one
	## foreground range per line.
	source : U64, U64, { lines_per_block : U64, highlight : Bool } -> Document
	source = |units, iteration, { lines_per_block, highlight }| {
		block_lines = if (lines_per_block == 0) units else lines_per_block
		var $remaining = units
		var $contents = [Pdf.heading(1, "Equipment log")]
		while $remaining > 0 {
			count = U64.min($remaining, block_lines)
			$contents = $contents.append(source_block(count, highlight))
			$remaining = $remaining - count
		}
		Pdf.document({ title: "Equipment log, run ${iteration.to_str()}", language: "en-AU", contents: $contents })
	}

	## Alternating bold and italic runs, `paragraph_units` per paragraph
	## (zero puts all `units` in one paragraph).
	style : U64, U64, U64 -> Document
	style = |units, iteration, requested_paragraph_units| {
		paragraph_units = if (requested_paragraph_units == 0) units else requested_paragraph_units
		var $contents = []
		var $index = 0
		while $index < units {
			count = U64.min(paragraph_units, units - $index)
			$contents = $contents.append(styled_paragraph($index, count))
			$index = $index + count
		}
		Pdf.document({
			title: "Inspection register, run ${iteration.to_str()}",
			language: "en-AU",
			contents: $contents,
		})
	}
}

notes : U64 -> List(Document.Block)
notes = |units| {
	var $blocks = [Pdf.heading(1, "Inspection notes")]
	var $index = 0
	while $index < units {
		reference = (24001 + $index).to_str()
		$blocks = $blocks.append(
			Pdf.rich_paragraph([
				Pdf.strong([Pdf.text("Work order ${reference}. ")]),
				Pdf.text("The technician inspected the supply fan and checked inlet pressure against the service history. The supervisor requested "),
				Pdf.emphasis([Pdf.text("a second reading after startup")]),
				Pdf.text(" before releasing the equipment."),
			]),
		)
		$index = $index + 1
	}
	$blocks
}

ledger : U64 -> Document.Block
ledger = |units| {
	var $rows = []
	var $index = 0
	while $index < units {
		reference = (24001 + $index).to_str()
		location = (1 + $index % 24).to_str()
		minutes = (45 + $index % 90).to_str()
		status = if ($index % 3 == 0) "Recheck" else "Recorded"
		$rows = $rows.append(
			Pdf.row([
				Pdf.header_cell(Row, [Pdf.text("WO-${reference}")]),
				Pdf.cell([Pdf.text("Plant room ${location}")]),
				Pdf.cell([Pdf.text(minutes)]),
				Pdf.cell([Pdf.text(status)]),
			]),
		)
		$index = $index + 1
	}
	Pdf.table({
		caption: Pdf.caption("Work orders by maintenance reference"),
		columns: [
			{ width: Content, align: Start },
			{ width: Share(1), align: Start },
			{ width: Content, align: End },
			{ width: Content, align: Start },
		],
		header_rows: [
			Pdf.row([
				Pdf.header_cell(Column, [Pdf.text("Work order")]),
				Pdf.header_cell(Column, [Pdf.text("Location")]),
				Pdf.header_cell(Column, [Pdf.text("Minutes")]),
				Pdf.header_cell(Column, [Pdf.text("Status")]),
			]),
		],
		body_rows: $rows,
	})
}

# Each glyph is 90 millipoints in the packaged Inter Regular at 0.1 pt.
# The share frame is exactly 13312 glyph advances. With these minima and
# weights, each redistribution clamps one column before the final division.
shared_tracks : List({ glyphs : U64, weight : U16 })
shared_tracks = [
	{ glyphs: 7168, weight: 1024 },
	{ glyphs: 3328, weight: 512 },
	{ glyphs: 1536, weight: 256 },
	{ glyphs: 704, weight: 128 },
	{ glyphs: 320, weight: 64 },
	{ glyphs: 144, weight: 32 },
	{ glyphs: 64, weight: 16 },
	{ glyphs: 28, weight: 8 },
	{ glyphs: 12, weight: 4 },
	{ glyphs: 5, weight: 2 },
	{ glyphs: 2, weight: 1 },
	{ glyphs: 1, weight: 1 },
]

source_block : U64, Bool -> Document.Block
source_block = |lines, highlight| {
	line = "\tstation: drying-yard; status: reviewed; dispatch: 14:30"
	next_line = "\n${line}"
	text = Str.concat(line, Str.repeat(next_line, lines - 1))
	stride = next_line.count_utf8_bytes()
	var $foregrounds = []
	if highlight {
		var $index = 0
		while $index < lines {
			start = $index * stride + 1
			$foregrounds = $foregrounds.append({ start, end: start + 7, color: "#0050A0" })
			$index = $index + 1
		}
	}
	Pdf.source_block({ text, tabs: ExpandTo(4), foregrounds: $foregrounds })
}

styled_paragraph : U64, U64 -> Document.Block
styled_paragraph = |start, count| {
	var $inlines = []
	var $index = start
	end = start + count
	while $index < end {
		reference = (24001 + $index).to_str()
		$inlines = $inlines.append(Pdf.strong([Pdf.text("Valve ${reference}: ")]))
		$inlines = $inlines.append(Pdf.emphasis([Pdf.text("inspect during the next service. ")]))
		$index = $index + 1
	}
	Pdf.rich_paragraph($inlines)
}
