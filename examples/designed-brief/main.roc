app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pf.OsStr
import pf.Path
import pf.Stdout
import pdf.Pdf
import pdf.RocFont
import Brief

main! : List(OsStr) => Try({}, _)
main! = |_args| {
	bytes = Pdf.to_bytes_with(Brief.document(1), { fonts: Families(RocFont.families), theme: Brief.theme, wtpdf: DeclareAccessibility }) ? PdfFailed
	output : Path
	output = "designed-brief.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote designed-brief.pdf") ? OutputFailed
	Ok({})
}
