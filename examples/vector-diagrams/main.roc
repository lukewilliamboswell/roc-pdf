app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import Diagram
import pdf.Font
import pdf.Pdf
import pf.OsStr
import pf.Path
import pf.Stdout

## PDF generation consumes prepared Roc data and exact font bytes only.
main! : List(OsStr) => Try({}, _)
main! = |_args| {
	options = Diagram.options(Font.ValidationLimits.default) ? FontRejected
	bytes = Pdf.to_bytes_with(Diagram.document(1), options) ? PdfFailed
	output : Path
	output = "vector-diagrams.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote vector-diagrams.pdf") ? OutputFailed
	Ok({})
}
