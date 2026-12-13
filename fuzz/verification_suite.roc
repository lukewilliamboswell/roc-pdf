app [target] {
	deflate: "https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst",
	pdf: "../package/all.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.10.0/HvZo5etN2kJru2755g1baLos2sRtLGWk4YAsX8k6Lokp.tar.zst",
}

import star.Star
import AppearanceTransparencyModel
import AnchoredFigureModel
import AssociatedFilesModel
import BibliographyModel
import FormAmbientTransparencyModel
import ContentScopeModel
import ColumnFlowModel
import GraphicsTransformModel
import ContinuationPaginationModel
import DocumentBuilderModel
import EmptyAuthoringModel
import FixedPageOrderModel
import FootnotePaginationModel
import WidgetFormsModel
import GroupingContainmentModel
import HeadingFamilyModel
import InterLatinModel
import InternationalLineModel
import InternationalCoverageModel
import LinkRegionModel
import OutlineModel
import PageBreakModel
import PageLabelModel
import PageViewport
import ReferenceWrapModel
import GeneratedNavigationModel
import ResourceGraphModel
import StreamSealModel
import TaggedStreamOwners
import TableHeaderModel
import TableSpanPaginationModel

target = Star.suite([
	AppearanceTransparencyModel.target,
	AnchoredFigureModel.target,
	AssociatedFilesModel.target,
	BibliographyModel.target,
	FormAmbientTransparencyModel.target,
	ContentScopeModel.target,
	ColumnFlowModel.target,
	GraphicsTransformModel.target,
	ContinuationPaginationModel.target,
	DocumentBuilderModel.target,
	EmptyAuthoringModel.target,
	FixedPageOrderModel.target,
	FootnotePaginationModel.target,
	WidgetFormsModel.target,
	GroupingContainmentModel.target,
	HeadingFamilyModel.target,
	InterLatinModel.target,
	InternationalLineModel.target,
	InternationalCoverageModel.target,
	LinkRegionModel.target,
	OutlineModel.target,
	PageBreakModel.target,
	PageLabelModel.target,
	ReferenceWrapModel.target,
	GeneratedNavigationModel.transitions_target,
	GeneratedNavigationModel.headings_target,
	GeneratedNavigationModel.index_terms_target,
	ResourceGraphModel.target,
	StreamSealModel.target,
	TaggedStreamOwners.target,
	TableHeaderModel.target,
	TableHeaderModel.span_machine_target,
	TableSpanPaginationModel.target,
])
