import pdf.Document
import pdf.Font
import pdf.KernelEmit
import pdf.KernelFacadeLines
import pdf.KernelFacadePages
import pdf.KernelFacadeSources
import pdf.KernelFacadeSemantics
import pdf.KernelFacadeShape
import pdf.KernelFont
import pdf.KernelLineLayout
import pdf.KernelPageLayout
import pdf.KernelSemantics
import pdf.KernelShape
import pdf.KernelStructure
import pdf.KernelTextSemantics
import pdf.KernelUnicode
import pdf.Layout
import pdf.Semantics
import pdf.Text
import pdf.Theme
import "../../package/RocPdfSans-Regular.ttf" as built_in_font_bytes : List(U8)
import "../assets/CallerFont-Regular.ttf" as caller_font_bytes : List(U8)
import "../assets/NotoSansSC-CJK-Fixture.ttf" as cjk_font_bytes : List(U8)

Fixture :: [].{
	normalize_builder : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	normalize_builder = |repetitions| normalize(repetitions, Builder)

	normalize_simple : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	normalize_simple = |repetitions| normalize(repetitions, Simple)

	line_layout : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	line_layout = |repetitions| evidence_line_layout(repetitions)

	line_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	line_facade = |repetitions| evidence_line_facade(repetitions)

	page_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	page_facade = |repetitions| evidence_page_facade(repetitions)

	page_layout : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	page_layout = |repetitions| evidence_page_layout(repetitions)

	semantic_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	semantic_facade = |repetitions| evidence_semantic_facade(repetitions)

	shape_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	shape_facade = |repetitions| evidence_shape_facade(repetitions)

	source_cache_shared : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	source_cache_shared = |repetitions| evidence_source_cache(repetitions, SharedSources)

	source_cache_unique : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	source_cache_unique = |repetitions| evidence_source_cache(repetitions, UniqueSources)

	ordered_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
	ordered_facade = |repetitions| evidence_ordered_facade(repetitions)
}

Authoring := [Builder, Simple]

SourcePattern := [SharedSources, UniqueSources]

evidence_semantic_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_semantic_facade = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	authoring = Document.normalize(build_with_builder(repetitions))
	nodes = repetitions + 10
	occurrences = repetitions + 6
	content = repetitions * 2 + 15
	inputs = repetitions + 6
	plan = KernelFacadeSemantics.Plan.build(
		authoring,
		KernelFacadeSemantics.Limits.make({
			max_container_depth: 16,
			max_inline_depth: 8,
			max_content_spine: content,
			max_nodes: nodes,
			max_occurrences: occurrences,
			max_properties: 2,
			max_source_inputs: inputs,
			semantics: KernelSemantics.Limits.make({ max_attributes: 1, max_content_spine: content, max_fragments: 0, max_namespaces: 2, max_nodes: nodes, max_occurrences: occurrences, max_semantic_depth: 4 }),
			sources: KernelFacadeSources.Limits.make({
				max_hash_probes: inputs * 100,
				max_inputs: inputs,
				max_source_bytes: inputs * 32,
				max_source_scalars: inputs * 32,
				max_table_slots: inputs * 4 + 8,
				max_unique_sources: inputs,
				unicode: { max_graphemes: 32, max_line_boundaries: 33, max_scalars: 32, max_script_runs: 8 },
			}),
			text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: 2, max_text_property_bytes: 8, max_text_source_bytes: inputs * 32, max_text_source_scalars: inputs * 32, max_text_sources: inputs }),
		}),
	) ? |_| EvidenceFailure
	work = KernelFacadeSemantics.Plan.work(plan)
	source_work = KernelFacadeSources.Plan.work(KernelFacadeSemantics.Plan.sources(plan))
	text_plan = KernelFacadeSemantics.Plan.preliminary(plan)
	semantic_work = KernelSemantics.Plan.work(KernelTextSemantics.Plan.semantics(text_plan))
	text_work = KernelTextSemantics.Plan.work(text_plan)
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions + 3,
			authoring.blocks.len(),
			work.node_writes,
			work.occurrence_writes,
			work.content_writes,
			work.property_writes,
			work.source_inputs,
			source_work.unique_sources,
			work.lists,
			work.list_items,
			semantic_work.node_visits,
			semantic_work.content_visits,
			semantic_work.occurrence_visits,
			semantic_work.max_semantic_depth,
			text_work.source_bytes,
			text_work.source_scalars,
			bytes.len(),
		],
	})
}

evidence_shape_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_shape_facade = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	authoring = Document.normalize(build_with_builder(repetitions))
	nodes = repetitions + 10
	occurrences = repetitions + 6
	content = repetitions * 2 + 15
	inputs = repetitions + 6
	semantic_result = KernelFacadeSemantics.Plan.build(
		authoring,
		KernelFacadeSemantics.Limits.make({
			max_container_depth: 16,
			max_inline_depth: 8,
			max_content_spine: content,
			max_nodes: nodes,
			max_occurrences: occurrences,
			max_properties: 2,
			max_source_inputs: inputs,
			semantics: KernelSemantics.Limits.make({ max_attributes: 1, max_content_spine: content, max_fragments: 0, max_namespaces: 2, max_nodes: nodes, max_occurrences: occurrences, max_semantic_depth: 4 }),
			sources: KernelFacadeSources.Limits.make({
				max_hash_probes: inputs * 100,
				max_inputs: inputs,
				max_source_bytes: inputs * 32,
				max_source_scalars: inputs * 32,
				max_table_slots: inputs * 4 + 8,
				max_unique_sources: inputs,
				unicode: { max_graphemes: 32, max_line_boundaries: 33, max_scalars: 32, max_script_runs: 8 },
			}),
			text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: 2, max_text_property_bytes: 8, max_text_source_bytes: inputs * 32, max_text_source_scalars: inputs * 32, max_text_sources: inputs }),
		}),
	)
	semantic = match semantic_result {
		Err(_) => return Err(EvidenceFailure)
		Ok(value) => value
	}
	text_units = repetitions * 4 + 21
	text_bytes = repetitions * 4 + 25
	source_store = KernelFacadeSources.Plan.sources(KernelFacadeSemantics.Plan.sources(semantic))
	font = KernelFont.inspect(built_in_font_bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	shape_result = KernelFacadeShape.Plan.build(
		KernelFacadeSemantics.Plan.authoring(semantic),
		KernelFacadeSemantics.Plan.block_ownership(semantic),
		KernelFacadeSemantics.Plan.flow_text(semantic),
		source_store,
		font,
		Theme.default,
		KernelFacadeShape.Limits.make({
			max_requests: occurrences,
			shape: KernelShape.Limits.make({ max_clusters: text_units, max_glyphs: text_units, max_scalars: text_units, max_source_bytes: text_bytes }),
		}),
	)
	shape = match shape_result {
		Err(_) => return Err(EvidenceFailure)
		Ok(value) => value
	}
	work = KernelFacadeShape.Plan.work(shape)
	batch = KernelFacadeShape.Plan.shape(shape)
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions,
			work.requests,
			work.source_bytes,
			work.scalars,
			work.glyphs,
			work.metric_reads,
			work.script_run_visits,
			batch.store.runs.len(),
			batch.store.clusters.len(),
			batch.store.glyph_indices.len(),
			batch.store.glyphs.len(),
			work.font_bytes,
			work.font_tables,
			bytes.len(),
		],
	})
}

evidence_line_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_line_facade = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	authoring = Document.normalize(build_with_builder(repetitions))
	nodes = repetitions + 10
	occurrences = repetitions + 6
	content = repetitions * 2 + 15
	inputs = repetitions + 6
	semantic = KernelFacadeSemantics.Plan.build(
		authoring,
		KernelFacadeSemantics.Limits.make({
			max_container_depth: 16,
			max_inline_depth: 8,
			max_content_spine: content,
			max_nodes: nodes,
			max_occurrences: occurrences,
			max_properties: 2,
			max_source_inputs: inputs,
			semantics: KernelSemantics.Limits.make({ max_attributes: 1, max_content_spine: content, max_fragments: 0, max_namespaces: 2, max_nodes: nodes, max_occurrences: occurrences, max_semantic_depth: 4 }),
			sources: KernelFacadeSources.Limits.make({
				max_hash_probes: inputs * 100,
				max_inputs: inputs,
				max_source_bytes: inputs * 32,
				max_source_scalars: inputs * 32,
				max_table_slots: inputs * 4 + 8,
				max_unique_sources: inputs,
				unicode: { max_graphemes: 32, max_line_boundaries: 33, max_scalars: 32, max_script_runs: 8 },
			}),
			text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: 2, max_text_property_bytes: 8, max_text_source_bytes: inputs * 32, max_text_source_scalars: inputs * 32, max_text_sources: inputs }),
		}),
	) ? |_| EvidenceFailure
	text_units = repetitions * 4 + 21
	text_bytes = repetitions * 4 + 25
	source_store = KernelFacadeSources.Plan.sources(KernelFacadeSemantics.Plan.sources(semantic))
	font = KernelFont.inspect(built_in_font_bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	shape = KernelFacadeShape.Plan.build(
		KernelFacadeSemantics.Plan.authoring(semantic),
		KernelFacadeSemantics.Plan.block_ownership(semantic),
		KernelFacadeSemantics.Plan.flow_text(semantic),
		source_store,
		font,
		Theme.default,
		KernelFacadeShape.Limits.make({
			max_requests: occurrences,
			shape: KernelShape.Limits.make({ max_clusters: text_units, max_glyphs: text_units, max_scalars: text_units, max_source_bytes: text_bytes }),
		}),
	) ? |_| EvidenceFailure
	line = KernelFacadeLines.Plan.build(
		KernelFacadeSemantics.Plan.authoring(semantic),
		shape,
		source_store,
		{ height: Layout.Unit.from_raw(842000), width: Layout.Unit.from_raw(595000) },
		Theme.default,
		KernelFacadeLines.Limits.make({
			line: KernelLineLayout.BatchLimits.make({
				line: KernelLineLayout.Limits.make({ max_boundaries: 33, max_candidates: 64, max_clusters: 32, max_glyph_indices: 32, max_glyphs: 32, max_lines: 32 }),
				max_key_probes: occurrences * 16,
				max_lines: text_units,
				max_runs: occurrences,
				max_table_slots: occurrences * 4 + 8,
				max_templates: occurrences,
			}),
			max_blocks: authoring.blocks.len(),
			max_runs: occurrences,
		}),
	) ? |_| EvidenceFailure
	work = KernelFacadeLines.Plan.work(line)
	line_work = work.line
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions,
			work.blocks,
			work.block_mapping_visits,
			work.run_writes,
			work.content_width,
			line_work.run_visits,
			line_work.templates,
			line_work.cache_hits,
			line_work.key_probes,
			line_work.table_slots,
			line_work.boundary_visits,
			line_work.cluster_visits,
			line_work.glyph_index_visits,
			line_work.glyph_visits,
			line_work.candidate_visits,
			line_work.line_writes,
			bytes.len(),
		],
	})
}

evidence_page_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_page_facade = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	authoring = Document.normalize(build_with_builder(repetitions))
	nodes = repetitions + 10
	occurrences = repetitions + 6
	content = repetitions * 2 + 15
	inputs = repetitions + 6
	semantic = KernelFacadeSemantics.Plan.build(
		authoring,
		KernelFacadeSemantics.Limits.make({
			max_container_depth: 16,
			max_inline_depth: 8,
			max_content_spine: content,
			max_nodes: nodes,
			max_occurrences: occurrences,
			max_properties: 2,
			max_source_inputs: inputs,
			semantics: KernelSemantics.Limits.make({ max_attributes: 1, max_content_spine: content, max_fragments: 0, max_namespaces: 2, max_nodes: nodes, max_occurrences: occurrences, max_semantic_depth: 4 }),
			sources: KernelFacadeSources.Limits.make({
				max_hash_probes: inputs * 100,
				max_inputs: inputs,
				max_source_bytes: inputs * 32,
				max_source_scalars: inputs * 32,
				max_table_slots: inputs * 4 + 8,
				max_unique_sources: inputs,
				unicode: { max_graphemes: 32, max_line_boundaries: 33, max_scalars: 32, max_script_runs: 8 },
			}),
			text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: 2, max_text_property_bytes: 8, max_text_source_bytes: inputs * 32, max_text_source_scalars: inputs * 32, max_text_sources: inputs }),
		}),
	) ? |_| EvidenceFailure
	text_units = repetitions * 4 + 21
	text_bytes = repetitions * 4 + 25
	source_store = KernelFacadeSources.Plan.sources(KernelFacadeSemantics.Plan.sources(semantic))
	font = KernelFont.inspect(built_in_font_bytes, KernelFont.Limits.make({ max_bytes: 200000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })) ? |_| EvidenceFailure
	shape = KernelFacadeShape.Plan.build(KernelFacadeSemantics.Plan.authoring(semantic), KernelFacadeSemantics.Plan.block_ownership(semantic), KernelFacadeSemantics.Plan.flow_text(semantic), source_store, font, Theme.default, KernelFacadeShape.Limits.make({ max_requests: occurrences, shape: KernelShape.Limits.make({ max_clusters: text_units, max_glyphs: text_units, max_scalars: text_units, max_source_bytes: text_bytes }) })) ? |_| EvidenceFailure
	page_size = { height: Layout.Unit.from_raw(842000), width: Layout.Unit.from_raw(595000) }
	line = KernelFacadeLines.Plan.build(
		KernelFacadeSemantics.Plan.authoring(semantic),
		shape,
		source_store,
		page_size,
		Theme.default,
		KernelFacadeLines.Limits.make({
			line: KernelLineLayout.BatchLimits.make({
				line: KernelLineLayout.Limits.make({ max_boundaries: 33, max_candidates: 64, max_clusters: 32, max_glyph_indices: 32, max_glyphs: 32, max_lines: 32 }),
				max_key_probes: occurrences * 16,
				max_lines: text_units,
				max_runs: occurrences,
				max_table_slots: occurrences * 4 + 8,
				max_templates: occurrences,
			}),
			max_blocks: authoring.blocks.len(),
			max_runs: occurrences,
		}),
	) ? |_| EvidenceFailure
	rows = repetitions + 4
	pages = KernelFacadePages.Plan.build(
		authoring,
		shape,
		line,
		page_size,
		Theme.default,
		KernelFacadePages.Limits.make({
			max_blocks: authoring.blocks.len(),
			max_rows: rows,
			page: KernelPageLayout.Limits.make({ max_blocks: authoring.blocks.len(), max_fragments: rows, max_lines: rows, max_pages: rows, max_placements: rows }),
		}),
	) ? |_| EvidenceFailure
	work = KernelFacadePages.Plan.work(pages)
	page_work = work.page
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions,
			work.block_planning_visits,
			work.block_writes,
			work.row_writes,
			work.label_rows,
			page_work.block_visits,
			page_work.line_visits,
			page_work.keep_policy_visits,
			page_work.fragment_writes,
			page_work.page_writes,
			page_work.placement_writes,
			bytes.len(),
		],
	})
}

normalize : U64, Authoring -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
normalize = |repetitions, authoring| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	document = match authoring {
		Builder => build_with_builder(repetitions)
		Simple => build_with_list(repetitions)
	}
	store = Document.normalize(document)
	work = inspect(store) ? |_| EvidenceFailure
	plan = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(plan) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions + 3,
			store.blocks.len(),
			work.text_bytes,
			work.titles,
			work.headings,
			work.paragraphs,
			work.bullets,
			work.lists,
			bytes.len(),
		],
	})
}

evidence_line_layout : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_line_layout = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	scalars = repetitions * 6
	input = synthetic_line_input(scalars)
	plan = KernelLineLayout.Plan.build_simple(
		input.analysis,
		input.shaped,
		Layout.Unit.from_raw(3000),
		KernelLineLayout.Limits.make({
			max_boundaries: scalars + 1,
			max_candidates: scalars * 2 - 2,
			max_clusters: scalars,
			max_glyph_indices: scalars,
			max_glyphs: scalars,
			max_lines: scalars / 2,
		}),
	) ? |_| EvidenceFailure
	work = KernelLineLayout.Plan.work(plan)
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions,
			scalars,
			work.boundary_visits,
			work.cluster_visits,
			work.glyph_index_visits,
			work.glyph_visits,
			work.candidate_visits,
			work.line_writes,
			bytes.len(),
		],
	})
}

synthetic_line_input : U64 -> { analysis : KernelUnicode.UnicodeAnalysis, shaped : KernelShape.Shape }
synthetic_line_input = |scalars| {
	var $boundaries = List.with_capacity(scalars + 1)
	var $clusters = List.with_capacity(scalars)
	var $graphemes = List.with_capacity(scalars)
	var $glyph_indices = List.with_capacity(scalars)
	var $glyphs = List.with_capacity(scalars)
	var $index = 0
	while $index < scalars {
		decision = if ($index > 0 and $index % 2 == 0) Allowed else Prohibited
		$boundaries = $boundaries.append({ authority: Tailorable, byte_offset: $index, decision, scalar_offset: $index })
		$clusters = $clusters.append({
			glyphs: Semantics.IndexRange.from_start_and_length({ start: $index, length: 1 }),
			kind: OneToOne,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: $index, length: 1 }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: $index, length: 1 }),
			},
		})
		$graphemes = $graphemes.append({ byte_start: $index, byte_end: $index + 1, scalar_start: $index, scalar_end: $index + 1 })
		$glyph_indices = $glyph_indices.append($index)
		$glyphs = $glyphs.append({
			advance_x: Layout.Unit.from_raw(1000),
			advance_y: Layout.Unit.from_raw(0),
			id: Text.GlyphId.from_raw(1),
			offset_x: Layout.Unit.from_raw(0),
			offset_y: Layout.Unit.from_raw(0),
		})
		$index = $index + 1
	}
	$boundaries = $boundaries.append({ authority: NonTailorable, byte_offset: scalars, decision: Mandatory, scalar_offset: scalars })
	{
		analysis: {
			graphemes: $graphemes,
			line_boundaries: $boundaries,
			script_runs: [{ range: { byte_start: 0, byte_end: scalars, scalar_start: 0, scalar_end: scalars }, script: "Latn" }],
			work: { grapheme_visits: scalars, line_boundary_visits: scalars + 1, scalar_visits: scalars, script_run_visits: 1 },
		},
		shaped: {
			advance: Layout.Unit.from_raw((scalars * 1000).to_i64_wrap()),
			store: {
				clusters: $clusters,
				glyph_indices: $glyph_indices,
				glyphs: $glyphs,
				runs: [
					{
						actual_text: FromOccurrence,
						clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: scalars }),
						direction: LeftToRight,
						glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: scalars }),
						id: Text.RunId.from_index(0),
						instance: Font.InstanceId.from_index(0),
						language: Language("en"),
						script: Font.Script.from_iso15924("Latn"),
						size: Layout.Unit.from_raw(1000),
						source: {
							scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: scalars }),
							utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: scalars }),
						},
						substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
						transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
						unicode: OccurrenceText(Semantics.OccurrenceId.from_index(0)),
						writing_mode: Horizontal,
					},
				],
				substitutions: [],
				transformations: [],
			},
			work: {
				cluster_visits: scalars,
				glyph_visits: scalars,
				metric_reads: scalars,
				scalar_visits: scalars,
				script_run_visits: 0,
				utf8_bytes: scalars,
			},
		},
	}
}

evidence_page_layout : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_page_layout = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	input = synthetic_page_input(repetitions)
	line_count = repetitions * 6
	plan = KernelPageLayout.Plan.build(
		input.blocks,
		input.lines,
		{
			margins: {
				bottom: Layout.Unit.from_raw(1000),
				left: Layout.Unit.from_raw(1000),
				right: Layout.Unit.from_raw(1000),
				top: Layout.Unit.from_raw(1000),
			},
			page: { height: Layout.Unit.from_raw(12000), width: Layout.Unit.from_raw(10000) },
		},
		KernelPageLayout.Limits.make({
			max_blocks: repetitions,
			max_fragments: line_count,
			max_lines: line_count,
			max_pages: line_count,
			max_placements: line_count,
		}),
	) ? |_| EvidenceFailure
	work = KernelPageLayout.Plan.work(plan)
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions,
			line_count,
			work.block_visits,
			work.line_visits,
			work.keep_policy_visits,
			work.fragment_writes,
			work.page_writes,
			work.placement_writes,
			bytes.len(),
		],
	})
}

synthetic_page_input : U64 -> { blocks : List(KernelPageLayout.Block), lines : List(KernelLineLayout.Line) }
synthetic_page_input = |block_count| {
	line_count = block_count * 6
	var $blocks = List.with_capacity(block_count)
	var $lines = List.with_capacity(line_count)
	var $block_index = 0
	while $block_index < block_count {
		line_start = $lines.len()
		var $local = 0
		while $local < 6 {
			$lines = $lines.append({
				advance: Layout.Unit.from_raw(3000),
				clusters: Semantics.IndexRange.from_start_and_length({ start: line_start + $local, length: 1 }),
				source: {
					scalars: Semantics.IndexRange.from_start_and_length({ start: $local, length: 1 }),
					utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: $local, length: 1 }),
				},
			})
			$local = $local + 1
		}
		kept = $block_index % 5 == 0
		$blocks = $blocks.append({
			baseline_offset: Layout.Unit.from_raw(800),
			decoration: Layout.Unit.from_raw(0),
			lead: Layout.Unit.from_raw(0),
			leading: Layout.Unit.from_raw(1000),
			lines: Semantics.IndexRange.from_start_and_length({ start: line_start, length: 6 }),
			owner: Content(Semantics.OccurrenceId.from_index($block_index)),
			policy: {
				break_before: $block_index > 0 and $block_index % 10 == 0,
				keep_together: kept,
				keep_with_next: if ($block_index % 10 == 5 and $block_index + 1 < block_count) Required else NoKeep,
				minimum_first_lines: 2,
				minimum_last_lines: 2,
			},
			space_after: Layout.Unit.from_raw(0),
			trailing: Layout.Unit.from_raw(0),
		})
		$block_index = $block_index + 1
	}
	{ blocks: $blocks, lines: $lines }
}

evidence_source_cache : U64, SourcePattern -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_source_cache = |repetitions, pattern| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	inputs = match pattern {
		SharedSources => List.repeat("Body", repetitions)
		UniqueSources => {
			var $values = List.with_capacity(repetitions)
			var $index = 0
			while $index < repetitions {
				$values = $values.append("Body ${Str.inspect($index)}")
				$index = $index + 1
			}
			$values
		}
	}
	plan = KernelFacadeSources.Plan.build(
		inputs,
		KernelFacadeSources.Limits.make({
			max_hash_probes: repetitions * 100,
			max_inputs: repetitions,
			max_source_bytes: repetitions * 32,
			max_source_scalars: repetitions * 32,
			max_table_slots: repetitions * 4 + 8,
			max_unique_sources: repetitions,
			unicode: { max_graphemes: 32, max_line_boundaries: 33, max_scalars: 32, max_script_runs: 8 },
		}),
	) ? |_| EvidenceFailure
	work = KernelFacadeSources.Plan.work(plan)
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			work.inputs,
			work.unique_sources,
			work.adjacent_hits,
			work.table_slots,
			work.hash_scalar_visits,
			work.probes,
			work.equality_checks,
			work.equality_byte_bound,
			work.unique_source_bytes,
			work.unique_source_scalars,
			bytes.len(),
		],
	})
}

build_with_list : U64 -> Document
build_with_list = |repetitions| {
	var $blocks = [Document.title("Report"), Document.heading(1, "Summary")]
	var $index = 0
	while $index < repetitions {
		$blocks = $blocks.append(Document.paragraph("Body"))
		$index = $index + 1
	}
	$blocks = $blocks.append(Document.bullets(["One", "Two"]))
	Document.from_blocks({ contents: $blocks, language: "en-AU", title: "Report" })
}

## Repeated mixed-script paragraphs through the ordered multi-face facade
## stages: coverage selection and the physical split happen once for the one
## unique source, every later occurrence reuses them, the line template cache
## hits for every repetition after the first, and exactly two dense fonts are
## selected regardless of the repetition count.
evidence_ordered_facade : U64 -> Try({ bytes : List(U8), work : List(U64) }, [EvidenceFailure, InvalidRepetitions])
evidence_ordered_facade = |repetitions| {
	if repetitions == 0 or repetitions > 100000 {
		return Err(InvalidRepetitions)
	}
	caller = Font.Registry.empty.register({ bytes: caller_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: Font.ValidationLimits.default }) ? |_| EvidenceFailure
	cjk = caller.registry.register({ bytes: cjk_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Hani")] }, limits: Font.ValidationLimits.default }) ? |_| EvidenceFailure
	configured = cjk.registry.with_policy([caller.face, cjk.face]) ? |_| EvidenceFailure
	theme = Theme.{ font_selection: Policy(configured.policy) }
	authoring = Document.normalize(
		Document.from_blocks({
			contents: List.repeat(Document.paragraph("C中é"), repetitions),
			language: "en-AU",
			title: "Ordered facade scale",
		}),
	)
	nodes = repetitions + 10
	occurrences = repetitions + 6
	content = repetitions * 2 + 15
	inputs = repetitions + 6
	semantic = KernelFacadeSemantics.Plan.build(
		authoring,
		KernelFacadeSemantics.Limits.make({
			max_container_depth: 16,
			max_inline_depth: 8,
			max_content_spine: content,
			max_nodes: nodes,
			max_occurrences: occurrences,
			max_properties: 2,
			max_source_inputs: inputs,
			semantics: KernelSemantics.Limits.make({ max_attributes: 1, max_content_spine: content, max_fragments: 0, max_namespaces: 2, max_nodes: nodes, max_occurrences: occurrences, max_semantic_depth: 4 }),
			sources: KernelFacadeSources.Limits.make({
				max_hash_probes: inputs * 100,
				max_inputs: inputs,
				max_source_bytes: inputs * 32,
				max_source_scalars: inputs * 32,
				max_table_slots: inputs * 4 + 8,
				max_unique_sources: inputs,
				unicode: { max_graphemes: 32, max_line_boundaries: 33, max_scalars: 32, max_script_runs: 8 },
			}),
			text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: 2, max_text_property_bytes: 8, max_text_source_bytes: inputs * 32, max_text_source_scalars: inputs * 32, max_text_sources: inputs }),
		}),
	) ? |_| EvidenceFailure
	source_store = KernelFacadeSources.Plan.sources(KernelFacadeSemantics.Plan.sources(semantic))
	sources_work = KernelFacadeSources.Plan.work(KernelFacadeSemantics.Plan.sources(semantic))
	physical_budget = repetitions * 3 + 8
	text_units = repetitions * 4 + 21
	text_bytes = repetitions * 8 + 25
	shape = KernelFacadeShape.Plan.build_ordered(
		KernelFacadeSemantics.Plan.authoring(semantic),
		KernelFacadeSemantics.Plan.block_ownership(semantic),
		KernelFacadeSemantics.Plan.flow_text(semantic),
		source_store,
		{ policy: configured.policy, registry: configured.registry },
		theme,
		KernelFacadeShape.Limits.make({
			max_requests: physical_budget,
			shape: KernelShape.Limits.make({ max_clusters: text_units, max_glyphs: text_units, max_scalars: text_units, max_source_bytes: text_bytes }),
		}),
	) ? |_| EvidenceFailure
	selection = match KernelFacadeShape.Plan.selection(shape) {
		OrderedFaces(ordered) => ordered
		SingleFace => return Err(EvidenceFailure)
	}
	line = KernelFacadeLines.Plan.build_ordered(
		KernelFacadeSemantics.Plan.authoring(semantic),
		shape,
		source_store,
		{ height: Layout.Unit.from_raw(842000), width: Layout.Unit.from_raw(595000) },
		theme,
		KernelFacadeLines.Limits.make({
			line: KernelLineLayout.BatchLimits.make({
				line: KernelLineLayout.Limits.make({ max_boundaries: 33, max_candidates: 64, max_clusters: 32, max_glyph_indices: 32, max_glyphs: 32, max_lines: 32 }),
				max_key_probes: physical_budget * 16,
				max_lines: text_units,
				max_runs: physical_budget,
				max_table_slots: physical_budget * 4 + 8,
				max_templates: physical_budget,
			}),
			max_blocks: authoring.blocks.len(),
			max_runs: physical_budget,
		}),
	) ? |_| EvidenceFailure
	line_work = KernelFacadeLines.Plan.work(line).line
	shape_store = KernelFacadeShape.Plan.shape(shape).store
	structure = KernelStructure.build_blank(1, A4) ? |_| EvidenceFailure
	bytes = KernelEmit.to_bytes(structure) ? |_| EvidenceFailure
	Ok({
		bytes,
		work: [
			repetitions,
			sources_work.unique_sources,
			selection.work.planned_sources,
			selection.work.grapheme_visits,
			selection.work.face_visits,
			selection.work.coverage_span_visits,
			selection.work.selection_ranges,
			selection.fonts.len(),
			shape_store.runs.len(),
			KernelFacadeShape.Plan.work(shape).metric_reads,
			line_work.templates,
			line_work.cache_hits,
			line_work.key_probes,
			line_work.line_writes,
			bytes.len(),
		],
	})
}

build_with_builder : U64 -> Document
build_with_builder = |repetitions| {
	var $builder = Document.builder({ language: "en-AU", title: "Report" })
		.add_title("Report")
		.add_heading({ level: 1, text: "Summary" })
	$builder = $builder.add_paragraphs(List.repeat("Body", repetitions))
	$builder.add_bullets(["One", "Two"]).finish()
}

NormalizationWork := {
	bullets : U64,
	headings : U64,
	lists : U64,
	paragraphs : U64,
	text_bytes : U64,
	titles : U64,
}

inspect : Document.NormalizedAuthoring -> Try(NormalizationWork, [InvalidStore])
inspect = |store| {
	var $bullets = 0
	var $headings = 0
	var $lists = 0
	var $paragraphs = 0
	var $text_bytes = 0
	var $titles = 0
	var $next_list = 0
	var $expected_item = 0
	var $index = 0
	while $index < store.blocks.len() {
		block = list_at(store.blocks, $index)
		$text_bytes = $text_bytes + block.text.count_utf8_bytes()
		match block.kind {
			Bullet({ item, list }) => {
				if item == 0 {
					if list != $next_list {
						return Err(InvalidStore)
					}
					$lists = $lists + 1
					$next_list = $next_list + 1
					$expected_item = 0
				} else if list + 1 != $next_list {
					return Err(InvalidStore)
				}
				if item != $expected_item {
					return Err(InvalidStore)
				}
				$expected_item = $expected_item + 1
				$bullets = $bullets + 1
			}
			Heading(_) => {
				$headings = $headings + 1
			}
			Paragraph => {
				$paragraphs = $paragraphs + 1
			}
			Title => {
				$titles = $titles + 1
			}
			DestinationHeading(_) | DestinationParagraph(_) | EmptyCell | EmptySourceLine(_) | Figure(_) | FigureCaption(_) | InternalLink(_) | Link(_) | RichParagraph(_) | SourceLine(_) => return Err(InvalidStore)
		}
		$index = $index + 1
	}
	Ok({ bullets: $bullets, headings: $headings, lists: $lists, paragraphs: $paragraphs, text_bytes: $text_bytes, titles: $titles })
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Err(OutOfBounds) => {
		crash "text-layout facade evidence index escaped"
	}
	Ok(value) => value
}

## Direct construction and the builder normalize to identical work and PDF
## bytes.
expect {
	simple = Fixture.normalize_simple(2)?
	builder = Fixture.normalize_builder(2)?
	simple.work == [5, 6, 27, 1, 1, 2, 2, 1, 715] and builder.work == simple.work and builder.bytes == simple.bytes
}

## Six scalars produce three lines in ten candidate visits.
expect {
	result = Fixture.line_layout(1)?
	result.work == [1, 6, 7, 6, 6, 6, 10, 3, 715]
}

## Page layout reports all nine counters for ten repetitions.
expect {
	result = Fixture.page_layout(10)?
	result.work.len() == 9
}

## Semantic planning interns eight source inputs as six unique sources.
expect {
	result = Fixture.semantic_facade(2)?
	result.work == [5, 6, 12, 8, 19, 2, 8, 6, 1, 2, 12, 19, 8, 4, 26, 24, 715]
}

## Eight shaping requests produce 29 glyphs in eight runs.
expect {
	result = Fixture.shape_facade(2)?
	result.work == [2, 8, 33, 29, 29, 24, 6, 8, 29, 29, 29, 166300, 17, 715]
}

## A four-scalar source fits the exact single-source budget.
expect {
	limits = KernelFacadeSources.Limits.make({
		max_hash_probes: 8,
		max_inputs: 1,
		max_source_bytes: 4,
		max_source_scalars: 4,
		max_table_slots: 8,
		max_unique_sources: 1,
		unicode: { max_graphemes: 4, max_line_boundaries: 5, max_scalars: 4, max_script_runs: 1 },
	})
	KernelFacadeSources.Plan.sources(KernelFacadeSources.Plan.build(["Body"], limits)?).len() == 1
}
