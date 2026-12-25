app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "../platform/main.roc",
}

import pdf.Conformance
import pdf.Document
import pdf.Font
import pdf.Pdf
import pdf.RocFont

main! : List(Str) => { bytes : List(U8), work : List(U64) }
main! = |_args| { bytes: [], work: [] }

Fault : { code : Conformance.DiagnosticCode, feature : Str, path : Str }

has_fault : Try(a, Pdf.Error), Fault -> Bool
has_fault = |result, expected| match result {
	Err(InvalidDocument({ diagnostics: [{ code, stage: AuthoringValidation, feature: Feature(feature), details: [path], .. }], truncation: Complete, .. })) =>
		{ code, feature, path } == expected
	_ => False
}

is_rejected : Document, { fault : Fault, options : Pdf.Options } -> Bool
is_rejected = |document, { fault, options }|
	has_fault(Pdf.prepare(document, options), fault)
		and has_fault(Pdf.prepare_with_report(document, { options: options }), fault)
		and has_fault(Pdf.to_bytes_with(document, options), fault)
		and has_fault(Pdf.to_chunks_with(document, options), fault)

make_document : List(Document.Block) -> Document
make_document = |contents| Pdf.document({ title: "T", language: "en-AU", contents })

## Layout directives alone report their authored location under default and ArabicLatin shaping.
expect {
	latin = Font.Registry.empty.register({ bytes: RocFont.inter_regular.bytes(), registration: { provision: BuiltIn, scripts: ["Latn"] }, limits: Font.ValidationLimits.default })?
	selected = latin.registry.with_policy([latin.face])?
	ordered = Pdf.Options.{ fonts: RegisteredWith({ registry: selected.registry, families: RocFont.families }), theme: { international_text: ArabicLatin, font_selection: Policy(selected.policy) } }
	_ = Pdf.prepare(make_document([Pdf.paragraph("Hello")]), ordered)?
	cases = [
		{ block: Pdf.page_break, code: LayoutConstraintViolated, feature: "layout.page_break_position" },
		{ block: Pdf.page_scope({}, []), code: InvalidRelationship, feature: "layout.page_scope" },
		{ block: Pdf.spacer(0), code: LayoutConstraintViolated, feature: "layout.spacer_position" },
		{ block: Pdf.spacer(12), code: LayoutConstraintViolated, feature: "layout.spacer_position" },
		{ block: Pdf.spacer(-1), code: LayoutConstraintViolated, feature: "layout.spacer_negative" },
	]
	[Pdf.Options.{ fonts: Families(RocFont.families) }, ordered].all(
		|options| cases.all(
			|{ block, code, feature }| is_rejected(make_document([block]), { fault: { code, feature, path: "contents[0]" }, options }),
		),
	)
}

## Blank Archive pages remain valid and a spacer at the top of a populated page is suppressed.
expect {
	blank = Pdf.to_bytes_with(make_document([]), { fonts: Families(RocFont.families), profile: Archive })?
	ordinary = Pdf.to_bytes(make_document([Pdf.paragraph("Body")]), Families(RocFont.families))?
	spaced = Pdf.to_bytes(make_document([Pdf.spacer(12), Pdf.paragraph("Body")]), Families(RocFont.families))?
	!blank.is_empty() and ordinary == spaced
}

## Missing plain text stays located inside its parent, including noninitial list items and entries.
expect {
	cases = [
		{ block: Pdf.title(""), feature: "semantics.block_text_empty", suffix: "" },
		{ block: Pdf.heading(1, ""), feature: "semantics.block_text_empty", suffix: "" },
		{ block: Pdf.paragraph(""), feature: "semantics.block_text_empty", suffix: "" },
		{ block: Pdf.destination_heading({ level: 1, name: "title", text: "" }), feature: "semantics.block_text_empty", suffix: "" },
		{ block: Pdf.destination_paragraph({ name: "intro", text: "" }), feature: "semantics.block_text_empty", suffix: "" },
		{ block: Pdf.bullets(["First", ""]), feature: "semantics.list_item_empty", suffix: ".items[1]" },
		{ block: Pdf.bibliography([{ target: "", text: "" }]), feature: "bibliography.entry", suffix: ".entries[0]" },
		{ block: Pdf.bibliography([{ target: "one", text: "First" }, { target: "two", text: "  " }]), feature: "bibliography.entry", suffix: ".entries[1]" },
	]
	cases.all(
		|{ block, feature, suffix }| {
			doc = make_document([Pdf.section([Pdf.bullets(["First", "Second"]), block])])
			is_rejected(doc, { fault: { code: InvalidRelationship, feature, path: "contents[0].contents[1]${suffix}" }, options: { fonts: Families(RocFont.families) } })
		},
	)
}

## Both authoring APIs locate an empty list before a populated list, including after a multi-item list.
expect {
	starter = Document.builder({ title: "T", language: "en-AU" })
	first = { code: InvalidRelationship, feature: "semantics.list_empty", path: "contents[0]" }
	second = { ..first, path: "contents[1]" }
	empty = Pdf.bullets([])
	populated = Pdf.bullets(["First", "Second"])
	[
		{ doc: make_document([empty, populated]), fault: first },
		{ doc: starter.add_bullets([]).add_bullets(["Heading"]).finish(), fault: first },
		{ doc: make_document([populated, empty]), fault: second },
		{ doc: starter.add_bullets(["First", "Second"]).add_bullets([]).finish(), fault: second },
	].all(|{ doc, fault }| is_rejected(doc, { fault, options: { fonts: Families(RocFont.families) } }))
}
