app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import Invoice
import pf.OsStr
import pf.Path
import pf.Stdout
import pdf.Pdf

main! : List(OsStr) => Try({}, _)
main! = |_args| {
	options = Invoice.options({})?
	document = Invoice.document({})
	bytes = Pdf.to_bytes_with(document, options) ? InvoiceRejected
	output : Path
	output = "bilingual-invoice.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote bilingual-invoice.pdf") ? OutputFailed
	Ok({})
}
