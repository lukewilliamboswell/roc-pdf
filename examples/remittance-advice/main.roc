app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import pdf.Pdf
import pf.OsStr
import pf.Path
import pf.Stdout
import Remittance

main! : List(OsStr) => Try({}, _)
main! = |_args| {
	bytes = Pdf.to_bytes(Remittance.document(2)) ? PdfFailed
	output : Path
	output = "remittance-advice.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote remittance-advice.pdf") ? OutputFailed
	Ok({})
}
