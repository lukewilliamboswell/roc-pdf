app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pdf.Color
import pdf.Pdf
import pdf.Theme
import pdf.RocFont
import pf.OsStr
import pf.Path
import pf.Stdout

## Body text at 11/15 pt and quiet running furniture at 8/10 pt.
main! : List(OsStr) => Try({}, _)
main! = |_args| {
	options : Pdf.Options
	options = { fonts: Families(RocFont.families), theme: theme }
	bytes = Pdf.to_bytes_with(document, options) ? PdfFailed
	output : Path
	output = "furniture-typography.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote furniture-typography.pdf") ? OutputFailed
	Ok({})
}

theme : Theme
theme = { body: { size: 11, leading: 15 }, furniture: Own({ size: 8, leading: 10, color: Color.srgb8({ red: 80, green: 80, blue: 80 }) }) }

header = Pdf.region({ height: 10, start: [Pdf.furniture_text([Pdf.text("Operations manual")])] })

footer = Pdf.region({ height: 10, end: [Pdf.furniture_text([Pdf.reserved_width({ width: 70, align: End, contents: [Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)] })])] })

document = Pdf.document({ title: "Independent furniture typography", language: "en", contents: [Pdf.paragraph("Body text uses eleven points with fifteen-point leading."), Pdf.page_break, Pdf.paragraph("The running furniture repeats with its own typography.")], page_templates: Templates({ first: Pdf.first_page_template({ header, footer }), continuation: Pdf.page_template({ header, footer }) }) })
