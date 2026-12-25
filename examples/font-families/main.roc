app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.OsStr
import pf.Path
import pf.Stdout
import pdf.Pdf
import pdf.RocFont

## Keep a licence for every family the example distributes.
expect !RocFont.licenses.sans.is_empty() and !RocFont.licenses.serif.is_empty() and !RocFont.licenses.mono.is_empty()

## Named families select exact static faces without loading files or a registry.
main! : List(OsStr) => Try({}, _)
main! = |_args| {
	options : Pdf.Options
	options = {
		fonts: Families(RocFont.families),
		theme: {
			family: Named(Sans),
			latin_shaping: InterLatin,
			inline: {
				code: { font: Family(Named(Mono)) },
				quote: { font: Family(Named(Serif)) },
			},
		},
	}
	document = Pdf.document({
		title: "Built-in font families",
		language: "en-AU",
		contents: [
			Pdf.title("Built-in font families"),
			Pdf.paragraph("Inter body text supports the Command shortcut ⌘K."),
			Pdf.heading(2, "Inter Regular shaping specimen"),
			Pdf.paragraph("AV"),
			Pdf.paragraph("Proposed -> Decided"),
			Pdf.paragraph("Proposed → Decided"),
			Pdf.rich_paragraph([
				Pdf.strong([Pdf.text("Genuine bold. ")]),
				Pdf.emphasis([Pdf.text("Genuine italic. ")]),
				Pdf.strong([Pdf.emphasis([Pdf.text("Genuine bold italic.")])]),
			]),
			Pdf.heading(2, "Explicit serif quotation"),
			Pdf.rich_paragraph([
				Pdf.quote([
					Pdf.text("Merriweather regular. "),
					Pdf.strong([Pdf.text("Serif bold. ")]),
					Pdf.emphasis([Pdf.text("Serif italic. ")]),
					Pdf.emphasis([Pdf.strong([Pdf.text("Serif bold italic.")])]),
				]),
			]),
			Pdf.heading(2, "Code uses its selected family"),
			Pdf.rich_paragraph([
				Pdf.code("Fira Code ⌘K"),
				Pdf.text(" and "),
				Pdf.strong([Pdf.code("genuine mono bold")]),
			]),
			Pdf.source_block({ face: Named({ family: Mono, style: Regular }), text: "shortcut = \"⌘K\"\nanswer = 42" }),
			Pdf.paragraph("Unavailable styles and characters reject before PDF bytes. Merriweather has no Command symbol; Fira Code has no genuine italic face."),
		],
	})
	bytes = Pdf.to_bytes_with(document, options) ? PdfFailed
	output : Path
	output = "font-families.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote font-families.pdf") ? OutputFailed
	Ok({})
}
