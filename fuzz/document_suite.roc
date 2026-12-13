app [target] {
	deflate: "https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst",
	pdf: "../package/all.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.10.0/HvZo5etN2kJru2755g1baLos2sRtLGWk4YAsX8k6Lokp.tar.zst",
}

import star.Star
import JpegInspectorMutation
import AssociatedFilesProperty
import WidgetFormsProperty
import CheckboxFormsProperty
import FacadeOutputEquivalence
import FacadeStructure
import NavigationProperty
import RegistryProperty
import ThemeOptions
import TableSpanProperty
import AnchoredFigureProperty
import FixedFigureProperty
import InternationalTextProperty
import FootnoteProperty

target = Star.suite([
	AnchoredFigureProperty.target,
	FixedFigureProperty.target,
	InternationalTextProperty.target,
	FootnoteProperty.target,
	JpegInspectorMutation.target,
	AssociatedFilesProperty.target,
	WidgetFormsProperty.target,
	CheckboxFormsProperty.target,
	FacadeOutputEquivalence.target,
	FacadeStructure.target,
	NavigationProperty.target,
	RegistryProperty.target,
	TableSpanProperty.target,
	ThemeOptions.target,
])
