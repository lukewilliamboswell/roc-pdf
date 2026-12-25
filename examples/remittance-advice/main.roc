app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import pdf.Pdf
import pdf.RocFont
import pf.OsStr
import pf.Path
import pf.Stdout
import Remittance

main! : List(OsStr) => Try({}, _)
main! = |_args| {
	bytes = Pdf.to_bytes(Remittance.document(2), Families(RocFont.families)) ? PdfFailed
	output : Path
	output = "remittance-advice.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote remittance-advice.pdf") ? OutputFailed
	Ok({})
}
