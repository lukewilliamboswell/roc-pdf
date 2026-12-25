import Callout
import pdf.Color
import pdf.Conformance
import pdf.Document
import pdf.Font
import pdf.Image
import pdf.KernelColor
import pdf.KernelContent
import pdf.KernelFacadeFragments
import pdf.KernelFacadeFonts
import pdf.KernelFacadeFurniture
import pdf.KernelFacadeLines
import pdf.KernelFacadeOutput
import pdf.KernelFacadePages
import pdf.KernelFacadeScenes
import pdf.KernelFacadeSemantics
import pdf.KernelFacadeShape
import pdf.KernelFacadeSources
import pdf.KernelFacadeText
import pdf.KernelFontPlan
import pdf.KernelImage
import pdf.KernelLineLayout
import pdf.KernelNavigation
import pdf.KernelObject
import pdf.KernelObjectPlan
import pdf.KernelPageLayout
import pdf.KernelPdfFont
import pdf.KernelPdfText
import pdf.KernelScene
import pdf.KernelSemantics
import pdf.KernelShape
import pdf.KernelSrgbProfile
import pdf.KernelTaggedTextStructure
import pdf.KernelTextSemantics
import pdf.Layout
import pdf.Pdf
import pdf.Scene
import pdf.Theme
import pdf.RocFont

## The custom-block seam and the preparation report
## (`reference-documents-v9`).
##
## - `report`: the reference report's first sections through the public
##   `Pdf` constructors, with the "Key figures" callout authored by the
##   separately written `Callout` extension, a table that continues with
##   repeated header rows, a 600 x 900 pt figure scaled to fit (REP-A6b),
##   and rich inline content. It is prepared with `Pdf.prepare_with_report`;
##   the fixture checks that the prepared bytes equal `Pdf.to_bytes_with`
##   and maps named report observations back to the authored paths.
## - `callouts xN`: N sections, each a heading, a paragraph, and a callout.
##   The 10/100 pair is the linear scale pair for layout and the report.
## - `rich_callouts xN`: N dark-panel callouts, each a scoped custom block
##   whose rich paragraphs (a bold label, code, a link) wrap over several
##   lines, sized by the package through `Pdf.measure_custom_content`; the
##   measured height must equal the pagination's own content height, which
##   preparation proves. It also rejects a measurement at zero width
##   (`layout.custom_block_measure`). The 10/50 pair is the linear scale
##   pair.
## - `defaults`: four custom blocks independently omit the panel/inset,
##   explicitly select zero inset, and omit both fields; every paragraph
##   and placement survives, while only two panels are painted.
## - `atomic_negatives`: every custom-block rejection with its stable
##   dotted code and authored path (REP-A10 among them), and report budget
##   exhaustion for entries and for text bytes, each with no bytes and no
##   report.
##
## Bytes come from the prepared document. Work comes from one facade
## selected-font pipeline probe through pagination over the same normalized
## authoring (lines and pages; the probe has no document facts, so it can
## neither paint a tinted panel nor lower navigation), and from the
## report's own counts.
Fixture :: [].{
	EvidenceError : [EvidenceFailure, BytesDiffer, InvalidScale, MissingObservation(U64), MissingRejection(U64)]

	report : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	report = |context| {
		document = report_document(context)
		evidence(document, report_observations)
	}

	callouts : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	callouts = |count| {
		if count == 0 or count > 100 {
			return Err(InvalidScale)
		}
		evidence(callouts_document(count), |observed| callout_observations(observed, count))
	}

	defaults : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	defaults = |_context| {
		contents = [Pdf.paragraph("Text inside a measured block.")]
		panel = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 300, height: 80 }), color: sea })
		blocks = [
			Pdf.custom_block({ contents, inset: 8, name: "Default panel", size: { width: 300, height: 80 } }),
			Pdf.custom_block({ contents, panel, name: "Default inset", size: { width: 300, height: 80 } }),
			Pdf.custom_block({ contents, inset: 0, panel, name: "Explicit zero inset", size: { width: 300, height: 80 } }),
			Pdf.custom_block({ contents, name: "Both defaults", size: { width: 300, height: 80 } }),
		]
		document = Pdf.document({ contents: blocks, language: "en-AU", title: "Custom block defaults" })
		evidence(
			document,
			|observed| [
				has_block(observed, "contents[0].contents[0]", "P"),
				has_block(observed, "contents[1].contents[0]", "P"),
				has_block(observed, "contents[2].contents[0]", "P"),
				has_block(observed, "contents[3].contents[0]", "P"),
				observed.facts.outcomes.count_if(
					|outcome| match outcome {
						CustomBlockPlaced(_) => True
						_ => False
					},
				) == 4,
			],
		)
	}

	atomic_negatives : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	atomic_negatives = |context| run_negatives(context)

	rich_callouts : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	rich_callouts = |count| {
		if count == 0 or count > 100 {
			return Err(InvalidScale)
		}
		run_rich_callouts(count)
	}
}

## The reference report theme: an A4 body frame of 483 x 746 pt.
report_theme : Theme
report_theme = Theme.{ page_margin: { bottom: 48, left: 56, right: 56, top: 48 } }

options : Pdf.Options
options = Pdf.Options.{ fonts: Families(RocFont.families), profile: Archive, theme: report_theme }

ink : Color.SourceValue
ink = Color.srgb8({ blue: 40, green: 40, red: 40 })

sea : Color.SourceValue
sea = Color.srgb8({ blue: 140, green: 90, red: 20 })

## The "Key figures" callout of the reference report, full body width.
key_figures : Document.Block
key_figures = Callout.key_figures(report_theme, { lines: ["Revenue: AUD 9.22 m (+5.0%)", "On-time delivery: 96.4%", "Certified timber: 88%"], name: "Key figures", width: 483 })

## A 600 x 900 pt plan drawing (REP-A6b), scaled to fit.
site_plan : Scene.Drawing
site_plan = Scene.Drawing.empty.path({ path: Scene.PathBuilder.start.rectangle(Layout.rect({ x: 4, y: 4, width: 592, height: 892 })).finish(), style: Scene.solid_stroke(ink, 4) })
	.path({ path: Scene.PathBuilder.start.rectangle(Layout.rect({ x: 60, y: 40, width: 480, height: 820 })).finish(), style: Scene.solid_fill(sea) })

supplier_row : U64 -> Pdf.Row
supplier_row = |index| {
	number = (index + 1).to_str()
	supplier = if (index == 7) Pdf.in_language("fr", [Pdf.text("Atelier Beaulieu")]) else Pdf.text("Supplier ${number} Pty Ltd")
	Pdf.row([
		Pdf.header_cell(Row, [supplier]),
		Pdf.cell([Pdf.text(if (index % 3 == 0) "Hobart TAS" else if (index % 3 == 1) "Launceston TAS" else "Lyon, France")]),
		Pdf.cell([Pdf.text(if (index % 2 == 0) "Timber" else "Hardware")]),
		Pdf.cell([Pdf.text("${(100 + index * 7).to_str()}")]),
		Pdf.cell([Pdf.text(if (index % 4 == 0) "No" else "Yes")]),
	])
}

supplier_table : Document.Block
supplier_table = {
	var $rows = List.with_capacity(40)
	var $index = 0
	while $index < 40 {
		$rows = $rows.append(supplier_row($index))
		$index = $index + 1
	}
	Pdf.table({
		body_rows: $rows,
		caption: Pdf.caption("Table 2. Active suppliers at 30 September 2026"),
		columns: [{ align: Start, width: Share(3) }, { align: Start, width: Share(2) }, { align: Start, width: Share(2) }, { align: End, width: Fixed(80) }, { align: Center, width: Fixed(56) }],
		header_rows: [Pdf.row([Pdf.header_cell(Column, [Pdf.text("Supplier")]), Pdf.header_cell(Column, [Pdf.text("Location")]), Pdf.header_cell(Column, [Pdf.text("Category")]), Pdf.header_cell(Column, [Pdf.text("Spend (AUD thousands)")]), Pdf.header_cell(Column, [Pdf.text("Certified")])])],
	})
}

report_document : U64 -> Document
report_document = |context| {
	title = if (context == 0) "Quarterly operations report" else "Quarterly operations report!"
	contents = [
		Pdf.title(title),
		Pdf.rich_paragraph([Pdf.text("Q1 "), Pdf.expansion({ text: "FY2027", expanded: "financial year 2027" }), Pdf.text(": July to September 2026 · Prepared by the Operations team, 12 October 2026")]),
		Pdf.section([
			Pdf.destination_heading({ name: "summary", level: 1, text: "1 Summary" }),
			Pdf.rich_paragraph([Pdf.text("Revenue rose "), Pdf.strong([Pdf.text("5.0%")]), Pdf.text(" to AUD 9.22 million, led by "), Pdf.emphasis([Pdf.text("Queensland")]), Pdf.text(". Freight costs fell for the second quarter; see "), Pdf.inline_internal_link([Pdf.text("section 3, Supply chain")], "supply-chain"), Pdf.text(".")]),
			Pdf.bullet_list([
				Pdf.list_item([Pdf.paragraph("On-time delivery reached 96.4%.")]),
				Pdf.list_item([Pdf.paragraph("Timber purchasing moved further toward certified sources:"), Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("88% of oak by volume is certified.")]), Pdf.list_item([Pdf.paragraph("All veneer suppliers are now audited annually.")])])]),
				Pdf.list_item([Pdf.paragraph("Warranty claims fell to 0.6% of units shipped.")]),
			]),
			key_figures,
		]),
		Pdf.section([
			Pdf.destination_heading({ name: "supply-chain", level: 1, text: "3 Supply chain" }),
			Pdf.rich_paragraph([Pdf.text("Our partner "), Pdf.in_language("fr", [Pdf.text("Atelier Beaulieu")]), Pdf.text(" puts it simply: "), Pdf.quote([Pdf.in_language("fr", [Pdf.text("« Le bois demande de la patience. »")])]), Pdf.text(" (“Timber asks for patience.”)")]),
			Pdf.figure({ drawing: site_plan, alt: "Plan of the Moonah yard: twelve drying bays inside the yard boundary.", caption: Pdf.caption("Figure 3. Moonah yard plan, scaled to fit."), fit: ScaleToFit({ minimum_percent: 50 }) }),
		]),
		Pdf.section([
			Pdf.destination_heading({ name: "appendix-a", level: 1, text: "Appendix A. Supplier register" }),
			Pdf.paragraph("Suppliers active at the end of the quarter, with their spend in the quarter."),
			supplier_table,
		]),
	]
	page_of = Pdf.reserved_width({ width: 64, align: End, contents: [Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)] })
	footer = Pdf.region({ end: [Pdf.furniture_text([page_of])], height: 16 })
	Pdf.document({
		contents,
		language: "en-AU",
		title,
		page_templates: Templates({
			continuation: Pdf.page_template({ footer, gap: 12, header: Pdf.region({ height: 16, start: [Pdf.furniture_text([Pdf.text("Harbour & Finch — Quarterly operations report · Q1 FY2027")])] }) }),
			first: Pdf.first_page_template({ footer, gap: 12 }),
		}),
	})
}

callouts_document : U64 -> Document
callouts_document = |count| {
	var $contents = List.with_capacity(count * 3 + 1)
	$contents = $contents.append(Pdf.title("Regional key figures"))
	var $index = 0
	while $index < count {
		number = ($index + 1).to_str()
		$contents = $contents
			.append(Pdf.heading(1, "Region ${number}"))
			.append(Pdf.paragraph("Revenue, delivery, and sourcing figures for region ${number} in the first quarter of financial year 2027."))
			.append(Callout.key_figures(report_theme, { lines: ["Revenue: AUD ${(($index % 9) + 1).to_str()}.2 m", "On-time delivery: 9${($index % 10).to_str()}%"], name: "Region ${number} figures", width: 320 }))
		$index = $index + 1
	}
	Pdf.document({ contents: $contents, language: "en-AU", title: "Regional key figures" })
}

run_rich_callouts : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_rich_callouts = |count| {
	near_white = Color.srgb8({ blue: 245, green: 242, red: 240 })
	scope = Theme.Scope.{ text: Themed(near_white), strong: Themed(Color.srgb8({ blue: 60, green: 190, red: 250 })), link: Themed(Color.srgb8({ blue: 250, green: 205, red: 125 })), code: Themed(near_white) }
	style = { fill: Color.srgb8({ blue: 70, green: 40, red: 20 }), radius: 6, stroke: Color.srgb8({ blue: 110, green: 70, red: 40 }) }
	var $contents = List.with_capacity(count * 2 + 1)
	$contents = $contents.append(Pdf.title("Release runbook"))
	var $index = 0
	while $index < count {
		number = ($index + 1).to_str()
		body = [
			Pdf.rich_paragraph([Pdf.strong([Pdf.text("Step ${number}. ")]), Pdf.text("Freeze the release branch, run "), Pdf.code("make release VERSION=${number}"), Pdf.text(", and confirm that every mirror reports the new checksum before you announce the build on "), Pdf.inline_link([Pdf.text("the status page")], "https://status.example/releases/${number}"), Pdf.text(".")]),
			Pdf.paragraph("If a mirror lags by more than an hour, pause the announcement and page the on-call engineer."),
		]
		callout = Callout.measured(options, style, { contents: body, language: "en-AU", name: "Step ${number}", width: 400 }) ? |_| EvidenceFailure
		$contents = $contents.append(Pdf.heading(2, "Step ${number}")).append(Pdf.scoped(scope, [callout]))
		$index = $index + 1
	}
	document = Pdf.document({ contents: $contents, language: "en-AU", title: "Release runbook" })
	zero = match Pdf.measure_custom_content(options, { contents: [Pdf.paragraph("Text ${count.to_str()}")], language: "en-AU", width: 0 }) {
		Err(InvalidDocument({ diagnostics: [{ feature: Feature("layout.custom_block_measure"), details: ["width"], .. }], .. })) => 1
		_ => 0
	}
	if zero != 1 {
		return Err(MissingRejection(zero))
	}
	evidenced = evidence(document, |_| [])?
	Ok({ bytes: evidenced.bytes, work: evidenced.work.append(zero) })
}

## Prepare once with the report; the prepared bytes must equal the bytes
## of the ordinary one-shot path (inspection does not alter output). Work
## comes from one selected-font pagination probe and the report's entry counts.
evidence : Document, (Pdf.Report -> List(Bool)) -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
evidence = |document, observe| {
	{ prepared, report } = Pdf.prepare_with_report(document, { options: options }) ? |_| EvidenceFailure
	bytes = Pdf.to_bytes_prepared(prepared) ? |_| EvidenceFailure
	plain = Pdf.to_bytes_with(document, options) ? |_| EvidenceFailure
	if bytes != plain {
		return Err(BytesDiffer)
	}
	observed = observe(report)
	var $index = 0
	for held in observed {
		if !held {
			return Err(MissingObservation($index))
		}
		$index = $index + 1
	}
	normalized = Document.normalize(document)
	customs = normalized.customs.len()
	flow = selected_layout(normalized)?
	facts = report.facts
	Ok({
		bytes,
		work: [
			flow.lines,
			flow.pages,
			facts.pages.map(|page| page.fragments).sum(),
			customs,
			facts.blocks.len(),
			facts.alternatives.len(),
			facts.outcomes.len(),
			facts.coverage.len(),
			report.obligations.len(),
			observed.len(),
			bytes.len(),
		],
	})
}

## These counters describe the public output's selected font geometry.
## Pagination needs no intent-dependent panel paint or PDF lowering. Report
## facts above independently cover the final fragments and custom placements.
selected_layout : Document.NormalizedAuthoring -> Try({ lines : U64, pages : U64 }, Fixture.EvidenceError)
selected_layout = |normalized| {
	resolved = KernelFacadeFonts.resolve(normalized, { origin: NamedFamilies, families: RocFont.families, registry: Font.Registry.empty, theme: report_theme }) ? |_| EvidenceFailure
	authoring = resolved.authoring
	theme = resolved.theme
	limits = pipeline_limit_fields
	semantics = KernelFacadeSemantics.Plan.build(authoring, limits.semantics) ? |_| EvidenceFailure
	source_store = KernelFacadeSources.Plan.sources(KernelFacadeSemantics.Plan.sources(semantics))
	shape = KernelFacadeShape.Plan.build_styled(KernelFacadeSemantics.Plan.authoring(semantics), KernelFacadeSemantics.Plan.block_ownership(semantics), KernelFacadeSemantics.Plan.flow_text(semantics), source_store, resolved.fonts, theme, limits.shape) ? |_| EvidenceFailure
	lines = KernelFacadeLines.Plan.build_ordered_authoring(authoring, shape, source_store, page_size, theme, limits.lines, KernelFacadeSemantics.Plan.table_grids(semantics)) ? |_| EvidenceFailure
	plain = match authoring.templates {
		NoTemplates => authoring.page_scopes.is_empty()
		Templates(_) => False
	}
	pages = if plain {
		KernelFacadePages.Plan.build(authoring, shape, lines, page_size, theme, limits.pages) ? |_| EvidenceFailure
	} else {
		static = KernelFacadeFurniture.Static.build(authoring, theme, page_size) ? |_| EvidenceFailure
		KernelFacadePages.Plan.build_with_scopes(authoring, shape, lines, page_size, theme, KernelFacadeFurniture.Static.flow(static), KernelFacadeFurniture.Static.scope_flows(static), limits.pages) ? |_| EvidenceFailure
	}
	Ok({ lines: KernelLineLayout.BatchPlan.lines(KernelFacadeLines.Plan.line(lines)).len(), pages: KernelPageLayout.Plan.pages(KernelFacadePages.Plan.page(pages)).len() })
}

has_obligation : Pdf.Report, Pdf.ReportObligation -> Bool
has_obligation = |report, expected| report.obligations.contains(expected)

has_block : Pdf.Report, Str, Str -> Bool
has_block = |report, path, role| report.facts.blocks.any(|block| block.path == path and block.role == role and block.fragments > 0)

has_alternative : Pdf.Report, Str, Str -> Bool
has_alternative = |report, path, text| report.facts.alternatives.any(|entry| entry.path == path and entry.text == text)

## Named observations of the report document, each mapped back to the
## authored path it came from.
report_observations : Pdf.Report -> List(Bool)
report_observations = |report| {
	facts = report.facts
	[
		facts.title == "Quarterly operations report" and facts.language == "en-AU",
		has_block(report, "contents[0]", "Title"),
		has_block(report, "contents[2].contents[3].contents[0]", "P"),
		has_block(report, "contents[2].contents[3].contents[2]", "P"),
		has_block(report, "contents[4].contents[2].caption", "Caption"),
		has_block(report, "contents[3].contents[2]", "Figure"),
		has_block(report, "contents[3].contents[2].caption", "Caption"),
		has_alternative(report, "contents[1].inlines[1]", "financial year 2027"),
		has_alternative(report, "contents[3].contents[1].inlines[1]", "fr"),
		has_alternative(report, "contents[3].contents[2]", "Plan of the Moonah yard: twelve drying bays inside the yard boundary."),
		facts.outcomes.any(
			|outcome| match outcome {
				CustomBlockPlaced({ height, name, page: _, path }) => path == "contents[2].contents[3]" and name == "Key figures" and height == Callout.measure(report_theme, 3, 483).height
				_ => False
			},
		),
		facts.outcomes.any(
			|outcome| match outcome {
				FigureScale({ fit: ScaleToFit, path, scale }) => path == "contents[3].contents[2]" and scale < 1000 and scale >= 500
				_ => False
			},
		),
		facts.outcomes.any(
			|outcome| match outcome {
				RepeatedHeader({ page, path, rows }) => path == "contents[4].contents[2]" and rows == 1 and page > 1
				_ => False
			},
		),
		has_obligation(report, { path: "document", obligation: ReadingOrderMeaningful }),
		has_obligation(report, { path: "contents[2].contents[3]", obligation: ReadingOrderMeaningful }),
		has_obligation(report, { path: "contents[3].contents[2]", obligation: AlternativeTextMeaningful }),
		has_obligation(report, { path: "contents[4].contents[2]", obligation: TableHeadersMeaningful }),
		has_obligation(report, { path: "contents[2].contents[1].inlines[5]", obligation: LinkPurposeMeaningful }),
		has_obligation(report, { path: "contents[3].contents[1].inlines[1]", obligation: LanguageAccurate }),
		has_obligation(report, { path: "contents[1].inlines[1]", obligation: ExpansionAccurate }),
		facts.coverage.any(|covered| covered.path == "contents[2].contents[3].contents[1]" and covered.script == "Latn" and covered.scalars > 0),
		facts.pages.len() > 1 and facts.pages.all(|page| page.fragments > 0),
	]
}

callout_observations : Pdf.Report, U64 -> List(Bool)
callout_observations = |report, count| {
	placed = report.facts.outcomes.count_if(
		|outcome| match outcome {
			CustomBlockPlaced(_) => True
			_ => False
		},
	)
	[
		placed == count,
		report.obligations.count_if(|entry| entry.obligation == ReadingOrderMeaningful) == count + 1,
		has_block(report, "contents[3].contents[1]", "P"),
		report.facts.blocks.len() == 1 + count * 4,
	]
}

page_size : Layout.Size
page_size = { height: Layout.Unit.from_raw(842000), width: Layout.Unit.from_raw(595000) }

rejects : Document, Conformance.DiagnosticCode, Str, List(Str) -> U64
rejects = |document, expected_code, expected_feature, expected_paths| match Pdf.prepare_with_report(document, { options: options }) {
	Err(InvalidDocument({ diagnostics: [{ code, details, feature: Feature(feature), location: Document, stage: AuthoringValidation, .. }], truncation: Complete, .. })) => if (code == expected_code and feature == expected_feature and details == expected_paths) 1 else 0
	_ => 0
}

budget_rejects : Document, Pdf.ReportBudget -> U64
budget_rejects = |document, budget| match Pdf.prepare_with_report(document, { options: options, budget: budget }) {
	Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, details: [], feature: Feature("report.budget_exceeded"), location: Document, stage: AuthoringValidation, .. }], truncation: Complete, .. })) => 1
	_ => 0
}

## Each document differs from a valid one in one custom-block fact or one
## report budget. Every rejection is transactional: a stable code, the
## authored path of each participating source, and no bytes or report.
run_negatives : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_negatives = |context| {
	title = if (context == 0) "Custom block negatives" else "guarded"
	offset = (context % 1).to_i64_wrap()
	document = |contents| Pdf.document({ contents, language: "en-AU", title })
	lines = ["Revenue: AUD 9.22 m (+5.0%)", "On-time delivery: 96.4%"]
	sized = |height, width| Callout.with_height(report_theme, { height: Layout.Unit.points(height + offset), lines, name: "Key figures", width: Layout.Unit.points(width) })
	custom = |contents, inset, name, panel| Pdf.custom_block({ contents, inset: Layout.Unit.points(inset), name, panel, size: { height: 80, width: 300 } })
	square = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 300, height: 80 }), color: sea })
	image = Scene.Drawing.empty.image({ image: Image.Source.rgb8({ alpha: NoAlpha, dimensions: { height: 1, width: 1 }, pixels: [200, 200, 200], row_stride: 3 }), placement: Layout.rect({ x: 0, y: 0, width: 10, height: 10 }) })
	lead_templates = {
		continuation: Pdf.page_template({ gap: 12 }),
		first: Pdf.first_page_template({ gap: 12, lead: Pdf.lead_region(120, [Pdf.paragraph("Letterhead"), key_figures]) }),
	}
	valid = Callout.key_figures(report_theme, { lines, name: "Key figures", width: 300 })
	many = document(List.repeat(valid, 40))
	checks = [
		## REP-A10: the extension reports a height larger than the body frame.
		rejects(document([Pdf.paragraph("Lead"), sized(900, 300)]), LayoutConstraintViolated, "layout.oversize_block", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), sized(80, 500)]), LayoutConstraintViolated, "layout.oversize_block", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), sized(40, 300)]), LayoutConstraintViolated, "layout.custom_block_measure", ["contents[1]"]),
		rejects(document([Pdf.section([Pdf.paragraph("Lead"), Callout.key_figures(report_theme, { lines: ["A figure line long enough that it must wrap inside a narrow callout panel"], name: "Key figures", width: 160 })])]), LayoutConstraintViolated, "layout.custom_block_measure", ["contents[0].contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body")], -1, "Key figures", square)]), LayoutConstraintViolated, "layout.custom_block_measure", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body")], 40, "Key figures", square)]), LayoutConstraintViolated, "layout.custom_block_measure", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body"), Pdf.heading(2, "Not in a callout")], 10, "Key figures", square)]), InvalidRelationship, "semantics.custom_block_content", ["contents[1]", "contents[1].contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body"), Pdf.division([Pdf.paragraph("Nested")])], 10, "Key figures", square)]), InvalidRelationship, "semantics.custom_block_content", ["contents[1]", "contents[1].contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body"), Pdf.spacer(4), Pdf.paragraph("More")], 10, "Key figures", square)]), InvalidRelationship, "semantics.custom_block_content", ["contents[1]", "contents[1].contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body")], 10, "", square)]), InvalidRelationship, "semantics.custom_block_name", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body")], 10, "Key figures", image)]), InvalidRelationship, "layout.custom_block_drawing", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([Pdf.paragraph("Body")], 10, "Key figures", Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 320, height: 80 }), color: sea }))]), InvalidRelationship, "layout.custom_block_drawing", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Lead"), custom([], 10, "Key figures", square)]), InvalidRelationship, "semantics.empty_container", ["contents[1]"]),
		rejects(document([Pdf.paragraph("Body")]).with_page_templates(lead_templates), InvalidRelationship, "semantics.custom_block_content", ["templates.first.lead.contents[1]"]),
		rejects(document([Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("Item"), valid])])]), InvalidRelationship, "semantics.list_item_content", ["contents[0].items[0].contents[1]"]),
		budget_rejects(many, { max_entries: 100, max_text_bytes: 1000000 }),
		budget_rejects(many, { max_entries: 100000, max_text_bytes: 400 }),
	]
	passed = checks.sum()
	if passed != checks.len() {
		return Err(MissingRejection(passed))
	}
	{ prepared, report } = Pdf.prepare_with_report(document([Pdf.title("Custom block carrier"), valid]), { options: options }) ? |_| EvidenceFailure
	carrier = Pdf.to_bytes_prepared(prepared) ? |_| EvidenceFailure
	Ok({ bytes: carrier, work: [passed, report.obligations.len(), carrier.len()] })
}

## The facade's standard pipeline limits (package/Pdf.roc).
pipeline_limit_fields = {
	fragment_semantics: KernelSemantics.Limits.make({ max_attributes: 65536, max_content_spine: 65536 + 65536, max_fragments: 1000000, max_namespaces: 2, max_nodes: 16384, max_occurrences: 16384, max_semantic_depth: 48 }),
	fragments: KernelFacadeFragments.Limits.make({ max_fragments: 1000000, max_occurrences: 16384, max_pages: 1024 }),
	navigation: KernelNavigation.standard_limits,
	lines: KernelFacadeLines.Limits.make({
		line: KernelLineLayout.BatchLimits.make({
			line: KernelLineLayout.Limits.make({ max_boundaries: 1000001, max_candidates: 2000000, max_clusters: 1000000, max_glyph_indices: 1000000, max_glyphs: 1000000, max_lines: 1000000 }),
			max_key_probes: 4000000,
			max_lines: 1000000,
			max_runs: 65536,
			max_table_slots: 262144,
			max_templates: 65536,
		}),
		max_blocks: 16384,
		max_runs: 65536,
	}),
	output: KernelFacadeOutput.Limits.make({
		content: KernelContent.Limits.make({ max_content_bytes: 16000000, max_content_streams: 1024 }),
		font_plan: KernelFontPlan.Limits.make({ max_retained_glyphs: 10000 }),
		images: KernelImage.Limits.make({ max_decoded_bytes: 67108864, max_encoded_bytes: 67108864, max_height: 16384, max_markers: 4096, max_resources: 2048, max_width: 16384 }),
		max_objects: 65536,
		objects: KernelObjectPlan.Limits.make({ max_objects: 65527, max_pages: 1024 }),
		structure: KernelTaggedTextStructure.Limits.make({
			font_limits: KernelPdfFont.Limits.make({ max_to_unicode_bytes: 1000000, max_unicode_mappings: 10000, max_unicode_scalars: 1000000 }),
			object_limits: object_limits,
		}),
		text: KernelPdfText.Limits.make({ max_actual_text_scalars: 1000000, max_content_bytes: 16000000, max_mappings: 10000, max_placements: 0, max_source_scalars: 16000000 }),
	}),
	pages: KernelFacadePages.Limits.make({
		max_blocks: 16384,
		max_rows: 1000000,
		page: KernelPageLayout.Limits.make({ max_blocks: 16384, max_fragments: 1000000, max_lines: 1000000, max_pages: 1024, max_placements: 1000000 }),
	}),
	scenes: KernelFacadeScenes.Limits.make({
		color: KernelColor.Limits.make({ max_icc_bytes: KernelSrgbProfile.byte_count, max_profiles: 1, max_spaces: 2, max_tags: KernelSrgbProfile.tag_count }),
		max_commands: 2000000,
		max_groups: 1000000,
		max_page_group_edges: 1000000,
		max_pages: 1024,
		scene: KernelScene.Limits.make({ max_commands: 2000000, max_dash_lengths: 0, max_graphics_depth: 2, max_groups: 1000000, max_pages: 1024, max_path_segments: 1000000, max_paths: 1000000 }),
	}),
	semantics: KernelFacadeSemantics.Limits.make({
		max_container_depth: 16,
		max_content_spine: 65536,
		max_inline_depth: 8,
		max_nodes: 16384,
		max_occurrences: 16384,
		max_properties: 16384,
		max_source_inputs: 16384,
		semantics: KernelSemantics.Limits.make({ max_attributes: 65536, max_content_spine: 65536, max_fragments: 0, max_namespaces: 2, max_nodes: 16384, max_occurrences: 16384, max_semantic_depth: 48 }),
		sources: KernelFacadeSources.Limits.make({
			max_hash_probes: 4000000,
			max_inputs: 16384,
			max_source_bytes: 1000000,
			max_source_scalars: 1000000,
			max_table_slots: 65536,
			max_unique_sources: 16384,
			unicode: { max_graphemes: 1000000, max_line_boundaries: 1000001, max_scalars: 1000000, max_script_runs: 2048 },
		}),
		text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: 16384, max_text_property_bytes: 1000000, max_text_source_bytes: 1000000, max_text_source_scalars: 1000000, max_text_sources: 16384 }),
	}),
	shape: KernelFacadeShape.Limits.make({ max_requests: 65536, shape: KernelShape.Limits.make({ max_clusters: 1000000, max_glyphs: 1000000, max_scalars: 1000000, max_source_bytes: 1000000 }) }),
	text: KernelFacadeText.Limits.make({ max_clusters: 1000000, max_glyph_indices: 1000000, max_glyphs: 1000000, max_pages: 1024, max_placements: 1000000, max_runs: 1000000 }),
}

object_limits : KernelObject.Limits
object_limits = {
	max_array_items: 4000000,
	max_byte_string_bytes: 8388608,
	max_byte_strings: 1000000,
	max_dictionary_entries: 4000000,
	max_direct_depth: 8,
	max_name_bytes: 8388608,
	max_names: 1000000,
	max_objects: 65536,
	max_payload_bytes: 16000000,
	max_payloads: 100000,
	max_streams: 100000,
	max_text_string_bytes: 1000000,
	max_text_strings: 16384,
	max_values: 4000000,
}
