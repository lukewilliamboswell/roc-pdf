app [target] {
	pdf: "../package/all.roc",
	star: platform "../../roc-fuzz/platform/main.roc",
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
