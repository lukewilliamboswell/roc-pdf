## Dense slots for the named families in `Font.Families`. The slot order fixes
## the order in which demanded faces join the registry, and so the PDF bytes.
KernelFontSlots :: [].{

	## Three families with four styles each.
	count : U64
	count = 12

	Selection : { family : [Sans, Serif, Mono], style : [Regular, Bold, Italic, BoldItalic] }

	index : Selection -> U64
	index = |{ family, style }| {
		first = match family {
			Sans => 0
			Serif => 4
			Mono => 8
		}
		first + match style {
			Regular => 0
			Bold => 1
			Italic => 2
			BoldItalic => 3
		}
	}

	at : U64 -> Selection
	at = |slot| {
		if slot >= count {
			crash "KernelFontSlots.at: index exceeds the slot count"
		}
		family = match slot // 4 {
			0 => Sans
			1 => Serif
			_ => Mono
		}
		style = match slot % 4 {
			0 => Regular
			1 => Bold
			2 => Italic
			_ => BoldItalic
		}
		{ family, style }
	}
}

## Each slot names one selection, and each selection has one slot.
expect {
	var $slot = 0
	var $agrees = True
	while $slot < KernelFontSlots.count {
		if KernelFontSlots.index(KernelFontSlots.at($slot)) != $slot {
			$agrees = False
		}
		$slot = $slot + 1
	}
	$agrees
}
