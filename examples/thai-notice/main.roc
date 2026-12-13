app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import Notice
import pf.OsStr
import pf.Path
import pf.Stdout
import pdf.Pdf

main! : List(OsStr) => Try({}, _)
main! = |_args| {
	options = Notice.options({})?
	document = Notice.document({})
	bytes = Pdf.to_bytes_with(document, options) ? NoticeRejected
	output : Path
	output = "thai-notice.pdf"
	output.write_bytes!(bytes) ? WriteFailed
	Stdout.line!("Wrote thai-notice.pdf") ? OutputFailed
	Ok({})
}
