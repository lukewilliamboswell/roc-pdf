app [target] {
	deflate: "https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst",
	pdf: "../package/all.roc",
	star: platform "../../roc-fuzz/platform/main.roc",
}

import star.Fuzz
import star.Star
import FootnoteProperty

target = Star.suite([FootnoteProperty.target])
