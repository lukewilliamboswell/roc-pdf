app [target] {
	pdf: "../package/all.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.9.0-rc1/47WEERg4Tv2vSQ2YZhenqkxy2TEE38sJpfUkX1UgsRR8.tar.zst",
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
