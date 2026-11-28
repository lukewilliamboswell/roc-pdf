app [target] {
	star: platform "../../roc-fuzz/platform/main.roc",
	pdf: "../package/all.roc",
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
