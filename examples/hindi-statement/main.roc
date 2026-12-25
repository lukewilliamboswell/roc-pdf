app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.29.0/9WyaGWRAjfxQYBS6Q1BkXR3F1mauDvLUzQDaQmLVAWWC.tar.zst",
}

import Statement
import pf.OsStr
import pf.Path
import pf.Stdout
import pdf.Pdf

main! : List(OsStr) => Try({}, _)
main! = |_args| {
	options = Statement.options({})?
	document = Statement.document({})
	bytes = Pdf.to_bytes_with(document, options) ? StatementRejected
	output : Path
	output = "hindi-statement.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote hindi-statement.pdf") ? OutputFailed
	Ok({})
}
