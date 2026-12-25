import pdf.Color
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
## `workloads.roc` suite. A sample identifies the size. Its `iteration`
## only varies the document title.
Documents :: [].{
	Sample := { units : U64, iteration : U64 ?? 0 }

	Stress := {
		detail_every : U64 ?? 4,
		flow_references : [FlowReferences, NoReferences] ?? NoReferences,
		generated_contents : [Contents, NoContents] ?? NoContents,
		index_targets : U64 ?? 0,
	}

	## A tagged maintenance report with one rich paragraph and one ledger
	## row per unit.
	flow : Sample -> Document
	flow = |{ units, iteration }| Pdf.document({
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
	wide_table : Sample -> Document
	wide_table = |{ units, iteration }| {
		var $columns = List.with_capacity(shared_tracks.len() + units)
		var $cells = List.with_capacity(shared_tracks.len() + 1)
		var $index = 0
		while $index < shared_tracks.len() {
			track = shared_tracks.get($index) ?? crash "Documents.wide_table: missing fixed track"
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
	filler_width = 65535.U64

	wide_table_options : Pdf.Options
	wide_table_options = {
		fonts: Families(RocFont.families),
		page_size: Custom({ width: 1264, height: 842 }),
		theme: {
			page_margin: { top: 36, right: 0.385, bottom: 36, left: 0 },
			body: { size: 0.1, leading: 2 },
			latin_shaping: NominalGlyphs,
			table: { cell_padding: 0, row_gap: 0, rule: NoRule },
		},
	}

	## One tagged figure per unit, all placing the same encoded JPEG.
	jpeg : Sample -> Document
	jpeg = |{ units, iteration }| {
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
	mixed_script : Sample -> Document
	mixed_script = |{ units, iteration }| Pdf.document({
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
		Ok(Pdf.Options.{ profile: Standard, fonts: RegisteredWith({ registry: ordered.registry, families: RocFont.families }), theme: { font_selection: Policy(ordered.policy) } })
	}

	## `units` tab-indented source lines in blocks of at most
	## `lines_per_block` lines (zero uses one block), optionally with one
	## foreground range per line.
	source : Sample, { lines_per_block : U64, highlight : Bool } -> Document
	source = |{ units, iteration }, { lines_per_block, highlight }| {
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
	style : Sample, U64 -> Document
	style = |{ units, iteration }, requested_paragraph_units| {
		paragraph_units = if (requested_paragraph_units == 0) units else requested_paragraph_units
		var $contents = []
		var $index = 0
		while $index < units {
			count = U64.min(paragraph_units, units - $index)
			$contents = $contents.append(styled_paragraph({ start: $index, count }))
			$index = $index + count
		}
		Pdf.document({
			title: "Inspection register, run ${iteration.to_str()}",
			language: "en-AU",
			contents: $contents,
		})
	}
	furniture_options : Pdf.Options
	furniture_options = {
		fonts: Families(RocFont.families),
		page_size: Custom({ width: 13000, height: 842 }),
		profile: Standard,
		theme: { latin_shaping: NominalGlyphs },
	}

	## Repeat a running header with one nominal run and a reserved box per slot.
	furniture : Sample, U64 -> Document
	furniture = |{ units: pages, iteration }, slots| {
		# Each reserved box remains a separate segment. The whole line is one
		# nominal run with one cluster per scalar and the same source per page.
		field = Pdf.reserved_width({ width: 12, align: End, contents: [Pdf.text("1")] })
		header = Pdf.region({ height: 16, start: [Pdf.furniture_text(List.repeat(field, slots))] })
		page_templates = Templates({
			first: Pdf.first_page_template({ header, gap: 12 }),
			continuation: Pdf.page_template({ header, gap: 12 }),
		})
		paragraph = Pdf.paragraph("Body text.")
		var $contents = List.with_capacity(2 * pages - 1).append(paragraph)
		var $page = 1
		while $page < pages {
			$contents = $contents.append(Pdf.page_break).append(paragraph)
			$page = $page + 1
		}
		Pdf.document({
			contents: $contents,
			language: "en",
			page_templates,
			title: "Running header, run ${iteration.to_str()}",
		})
	}

	## Place a vector chart beside a survey raster, cycling through the requested raster sources.
	graphics : Sample, U64 -> Document
	graphics = |{ units, iteration }, requested_rasters| {
		raster_count = if (requested_rasters == 0) units else U64.min(requested_rasters, units)
		rasters = raster_sources(raster_count)
		var $blocks = [Pdf.heading(1, "Survey stations")]
		var $index = 0
		while $index < units {
			station = ($index + 1).to_str()
			image = rasters.get($index % raster_count) ?? crash "benchmark raster index out of bounds"
			$blocks = $blocks.append(
				Pdf.figure({
					drawing: station_drawing(image, $index % 9),
					alt: "A false-color survey image next to a bar chart of relative sensor readings.",
					caption: Pdf.caption("Station ${station}. Survey image and sensor readings."),
				}),
			)
			$index = $index + 1
		}
		Pdf.document({
			title: "Sensor survey atlas, run ${iteration.to_str()}",
			language: "en-AU",
			contents: [Pdf.title("Sensor survey atlas"), Pdf.section($blocks)],
		})
	}

	## Nest identical paragraphs under inherited text scopes.
	scoped_wrapper : Sample, U64 -> Document
	scoped_wrapper = |{ units, iteration }, depth| {
		ink = Color.srgb8({ red: 0, green: 50, blue: 80 })
		var $contents = List.repeat(Pdf.paragraph("Check the receiving station and record the scheduled service."), units)
		var $level = 0
		while $level < depth {
			$contents = [Pdf.scoped({}, $contents)]
			$level = $level + 1
		}
		Pdf.document({ contents: [Pdf.scoped({ text: Themed(ink) }, $contents)], language: "en-AU", title: "Station checks, run ${iteration.to_str()}" })
	}

	## Start a new page per station, with optional references, an index and a shared photo.
	stress : Sample, Stress -> Document
	stress = |{ units, iteration }, { detail_every, flow_references, generated_contents, index_targets }| {
		var $contents = if generated_contents == Contents {
			[
				Pdf.generated_contents({ depth: 1, leader: Dots, numbering: PageLabel, page_width: 56 }),
				Pdf.page_break,
			]
		} else {
			[]
		}
		var $page = 0
		var $entries = []
		var $destinations = []
		var $first_station = 1
		while $page < units {
			if $page > 0 {
				$contents = $contents.append(Pdf.page_break)
			}
			if detail_every == 0 {
				if generated_contents == Contents or flow_references == FlowReferences or index_targets > 0 {
					$contents = $contents.append(station_heading(($page + 1).to_str()))
				}
				$contents = $contents.append(Pdf.paragraph("The inspection team checked the drying yard and recorded the equipment readings."))
			} else {
				number = ($page + 1).to_str()
				$contents = $contents.append(station_heading(number))
				$contents = $contents.append(
					Pdf.rich_paragraph([
						Pdf.strong([Pdf.text("Inspection complete. ")]),
						Pdf.text("Compare results with "),
						Pdf.inline_internal_link([Pdf.text("the first station")], "station-1"),
						Pdf.text(" before signing off the maintenance review."),
					]),
				)
				if $page % detail_every == 0 {
					$contents = $contents.append(station_ledger(number)).append(figure)
				}
			}
			$page = $page + 1
			if flow_references == FlowReferences {
				next = if ($page == units) 1 else $page + 1
				$contents = $contents.append(
					Pdf.rich_paragraph([
						Pdf.text("Continue the maintenance review on page "),
						Pdf.flow_page_reference({ destination: "station-${next.to_str()}" }),
						Pdf.text("."),
					]),
				)
			}
			if index_targets > 0 {
				$destinations = $destinations.append("station-${$page.to_str()}")
				if $destinations.len() == index_targets or $page == units {
					$entries = $entries.append({ term: "Stations ${$first_station.to_str()} to ${$page.to_str()}", destinations: $destinations })
					$destinations = []
					$first_station = $page.plus_saturated(1)
				}
			}
		}
		if index_targets > 0 {
			$contents = $contents.append(Pdf.page_break).append(Pdf.index({ entries: $entries, numbering: Physical }))
		}
		Pdf.document({ title: "Drying yard maintenance, run ${iteration.to_str()}", language: "en-AU", contents: $contents })
	}

	## Count one translation per group and one rectangle in the innermost group.
	drawing_commands : U64 -> U64
	drawing_commands = |depth| {
		var $drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 16, height: 10 }), color: "#316575" })
		var $level = 0
		while $level < depth {
			$drawing = Scene.Drawing.empty.group({ offset: Layout.point({ x: 0, y: 0 }), drawing: $drawing })
			$level = $level + 1
		}
		$drawing.commands().len()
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
	text = "${line}${Str.repeat(next_line, lines - 1)}"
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

styled_paragraph : { start : U64, count : U64 } -> Document.Block
styled_paragraph = |{ start, count }| {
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

raster_sources : U64 -> List(Image.Source)
raster_sources = |count| {
	base = sensor_pixels()
	var $images = List.with_capacity(count)
	var $ordinal = 0
	while $ordinal < count {
		pixels = if ($ordinal == 0) base else stamp_raster(base, $ordinal)
		$images = $images.append(
			Image.Source.rgb8({
				pixels,
				row_stride: 192,
				alpha: NoAlpha,
				dimensions: { width: 64, height: 64 },
			}),
		)
		$ordinal = $ordinal + 1
	}
	$images
}

# Preserve the same texture and dimensions while varying source identity.
stamp_raster : List(U8), U64 -> List(U8)
stamp_raster = |base, ordinal| {
	var $pixels = base
	var $index = 0
	while $index < 8 {
		byte = ($pixels.get($index) ?? crash "benchmark stamp out of bounds").bitwise_xor(ordinal.shr_wrap(($index * 8).to_u8_wrap()).to_u8_wrap())
		$pixels = $pixels.set($index, byte) ?? crash "benchmark stamp out of bounds"
		$index = $index + 1
	}
	$pixels
}

sensor_pixels : () -> List(U8)
sensor_pixels = || {
	width : U32
	width = 64
	height : U32
	height = 64
	stride = width.to_u64() * 3
	var $pixels = List.with_capacity(stride * height.to_u64())
	var $y = 0
	while $y < height {
		var $x = 0
		while $x < width {
			# Broad color bands with deterministic fine variation model sensor data.
			texture = (($x * 17 + $y * 13) % 9) + (($x * $y) % 7)
			red = (24 + $x * 2 + texture).to_u8_wrap()
			green = (38 + $y * 5 // 2 + texture).to_u8_wrap()
			blue = (68 + ($x // 8 + $y // 8) % 6 * 21 + texture).to_u8_wrap()
			$pixels = $pixels.append(red).append(green).append(blue)
			$x = $x + 1
		}
		$y = $y + 1
	}
	$pixels
}

station_drawing : Image.Source, U64 -> Scene.Drawing
station_drawing = |image, offset| {
	var $chart = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 162, height: 96 }), color: "#EDF4F5" })
	for y in [16, 32, 48, 64, 80] {
		$chart = $chart.rectangle({ bounds: Layout.rect({ x: 8, y, width: 146, height: 1 }), color: "#B4C9CC" })
	}
	var $index = 0
	while $index < 12 {
		x = ($index.to_i64_wrap() * 12) + 10
		height = (18 + (($index * 17 + offset * 11) % 57)).to_i64_wrap()
		$chart = $chart.rectangle({ bounds: Layout.rect({ x, y: 8, width: 8, height }), color: "#316575" })
		$index = $index + 1
	}
	axis = Scene.PathBuilder.start
		.move_to(Layout.point({ x: 8, y: 88 }))
		.line_to(Layout.point({ x: 8, y: 8 }))
		.line_to(Layout.point({ x: 154, y: 8 }))
		.finish()
	$chart = $chart.path({ path: axis, style: Scene.solid_stroke("#244550", 1) })
	Scene.Drawing.empty
		.image({ image, placement: Layout.rect({ x: 0, y: 0, width: 96, height: 96 }) })
		.group({ offset: Layout.point({ x: 112, y: 0 }), drawing: $chart })
}

station_heading : Str -> Document.Block
station_heading = |number| Pdf.destination_heading({ name: "station-${number}", level: 1, text: "Station ${number}" })

station_ledger : Str -> Document.Block
station_ledger = |number| Pdf.table({
	caption: Pdf.no_caption,
	columns: [{ width: Content, align: Start }, { width: Share(1), align: Start }],
	header_rows: [Pdf.row([Pdf.header_cell(Column, [Pdf.text("Station")]), Pdf.header_cell(Column, [Pdf.text("Result")])])],
	body_rows: [Pdf.row([Pdf.cell([Pdf.text(number)]), Pdf.cell([Pdf.text("Reviewed")])])],
	footer_rows: [],
	row_split: KeepRows,
})

figure : Document.Block
figure = Pdf.figure({
	drawing: Scene.Drawing.empty
		.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 132, height: 74 }), color: "#EBF0F1" })
		.image({ image: Image.Source.jpeg_srgb(photo, RequireDisplayReady), placement: Layout.rect({ x: 6, y: 5, width: 120, height: 64 }) }),
	alt: "Stacks of boards drying under the yard shelter.",
	caption: Pdf.caption("The drying yard shelter."),
})
