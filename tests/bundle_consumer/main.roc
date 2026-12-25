app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "../platform/main.roc",
}

import pdf.Pdf
import pdf.RocFont

facade_document = Pdf.document({
	contents: [Pdf.paragraph("Café PDF generation in pure Roc.")],
	language: "en-AU",
	title: "text-layout public facade output",
})

## The bundled Pdf import emits a PDF 2.0 paragraph with accented text.
expect {
	bytes = Pdf.to_bytes(facade_document, Families(RocFont.families))?
	bytes.sublist({ start: 0, len: 9 }) == Str.to_utf8("%PDF-2.0\n") and bytes.len() > 667
}

## A standalone footnote returns FeatureUnavailable before emission.
expect {
	document = Pdf.document({
		contents: [Pdf.footnote("Not implemented")],
		language: "en-AU",
		title: "Atomic negative",
	})

	match Pdf.to_bytes(document, Families(RocFont.families)) {
		Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, .. }], .. })) => True
		_ => False
	}
}

main! : List(Str) => { bytes : List(U8), work : List(U64) }
main! = |args| {
	title = if list_at(args, 1) == "0" {
		"text-layout public facade output"
	} else {
		crash "text-layout public facade runtime guard is invalid"
	}
	document = Pdf.document({
		contents: [Pdf.paragraph("Café PDF generation in pure Roc.")],
		language: "en-AU",
		title,
	})
	bytes = Pdf.to_bytes(document, Families(RocFont.families)) ?? crash "bundle consumer failed to emit a PDF"

	{ bytes, work: [bytes.len()] }
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Err(OutOfBounds) => crash "text-layout public facade argument missing"
	Ok(value) => value
}
