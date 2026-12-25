app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "../platform/main.roc",
}

import pdf.Document
import pdf.Pdf
import pdf.RocFont

## The public compact builder chains through its nested opaque Builder type.
expect {
	builder : Document.Builder
	builder = Document.builder({ language: "en-AU", title: "Quarterly report" })
		.add_title("Quarterly report")
		.add_heading({ level: 1, text: "Summary" })
		.add_paragraph("Typed contract")
		.add_bullets(["Dense block descriptors", "Single-owned text"])

	builder.stats() == { blocks: 4, text_sources: 5 }
}

has_heading_error : Document -> Bool
has_heading_error = |document| match Pdf.to_bytes_with(document, { fonts: Families(RocFont.families), profile: Standard }) {
	Err(InvalidDocument({ diagnostics: [{ feature: Feature("semantics.heading_level"), details: ["contents[0]"], .. }], .. })) => True
	_ => False
}

## The builder and direct document reject heading level nine at the same path.
expect {
	metadata = { language: "en-AU", title: "Quarterly report" }
	heading = { level: 9, name: "section", text: "Section" }
	compact = Document.builder(metadata).add_destination_heading(heading).finish()
	direct = Pdf.document({ language: metadata.language, title: metadata.title, contents: [Pdf.destination_heading(heading)] })
	has_heading_error(compact) and has_heading_error(direct)
}

main! : List(Str) => { bytes : List(U8), work : List(U64) }
main! = |_args| { bytes: [], work: [] }
