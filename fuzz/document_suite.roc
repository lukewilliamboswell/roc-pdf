app [target] {
	deflate: "https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst",
	pdf: "../package/all.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.9.0-rc1/47WEERg4Tv2vSQ2YZhenqkxy2TEE38sJpfUkX1UgsRR8.tar.zst",
}

import star.Fuzz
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

# roc test also runs the bounded models and proofs in this suite.
import AppearanceTransparencyModel
import AnchoredFigureModel
import AssociatedFilesModel
import BibliographyModel
import FormAmbientTransparencyModel
import ContentScopeModel
import ColumnFlowModel
import GraphicsTransformModel
import ContinuationPaginationModel
import DenseSpanProof
import DocumentBuilderModel
import FixedPageOrderModel
import FootnotePaginationModel
import WidgetFormsModel
import GroupingContainmentModel
import HeadingFamilyModel
import InterLatinModel
import InternationalLineModel
import InternationalAdvanceProof
import InternationalCoverageModel
import LinkRegionModel
import OutlineModel
import PageBreakModel
import PageLabelModel
import PageTreeProof
import PageViewport
import ReferenceWrapModel
import GeneratedNavigationModel
import ResourceGraphModel
import StreamSealModel
import TaggedStreamOwners
import TableHeaderModel
import TableSpanPaginationModel
import XrefSlotProof

target = Star.suite([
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
