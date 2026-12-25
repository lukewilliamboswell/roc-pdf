import pdf.Color
import pdf.Conformance
import pdf.Document
import pdf.Font
import pdf.Image
import pdf.KernelBuiltInFont
import pdf.KernelColor
import pdf.KernelContent
import pdf.KernelFacadeFragments
import pdf.KernelFacadeFurniture
import pdf.KernelFacadeLines
import pdf.KernelFacadeOutput
import pdf.KernelFacadePages
import pdf.KernelFacadePipeline
import pdf.KernelFacadeScenes
import pdf.KernelFacadeSemantics
import pdf.KernelFacadeShape
import pdf.KernelFacadeSources
import pdf.KernelFacadeText
import pdf.KernelFont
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
import "../assets/NotoSansMono-Code-Fixture.ttf" as mono_font_bytes : List(U8)
import "../assets/NotoSansSC-CJK-Fixture.ttf" as cjk_font_bytes : List(U8)

## Page templates, furniture, and page fields through the public `Pdf`
## constructors (`reference-documents-v6`).
##
## - `letter xN`: the reference letter's templates: a first-page header with
##   a logo image, a semantic letterhead in the lead region, and a centered
##   footer; continuation pages with a start-slot header and `Page N of M`
##   in an end-aligned reserved width. N body paragraphs, a numbered list,
##   an unsplit signature block, and a schedule table after an explicit
##   break. The 20/200 pair (6 and 36 pages) is the linear scale pair.
## - `report`: a first page with only a `Page N of M` footer; continuation
##   pages add a running title and a full-width vector rule at the bottom
##   of the header region.
## - `ordered`: the report under an ordered policy of the packaged face
##   and a Han fixture face: the body uses only the packaged face, and the
##   continuation header `Quarterly operations report · 中 · Q1 FY2027`
##   selects its Han cluster onto the Han face, which becomes an extra
##   output font; pieces split at the face boundaries. Its rejections:
##   furniture text in an undeclared script (`text.unsupported_script`)
##   and a Han cluster no policy face covers (`text.coverage_missing`),
##   each at its furniture item path.
## - `numbering`: page fields in every number style across five pages.
## - `images`: raster and vector furniture drawings in both templates.
## - `page_sizes`: a landscape A4 report (842 × 595 pt) whose templates,
##   margins, and wide table lay out against the landscape frame, beside
##   a US Letter landscape and a 6 × 9 in custom document that must
##   prepare, and the `layout.page_size` rejections of custom sides that
##   are too small, too large, fractional, or negative, and of a custom
##   page too small for the theme's margins.
## - `backdrops xN`: N pages whose header region has a full-width rule
##   backdrop under start-slot title text and end-slot `Page N of M`, and
##   whose footer region is a tinted band backdrop behind centered footer
##   text; the first page's header is a backdrop only. Rejections: a
##   backdrop taller than its region or wider than the frame
##   (`layout.template_region_overflow` at `.backdrop`) and a backdrop on
##   `no_region` (`layout.template_region_empty`). The 3/30 pair is the
##   linear scale pair.
## - `slot_inset`: a header whose start and end text sit 3 pt above a
##   bottom rule backdrop and a footer whose text hangs 4 pt below a top
##   rule backdrop (`slot_inset`). The furniture plan of the same
##   document without insets is resolved beside it: every header piece's
##   baseline must rise by exactly 3 pt, every footer piece's must drop by
##   exactly 4 pt, and every backdrop must stay where it was. Rejections:
##   a 6 pt inset that pushes a one-line stack out of its 16 pt region
##   (`layout.template_region_overflow` at the slot), a negative inset
##   (`layout.spacer_negative` at `.inset`), and an inset on `no_region`
##   (`layout.template_region_empty`).
## - `furniture_groups`: one mark drawing (a square, a bar, and an image)
##   reused three times through `Scene.Drawing.group` in a header item,
##   nested twice in a footer item, and grouped inside a backdrop; the
##   flattened marks must land where their offsets put them. It rejects
##   groups nested nine deep (`document.drawing_group_depth`).
## - `atomic_negatives`: every template rejection with its stable dotted
##   code and template path, and no bytes.
##
## Bytes always come from `Pdf.to_bytes_with` with an explicit profile.
## Work comes from one additional facade pipeline probe, through
## pagination, furniture, text, and fragments, over the same normalized
## authoring.
Fixture :: [].{
	EvidenceError : [EvidenceFailure, InvalidScale, MissingRejection(U64)]

	chapter_negatives : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	chapter_negatives = |context| run_chapter_negatives(context)

	chapters : U64, U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	chapters = |count, mode| chapter_evidence(count, mode)
	page_labels : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	page_labels = |pages| {
		if pages != 3 and pages != 30 {
			return Err(InvalidScale)
		}
		evidence(page_labels_document(pages, 72, False), report_theme, Archive)
	}

	letter : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	letter = |paragraphs| {
		if paragraphs == 0 or paragraphs > 200 {
			return Err(InvalidScale)
		}
		field_width = if (paragraphs > 60) 96 else 72
		evidence(letter_document(paragraphs, field_width), letter_theme, Archive)
	}

	report : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	report = |sections| {
		if sections == 0 or sections > 100 {
			return Err(InvalidScale)
		}
		evidence(report_document(sections), report_theme, Archive)
	}

	ordered : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	ordered = |sections| {
		if sections == 0 or sections > 100 {
			return Err(InvalidScale)
		}
		run_ordered(sections)
	}

	numbering : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	numbering = |context| evidence(numbering_document(context), report_theme, Archive)

	images : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	images = |context| evidence(images_document(context), report_theme, Archive)

	atomic_negatives : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	atomic_negatives = |context| run_negatives(context)

	page_sizes : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	page_sizes = |context| run_page_sizes(context)

	furniture_groups : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	furniture_groups = |context| run_furniture_groups(context)

	typography : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	typography = |pages| run_typography(pages)

	slot_inset : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	slot_inset = |context| run_slot_inset(context)

	backdrops : U64 -> Try({ bytes : List(U8), work : List(U64) }, EvidenceError)
	backdrops = |pages| {
		if pages == 0 or pages > 100 {
			return Err(InvalidScale)
		}
		run_backdrops(pages)
	}
}

## The reference themes: A4 body frames of 451 × 746 pt (letter) and
## 483 × 746 pt (report).
letter_theme : Theme
letter_theme = Theme.{ page_margin: { bottom: 48, left: 72, right: 72, top: 48 } }

report_theme : Theme
report_theme = Theme.{ page_margin: { bottom: 48, left: 56, right: 56, top: 48 } }

## A small raster logo: an 8 × 4 sRGB image in two bands.
logo_image : Image.Source
logo_image = {
	band = |red, green, blue| List.repeat([red, green, blue], 8).join()
	pixels = [band(20, 90, 140), band(20, 90, 140), band(240, 180, 40), band(240, 180, 40)].join()
	Image.Source.rgb8({ alpha: NoAlpha, dimensions: { height: 4, width: 8 }, pixels, row_stride: 24 })
}

## A gray mark for footers: 4 × 2 gray pixels.
gray_mark : Image.Source
gray_mark = Image.Source.gray8({ alpha: NoAlpha, dimensions: { height: 2, width: 4 }, pixels: [0, 80, 160, 240, 240, 160, 80, 0], row_stride: 4 })

logo : I64, I64 -> Pdf.Furniture
logo = |width, height| Pdf.furniture_image(Scene.Drawing.empty.image({ image: logo_image, placement: Layout.rect({ x: 0, y: 0, width: width, height: height }) }))

## `Page N of M`, end-aligned in a reserved width.
page_of : I64 -> Pdf.Inline
page_of = |width| Pdf.reserved_width({ width: Layout.Unit.points(width), align: End, contents: [Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)] })

sentences : List(Str)
sentences = [
	"Thank you for choosing Harbour & Finch for the Level 2 to 5 fit-out at Kestrel Parade.",
	"We are pleased to extend the warranty on every covered item by a further three years.",
	"The extension applies to frames, desktops, chairs, lamps, and cable trays delivered under purchase order PO 88213.",
	"Our installers will inspect each level in November and record the serial number of every desk frame.",
	"Where a part needs replacement, we will supply it within ten business days at no charge.",
	"The extension does not cover damage from misuse, relocation by third parties, or unapproved modifications.",
	"Please keep this letter with your asset register so that your facilities team can quote it when lodging a claim.",
	"If you would like the inspection scheduled outside business hours, let us know by the end of October.",
]

body_paragraph : U64 -> Document.Block
body_paragraph = |index| {
	start = index % sentences.len()
	var $text = ""
	var $offset = 0
	while $offset < 6 {
		sentence = match sentences.get((start + $offset) % sentences.len()) {
			Ok(value) => value
			Err(OutOfBounds) => crash "letter sentence escaped"
		}
		$text = if ($offset == 0) sentence else "${$text} ${sentence}"
		$offset = $offset + 1
	}
	if index == 2 {
		Pdf.rich_paragraph([Pdf.text("Our oak supplier "), Pdf.in_language("fr", [Pdf.text("Atelier Beaulieu")]), Pdf.text(" in Lyon has confirmed the timber grades. ${$text}")])
	} else {
		Pdf.paragraph("${$text} (${(index + 1).to_str()})")
	}
}

letter_templates : I64 -> { continuation : Pdf.PageTemplate, first : Pdf.FirstPageTemplate }
letter_templates = |field_width| {
	first: Pdf.first_page_template({
		footer: Pdf.region({ center: [Pdf.furniture_text([Pdf.text("harbourfinch.example")])], height: 16 }),
		gap: 12,
		header: Pdf.region({ end: [logo(140, 48)], height: 48 }),
		lead: Pdf.lead_region(
			60,
			[
				Pdf.rich_paragraph([Pdf.strong([Pdf.text("Harbour & Finch Pty Ltd")])]),
				Pdf.rich_paragraph([Pdf.text("Level 3, 18 Wharf Street, Hobart TAS 7000"), Pdf.line_break, Pdf.text("(03) 5550 0142 · hello@harbourfinch.example · ABN 00 123 456 789")]),
			],
		),
	}),
	continuation: Pdf.page_template({
		gap: 12,
		header: Pdf.region({ end: [Pdf.furniture_text([page_of(field_width)])], height: 16, start: [Pdf.furniture_text([Pdf.text("Northstar Cooperative Ltd · 21 September 2026")])] }),
	}),
}

letter_document : U64, I64 -> Document
letter_document = |paragraphs, field_width| {
	var $body = List.with_capacity(paragraphs)
	var $index = 0
	while $index < paragraphs {
		$body = $body.append(body_paragraph($index))
		$index = $index + 1
	}
	terms = [
		"Frames and motors are covered until 30 September 2031.",
		"Desktops are covered against warping and delamination.",
		"Chairs are covered for mechanisms and upholstery seams.",
		"Replacement parts ship within ten business days.",
	]
	schedule = Pdf.table({
		body_rows: ["HF-DSK-140", "HF-TOP-OAK", "HF-CHR-ERG", "HF-CAF-ELG", "HF-LMP-LED", "HF-CBL-TRY", "HF-INS-HRS", "HF-DEL-MET"].map(|code| Pdf.row([Pdf.header_cell(Row, [Pdf.text(code)]), Pdf.cell([Pdf.text("Covered item ${code}")]), Pdf.cell([Pdf.text("30 September 2031")])])),
		caption: Pdf.caption("Items covered by the extended warranty"),
		columns: [{ align: Start, width: Content }, { align: Start, width: Share(1) }, { align: End, width: Fixed(96) }],
		header_rows: [Pdf.row([Pdf.header_cell(Column, [Pdf.text("Code")]), Pdf.header_cell(Column, [Pdf.text("Description")]), Pdf.header_cell(Column, [Pdf.text("Warranty until")])])],
	})
	contents = List.concat(
		[
			Pdf.paragraph("21 September 2026"),
			Pdf.rich_paragraph([Pdf.text("Ms Priya Raman"), Pdf.line_break, Pdf.text("Operations Manager"), Pdf.line_break, Pdf.text("Northstar Cooperative Ltd"), Pdf.line_break, Pdf.text("42 Kestrel Parade"), Pdf.line_break, Pdf.text("Fremantle WA 6160")]),
			Pdf.spacer(12),
			Pdf.paragraph("Dear Ms Raman,"),
			Pdf.rich_paragraph([Pdf.text("Subject: "), Pdf.strong([Pdf.text("Extended warranty for your Level 2–5 fit-out")])]),
		],
		List.concat(
			$body,
			[
				Pdf.numbered_list({}, terms.map(|term| Pdf.list_item([Pdf.paragraph(term)]))),
				Pdf.paragraph("Please call me if you have any questions about the extension."),
				Pdf.paragraph("We look forward to supporting Northstar Cooperative for many years."),
				Pdf.keep_together([Pdf.paragraph("Yours sincerely,"), Pdf.spacer(36), Pdf.paragraph("Tom Finch"), Pdf.paragraph("Director, Harbour & Finch Pty Ltd")]),
				Pdf.paragraph("Enclosure: Schedule 1, covered items"),
				Pdf.page_break,
				Pdf.section([Pdf.heading(1, "Schedule 1. Covered items"), schedule]),
			],
		),
	)
	Pdf.document({
		contents,
		language: "en-AU",
		title: "Letter to Northstar Cooperative about the warranty extension, 21 September 2026",
		page_templates: Templates(letter_templates(field_width)),
	})
}

## A full-width 0.5 pt rule as a vector drawing.
rule : Pdf.Furniture
rule = Pdf.furniture_image(Scene.Drawing.empty.rectangle({ bounds: { origin: { x: 0, y: 0 }, size: { height: 0.5, width: 483 } }, color: Color.srgb8({ blue: 110, green: 90, red: 60 }) }))

report_footer : Pdf.Region
report_footer = Pdf.region({ end: [Pdf.furniture_text([page_of(64)])], height: 16 })

report_document : U64 -> Document
report_document = |sections| report_with_header(sections, "Quarterly operations report · Q1 FY2027")

report_with_header : U64, Str -> Document
report_with_header = |sections, running_title| {
	var $contents = [Pdf.title("Quarterly operations report")]
	var $index = 0
	while $index < sections {
		number = ($index + 1).to_str()
		$contents = $contents.append(
			Pdf.section([
				Pdf.heading(1, "${number}. Operations area ${number}"),
				body_paragraph($index),
				body_paragraph($index + 3),
				body_paragraph($index + 5),
			]),
		)
		$index = $index + 1
	}
	Pdf.document({
		contents: $contents,
		language: "en-AU",
		title: "Harbour & Finch quarterly operations report, Q1 FY2027",
		page_templates: Templates({
			continuation: Pdf.page_template({
				footer: report_footer,
				gap: 12,
				header: Pdf.region({ height: 24, start: [Pdf.furniture_text([Pdf.text(running_title)]), rule] }),
			}),
			first: Pdf.first_page_template({ footer: report_footer, gap: 12 }),
		}),
	})
}

numbering_document : U64 -> Document
numbering_document = |context| {
	styled = |label, style| Pdf.furniture_text([Pdf.text("${label} "), Pdf.page_number(style), Pdf.text(" of "), Pdf.total_pages(style)])
	footer = Pdf.region({
		center: [styled("Decimal", Decimal), styled("Lower alpha", LowerAlpha), styled("Upper alpha", UpperAlpha)],
		end: [styled("Lower roman", LowerRoman), styled("Upper roman", UpperRoman)],
		height: 42,
	})
	template = Pdf.page_template({ footer, gap: 12 })
	var $contents = []
	var $page = 0
	while $page < numbering_pages {
		if $page > 0 {
			$contents = $contents.append(Pdf.page_break)
		}
		$contents = $contents.append(Pdf.paragraph("Page body ${($page + 1).to_str()}${if (context == 0) "." else "!"}"))
		$page = $page + 1
	}
	Pdf.document({
		contents: $contents,
		language: "en-AU",
		title: "Page field number styles",
		page_templates: Templates({ continuation: template, first: Pdf.first_page_template({ footer, gap: 12 }) }),
	})
}

numbering_pages : U64
numbering_pages = 5

page_labels_document : U64, Layout.Unit, Bool -> Document
page_labels_document = |pages, width, empty| {
	footer = Pdf.region({ height: 16, end: [Pdf.furniture_text([Pdf.text("Label "), Pdf.reserved_width({ width: width, align: End, contents: [Pdf.page_label] }), Pdf.text(" · Physical "), Pdf.page_number(Decimal), Pdf.text("/"), Pdf.total_pages(Decimal)])] })
	var $contents = []
	var $page = 0
	while $page < pages {
		if $page > 0 {
			$contents = $contents.append(Pdf.page_break)
		}
		$contents = $contents.append(Pdf.paragraph("Page body ${($page + 1).to_str()}."))
		$page = $page + 1
	}
	var $labels = [{ prefix: if (empty) "" else "pré-", start_number: 1, start_page: 0, style: if (empty) NoNumber else RomanLower }, { prefix: "A-", start_number: 27, start_page: 2, style: LettersUpper }]
	if pages > 15 {
		$labels = $labels.append({ prefix: "R-", start_number: 4, start_page: 15, style: DecimalArabic })
	}
	Pdf.document({ contents: $contents, language: "en-AU", title: "Configured visible page labels", page_labels: $labels, page_templates: Templates({ first: Pdf.first_page_template({ footer, gap: 12 }), continuation: Pdf.page_template({ footer, gap: 12 }) }) })
}

image_pages : U64
image_pages = 3

images_document : U64 -> Document
images_document = |context| {
	stroke = Scene.Drawing.empty.path({ path: Scene.PathBuilder.start.move_to(Layout.point({ x: 1, y: 1 })).line_to(Layout.point({ x: 119, y: 1 })).finish(), style: Scene.solid_stroke(Color.srgb8({ blue: 40, green: 40, red: 160 }), 1) })
	boxed = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 24, height: 12 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	mark = Pdf.furniture_image(Scene.Drawing.empty.image({ image: gray_mark, placement: Layout.rect({ x: 0, y: 0, width: 16, height: 8 }) }))
	var $contents = []
	var $page = 0
	while $page < image_pages {
		if $page > 0 {
			$contents = $contents.append(Pdf.page_break)
		}
		$contents = $contents.append(Pdf.paragraph("Furniture drawing page ${($page + 1).to_str()}${if (context == 0) "." else "!"}"))
		$page = $page + 1
	}
	Pdf.document({
		contents: $contents,
		language: "en-AU",
		title: "Furniture drawings",
		page_templates: Templates({
			continuation: Pdf.page_template({
				footer: Pdf.region({ center: [mark], height: 16, start: [Pdf.furniture_text([Pdf.text("Continued")])] }),
				gap: 12,
				header: Pdf.region({ center: [Pdf.furniture_image(boxed)], end: [Pdf.furniture_image(stroke)], height: 20, start: [logo(40, 20)] }),
			}),
			first: Pdf.first_page_template({
				footer: Pdf.region({ center: [mark], end: [Pdf.furniture_text([page_of(64)])], height: 16 }),
				gap: 12,
				header: Pdf.region({ height: 48, start: [logo(140, 48)] }),
			}),
		}),
	})
}

## Bytes come from `Pdf.to_bytes_with`; work comes from one facade pipeline
## probe through fragments over the same normalized authoring.
## The packaged face and the Han fixture face in one ordered policy.
##
## The limits depend on the runtime case so the registration is not
## evaluated at compile time.
ordered_faces : U64 -> Try({ policy : Font.PolicyId, registry : Font.Registry }, Fixture.EvidenceError)
ordered_faces = |sections| {
	limits = if (sections > 0) Font.ValidationLimits.default else Font.ValidationLimits.make({ max_bytes: 0, max_cmap_mappings: 0, max_glyphs: 0, max_tables: 0 })
	latin = match Font.Registry.empty.register({ bytes: KernelBuiltInFont.bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: limits }) {
		Err(_) => return Err(EvidenceFailure)
		Ok(value) => value
	}
	cjk = match latin.registry.register({ bytes: cjk_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Hani")] }, limits: limits }) {
		Err(_) => return Err(EvidenceFailure)
		Ok(value) => value
	}
	configured = match cjk.registry.with_policy([latin.face, cjk.face]) {
		Err(_) => return Err(EvidenceFailure)
		Ok(value) => value
	}
	Ok({ policy: configured.policy, registry: configured.registry })
}

run_ordered : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_ordered = |sections| {
	ordered = ordered_faces(sections)?
	theme = { ..report_theme, font_selection: Policy(ordered.policy) }
	options = Pdf.Options.{ profile: Archive, theme: theme, fonts: RegisteredWith({ registry: ordered.registry, families: RocFont.families }) }
	document = report_with_header(sections, "Quarterly operations report · Q1 FY2027 · Office中")
	bytes = Pdf.to_bytes_with(document, options) ? |_| EvidenceFailure
	flow = KernelFacadePipeline.probe_ordered(Document.normalize(document), ordered, theme, page_size, pipeline_limits) ? |_| EvidenceFailure
	rejected = |running_title, feature| match Pdf.to_bytes_with(report_with_header(6, running_title), options) {
		Err(InvalidDocument({ diagnostics: [{ code: FontCoverageMissing, details: ["templates.continuation.header.start[0]"], feature: Feature(found), .. }], .. })) => if (found == feature) 1 else 0
		_ => 0
	}
	rejections = rejected("Report שלום", "text.unsupported_script") + rejected("Report 中文", "text.coverage_missing")
	if rejections != 2 {
		return Err(MissingRejection(rejections))
	}
	Ok({
		bytes,
		work: [
			flow.lines,
			flow.pages,
			flow.reference_passes,
			flow.field_resolutions,
			flow.furniture_items,
			flow.fragments,
			flow.final_runs - flow.fragments,
			rejections,
			bytes.len(),
		],
	})
}

evidence : Document, Theme, Pdf.Profile -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
evidence = |document, theme, profile| {
	bytes = Pdf.to_bytes_with(document, Pdf.Options.{ fonts: Families(RocFont.families), theme: theme, profile }) ? |_| EvidenceFailure
	font = KernelFont.inspect(KernelBuiltInFont.bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	flow = KernelFacadePipeline.probe(Document.normalize(document), font, theme, page_size, descriptor, pipeline_limits, FragmentsReady) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			flow.lines,
			flow.pages,
			flow.reference_passes,
			flow.field_resolutions,
			flow.furniture_items,
			flow.fragments,
			flow.final_runs - flow.fragments,
			bytes.len(),
		],
	})
}

page_size : Layout.Size
page_size = { height: Layout.Unit.from_raw(842000), width: Layout.Unit.from_raw(595000) }

descriptor : KernelPdfFont.Descriptor
descriptor = { flags: 32, italic_angle: 0, stem_v: 80 }

rejects : Document, Conformance.DiagnosticCode, Str, List(Str) -> U64
rejects = |document, expected_code, expected_feature, expected_paths| match Pdf.to_bytes_with(document, Pdf.Options.{ fonts: Families(RocFont.families), profile: Archive, theme: letter_theme }) {
	Err(InvalidDocument({ diagnostics: [{ code, details, feature: Feature(feature), location: Document, stage: AuthoringValidation, .. }], truncation: Complete, .. })) => if (code == expected_code and feature == expected_feature and details == expected_paths) 1 else 0
	_ => 0
}

## Each document differs from a valid templated letter in one template
## fact. Every rejection is transactional: a stable code, the template path
## of each participating source, and no bytes.
run_negatives : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_negatives = |context| {
	title = if (context == 0) "Template negatives" else "guarded"
	offset = context % 1
	body = [Pdf.paragraph("Body text.")]
	templated = |contents, templates| Pdf.document({
		contents,
		language: "en-AU",
		title,
		page_templates: Templates(templates),
	})
	header = |items| Pdf.region({ height: 16, start: items })
	simple = |first_header, next_header| {
		continuation: Pdf.page_template({ gap: 12, header: next_header }),
		first: Pdf.first_page_template({ gap: 12, header: first_header }),
	}
	text_header = header([Pdf.furniture_text([Pdf.text("Header")])])
	lead_of = |height, blocks| {
		continuation: Pdf.page_template({ gap: 12, header: text_header }),
		first: Pdf.first_page_template({ gap: 12, header: text_header, lead: Pdf.lead_region(Layout.Unit.points(height), blocks) }),
	}
	two_pages = [Pdf.paragraph("First page."), Pdf.page_break, Pdf.paragraph("Second page.")]
	ten_pages = List.repeat([Pdf.paragraph("A page."), Pdf.page_break], 9).join().append(Pdf.paragraph("The last page."))
	one_digit = header([Pdf.furniture_text([Pdf.reserved_width({ width: 8, align: End, contents: [Pdf.page_number(Decimal)] })])])
	long = Str.repeat("Northstar Cooperative Ltd ", 2 + offset)
	checks = [
		rejects(templated(body, lead_of(700, [Pdf.paragraph("Letterhead")])), LayoutConstraintViolated, "layout.template_body_space", ["templates.first"]),
		rejects(templated(body, lead_of(60, List.repeat(Pdf.paragraph("A letterhead line"), 12))), LayoutConstraintViolated, "layout.template_region_overflow", ["templates.first.lead"]),
		rejects(templated(two_pages, simple(text_header, Pdf.region({ end: [Pdf.furniture_text([Pdf.text(long)])], height: 16, start: [Pdf.furniture_text([Pdf.text("Northstar Cooperative Ltd · 21 September 2026")])] }))), LayoutConstraintViolated, "layout.template_region_overflow", ["templates.continuation.header"]),
		rejects(templated(ten_pages, simple(one_digit, one_digit)), LayoutConstraintViolated, "layout.field_overflow", ["templates.continuation.header.start[0].inlines[0].inlines[0]"]),
		rejects(templated(body, simple(Pdf.region({ height: 16 }), text_header)), LayoutConstraintViolated, "layout.template_region_empty", ["templates.first.header"]),
		rejects(templated(body, simple(header([Pdf.furniture_image(Scene.Drawing.empty)]), text_header)), InvalidRelationship, "layout.furniture_drawing", ["templates.first.header.start[0]"]),
		rejects(templated(body, simple(header([Pdf.furniture_text([Pdf.text("Header "), Pdf.emphasis([Pdf.text("styled")])])]), text_header)), LayoutConstraintViolated, "layout.furniture_inline", ["templates.first.header.start[0].inlines[1]"]),
		rejects(templated(body, simple(header([Pdf.furniture_text([])]), text_header)), InvalidRelationship, "semantics.inline_empty", ["templates.first.header.start[0]"]),
		rejects(templated(body, simple(Pdf.region({ height: 10, start: [Pdf.furniture_text([Pdf.text("Too tall")])] }), text_header)), LayoutConstraintViolated, "layout.template_region_overflow", ["templates.first.header.start"]),
		rejects(templated(body, { continuation: Pdf.page_template({ gap: -1, header: text_header }), first: Pdf.first_page_template({ gap: 12, header: text_header }) }), LayoutConstraintViolated, "layout.spacer_negative", ["templates.continuation.gap"]),
		rejects(templated([], simple(text_header, text_header)), LayoutConstraintViolated, "layout.template_body_empty", []),
		rejects(templated(body, lead_of(60, [Pdf.paragraph("Letterhead"), Pdf.page_break, Pdf.paragraph("More")])), LayoutConstraintViolated, "layout.page_break_position", ["templates.first.lead.contents[1]"]),
		rejects(Pdf.document({ contents: [Pdf.paragraph("Lead"), Pdf.rich_paragraph([Pdf.text("Page "), Pdf.page_number(Decimal)])], language: "en-AU", title }), FeatureUnavailable, "document.generated_reference", ["contents[1].inlines[1]"]),
	]
	passed = checks.sum()
	if passed != checks.len() {
		return Err(MissingRejection(passed))
	}
	carrier = Pdf.to_bytes_with(templated([Pdf.title("Template carrier"), Pdf.paragraph("A valid templated page.")], simple(text_header, text_header)), Pdf.Options.{ fonts: Families(RocFont.families), profile: Archive, theme: letter_theme }) ? |_| EvidenceFailure
	Ok({ bytes: carrier, work: [passed, carrier.len()] })
}

## A landscape report with a wide ledger table. The pipeline probe runs
## against the same landscape size the options select.
run_page_sizes : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_page_sizes = |context| {
	title = if (context == 0) "Landscape ledger" else "guarded"
	landscape = { height: Layout.Unit.from_raw(595000), width: Layout.Unit.from_raw(842000) }
	options = |size| Pdf.Options.{ fonts: Families(RocFont.families), profile: Archive, theme: report_theme, page_size: size }
	heading_cell = |value| Pdf.header_cell(Column, [Pdf.text(value)])
	var $rows = []
	var $index = 0
	while $index < 36 + context % 1 {
		$rows = $rows.append(ledger_row($index))
		$index = $index + 1
	}
	rows = $rows
	header = Pdf.region({ end: [Pdf.furniture_text([Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)])], height: 16, start: [Pdf.furniture_text([Pdf.text(title)])] })
	templates = {
		continuation: Pdf.page_template({ gap: 12, header }),
		first: Pdf.first_page_template({ gap: 12, header }),
	}
	document = Pdf.document({
		contents: [
			Pdf.title(title),
			Pdf.paragraph("A wide ledger lays out against the landscape body frame: 730 pt between the margins instead of 483 pt."),
			Pdf.table({
				body_rows: rows,
				caption: Pdf.caption("Settlement ledger"),
				columns: [{ align: Start, width: Content }, { align: Start, width: Content }, { align: Start, width: Share(1) }, { align: Start, width: Share(2) }, { align: End, width: Fixed(72) }, { align: End, width: Fixed(72) }, { align: End, width: Fixed(72) }, { align: Start, width: Content }],
				header_rows: [Pdf.row([heading_cell("Batch"), heading_cell("Date"), heading_cell("Depot"), heading_cell("Street"), heading_cell("Gross"), heading_cell("Fees"), heading_cell("Net"), heading_cell("Status")])],
			}),
		],
		language: "en-AU",
		title,
		page_templates: Templates(templates),
	})
	bytes = Pdf.to_bytes_with(document, options(A4Landscape)) ? |_| EvidenceFailure
	letter = Pdf.to_bytes_with(document, options(LetterLandscape)) ? |_| EvidenceFailure
	custom = Pdf.to_bytes_with(Pdf.document({ contents: [Pdf.title("Six by nine"), Pdf.paragraph("A custom 432 × 648 pt page.")], language: "en-AU", title }), options(Custom({ height: 648, width: 432 }))) ? |_| EvidenceFailure
	blank = Pdf.to_bytes_with(Pdf.document({ contents: [], language: "en-AU", title }), options(Custom({ height: 648, width: 432 }))) ? |_| EvidenceFailure
	rejects_size = |size, feature, paths| match Pdf.to_bytes_with(Pdf.document({ contents: [Pdf.paragraph("Body.")], language: "en-AU", title }), options(size)) {
		Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, details, feature: Feature(found), .. }], truncation: Complete, .. })) => if (found == feature and details == paths) 1 else 0
		_ => 0
	}
	custom_side = |width_raw, height_raw| Custom({ height: Layout.Unit.from_raw(height_raw), width: Layout.Unit.from_raw(width_raw) })
	checks = [
		rejects_size(custom_side(2000, 648000), "layout.page_size", ["options.page_size"]),
		rejects_size(custom_side(432000, 14401000), "layout.page_size", ["options.page_size"]),
		rejects_size(custom_side(432500, 648000), "layout.page_size", ["options.page_size"]),
		rejects_size(custom_side(-432000, 648000), "layout.page_size", ["options.page_size"]),
		rejects_size(custom_side(100000, 100000), "layout.page_margin", ["theme.page_margin", "options.page_size"]),
	]

	rejections = checks.sum()
	if rejections != checks.len() {
		return Err(MissingRejection(rejections))
	}
	font = KernelFont.inspect(KernelBuiltInFont.bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	flow = KernelFacadePipeline.probe(Document.normalize(document), font, report_theme, landscape, descriptor, pipeline_limits, FragmentsReady) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			flow.lines,
			flow.pages,
			flow.fragments,
			letter.len(),
			custom.len(),
			blank.len(),
			rejections,
			bytes.len(),
		],
	})
}

run_furniture_groups : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_furniture_groups = |context| {
	square = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 10, height: 10 }), color: Color.srgb8({ blue: 140, green: 70, red: 20 }) })
	mark = square.rectangle({ bounds: Layout.rect({ x: 12, y: 3, width: 18, height: 4 }), color: Color.srgb8({ blue: 40, green: 150, red: 230 }) }).image({ image: gray_mark, placement: Layout.rect({ x: 32, y: 0, width: 8, height: 10 }) })
	row = Scene.Drawing.empty.group({ offset: Layout.point({ x: 0, y: 0 }), drawing: mark }).group({ offset: Layout.point({ x: 48, y: 0 }), drawing: mark }).group({ offset: Layout.point({ x: 96, y: 0 }), drawing: mark })
	nested = Scene.Drawing.empty.group({ offset: Layout.point({ x: 4, y: 2 }), drawing: Scene.Drawing.empty.group({ offset: Layout.point({ x: 6, y: 0 }), drawing: mark }) })
	underline = Scene.Drawing.empty.group({ offset: Layout.point({ x: 0, y: 0 }), drawing: Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 483, height: 1 }), color: Color.srgb8({ blue: 140, green: 70, red: 20 }) }) })
	header = Pdf.region({ end: [Pdf.furniture_text([page_of(80)])], height: 20, start: [Pdf.furniture_image(row)], backdrop: Backdrop(underline) })
	footer = Pdf.region({ center: [Pdf.furniture_image(nested)], height: 16 })
	document = Pdf.document({
		contents: [Pdf.title("Reused marks"), body_paragraph(context), Pdf.page_break, body_paragraph(context + 1)],
		language: "en-AU",
		title: "Furniture groups",
		page_templates: Templates({
			continuation: Pdf.page_template({ footer, gap: 12, header }),
			first: Pdf.first_page_template({ footer, gap: 12, header }),
		}),
	})
	evidenced = evidence(document, report_theme, Archive)?
	var $deep = mark
	var $depth = 0
	while $depth < 9 {
		$deep = Scene.Drawing.empty.group({ offset: Layout.point({ x: 1, y: 0 }), drawing: $deep })
		$depth = $depth + 1
	}
	deep_header = Pdf.region({ height: 20, start: [Pdf.furniture_image($deep)] })
	rejected = rejects(
		Pdf.document({
			contents: [Pdf.paragraph("Body.")],
			language: "en-AU",
			title: "Deep groups",
			page_templates: Templates({ continuation: Pdf.page_template({ gap: 12, header: deep_header }), first: Pdf.first_page_template({ gap: 12, header: deep_header }) }),
		}),
		BudgetExceeded,
		"document.drawing_group_depth",
		["templates.first.header.start[0].commands[8]"],
	)
	if rejected != 1 {
		return Err(MissingRejection(rejected))
	}
	Ok({ bytes: evidenced.bytes, work: evidenced.work.append(rejected) })
}

backdrop_templates : Layout.Unit -> { continuation : Pdf.PageTemplate, first : Pdf.FirstPageTemplate }
backdrop_templates = |rule_width| {
	rule_mark = Scene.Drawing.empty.rectangle({ bounds: { origin: Layout.point({ x: 0, y: 0 }), size: { height: Layout.Unit.from_raw(750), width: rule_width } }, color: Color.srgb8({ blue: 110, green: 60, red: 20 }) })
	band = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 483, height: 20 }), color: Color.srgb8({ blue: 245, green: 238, red: 232 }) })
	header = Pdf.region({ end: [Pdf.furniture_text([page_of(80)])], height: 20, start: [Pdf.furniture_text([Pdf.text("Quarterly operations report")])], backdrop: Backdrop(rule_mark) })
	footer = Pdf.region({ center: [Pdf.furniture_text([Pdf.text("Harbour & Finch Pty Ltd · Confidential")])], height: 20, backdrop: Backdrop(band) })
	{
		continuation: Pdf.page_template({ footer, gap: 12, header }),
		first: Pdf.first_page_template({ footer, gap: 12, header: Pdf.region({ height: 6, backdrop: Backdrop(rule_mark) }) }),
	}
}

run_backdrops : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_backdrops = |pages| {
	var $contents = [Pdf.title("Quarterly operations report")]
	var $page = 0
	while $page < pages {
		if $page > 0 {
			$contents = $contents.append(Pdf.page_break)
		}
		$contents = $contents.append(body_paragraph($page))
		$page = $page + 1
	}
	document = Pdf.document({
		contents: $contents,
		language: "en-AU",
		title: "Backdrops (${pages.to_str()} pages)",
		page_templates: Templates(backdrop_templates(483)),
	})
	evidenced = evidence(document, report_theme, Archive)?
	body = [Pdf.paragraph("Body.")]
	templated = |templates| Pdf.document({
		contents: body,
		language: "en-AU",
		title: "Backdrop negatives",
		page_templates: Templates(templates),
	})
	header_props : Pdf.RegionProps
	header_props = { height: 16, start: [Pdf.furniture_text([Pdf.text("Header")])] }
	text_header = Pdf.region(header_props)
	simple = |first_header| {
		continuation: Pdf.page_template({ gap: 12, header: text_header }),
		first: Pdf.first_page_template({ gap: 12, header: first_header }),
	}
	tall = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 100, height: 30 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	checks = [
		rejects(templated(simple(Pdf.region({ ..header_props, backdrop: Backdrop(tall) }))), LayoutConstraintViolated, "layout.template_region_overflow", ["templates.first.header.backdrop"]),
		rejects(templated(backdrop_templates(Layout.Unit.points(452 + (pages % 1).to_i64_wrap()))), LayoutConstraintViolated, "layout.template_region_overflow", ["templates.first.header.backdrop"]),
		rejects(templated(simple(Pdf.region({ height: 0, backdrop: Backdrop(tall) }))), LayoutConstraintViolated, "layout.template_region_empty", ["templates.first.header"]),
	]
	rejections = checks.sum()
	if rejections != checks.len() {
		return Err(MissingRejection(rejections))
	}
	Ok({ bytes: evidenced.bytes, work: evidenced.work.append(rejections) })
}

## Header text over a bottom rule and footer text under a top rule, with
## the given slot insets.
inset_templates : Layout.Unit, Layout.Unit -> { continuation : Pdf.PageTemplate, first : Pdf.FirstPageTemplate }
inset_templates = |header_inset, footer_inset| {
	edge_rule = |y| Scene.Drawing.empty.rectangle({ bounds: { origin: Layout.point({ x: 0, y: y }), size: { height: Layout.Unit.from_raw(750), width: 483 } }, color: Color.srgb8({ blue: 110, green: 60, red: 20 }) })
	header = Pdf.region({ end: [Pdf.furniture_text([page_of(80)])], height: 24, start: [Pdf.furniture_text([Pdf.text("Quarterly operations report")])], backdrop: Backdrop(edge_rule(0)), slot_inset: header_inset })
	footer = Pdf.region({ center: [Pdf.furniture_text([Pdf.text("Harbour & Finch Pty Ltd · Confidential")])], height: 24, backdrop: Backdrop(edge_rule(23)), slot_inset: footer_inset })
	{
		continuation: Pdf.page_template({ footer, gap: 12, header }),
		first: Pdf.first_page_template({ footer, gap: 12, header }),
	}
}

## The resolved furniture plan of a two-page document under `templates`.
inset_plan : Document, Theme -> Try(KernelFacadeFurniture.Plan, Fixture.EvidenceError)
inset_plan = |document, theme| {
	font = KernelFont.inspect(KernelBuiltInFont.bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	static = KernelFacadeFurniture.Static.build(Document.normalize(document), theme, page_size) ? |_| EvidenceFailure
	shape = KernelShape.Limits.make({ max_clusters: 1000000, max_glyphs: 1000000, max_scalars: 1000000, max_source_bytes: 1000000 })
	sources = KernelFacadeSources.Limits.make({ max_hash_probes: 4000000, max_inputs: 1000000, max_source_bytes: 1000000, max_source_scalars: 1000000, max_table_slots: 2097152, max_unique_sources: 1000000, unicode: { max_graphemes: 1000000, max_line_boundaries: 1000001, max_scalars: 1000000, max_script_runs: 2048 } })
	KernelFacadeFurniture.Plan.resolve(static, 2, SingleFace(font), Language("en-AU"), 0, KernelFacadeFurniture.Limits.make({ max_inputs: 1000000, max_items: 4096, max_pieces: 1000000, shape, sources })).map_err(|_| EvidenceFailure)
}

run_slot_inset : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_slot_inset = |context| {
	inset_document = |templates| Pdf.document({
		contents: [Pdf.title("Quarterly operations report"), body_paragraph(context), Pdf.page_break, body_paragraph(context + 1)],
		language: "en-AU",
		title: "Slot insets",
		page_templates: Templates(templates),
	})
	document = inset_document(inset_templates(3, 4))
	evidenced = evidence(document, report_theme, Archive)?
	inset = inset_plan(document, report_theme)?
	plain = inset_plan(inset_document(inset_templates(0, 0)), report_theme)?
	inset_pieces = KernelFacadeFurniture.Plan.pieces(inset)
	plain_pieces = KernelFacadeFurniture.Plan.pieces(plain)
	if inset_pieces.len() != plain_pieces.len() or inset_pieces.is_empty() {
		return Err(EvidenceFailure)
	}
	var $moved = 0
	var $index = 0
	while $index < inset_pieces.len() {
		after = list_at(inset_pieces, $index)
		before = list_at(plain_pieces, $index)
		shift = after.origin.y.raw() - before.origin.y.raw()
		expected = match after.band {
			Above => 3000
			Below => -4000
		}
		if shift != expected or after.origin.x != before.origin.x {
			return Err(EvidenceFailure)
		}
		$moved = $moved + 1
		$index = $index + 1
	}
	origins = |plan| KernelFacadeFurniture.Plan.drawing_paints(plan).map(|paint| (paint.origin.x.raw(), paint.origin.y.raw(), paint.page))
	if origins(inset) != origins(plain) {
		return Err(EvidenceFailure)
	}
	body = [Pdf.paragraph("Body.")]
	templated = |header| Pdf.document({
		contents: body,
		language: "en-AU",
		title: "Inset negatives",
		page_templates: Templates({ continuation: Pdf.page_template({ gap: 12, header }), first: Pdf.first_page_template({ gap: 12, header }) }),
	})
	header_props : Pdf.RegionProps
	header_props = { height: 16, start: [Pdf.furniture_text([Pdf.text("Header")])] }
	checks = [
		rejects(templated(Pdf.region({ ..header_props, slot_inset: 6 })), LayoutConstraintViolated, "layout.template_region_overflow", ["templates.first.header.start"]),
		rejects(templated(Pdf.region({ ..header_props, slot_inset: -1 })), LayoutConstraintViolated, "layout.spacer_negative", ["templates.first.header.inset"]),
		rejects(templated(Pdf.region({ height: 0, slot_inset: 2 })), LayoutConstraintViolated, "layout.template_region_empty", ["templates.first.header"]),
	]
	rejections = checks.sum()
	if rejections != checks.len() {
		return Err(MissingRejection(rejections))
	}
	Ok({ bytes: evidenced.bytes, work: evidenced.work.append($moved).append(rejections) })
}

ledger_row : U64 -> Pdf.Row
ledger_row = |index| {
	n = (index + 1).to_str()
	day = (index % 28 + 1).to_str()
	cell = |value| Pdf.cell([Pdf.text(value)])
	Pdf.row([Pdf.header_cell(Row, [Pdf.text("Batch ${n}")]), cell("2026-09-${if (day.count_utf8_bytes() == 1) "0${day}" else day}"), cell("Hobart"), cell("${n} Kestrel Parade"), cell("${n}4.20"), cell("${n}1.75"), cell("${n}2.45"), cell("Settled")])
}

## The facade's standard pipeline limits (package/Pdf.roc).
pipeline_limits : KernelFacadePipeline.Limits
pipeline_limits = KernelFacadePipeline.Limits.make({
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
})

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

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => crash "page-template evidence index escaped"
}

## Independent furniture typography, including a face never used by body text.
run_typography : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_typography = |pages| {
	if pages == 0 or pages > 100 {
		return Err(InvalidScale)
	}
	limits = Font.ValidationLimits.default
	body = Font.Registry.empty.register({ bytes: KernelBuiltInFont.bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: limits }) ? |_| EvidenceFailure
	mono = body.registry.register({ bytes: mono_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: limits }) ? |_| EvidenceFailure
	quiet = Color.srgb8({ red: 80, green: 80, blue: 80 })
	theme : Theme
	theme = { body: { size: 11, leading: 15 }, furniture: Own({ face: Face(mono.face), size: 8, leading: 10, color: quiet }) }
	make = |height, width| {
		header = Pdf.region({ height, start: [Pdf.furniture_text([Pdf.text("Quiet running header")])] })
		footer = Pdf.region({ height, end: [Pdf.furniture_text([Pdf.reserved_width({ width: width, align: End, contents: [Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)] })])] })
		var $contents = []
		var $page = 0
		while $page < pages {
			if $page > 0 {
				$contents = $contents.append(Pdf.page_break)
			}
			$contents = $contents.append(Pdf.paragraph("Body remains eleven points."))
			$page = $page + 1
		}
		Pdf.document({ contents: $contents, language: "en-AU", title: "Independent furniture typography", page_templates: Templates({ first: Pdf.first_page_template({ header, footer }), continuation: Pdf.page_template({ header, footer }) }) })
	}
	options = Pdf.Options.{ profile: Archive, theme, fonts: RegisteredWith({ registry: mono.registry, families: RocFont.families }) }
	document = make(10, 70)
	bytes = Pdf.to_bytes_with(document, options) ? |_| EvidenceFailure
	body_font = mono.registry.prepared_face(body.face) ? |_| EvidenceFailure
	mono_font = mono.registry.prepared_face(mono.face) ? |_| EvidenceFailure
	styled = { faces: [body.face, mono.face], fonts: [body_font, mono_font], inline_faces: [], face_indexes: [], roles: { code: Inherited, emphasis: Inherited, quote: Inherited, strong: Inherited } }
	probe_theme = { ..theme, furniture: Own({ face: Face(mono.face), size: 8, leading: 10 }) }
	pipeline = KernelFacadePipeline.Plan.build_styled_with_facts(Document.normalize(document), styled, probe_theme, page_size, descriptor, NoDocumentFacts, pipeline_limits) ? |_| EvidenceFailure
	flow = KernelFacadePipeline.Plan.work(pipeline)
	reject = |doc, opts, feature| match Pdf.to_bytes_with(doc, opts) {
		Err(InvalidDocument({ diagnostics: [{ feature: Feature(found), .. }], .. })) => if (found == feature) 1 else 0
		_ => 0
	}
	rejections = reject(make(9, 70), options, "layout.template_region_overflow") + reject(make(10, 1), options, "layout.field_overflow") + reject(document, { ..options, theme: { ..theme, furniture: Own({ size: 8, leading: 7 }) } }, "text.furniture_style")
	if rejections != 3 {
		return Err(MissingRejection(rejections))
	}
	Ok({ bytes, work: [flow.lines, flow.pages, flow.reference_passes, flow.field_resolutions, flow.furniture_items, flow.fragments, flow.final_runs - flow.fragments, rejections, bytes.len()] })
}

## Chapter scopes keep their own exact frames and resolve repeated labels
## only after final placement. The report proves scope identities, not headings.
chapter_evidence : U64, U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
chapter_evidence = |count, mode| {
	if count == 0 or count > 20 or mode > 2 {
		return Err(InvalidScale)
	}
	footer = Pdf.region({ height: 18, end: [Pdf.furniture_text([Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)])] })
	header = Pdf.region({ height: 44, start: [Pdf.furniture_text([Pdf.reserved_width({ width: 400, align: Start, contents: [Pdf.running_label] })])] })
	opening = Pdf.page_template({ footer, gap: 10 })
	continuation = Pdf.page_template({ footer, gap: 10, header })
	var $contents = if (mode == 1) [] else [Pdf.paragraph("Front matter belongs to the document.")]
	var $chapter = 0
	while $chapter < count {
		number = $chapter + 1
		label = "Chapter ${number.to_str()} · Café"
		var $body = [Pdf.heading(1, "Chapter ${number.to_str()}")]
		var $paragraph = 0
		while $paragraph < 20 {
			$body = $body.append(Pdf.paragraph("Chapter ${number.to_str()} paragraph ${($paragraph + 1).to_str()}. ${Str.repeat("The body keeps its authored order while chapter furniture changes only at committed full-page boundaries. ", 2)}"))
			$paragraph = $paragraph + 1
		}
		$contents = $contents.append(Pdf.page_scope({ page_templates: Templates({ opening, continuation }), running_label: if (mode == 2) Reset else Label(label) }, $body))
		$chapter = $chapter + 1
	}
	$contents = $contents.append(Pdf.paragraph("Unscoped ending resets the chapter label."))
	doc = Pdf.document({ contents: $contents, language: "en-AU", title: "Chapter scope evidence", page_templates: if (mode == 1) NoTemplates else Templates({ first: Pdf.first_page_template({ footer, gap: 10, lead: Pdf.lead_region(40, [Pdf.paragraph("Semantic document lead")]) }), continuation: Pdf.page_template({ footer, gap: 10, header }) }) })
	reported = Pdf.prepare_with_report(doc, { options: { fonts: Families(RocFont.families), profile: Archive, theme: report_theme } }) ? |error| crash Str.inspect(error)
	var $scopes = 0
	var $openings = 0
	for outcome in reported.report.facts.outcomes {
		match outcome {
			PageScopeApplied({ page: _, path: _, part, running_label: _ }) => {
				$scopes = $scopes + 1
				if part == Opening {
					$openings = $openings + 1
				}
			}
			_ => {}
		}
	}
	if $openings != count or $scopes <= count {
		crash "unexpected scope facts ${$openings.to_str()} / ${$scopes.to_str()}"
	}
	result = evidence(doc, report_theme, if (mode == 0) AccessibleArchive else Archive)?
	font = KernelFont.inspect(KernelBuiltInFont.bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	flow = KernelFacadePipeline.probe(Document.normalize(doc), font, report_theme, page_size, descriptor, pipeline_limits, FragmentsReady) ? |_| EvidenceFailure
	Ok({ bytes: result.bytes, work: result.work.append($scopes).append($openings).append(flow.scope_visits).append(flow.template_region_visits) })
}

run_chapter_negatives : U64 -> Try({ bytes : List(U8), work : List(U64) }, Fixture.EvidenceError)
run_chapter_negatives = |context| {
	paragraph = Pdf.paragraph("A scoped body paragraph.")
	document = |contents| Pdf.document({ contents, language: "en-AU", title: if (context == 0) "Scope rejections" else "Guard" })
	scope = |contents| Pdf.page_scope({}, contents)
	reject = |doc, feature, paths| rejects(doc, InvalidRelationship, feature, paths)
	bad_header = Pdf.region({ height: 740, start: [Pdf.furniture_text([Pdf.text("Impossible")])] })
	bad_template = Pdf.page_template({ header: bad_header, gap: 20 })
	checks = [
		reject(document([paragraph, scope([])]), "layout.page_scope", ["contents[1]"]),
		reject(document([scope([scope([paragraph])])]), "layout.page_scope", ["contents[0].contents[0]"]),
		reject(document([Pdf.numbered_list({ start: 1, style: Decimal }, [Pdf.list_item([paragraph, scope([paragraph])])])]), "layout.page_scope", ["contents[0].items[0].contents[1]"]),
		rejects(document([Pdf.page_scope({ page_templates: Templates({ opening: bad_template, continuation: Pdf.page_template({}) }) }, [paragraph])]), LayoutConstraintViolated, "layout.template_body_space", ["contents[0].page_templates.opening"]),
		rejects(document([Pdf.keep_with_next(Required, paragraph), scope([paragraph])]), LayoutConstraintViolated, "layout.keep_conflict", ["contents[0]", "contents[1]"]),
		rejects(document([scope([Pdf.keep_with_next(Required, paragraph)]), paragraph]), LayoutConstraintViolated, "layout.keep_conflict", ["contents[0].contents[0]", "contents[0]"]),
	]
	var $passed = 0
	for check in checks {
		$passed = $passed + check
	}
	if $passed != checks.len() {
		crash "chapter rejections ${$passed.to_str()} / ${checks.len().to_str()} ${Str.inspect(checks)}"
	}
	result = evidence(document([paragraph]), letter_theme, Archive)?
	Ok({ bytes: result.bytes, work: result.work.append($passed) })
}
