app [target] {
	pdf: "../package/all.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.10.0/HvZo5etN2kJru2755g1baLos2sRtLGWk4YAsX8k6Lokp.tar.zst",
}

import star.Fuzz
import star.Star
import FontInspectorMutation
import FontInspectorRepair
import FontSubsetRoundtrip

target = Star.suite([
	FontInspectorMutation.target,
	FontInspectorRepair.target,
	FontSubsetRoundtrip.target,
])
