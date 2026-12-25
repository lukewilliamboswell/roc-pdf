import Search
import star.Target
import star.Model
import pdf.Color
import pdf.Layout
import pdf.Pdf
import pdf.Scene
import pdf.RocFont

AnchoredFigureModel :: [].{
	target : Target
	target = search.target()

	## Model search checks preparation. Named and generated properties also emit the result.
	is_placed_as_expected : { capacity : U64, drawing : U64, lines : U64, placement : [ForcedBreak, AfterSpacer(U64)], check : [Prepare, Emit] } -> Bool
	is_placed_as_expected = |state| {
		tint : Color.SourceValue
		tint = "#145B68"
		drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 80, height: state.drawing.to_i64_wrap() }), color: tint })
		var $paragraph = [Pdf.text("Introducing the figure.")]
		var $line = 1
		while $line < state.lines {
			$paragraph = $paragraph.append(Pdf.line_break).append(Pdf.text("A new anchor line."))
			$line = $line + 1
		}
		context = Pdf.paragraph("Preceding context.")
		anchor = Pdf.anchored_figure($paragraph, { drawing, alt: "A teal patch", caption: "Diagram caption" })
		contents = match state.placement {
			ForcedBreak => [context, Pdf.page_break, anchor]
			AfterSpacer(spacer) => [context, Pdf.spacer(Layout.Unit.points(spacer.to_i64_wrap())), anchor]
		}
		document = Pdf.document({ title: "Anchor placement model", language: "en-AU", contents })
		# Page sides use whole points. The bottom margin can reserve a millipoint.
		frame_points = (state.capacity + 999) / 1000
		bottom = 20000 + frame_points * 1000 - state.capacity
		options : Pdf.Options
		options = {
			fonts: Families(RocFont.families),
			page_size: Custom({ width: 310, height: Layout.Unit.points((frame_points + 40).to_i64_wrap()) }),
			theme: { page_margin: { top: 20, bottom: Layout.Unit.millipoints(bottom.to_i64_wrap()), left: 20, right: 20 }, paragraph_spacing: 4, body: { size: 10, leading: 14 } },
		}
		# Body lines and the caption each occupy one leading per line.
		# Two paragraph gaps separate the anchor, drawing and caption.
		required = (state.lines * 14 + state.drawing + 22) * 1000
		expected_page = match state.placement {
			ForcedBreak => 2
			AfterSpacer(spacer) => if (required + (18 + spacer) * 1000 > state.capacity) 2 else 1
		}
		match Pdf.prepare_with_report(document, { options: options }) {
			Ok({ report, prepared, .. }) => {
				if state.check == Emit {
					match Pdf.to_bytes_prepared(prepared) {
						Ok(bytes) if bytes.take_first(8) == "%PDF-2.0".to_utf8() => {}
						_ => return False
					}
				}
				required <= state.capacity and report.facts.pages.len() == expected_page and
					report.facts.blocks.map(|block| (block.path, block.role, block.first_page, block.last_page)) ==
						[
							("contents[0]", "P", 1, 1),
							("contents[2].anchor", "P", expected_page, expected_page),
							("contents[2].figure", "Figure", expected_page, expected_page),
							("contents[2].figure.caption", "Caption", expected_page, expected_page),
						]
			}
			Err(error) => {
				if !is_located_rejection(error) {
					crash "anchor model ${Str.inspect(state)} hit ${Pdf.Error.to_inspect(error)}"
				}
				required > state.capacity and (state.check == Prepare or (is_rejected(Pdf.to_bytes_with(document, options)) and is_rejected(Pdf.to_chunks_with(document, options))))
			}
		}
	}
}

State : { capacity : U64, drawing : U64, lines : U64, lead : [Pending, Lead(U64)] }

Action : [Capacity(U64), Drawing(U64), Lines(U64), Before(U64)]

machine : Model.Machine(State, Action)
machine = {
	init: { capacity: 0, drawing: 0, lines: 0, lead: Pending },
	enabled: |state| {
		if state.capacity == 0 {
			[Capacity(82000), Capacity(96000), Capacity(113999), Capacity(114000)]
		} else if state.drawing == 0 {
			[Drawing(30), Drawing(48), Drawing(64)]
		} else if state.lines == 0 {
			[Lines(1), Lines(2), Lines(3)]
		} else if state.lead == Pending {
			[Before(0), Before(20), Before(55)]
		} else {
			[]
		}
	},
	step: |state, action| match action {
		Capacity(capacity) => { ..state, capacity }
		Drawing(drawing) => { ..state, drawing }
		Lines(lines) => { ..state, lines }
		Before(lead) => { ..state, lead: Lead(lead) }
	},
	rules: [
		Model.always(
			"the whole pair stays, defers once, or is rejected at both authored locations",
			|state| match state.lead {
				Pending => True
				Lead(spacer) => AnchoredFigureModel.is_placed_as_expected({ capacity: state.capacity, drawing: state.drawing, lines: state.lines, placement: AfterSpacer(spacer), check: Prepare })
			},
		),
		witness("the pair fits after preceding context", { capacity: 114000, drawing: 30, lines: 1, lead: Lead(0) }),
		witness("deferral makes an exact empty-frame fit", { capacity: 114000, drawing: 64, lines: 2, lead: Lead(55) }),
		witness("one unit less than the empty-frame fit rejects", { capacity: 113999, drawing: 64, lines: 2, lead: Lead(55) }),
	],
}

witness : Str, State -> Model.Rule(State, Action, Bool)
witness = |name, expected| Model.sometimes(name, |state| state == expected)

is_located_rejection : Pdf.Error -> Bool
is_located_rejection = |error| match error {
	InvalidDocument({ diagnostics: [{ feature: Feature("layout.anchored_figure_fit"), details: ["contents[2].anchor", "contents[2].figure"], .. }], truncation: Complete, .. }) => True
	_ => False
}

is_rejected : Try(a, Pdf.Error) -> Bool
is_rejected = |result| match result {
	Err(error) => is_located_rejection(error)
	_ => False
}

search : Search(State, Action)
search = { name: "roc-pdf-model-anchored-figure", machine, depth: 5 }

## Each anchor and figure fit together, defer together or fail at both locations.
expect search.coverage() == { states: 161, steps: 160, depth: 4, goals: 3 }

## After a forced break, the pair fits a 114-point frame exactly.
expect AnchoredFigureModel.is_placed_as_expected({ capacity: 114000, drawing: 64, lines: 2, placement: ForcedBreak, check: Emit })

## Removing one millipoint rejects the pair on both output paths.
expect AnchoredFigureModel.is_placed_as_expected({ capacity: 113999, drawing: 64, lines: 2, placement: ForcedBreak, check: Emit })
