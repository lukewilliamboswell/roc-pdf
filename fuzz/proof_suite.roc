app [target] {
	deflate: "https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst",
	pdf: "../package/all.roc",
	star: platform "https://github.com/lukewilliamboswell/roc-star/releases/download/0.10.0/HvZo5etN2kJru2755g1baLos2sRtLGWk4YAsX8k6Lokp.tar.zst",
}

import star.Star
import DenseSpanProof
import FootnotePaginationModel
import InterLatinModel
import InternationalAdvanceProof
import PageTreeProof
import WidgetFormsModel
import XrefSlotProof

target = Star.suite([
	DenseSpanProof.dense_span_target,
	DenseSpanProof.wrapped_span_target,
	InterLatinModel.latin_span_target,
	InternationalAdvanceProof.advance_limit_target,
	InternationalAdvanceProof.advance_overflow_target,
	XrefSlotProof.compressed_slot_target,
	XrefSlotProof.direct_offset_target,
	PageTreeProof.page_group_count_target,
	PageTreeProof.page_child_spans_target,
	FootnotePaginationModel.footnote_fit_target,
	WidgetFormsModel.text_widget_fit_target,
	WidgetFormsModel.checkbox_fit_target,
])
