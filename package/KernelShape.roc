import Font
import KernelBidiBoundary
import shaping.Font as BuiltInFaces
import KernelFont
import KernelGsub
import KernelLatinShape
import KernelUnicode
import Layout
import Semantics
import Text
import unicode.ByteRange
import unicode.Scalar

KernelShape :: [].{
	Dimension : [Clusters, GlyphIndices, Glyphs, Runs, Scalars, SourceBytes, Substitutions, Transformations]
	Error : [
		AnalysisMismatch([GraphemeFacts, ScalarFacts, ScriptFacts]),
		ArithmeticOverflow,
		EmptySource,
		InvalidSource({ request : U64, source : U64 }),
		InvalidSize(I64),
		InterLatin({ request : U64, reason : KernelLatinShape.Error }),
		LimitExceeded({ attempted : U64, dimension : Dimension, limit : U64 }),
		MetricFailure(U32),
		MissingGlyph({ scalar : U32, scalar_index : U64 }),
		NotdefGlyph({ scalar : U32, scalar_index : U64 }),
		AdvancedClusterInvalid({ cluster : U64, reason : [Cardinality, GeneratedDiscretionary, GlyphIndexRange, SourceRange] }),
		SelectedRequestInvalid({ reason : [ClusterRange, Coverage, FontIndex, Script, Size, SplitMismatch], request : U64 }),
		BidiOrderInvalid({ reason : [ClusterCoverage, MirrorGlyphMissing, MirrorGlyphMismatch, MirrorNotRequired, PaintPosition, RunDirection, SourceRange], visual : U64 }),
		AdvancedGlyphInvalid({ glyph : U64, reason : [Advance, GlyphId] }),
		AdvancedRunInvalid({ reason : [AuxiliaryRange, ClusterRange, GlyphRange, RunId, Size, SourceRange], run : U64 }),
		DuplicateGlyphReference({ glyph : U64, run : U64 }),
		GlyphOutsideRun({ glyph : U64, run : U64 }),
		InstanceMismatch({ actual : Font.InstanceId, expected : Font.InstanceId, run : U64 }),
		SelectedFaceMissing({ instance : Font.InstanceId, run : U64 }),
		SelectedFaceRangeMismatch({ run : U64 }),
		OccurrenceMismatch({ actual : Semantics.OccurrenceId, expected : Semantics.OccurrenceId, run : U64 }),

		## Advanced caller runs shape content occurrences; artifact text is
		## produced only by the facade's page furniture.
		ArtifactRunUnsupported({ run : U64 }),
		UnreferencedGlyph({ glyph : U64, run : U64 }),
		UnsupportedCluster({ grapheme : U64, scalars : U64 }),
		UnsupportedDirection(Text.Direction),
		UnsupportedScript({ actual : Str, expected : Str, run : U64 }),
		UnsupportedWritingMode(Text.WritingMode),
	]

	Limits :: { max_clusters : U64, max_glyphs : U64, max_scalars : U64, max_source_bytes : U64 }.{
		make : { max_clusters : U64, max_glyphs : U64, max_scalars : U64, max_source_bytes : U64 } -> Limits
		make = |limits| Limits.(limits)
		values : Limits -> { max_clusters : U64, max_glyphs : U64, max_scalars : U64, max_source_bytes : U64 }
		values = |Limits.(limits)| limits
	}

	scale_font_units : I32, Layout.Unit, U16 -> Try(Layout.Unit, Error)
	scale_font_units = |value, size, units_per_em| {
		raw = scale_offset(value, size.raw(), units_per_em)?
		Ok(Layout.Unit.from_raw(raw))
	}

	AdvancedLimits :: { max_clusters : U64, max_glyph_indices : U64, max_glyphs : U64, max_runs : U64, max_scalars : U64, max_source_bytes : U64, max_substitutions : U64, max_transformations : U64 }.{
		make : { max_clusters : U64, max_glyph_indices : U64, max_glyphs : U64, max_runs : U64, max_scalars : U64, max_source_bytes : U64, max_substitutions : U64, max_transformations : U64 } -> AdvancedLimits
		make = |limits| AdvancedLimits.(limits)
	}

	AdvancedContext : {
		instance : Font.InstanceId,
		occurrence : Semantics.OccurrenceId,
	}

	## This is the explicit handoff from ordered font planning. A range is the
	## planner's cluster range, not a range reconstructed from glyph IDs or
	## coverage during shaping. The inspection is the once-retained validation
	## result for that selected static instance.
	SelectedFace : { font : KernelFont.Inspection, range : Font.FaceRange }
	SelectedContext : { faces : List(SelectedFace), occurrence : Semantics.OccurrenceId }

	ValidationWork : {
		auxiliary_visits : U64,
		cluster_visits : U64,
		glyph_index_visits : U64,
		glyph_visits : U64,
		run_visits : U64,
		scalar_visits : U64,
		utf8_bytes : U64,
	}

	Validated : {
		store : Text.Store,
		work : ValidationWork,
	}

	Options : {
		direction : Text.Direction,
		instance : Font.InstanceId,
		language : Semantics.Language,
		occurrence : Semantics.OccurrenceId,
		script : Font.Script,
		size : Layout.Unit,
		writing_mode : Text.WritingMode,
	}

	Work : {
		cluster_visits : U64,
		glyph_visits : U64,
		metric_reads : U64,
		scalar_visits : U64,
		script_run_visits : U64,
		utf8_bytes : U64,
	}

	Shape : {
		advance : Layout.Unit,
		store : Text.Store,
		work : Work,
	}

	SimpleSource : { analysis : KernelUnicode.UnicodeAnalysis, unicode : Str }

	BatchOptions : {
		direction : Text.Direction,
		instance : Font.InstanceId,
		language : Semantics.Language,
		script : Font.Script,
		writing_mode : Text.WritingMode,
	}

	SimpleRequest : { occurrence : Semantics.OccurrenceId, size : Layout.Unit, source : Semantics.TextSourceId }

	SelectedBatchOptions : {
		direction : Text.Direction,
		language : Semantics.Language,
		writing_mode : Text.WritingMode,
	}

	## One physical run selected by earlier ordered font planning: a contiguous
	## grapheme-cluster range of one interned source shaped with one dense
	## output font. The instance index is the dense output-font identity that
	## PDF lowering resolves to the matching plan, subset, and resource name;
	## it is never re-derived from coverage during or after shaping. The
	## request's language is the natural language of its occurrence and
	## becomes the run's language fact.
	SelectedBatchRequest : {
		clusters : Semantics.IndexRange,
		instance : Font.InstanceId,
		language : Semantics.Language,
		occurrence : Semantics.OccurrenceId,
		script : Font.Script,
		size : Layout.Unit,
		source : Semantics.TextSourceId,
	}

	Batch : {
		advances : List(Layout.Unit),
		inter_runs : List(Bool),
		store : Text.Store,
		work : Work,
	}

	## The built-in convenience path is intentionally narrow. It consumes the
	## earlier Unicode analysis, supports horizontal LTR Latin with one scalar
	## per grapheme, and rejects every unsupported relationship explicitly.
	shape_simple : KernelFont.Inspection, Str, KernelUnicode.UnicodeAnalysis, Options, Limits -> Try(Shape, Error)
	shape_simple = |font, source, analysis, options, limits| shape_simple_latin(font, source, analysis, options, limits)

	## Facade shaping writes all run, cluster, glyph-index, and glyph records
	## directly into one dense store rather than materializing one store per
	## authored block.
	shape_simple_batch : KernelFont.Inspection, List(SimpleSource), BatchOptions, List(SimpleRequest), Limits -> Try(Batch, Error)
	shape_simple_batch = |font, sources, options, requests, limits| shape_simple_batch_latin(font, sources, options, requests, limits)

	## The ordered multi-face facade path. Requests arrive in groups that
	## each exactly partition one source in cluster order: one occurrence
	## covering its whole source, or the consecutive occurrences of a rich
	## paragraph covering adjacent sub-ranges of their shared source. Groups
	## over one interned source may carry different font splits: identical
	## text can occur plainly in one place and inside a strong or code role
	## in another. The first group's split is the source's primary split; a
	## later group with the same split reuses its template, and a group whose
	## split differs gets its own template, built once from that group's own
	## clusters, so the work stays linear in the requested clusters. Shaping
	## assigns the planner-selected dense font per grapheme cluster; it
	## remains the horizontal left-to-right one-scalar-per-cluster
	## convenience boundary.
	shape_selected_batch : List(KernelFont.Inspection), List(SimpleSource), SelectedBatchOptions, List(SelectedBatchRequest), Limits -> Try(Batch, Error)
	shape_selected_batch = |fonts, sources, options, requests, limits| shape_selected_batch_horizontal(fonts, sources, options, requests, limits, NoInterLatin)

	shape_selected_inter_batch : List(KernelFont.Inspection), List(SimpleSource), SelectedBatchOptions, List(SelectedBatchRequest), Limits, InterLatinPlan -> Try(Batch, Error)
	shape_selected_inter_batch = |fonts, sources, options, requests, limits, latin| shape_selected_batch_horizontal(fonts, sources, options, requests, limits, InterLatin(latin))

	InterLatinPlan : { face : U64, max_scalars : U64, paragraphs : List(Bool), plan : KernelLatinShape.Plan }

	## Explicit partial-source shaping for preformatted logical lines. Requests
	## retain canonical source coordinates and may exclude LF separators and
	## empty lines. Unlike shape_selected_batch, they need not partition a
	## whole source. Unicode grapheme offsets permit bounded direct scalar
	## decoding, so no request rescans preceding source bytes.
	shape_ranged_selected_batch : List(KernelFont.Inspection), List(SimpleSource), SelectedBatchOptions, List(SelectedBatchRequest), Limits -> Try(Batch, Error)
	shape_ranged_selected_batch = |fonts, sources, options, requests, limits| shape_ranged_selected(fonts, sources, options, requests, limits, NoInterLatin, NoReuse)

	shape_ranged_inter_batch : List(KernelFont.Inspection), List(SimpleSource), SelectedBatchOptions, List(SelectedBatchRequest), Limits, InterLatinPlan -> Try(Batch, Error)
	shape_ranged_inter_batch = |fonts, sources, options, requests, limits, latin| shape_ranged_selected(fonts, sources, options, requests, limits, InterLatin(latin), NoReuse)

	## The facade associates these run ordinals only with previously shaped
	## nominal requests for the same source range and prepared face. Reuse
	## still passes through the complete aggregate ranged preflight.
	NominalReuse : { advances : List(Layout.Unit), runs : List([Fresh, Reuse(U64)]), store : Text.Store }

	shape_ranged_reusing_batch : List(KernelFont.Inspection), List(SimpleSource), SelectedBatchOptions, List(SelectedBatchRequest), Limits, NominalReuse -> Try(Batch, Error)
	shape_ranged_reusing_batch = |fonts, sources, options, requests, limits, reuse|
		shape_ranged_selected(fonts, sources, options, requests, limits, NoInterLatin, Reuse(reuse))

	## Advanced callers supply positioned glyphs, but validation still proves
	## dense IDs, complete source/glyph partitions, cluster cardinalities, exact
	## instance/occurrence ownership, glyph legality, and horizontal advances.
	validate_advanced : KernelFont.Inspection, Str, Text.Store, AdvancedContext, AdvancedLimits -> Try(Validated, Error)
	validate_advanced = |font, source, store, context, limits| validate_advanced_store(font, source, store, context, limits)

	## Advanced multi-face callers retain the selected `Font.FaceRange` facts
	## through validation. Every run must consume one exact selected range; this
	## boundary never repeats coverage selection or chooses another font.
	validate_advanced_selected : Str, Text.Store, SelectedContext, AdvancedLimits -> Try(Validated, Error)
	validate_advanced_selected = |source, store, context, limits| validate_advanced_selected_store(source, store, context, limits)

	## The typed handoff from resolved UAX #9 facts into a validated advanced
	## run. The bidi fact is the only authority for paint order and mirroring:
	## this boundary never infers direction from glyph order, and it rejects a
	## store whose painted sequence, run direction, or mirrored presentation
	## disagrees with the resolved line. Logical source ranges stay untouched,
	## so `ToUnicode` and the required `/ActualText` keep reading order.
	validate_advanced_with_bidi_order : KernelFont.Inspection, Str, Text.Store, AdvancedContext, KernelBidiBoundary.LineOrder, AdvancedLimits -> Try(Validated, Error)
	validate_advanced_with_bidi_order = |font, source, store, context, order, limits| {
		validated = validate_advanced_store(font, source, store, context, limits)?
		validate_bidi_order(font, validated.store, order)?
		Ok(validated)
	}

	## A GSUB fact is consumed alongside an advanced run when that run claims a
	## ligature. The fact is already font-validated; this boundary proves that it
	## names the run's exact ligature cluster, feature, and painted output glyph.
	validate_advanced_with_ligature_fact : KernelFont.Inspection, Str, Text.Store, AdvancedContext, KernelGsub.Fact, AdvancedLimits -> Try(Validated, Error)
	validate_advanced_with_ligature_fact = |font, source, store, context, fact, limits| {
		validated = validate_advanced_store(font, source, store, context, limits)?
		validate_ligature_fact(validated.store, fact)?
		Ok(validated)
	}
}

## A genuine multi-scalar grapheme is outside the simple shaper's
## repertoire. A count mismatch alone can also indicate inconsistent
## analysis, so inspect the cluster spans only on this rejection path.
simple_cluster_error : List(KernelUnicode.UnicodeRange) -> KernelShape.Error
simple_cluster_error = |graphemes| {
	var $index = 0
	for grapheme in graphemes {
		if grapheme.scalar_end > grapheme.scalar_start and grapheme.scalar_end - grapheme.scalar_start > 1 {
			return UnsupportedCluster({ grapheme: $index, scalars: grapheme.scalar_end - grapheme.scalar_start })
		}
		$index = $index + 1
	}
	AnalysisMismatch(GraphemeFacts)
}

shape_simple_latin : KernelFont.Inspection, Str, KernelUnicode.UnicodeAnalysis, KernelShape.Options, KernelShape.Limits -> Try(KernelShape.Shape, KernelShape.Error)
shape_simple_latin = |font, source, analysis, options, limits| {
	if options.direction != LeftToRight {
		return Err(UnsupportedDirection(options.direction))
	}
	if options.writing_mode != Horizontal {
		return Err(UnsupportedWritingMode(options.writing_mode))
	}
	expected_script = options.script.to_str()
	if expected_script != latin_script {
		return Err(UnsupportedScript({ actual: expected_script, expected: latin_script, run: 0 }))
	}
	size = options.size.raw()
	if size <= 0 {
		return Err(InvalidSize(size))
	}

	source_bytes = source.count_utf8_bytes()
	scalar_count = analysis.work.scalar_visits
	cluster_count = analysis.graphemes.len()
	if source_bytes == 0 or scalar_count == 0 or cluster_count == 0 {
		return Err(EmptySource)
	}
	check_limit(source_bytes, limits.max_source_bytes, SourceBytes)?
	check_limit(scalar_count, limits.max_scalars, Scalars)?
	check_limit(scalar_count, limits.max_glyphs, Glyphs)?
	check_limit(cluster_count, limits.max_clusters, Clusters)?
	if cluster_count != scalar_count {
		return Err(simple_cluster_error(analysis.graphemes))
	}
	validate_scripts(analysis.script_runs, source_bytes, scalar_count, expected_script)?

	var $glyphs = List.with_capacity(scalar_count)
	var $clusters = List.with_capacity(cluster_count)
	var $glyph_indices = List.with_capacity(scalar_count)
	var $total_advance = 0
	var $visited = 0
	for located in Scalar.iter(source) {
		if $visited >= scalar_count {
			return Err(AnalysisMismatch(ScalarFacts))
		}
		grapheme = list_at(analysis.graphemes, $visited)
		grapheme_scalars = if (grapheme.scalar_end >= grapheme.scalar_start) grapheme.scalar_end - grapheme.scalar_start else 0
		if grapheme_scalars != 1 {
			return Err(UnsupportedCluster({ grapheme: $visited, scalars: grapheme_scalars }))
		}
		byte_start = ByteRange.start(located.byte_range)
		byte_end = ByteRange.end(located.byte_range)
		if grapheme.scalar_start != located.scalar_index or grapheme.scalar_end != located.scalar_index + 1 or grapheme.byte_start != byte_start or grapheme.byte_end != byte_end {
			return Err(AnalysisMismatch(GraphemeFacts))
		}
		scalar = Scalar.to_u32(located.scalar)
		glyph = match KernelFont.glyph_for_scalar(font, scalar) {
			None => return Err(MissingGlyph({ scalar, scalar_index: located.scalar_index }))
			Some(0) => return Err(NotdefGlyph({ scalar, scalar_index: located.scalar_index }))
			Some(value) => value
		}
		width = KernelFont.advance_width(font, glyph) ? |_| MetricFailure(glyph)
		advance = scale_advance(width, size, font.metrics.units_per_em)?
		$total_advance = checked_add($total_advance, advance)?
		$glyphs = $glyphs.append({
			advance_x: Layout.Unit.from_raw(advance.to_i64_wrap()),
			advance_y: zero_unit,
			id: Text.GlyphId.from_raw(glyph),
			offset_x: zero_unit,
			offset_y: zero_unit,
		})
		$clusters = $clusters.append({
			glyphs: Semantics.IndexRange.from_start_and_length({ start: $glyph_indices.len(), length: 1 }),
			kind: OneToOne,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: located.scalar_index, length: 1 }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: byte_start, length: byte_end - byte_start }),
			},
		})
		$glyph_indices = $glyph_indices.append($visited)
		$visited = $visited + 1
	}
	if $visited != scalar_count {
		return Err(AnalysisMismatch(ScalarFacts))
	}

	run = {
		actual_text: FromOccurrence,
		clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: $clusters.len() }),
		direction: options.direction,
		glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: $glyphs.len() }),
		id: Text.RunId.from_index(0),
		instance: options.instance,
		language: options.language,
		script: options.script,
		size: Layout.Unit.from_raw(size),
		source: {
			scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: scalar_count }),
			utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: source_bytes }),
		},
		substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
		transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
		unicode: OccurrenceText(options.occurrence),
		writing_mode: options.writing_mode,
	}
	Ok({
		advance: Layout.Unit.from_raw($total_advance.to_i64_wrap()),
		store: {
			clusters: $clusters,
			glyph_indices: $glyph_indices,
			glyphs: $glyphs,
			runs: [run],
			substitutions: [],
			transformations: [],
		},
		work: {
			cluster_visits: $visited,
			glyph_visits: $visited,
			metric_reads: $visited,
			scalar_visits: $visited,
			script_run_visits: analysis.script_runs.len(),
			utf8_bytes: source_bytes,
		},
	})
}

SimpleGlyphTemplate : { byte_end : U64, byte_start : U64, glyph : U32, scalar_index : U64, width : U32 }

SourceTemplate : { glyphs : Semantics.IndexRange }

shape_simple_batch_latin : KernelFont.Inspection, List(KernelShape.SimpleSource), KernelShape.BatchOptions, List(KernelShape.SimpleRequest), KernelShape.Limits -> Try(KernelShape.Batch, KernelShape.Error)
shape_simple_batch_latin = |font, sources, options, requests, limits| {
	if options.direction != LeftToRight {
		return Err(UnsupportedDirection(options.direction))
	}
	if options.writing_mode != Horizontal {
		return Err(UnsupportedWritingMode(options.writing_mode))
	}
	expected_script = options.script.to_str()
	if expected_script != latin_script {
		return Err(UnsupportedScript({ actual: expected_script, expected: latin_script, run: 0 }))
	}
	var $planned_clusters = 0
	var $planned_scalars = 0
	var $planned_source_bytes = 0
	var $planning_index = 0
	while $planning_index < requests.len() {
		request = list_at(requests, $planning_index)
		source_index = request.source.index()
		if source_index >= sources.len() {
			return Err(InvalidSource({ request: $planning_index, source: source_index }))
		}
		source = list_at(sources, source_index)
		if request.size <= 0 {
			return Err(InvalidSize(request.size.raw()))
		}
		source_bytes = source.unicode.count_utf8_bytes()
		scalar_count = source.analysis.work.scalar_visits
		cluster_count = source.analysis.graphemes.len()
		if source_bytes == 0 or scalar_count == 0 or cluster_count == 0 {
			return Err(EmptySource)
		}
		if cluster_count != scalar_count {
			return Err(simple_cluster_error(source.analysis.graphemes))
		}
		$planned_source_bytes = checked_add($planned_source_bytes, source_bytes)?
		$planned_scalars = checked_add($planned_scalars, scalar_count)?
		$planned_clusters = checked_add($planned_clusters, cluster_count)?
		check_limit($planned_source_bytes, limits.max_source_bytes, SourceBytes)?
		check_limit($planned_scalars, limits.max_scalars, Scalars)?
		check_limit($planned_scalars, limits.max_glyphs, Glyphs)?
		check_limit($planned_clusters, limits.max_clusters, Clusters)?
		$planning_index = $planning_index + 1
	}
	var $source_templates = List.with_capacity(sources.len())
	var $template_glyphs = []
	var $metric_reads = 0
	var $script_run_visits = 0
	var $source_index = 0
	while $source_index < sources.len() {
		source_record = list_at(sources, $source_index)
		source = source_record.unicode
		analysis = source_record.analysis
		source_bytes = source.count_utf8_bytes()
		scalar_count = analysis.work.scalar_visits
		cluster_count = analysis.graphemes.len()
		if source_bytes == 0 or scalar_count == 0 or cluster_count == 0 {
			return Err(EmptySource)
		}
		if cluster_count != scalar_count {
			return Err(AnalysisMismatch(GraphemeFacts))
		}
		validate_scripts(analysis.script_runs, source_bytes, scalar_count, latin_script)?
		$script_run_visits = checked_add($script_run_visits, analysis.script_runs.len())?
		template_start = $template_glyphs.len()
		var $visited = 0
		for located in Scalar.iter(source) {
			if $visited >= scalar_count {
				return Err(AnalysisMismatch(ScalarFacts))
			}
			grapheme = list_at(analysis.graphemes, $visited)
			grapheme_scalars = if (grapheme.scalar_end >= grapheme.scalar_start) grapheme.scalar_end - grapheme.scalar_start else 0
			if grapheme_scalars != 1 {
				return Err(UnsupportedCluster({ grapheme: $visited, scalars: grapheme_scalars }))
			}
			byte_start = ByteRange.start(located.byte_range)
			byte_end = ByteRange.end(located.byte_range)
			if grapheme.scalar_start != located.scalar_index or grapheme.scalar_end != located.scalar_index + 1 or grapheme.byte_start != byte_start or grapheme.byte_end != byte_end {
				return Err(AnalysisMismatch(GraphemeFacts))
			}
			scalar = Scalar.to_u32(located.scalar)
			glyph = match KernelFont.glyph_for_scalar(font, scalar) {
				None => return Err(MissingGlyph({ scalar, scalar_index: located.scalar_index }))
				Some(0) => return Err(NotdefGlyph({ scalar, scalar_index: located.scalar_index }))
				Some(value) => value
			}
			width = KernelFont.advance_width(font, glyph) ? |_| MetricFailure(glyph)
			$template_glyphs = $template_glyphs.append({ byte_end, byte_start, glyph, scalar_index: located.scalar_index, width })
			$metric_reads = checked_add($metric_reads, 1)?
			$visited = $visited + 1
		}
		if $visited != scalar_count {
			return Err(AnalysisMismatch(ScalarFacts))
		}
		$source_templates = $source_templates.append({ glyphs: Semantics.IndexRange.from_start_and_length({ start: template_start, length: $visited }) })
		$source_index = $source_index + 1
	}
	var $advances = List.with_capacity(requests.len())
	var $clusters = List.with_capacity($planned_clusters)
	var $glyph_indices = List.with_capacity($planned_scalars)
	var $glyphs = List.with_capacity($planned_scalars)
	var $runs = List.with_capacity(requests.len())
	var $cluster_visits = 0
	var $glyph_visits = 0
	var $scalar_visits = 0
	var $utf8_bytes = 0
	var $request_index = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		source_record = list_at(sources, request.source.index())
		source = source_record.unicode
		analysis = source_record.analysis
		size = request.size.raw()

		source_bytes = source.count_utf8_bytes()
		scalar_count = analysis.work.scalar_visits
		cluster_count = analysis.graphemes.len()

		cluster_start = $clusters.len()
		glyph_start = $glyphs.len()
		template = list_at($source_templates, request.source.index())
		var $advance_total = 0
		var $visited = 0
		while $visited < template.glyphs.length() {
			template_glyph = list_at($template_glyphs, template.glyphs.start() + $visited)
			advance = scale_advance(template_glyph.width, size, font.metrics.units_per_em)?
			$advance_total = checked_add($advance_total, advance)?
			glyph_index = $glyphs.len()
			$glyphs = $glyphs.append({
				advance_x: Layout.Unit.from_raw(advance.to_i64_wrap()),
				advance_y: zero_unit,
				id: Text.GlyphId.from_raw(template_glyph.glyph),
				offset_x: zero_unit,
				offset_y: zero_unit,
			})
			$clusters = $clusters.append({
				glyphs: Semantics.IndexRange.from_start_and_length({ start: $glyph_indices.len(), length: 1 }),
				kind: OneToOne,
				source: {
					scalars: Semantics.IndexRange.from_start_and_length({ start: template_glyph.scalar_index, length: 1 }),
					utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: template_glyph.byte_start, length: template_glyph.byte_end - template_glyph.byte_start }),
				},
			})
			$glyph_indices = $glyph_indices.append(glyph_index)
			$visited = $visited + 1
		}
		if $visited != scalar_count {
			return Err(AnalysisMismatch(ScalarFacts))
		}

		$runs = $runs.append({
			actual_text: FromOccurrence,
			clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start, length: cluster_count }),
			direction: options.direction,
			glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start, length: scalar_count }),
			id: Text.RunId.from_index($request_index),
			instance: options.instance,
			language: options.language,
			script: options.script,
			size: request.size,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: scalar_count }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: source_bytes }),
			},
			substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			unicode: OccurrenceText(request.occurrence),
			writing_mode: options.writing_mode,
		})
		$advances = $advances.append(Layout.Unit.from_raw($advance_total.to_i64_wrap()))
		$cluster_visits = checked_add($cluster_visits, $visited)?
		$glyph_visits = checked_add($glyph_visits, $visited)?
		$scalar_visits = checked_add($scalar_visits, $visited)?
		$utf8_bytes = checked_add($utf8_bytes, source_bytes)?
		$request_index = $request_index + 1
	}
	Ok({
		advances: $advances,
		inter_runs: [],
		store: {
			clusters: $clusters,
			glyph_indices: $glyph_indices,
			glyphs: $glyphs,
			runs: $runs,
			substitutions: [],
			transformations: [],
		},
		work: { cluster_visits: $cluster_visits, glyph_visits: $glyph_visits, metric_reads: $metric_reads, scalar_visits: $scalar_visits, script_run_visits: $script_run_visits, utf8_bytes: $utf8_bytes },
	})
}

## One template glyph per grapheme cluster of one unique source, carrying the
## planner-assigned dense font. The width stays in that font's units; each
## request scales it with its own size and the assigned font's em square.
SelectedGlyphTemplate : { byte_end : U64, byte_start : U64, font : U64, glyph : U32, scalar_index : U64, width : U16 }

InterSelection : [InterLatin(KernelShape.InterLatinPlan), NoInterLatin]

InterSource : [Ordinary, Shaped(List(KernelLatinShape.Glyph)), Unseen]

initial_inter_sources : InterSelection, U64 -> List(InterSource)
initial_inter_sources = |selection, count| match selection {
	NoInterLatin => []
	InterLatin(_) => List.repeat(Unseen, count)
}

## Prepare the first eligible use of an interned source. Every later use has
## the same exact font, plan and entire scalar range, independent of size.
build_inter_source : KernelShape.InterLatinPlan, KernelFont.Inspection, KernelShape.SimpleSource, KernelShape.SelectedBatchRequest, U64 -> Try({ value : InterSource, work : U64 }, KernelShape.Error)
build_inter_source = |latin, font, source, request, index| {
	if request.clusters.start() != 0 or request.clusters.length() != source.analysis.graphemes.len() {
		return Err(SelectedRequestInvalid({ reason: ClusterRange, request: index }))
	}
	match KernelLatinShape.input(source.unicode, { analysis: source.analysis, max_run_scalars: latin.max_scalars }) ? |reason| InterLatin({ request: index, reason }) {
		OutsidePolicy => Ok({ value: Ordinary, work: 0 })
		Eligible(scalars) => {
			ready = KernelLatinShape.shape(latin.plan, { inspection: font, scalars, analysis: source.analysis }) ? |reason| InterLatin({ request: index, reason })
			Ok({ value: Shaped(ready.glyphs), work: ready.scalar_visits })
		}
	}
}

shape_selected_batch_horizontal : List(KernelFont.Inspection), List(KernelShape.SimpleSource), KernelShape.SelectedBatchOptions, List(KernelShape.SelectedBatchRequest), KernelShape.Limits, InterSelection -> Try(KernelShape.Batch, KernelShape.Error)
shape_selected_batch_horizontal = |fonts, sources, options, requests, limits, inter| {
	if options.direction != LeftToRight {
		return Err(UnsupportedDirection(options.direction))
	}
	if options.writing_mode != Horizontal {
		return Err(UnsupportedWritingMode(options.writing_mode))
	}
	if requests.len() == 0 {
		return Err(EmptySource)
	}

	# Pass one validates groups whose cluster ranges exactly partition one
	# source, dense font identities, and cumulative limits.
	var $assignments = List.repeat([], sources.len())
	var $source_seen = List.repeat(False, sources.len())

	# Splits of repeated groups that differ from their source's primary
	# split, and each request's template: 0 is its source's primary split,
	# k > 0 is `$variants[k - 1]`. Both stay empty (unallocated) until a
	# split first differs.
	var $variants = []
	var $request_variants = []
	var $group_split = []
	var $group_differs = False
	var $group_first_request = 0
	var $planned_clusters = 0
	var $planned_scalars = 0
	var $planned_source_bytes = 0
	var $group_source = sources.len()
	var $group_cursor = 0
	var $script_cursor = ScanScripts
	var $group_open = False
	var $group_writes = False
	var $request_index = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		source_index = request.source.index()
		if source_index >= sources.len() {
			return Err(InvalidSource({ request: $request_index, source: source_index }))
		}
		if request.size <= 0 {
			return Err(SelectedRequestInvalid({ reason: Size, request: $request_index }))
		}
		if request.instance.index() >= fonts.len() {
			return Err(SelectedRequestInvalid({ reason: FontIndex, request: $request_index }))
		}
		source = list_at(sources, source_index)
		cluster_count = source.analysis.graphemes.len()
		scalar_count = source.analysis.work.scalar_visits
		if source.unicode.count_utf8_bytes() == 0 or scalar_count == 0 or cluster_count == 0 {
			return Err(EmptySource)
		}
		if cluster_count != scalar_count {
			return Err(AnalysisMismatch(GraphemeFacts))
		}

		## A group stays open until its cursor reaches the end of its source;
		## the next request must then continue it exactly where it stopped.
		continues_group = $group_open and $group_cursor != list_at(sources, $group_source).analysis.graphemes.len()
		if continues_group {
			if $group_source != source_index {
				return Err(SelectedRequestInvalid({ reason: Coverage, request: $request_index }))
			}
		} else {
			$group_source = source_index
			$group_cursor = 0
			$script_cursor = selected_script_cursor(source.analysis.script_runs, source.unicode.count_utf8_bytes(), scalar_count)
			$group_open = True
			$group_writes = list_at($source_seen, source_index) == False
			$group_differs = False
			$group_first_request = $request_index
			$source_seen = list_set($source_seen, source_index, True)
		}
		range_start = request.clusters.start()
		range_length = request.clusters.length()
		if range_length == 0 or range_start != $group_cursor or range_start > cluster_count or range_length > cluster_count - range_start {
			return Err(SelectedRequestInvalid({ reason: ClusterRange, request: $request_index }))
		}
		range_end_index = range_start + range_length
		script = request.script.to_str()
		$script_cursor = match $script_cursor {
			ScanScripts => {
				validate_selected_script(source.analysis.script_runs, range_start, range_end_index, script, $request_index)?
				ScanScripts
			}
			TrackScript(start) => {
				advanced = advance_selected_script(source.analysis.script_runs, start, range_start, range_end_index, script, $request_index)?
				TrackScript(advanced.next)
			}
		}
		font_index = request.instance.index()
		if $group_writes {
			# Keep the primary split uniquely owned until the entire group
			# closes. Publishing it here would share it with the source
			# table while the next request updates it.
			if range_start == 0 {
				$group_split = List.repeat(fonts.len(), cluster_count)
			}
			var $cluster = range_start
			while $cluster < range_end_index {
				$group_split = list_set($group_split, $cluster, font_index)
				$cluster = $cluster + 1
			}
		} else {
			# A repeated group reuses the primary split while it agrees. At
			# its first differing cluster it copies the primary split, whose
			# earlier clusters it matched, and continues in that copy.
			var $cluster = range_start
			while $cluster < range_end_index {
				if !$group_differs and list_at(list_at($assignments, source_index), $cluster) != font_index {
					$group_split = list_at($assignments, source_index)
					$group_differs = True
				}
				if $group_differs {
					$group_split = list_set($group_split, $cluster, font_index)
				}
				$cluster = $cluster + 1
			}
		}
		grapheme_start = list_at(source.analysis.graphemes, range_start)
		grapheme_last = list_at(source.analysis.graphemes, range_end_index - 1)
		request_bytes = if (grapheme_last.byte_end >= grapheme_start.byte_start) grapheme_last.byte_end - grapheme_start.byte_start else 0
		$planned_source_bytes = checked_add($planned_source_bytes, request_bytes)?
		$planned_scalars = checked_add($planned_scalars, range_length)?
		$planned_clusters = checked_add($planned_clusters, range_length)?
		check_limit($planned_source_bytes, limits.max_source_bytes, SourceBytes)?
		check_limit($planned_scalars, limits.max_scalars, Scalars)?
		check_limit($planned_scalars, limits.max_glyphs, Glyphs)?
		check_limit($planned_clusters, limits.max_clusters, Clusters)?
		$group_cursor = range_end_index
		if $group_writes and range_end_index == cluster_count {
			$assignments = list_set($assignments, source_index, $group_split)
			$group_split = []
		} else if $group_differs and range_end_index == cluster_count {
			## The group is complete and its split differs: record it as a
			## variant and point every request of the group at it.
			$variants = $variants.append({ assignment: $group_split, source: source_index })
			$group_split = []
			$group_differs = False
			if $request_variants.is_empty() {
				$request_variants = List.repeat(0, requests.len())
			}
			variant = $variants.len()
			var $member = $group_first_request
			while $member <= $request_index {
				$request_variants = list_set($request_variants, $member, variant)
				$member = $member + 1
			}
		}
		$request_index = $request_index + 1
	}
	if $group_open and $group_cursor != list_at(sources, $group_source).analysis.graphemes.len() {
		return Err(SelectedRequestInvalid({ reason: Coverage, request: requests.len() }))
	}

	## Pass two walks each requested unique source once for its primary split,
	## and once more for each differing split, validating its grapheme facts
	## and resolving the assigned font's glyph and metrics per cluster. No
	## coverage search happens here: the assignment is the planner's
	## completed selection fact. Template `j` is source `j`'s primary split
	## for `j < sources.len()`, else variant `j - sources.len()`.
	template_count = sources.len() + $variants.len()
	var $source_templates = List.with_capacity(template_count)
	var $template_glyphs = []
	var $metric_reads = 0
	var $script_run_visits = 0
	var $template_index = 0
	while $template_index < template_count {
		(template_source, assignment) = if $template_index < sources.len() {
			($template_index, list_at($assignments, $template_index))
		} else {
			variant = list_at($variants, $template_index - sources.len())
			(variant.source, variant.assignment)
		}
		source_record = list_at(sources, template_source)
		template_start = $template_glyphs.len()
		if assignment.is_empty() {
			$source_templates = $source_templates.append({ glyphs: Semantics.IndexRange.from_start_and_length({ start: template_start, length: 0 }) })
		} else {
			source = source_record.unicode
			analysis = source_record.analysis
			source_bytes = source.count_utf8_bytes()
			scalar_count = analysis.work.scalar_visits
			validate_script_structure(analysis.script_runs, source_bytes, scalar_count)?
			$script_run_visits = checked_add($script_run_visits, analysis.script_runs.len())?
			var $visited = 0
			for located in Scalar.iter(source) {
				if $visited >= scalar_count {
					return Err(AnalysisMismatch(ScalarFacts))
				}
				grapheme = list_at(analysis.graphemes, $visited)
				grapheme_scalars = if (grapheme.scalar_end >= grapheme.scalar_start) grapheme.scalar_end - grapheme.scalar_start else 0
				if grapheme_scalars != 1 {
					return Err(UnsupportedCluster({ grapheme: $visited, scalars: grapheme_scalars }))
				}
				byte_start = ByteRange.start(located.byte_range)
				byte_end = ByteRange.end(located.byte_range)
				if grapheme.scalar_start != located.scalar_index or grapheme.scalar_end != located.scalar_index + 1 or grapheme.byte_start != byte_start or grapheme.byte_end != byte_end {
					return Err(AnalysisMismatch(GraphemeFacts))
				}
				font_index = list_at(assignment, $visited)
				if font_index >= fonts.len() {
					return Err(SelectedRequestInvalid({ reason: Coverage, request: requests.len() }))
				}
				font = list_at(fonts, font_index)
				scalar = Scalar.to_u32(located.scalar)
				glyph = match KernelFont.glyph_for_scalar(font, scalar) {
					None => return Err(MissingGlyph({ scalar, scalar_index: located.scalar_index }))
					Some(0) => return Err(NotdefGlyph({ scalar, scalar_index: located.scalar_index }))
					Some(value) => value
				}
				width = KernelFont.advance_width(font, glyph) ? |_| MetricFailure(glyph)
				$template_glyphs = $template_glyphs.append({ byte_end, byte_start, font: font_index, glyph, scalar_index: located.scalar_index, width })
				$metric_reads = checked_add($metric_reads, 1)?
				$visited = $visited + 1
			}
			if $visited != scalar_count {
				return Err(AnalysisMismatch(ScalarFacts))
			}
			$source_templates = $source_templates.append({ glyphs: Semantics.IndexRange.from_start_and_length({ start: template_start, length: $visited }) })
		}
		$template_index = $template_index + 1
	}

	# Pass three materializes the dense store: one physical run per request,
	# scaling the assigned font's template metrics by the request size.
	var $advances = List.with_capacity(requests.len())
	var $clusters = List.with_capacity($planned_clusters)
	var $glyph_indices = List.with_capacity($planned_scalars)
	var $glyphs = List.with_capacity($planned_scalars)
	var $runs = List.with_capacity(requests.len())
	var $cluster_visits = 0
	var $glyph_visits = 0
	var $scalar_visits = 0
	var $utf8_bytes = 0
	# Each eligible complete source is shaped once in font units. Repeated
	# placements reuse its accepted template and scale only their own glyphs.
	var $inter_sources = initial_inter_sources(inter, sources.len())
	var $inter_runs = if ($inter_sources.is_empty()) [] else List.with_capacity(requests.len())
	$request_index = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		source_index = request.source.index()
		variant = if ($request_variants.is_empty()) 0 else list_at($request_variants, $request_index)
		template = list_at($source_templates, if (variant == 0) source_index else sources.len() + variant - 1)
		size = request.size.raw()
		range_start = request.clusters.start()
		range_length = request.clusters.length()
		font_index = request.instance.index()
		font = list_at(fonts, font_index)
		cluster_start = $clusters.len()
		glyph_start = $glyphs.len()
		var $advance_total = 0
		var $run_byte_start = 0
		var $run_byte_end = 0
		var $selected_inter = []
		match inter {
			InterLatin(latin) if font_index == latin.face and list_at(latin.paragraphs, $request_index) => {
				held = list_at($inter_sources, source_index)
				var $source = held
				if match held {
					Unseen => True
					_ => False
				} {
					built = build_inter_source(latin, font, list_at(sources, source_index), request, $request_index)?
					$inter_sources = list_set($inter_sources, source_index, built.value)
					$scalar_visits = checked_add($scalar_visits, built.work)?
					$source = built.value
				}
				match $source {
					Shaped(glyphs) => {
						$selected_inter = glyphs
					}
					_ => {}
				}
			}
			_ => {}
		}
		if !$inter_sources.is_empty() {
			$inter_runs = $inter_runs.append(!$selected_inter.is_empty())
		}
		var $visited = 0
		if $selected_inter.is_empty() {
			while $visited < range_length {
				template_glyph = list_at($template_glyphs, template.glyphs.start() + range_start + $visited)
				if template_glyph.font != font_index {
					return Err(SelectedRequestInvalid({ reason: SplitMismatch, request: $request_index }))
				}
				advance = scale_advance(template_glyph.width, size, font.metrics.units_per_em)?
				$advance_total = checked_add($advance_total, advance)?
				if $visited == 0 {
					$run_byte_start = template_glyph.byte_start
				}
				$run_byte_end = template_glyph.byte_end
				glyph_index = $glyphs.len()
				$glyphs = $glyphs.append({
					advance_x: Layout.Unit.from_raw(advance.to_i64_wrap()),
					advance_y: zero_unit,
					id: Text.GlyphId.from_raw(template_glyph.glyph),
					offset_x: zero_unit,
					offset_y: zero_unit,
				})
				$clusters = $clusters.append({
					glyphs: Semantics.IndexRange.from_start_and_length({ start: $glyph_indices.len(), length: 1 }),
					kind: OneToOne,
					source: {
						scalars: Semantics.IndexRange.from_start_and_length({ start: template_glyph.scalar_index, length: 1 }),
						utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: template_glyph.byte_start, length: template_glyph.byte_end - template_glyph.byte_start }),
					},
				})
				$glyph_indices = $glyph_indices.append(glyph_index)
				$visited = $visited + 1
			}
		} else {
			for shaped in $selected_inter {
				entry = inter_entry(shaped, size, font.metrics.units_per_em, $glyph_indices.len())?
				$advance_total = checked_add($advance_total, entry.glyph.advance_x.raw().to_u64_wrap())?
				if $visited == 0 {
					$run_byte_start = shaped.range.byte_start
				}
				$run_byte_end = shaped.range.byte_end
				$glyph_indices = $glyph_indices.append($glyphs.len())
				$glyphs = $glyphs.append(entry.glyph)
				$clusters = $clusters.append(entry.cluster)
				$visited = $visited + 1
			}
		}

		$runs = $runs.append({
			actual_text: FromOccurrence,
			clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start, length: $visited }),
			direction: options.direction,
			glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start, length: $visited }),
			id: Text.RunId.from_index($request_index),
			instance: request.instance,
			language: request.language,
			script: request.script,
			size: request.size,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: range_start, length: range_length }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: $run_byte_start, length: $run_byte_end - $run_byte_start }),
			},
			substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			unicode: OccurrenceText(request.occurrence),
			writing_mode: options.writing_mode,
		})
		$advances = $advances.append(Layout.Unit.from_raw($advance_total.to_i64_wrap()))
		$cluster_visits = checked_add($cluster_visits, $visited)?
		$glyph_visits = checked_add($glyph_visits, $visited)?
		$scalar_visits = checked_add($scalar_visits, range_length)?
		$utf8_bytes = checked_add($utf8_bytes, $run_byte_end - $run_byte_start)?
		$request_index = $request_index + 1
	}
	Ok({
		advances: $advances,
		inter_runs: $inter_runs,
		store: {
			clusters: $clusters,
			glyph_indices: $glyph_indices,
			glyphs: $glyphs,
			runs: $runs,
			substitutions: [],
			transformations: [],
		},
		work: { cluster_visits: $cluster_visits, glyph_visits: $glyph_visits, metric_reads: $metric_reads, scalar_visits: $scalar_visits, script_run_visits: $script_run_visits, utf8_bytes: $utf8_bytes },
	})
}

## Partial-source requests use earlier grapheme facts as a random-access UTF-8
## index. The whole-source selected shaper above keeps its partition contract.
shape_ranged_selected : List(KernelFont.Inspection), List(KernelShape.SimpleSource), KernelShape.SelectedBatchOptions, List(KernelShape.SelectedBatchRequest), KernelShape.Limits, InterSelection, [NoReuse, Reuse(KernelShape.NominalReuse)] -> Try(KernelShape.Batch, KernelShape.Error)
shape_ranged_selected = |fonts, sources, options, requests, limits, inter, reuse| {
	if options.direction != LeftToRight {
		return Err(UnsupportedDirection(options.direction))
	}
	if options.writing_mode != Horizontal {
		return Err(UnsupportedWritingMode(options.writing_mode))
	}
	var $seen = List.repeat(False, sources.len())
	var $script_run_visits = 0
	var $planned = 0
	var $planned_bytes = 0
	var $request = 0
	while $request < requests.len() {
		request = list_at(requests, $request)
		if request.source.index() >= sources.len() {
			return Err(InvalidSource({ request: $request, source: request.source.index() }))
		}
		if request.instance.index() >= fonts.len() {
			return Err(SelectedRequestInvalid({ reason: FontIndex, request: $request }))
		}
		if request.size <= 0 {
			return Err(InvalidSize(request.size.raw()))
		}
		analysis = list_at(sources, request.source.index()).analysis
		if !list_at($seen, request.source.index()) {
			validate_script_structure(analysis.script_runs, list_at(sources, request.source.index()).unicode.count_utf8_bytes(), analysis.work.scalar_visits)?
			$script_run_visits = checked_add($script_run_visits, analysis.script_runs.len())?
			$seen = list_set($seen, request.source.index(), True)
		}
		start = request.clusters.start()
		length = request.clusters.length()
		if length == 0 or start > analysis.graphemes.len() or length > analysis.graphemes.len() - start or analysis.graphemes.len() != analysis.work.scalar_visits {
			return Err(SelectedRequestInvalid({ reason: ClusterRange, request: $request }))
		}
		first = list_at(analysis.graphemes, start)
		last = list_at(analysis.graphemes, start + length - 1)
		if last.byte_end < first.byte_start or last.byte_end > list_at(sources, request.source.index()).unicode.count_utf8_bytes() {
			return Err(AnalysisMismatch(GraphemeFacts))
		}
		$planned_bytes = checked_add($planned_bytes, last.byte_end - first.byte_start)?
		check_limit($planned_bytes, limits.max_source_bytes, SourceBytes)?
		$planned = checked_add($planned, length)?
		check_limit($planned, limits.max_clusters, Clusters)?
		check_limit($planned, limits.max_glyphs, Glyphs)?
		check_limit($planned, limits.max_scalars, Scalars)?
		$request = $request + 1
	}
	planned = $planned
	var $metric_reads = 0

	var $advances = List.with_capacity(requests.len())
	var $clusters = List.with_capacity(planned)
	var $glyph_indices = List.with_capacity(planned)
	var $glyphs = List.with_capacity(planned)
	var $runs = List.with_capacity(requests.len())
	var $cluster_visits = 0
	var $glyph_visits = 0
	var $scalar_visits = 0
	var $utf8_bytes = 0
	var $inter_sources = initial_inter_sources(inter, sources.len())
	var $inter_runs = if ($inter_sources.is_empty()) [] else List.with_capacity(requests.len())
	var $request_index = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		source_index = request.source.index()
		source = list_at(sources, source_index)
		size = request.size.raw()
		range_start = request.clusters.start()
		range_length = request.clusters.length()
		font_index = request.instance.index()
		font = list_at(fonts, font_index)
		$script_run_visits = checked_add($script_run_visits, check_ranged_script(source.analysis.script_runs, range_start, range_start + range_length, request.script.to_str(), $request_index)?)?
		cluster_start = $clusters.len()
		glyph_start = $glyphs.len()
		var $advance_total = 0
		var $run_byte_start = 0
		var $run_byte_end = 0
		var $selected_inter = []
		match inter {
			InterLatin(latin) if font_index == latin.face and list_at(latin.paragraphs, $request_index) => {
				held = list_at($inter_sources, source_index)
				var $source = held
				if match held {
					Unseen => True
					_ => False
				} {
					built = build_inter_source(latin, font, list_at(sources, source_index), request, $request_index)?
					$inter_sources = list_set($inter_sources, source_index, built.value)
					$scalar_visits = checked_add($scalar_visits, built.work)?
					$source = built.value
				}
				match $source {
					Shaped(glyphs) => {
						$selected_inter = glyphs
					}
					_ => {}
				}
			}
			_ => {}
		}
		if !$inter_sources.is_empty() {
			$inter_runs = $inter_runs.append(!$selected_inter.is_empty())
		}
		var $visited = 0
		cached = match reuse {
			Reuse(prior) => match list_at(prior.runs, $request_index) {
				Reuse(index) => Cached({ index, prior })
				Fresh => Fresh
			}
			NoReuse => Fresh
		}
		match cached {
			Cached({ index, prior }) => {
				old = list_at(prior.store.runs, index)
				$run_byte_start = old.source.utf8_bytes.start()
				$run_byte_end = $run_byte_start + old.source.utf8_bytes.length()
				$advance_total = list_at(prior.advances, index).raw().to_u64_wrap()
				while $visited < range_length {
					cluster = list_at(prior.store.clusters, old.clusters.start() + $visited)
					glyph = list_at(prior.store.glyphs, old.glyphs.start() + $visited)
					glyph_range = Semantics.IndexRange.from_start_and_length({ start: $glyph_indices.len(), length: 1 })
					$glyph_indices = $glyph_indices.append($glyphs.len())
					$glyphs = $glyphs.append(glyph)
					$clusters = $clusters.append({ ..cluster, glyphs: glyph_range })
					$visited = $visited + 1
				}
			}
			Fresh => {
				if $selected_inter.is_empty() {
					bytes = source.unicode.to_utf8()
					while $visited < range_length {
						grapheme = list_at(source.analysis.graphemes, range_start + $visited)
						if grapheme.scalar_start != range_start + $visited or grapheme.scalar_end != grapheme.scalar_start + 1 {
							return Err(UnsupportedCluster({ grapheme: range_start + $visited, scalars: if (grapheme.scalar_end >= grapheme.scalar_start) grapheme.scalar_end - grapheme.scalar_start else 0 }))
						}
						scalar = ranged_scalar(bytes, grapheme.byte_start, grapheme.byte_end)?
						glyph = match KernelFont.glyph_for_scalar(font, scalar) {
							None => return Err(MissingGlyph({ scalar, scalar_index: grapheme.scalar_start }))
							Some(0) => return Err(NotdefGlyph({ scalar, scalar_index: grapheme.scalar_start }))
							Some(value) => value
						}
						width = KernelFont.advance_width(font, glyph) ? |_| MetricFailure(glyph)
						$metric_reads = checked_add($metric_reads, 1)?
						template_glyph = { byte_start: grapheme.byte_start, byte_end: grapheme.byte_end, scalar_index: grapheme.scalar_start, glyph, width }
						advance = scale_advance(template_glyph.width, size, font.metrics.units_per_em)?
						$advance_total = checked_add($advance_total, advance)?
						if $visited == 0 {
							$run_byte_start = template_glyph.byte_start
						}
						$run_byte_end = template_glyph.byte_end
						glyph_index = $glyphs.len()
						$glyphs = $glyphs.append({
							advance_x: Layout.Unit.from_raw(advance.to_i64_wrap()),
							advance_y: zero_unit,
							id: Text.GlyphId.from_raw(template_glyph.glyph),
							offset_x: zero_unit,
							offset_y: zero_unit,
						})
						$clusters = $clusters.append({
							glyphs: Semantics.IndexRange.from_start_and_length({ start: $glyph_indices.len(), length: 1 }),
							kind: OneToOne,
							source: {
								scalars: Semantics.IndexRange.from_start_and_length({ start: template_glyph.scalar_index, length: 1 }),
								utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: template_glyph.byte_start, length: template_glyph.byte_end - template_glyph.byte_start }),
							},
						})
						$glyph_indices = $glyph_indices.append(glyph_index)
						$visited = $visited + 1
					}
				} else {
					for shaped in $selected_inter {
						entry = inter_entry(shaped, size, font.metrics.units_per_em, $glyph_indices.len())?
						$advance_total = checked_add($advance_total, entry.glyph.advance_x.raw().to_u64_wrap())?
						if $visited == 0 {
							$run_byte_start = shaped.range.byte_start
						}
						$run_byte_end = shaped.range.byte_end
						$glyph_indices = $glyph_indices.append($glyphs.len())
						$glyphs = $glyphs.append(entry.glyph)
						$clusters = $clusters.append(entry.cluster)
						$visited = $visited + 1
					}
				}
			}
		}

		$runs = $runs.append({
			actual_text: FromOccurrence,
			clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start, length: $visited }),
			direction: options.direction,
			glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start, length: $visited }),
			id: Text.RunId.from_index($request_index),
			instance: request.instance,
			language: request.language,
			script: request.script,
			size: request.size,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: range_start, length: range_length }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: $run_byte_start, length: $run_byte_end - $run_byte_start }),
			},
			substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			unicode: OccurrenceText(request.occurrence),
			writing_mode: options.writing_mode,
		})
		$advances = $advances.append(Layout.Unit.from_raw($advance_total.to_i64_wrap()))
		$cluster_visits = checked_add($cluster_visits, $visited)?
		$glyph_visits = checked_add($glyph_visits, $visited)?
		$scalar_visits = checked_add($scalar_visits, range_length)?
		$utf8_bytes = checked_add($utf8_bytes, $run_byte_end - $run_byte_start)?
		check_limit($utf8_bytes, limits.max_source_bytes, SourceBytes)?
		$request_index = $request_index + 1
	}
	Ok({
		advances: $advances,
		inter_runs: $inter_runs,
		store: {
			clusters: $clusters,
			glyph_indices: $glyph_indices,
			glyphs: $glyphs,
			runs: $runs,
			substitutions: [],
			transformations: [],
		},
		work: { cluster_visits: $cluster_visits, glyph_visits: $glyph_visits, metric_reads: $metric_reads, scalar_visits: $scalar_visits, script_run_visits: $script_run_visits, utf8_bytes: $utf8_bytes },
	})
}

## Binary search locates the first itemization run touched by this request;
## only overlapped runs are visited, including on repeated canonical sources.
check_ranged_script : List(KernelUnicode.ScriptRun), U64, U64, Str, U64 -> Try(U64, KernelShape.Error)
check_ranged_script = |runs, start, end, expected, request| {
	var $low = 0
	var $high = runs.len()
	var $visits = 0
	while $low < $high {
		middle = $low + ($high - $low) // 2
		$visits = $visits + 1
		if list_at(runs, middle).range.scalar_end <= start {
			$low = middle + 1
		} else {
			$high = middle
		}
	}
	var $index = $low
	var $cursor = start
	while $index < runs.len() and $cursor < end {
		run = list_at(runs, $index)
		$visits = $visits + 1
		if run.range.scalar_start > $cursor or run.range.scalar_end <= $cursor or !script_compatible(run.script, expected) {
			return Err(SelectedRequestInvalid({ reason: Script, request }))
		}
		$cursor = U64.min(end, run.range.scalar_end)
		$index = $index + 1
	}
	if ($cursor != end) Err(SelectedRequestInvalid({ reason: Script, request })) else Ok($visits)
}

## A Unicode analysis supplies a whole one-scalar grapheme range. Decode at
## most four UTF-8 bytes at that exact offset without allocating a substring.
ranged_scalar : List(U8), U64, U64 -> Try(U32, KernelShape.Error)
ranged_scalar = |bytes, start, end| {
	if start >= end or end > bytes.len() or end - start > 4 {
		return Err(AnalysisMismatch(GraphemeFacts))
	}
	first = list_at(bytes, start).to_u32()
	length = end - start
	initial = if length == 1 and first < 128 {
		first
	} else if length == 2 and first >= 194 and first < 224 {
		first.bitwise_and(31)
	} else if length == 3 and first >= 224 and first < 240 {
		first.bitwise_and(15)
	} else if length == 4 and first >= 240 and first < 245 {
		first.bitwise_and(7)
	} else {
		return Err(AnalysisMismatch(GraphemeFacts))
	}
	var $scalar = initial
	var $index = start + 1
	while $index < end {
		byte = list_at(bytes, $index).to_u32()
		if byte < 128 or byte >= 192 {
			return Err(AnalysisMismatch(GraphemeFacts))
		}
		$scalar = $scalar * 64 + byte.bitwise_and(63)
		$index = $index + 1
	}
	minimum = if (length == 1) 0 else if (length == 2) 128 else if (length == 3) 2048 else 65536
	if ($scalar < minimum or $scalar > 1114111 or ($scalar >= 55296 and $scalar <= 57343)) Err(AnalysisMismatch(GraphemeFacts)) else Ok($scalar)
}

## Decode a two-byte Greek scalar at its source offset.
expect ranged_scalar("aα木😀".to_utf8(), 1, 3) == Ok(945)

## Decode a three-byte CJK scalar at its source offset.
expect ranged_scalar("aα木😀".to_utf8(), 3, 6) == Ok(26408)

## Decode a four-byte supplementary scalar at its source offset.
expect ranged_scalar("aα木😀".to_utf8(), 6, 10) == Ok(128512)

## Reject a range that starts at a UTF-8 continuation byte.
expect ranged_scalar("α".to_utf8(), 1, 2) == Err(AnalysisMismatch(GraphemeFacts))

## Reject a range that ends inside a scalar.
expect ranged_scalar("α".to_utf8(), 0, 1) == Err(AnalysisMismatch(GraphemeFacts))

## Reject an overlong UTF-8 encoding of NUL.
expect ranged_scalar([192, 128], 0, 2) == Err(AnalysisMismatch(GraphemeFacts))

## Structural continuity of the itemization runs over one source, without a
## whole-source script requirement: per-request scripts are validated against
## the exact overlapped runs instead.
validate_script_structure : List(KernelUnicode.ScriptRun), U64, U64 -> Try({}, KernelShape.Error)
validate_script_structure = |runs, source_bytes, scalar_count| {
	if runs.len() == 0 {
		return Err(AnalysisMismatch(ScriptFacts))
	}
	var $byte_cursor = 0
	var $scalar_cursor = 0
	var $index = 0
	while $index < runs.len() {
		run = list_at(runs, $index)
		if run.range.byte_start != $byte_cursor or run.range.scalar_start != $scalar_cursor or run.range.byte_end < run.range.byte_start or run.range.scalar_end < run.range.scalar_start {
			return Err(AnalysisMismatch(ScriptFacts))
		}
		$byte_cursor = run.range.byte_end
		$scalar_cursor = run.range.scalar_end
		$index = $index + 1
	}
	if $byte_cursor != source_bytes or $scalar_cursor != scalar_count {
		return Err(AnalysisMismatch(ScriptFacts))
	}
	Ok({})
}

SelectedScriptCursor : [ScanScripts, TrackScript(U64)]

## Ordered analyses can reuse the cursor across requests in each full
## source group. Keep the old overlap check on structurally malformed
## analyses so the first request error still precedes a template error.
selected_script_cursor : List(KernelUnicode.ScriptRun), U64, U64 -> SelectedScriptCursor
selected_script_cursor = |runs, source_bytes, scalar_count| {
	if runs.len() <= 1 {
		return ScanScripts
	}
	match validate_script_structure(runs, source_bytes, scalar_count) {
		Ok(_) => TrackScript(0)
		Err(_) => ScanScripts
	}
}

advance_selected_script : List(KernelUnicode.ScriptRun), U64, U64, U64, Str, U64 -> Try({ next : U64, visits : U64 }, KernelShape.Error)
advance_selected_script = |runs, index, scalar_start, scalar_end, expected, request| {
	var $index = index
	while $index < runs.len() {
		run = list_at(runs, $index)
		if run.range.scalar_end > scalar_start {
			if run.range.scalar_start >= scalar_end or !script_compatible(run.script, expected) {
				return Err(SelectedRequestInvalid({ reason: Script, request }))
			}
			if run.range.scalar_end >= scalar_end {
				next = if (run.range.scalar_end == scalar_end) $index + 1 else $index
				return Ok({ next, visits: $index - index + 1 })
			}
		}
		$index = $index + 1
	}
	Err(SelectedRequestInvalid({ reason: Script, request }))
}

## Every itemization run overlapping the request's scalar range must carry the
## request's exact selected script (with the Latin common/inherited allowance
## the simple path already grants). One scalar per cluster keeps scalar and
## cluster coordinates identical here.
validate_selected_script : List(KernelUnicode.ScriptRun), U64, U64, Str, U64 -> Try({}, KernelShape.Error)
validate_selected_script = |runs, scalar_start, scalar_end, expected, request| {
	var $index = 0
	var $checked = False
	while $index < runs.len() {
		run = list_at(runs, $index)
		if run.range.scalar_start < scalar_end and run.range.scalar_end > scalar_start {
			if !script_compatible(run.script, expected) {
				return Err(SelectedRequestInvalid({ reason: Script, request }))
			}
			$checked = True
		}
		$index = $index + 1
	}
	if ($checked) Ok({}) else Err(SelectedRequestInvalid({ reason: Script, request }))
}

# Whole groups of alternating one-scalar scripts inspect exactly one row
# per request after the single structural walk.
selected_script_scale : U64 -> Try(U64, KernelShape.Error)
selected_script_scale = |count| {
	var $runs = List.with_capacity(count)
	var $index = 0
	while $index < count {
		script = if ($index % 2 == 0) "Latn" else "Hani"
		$runs = $runs.append({ range: { byte_start: $index, byte_end: $index + 1, scalar_start: $index, scalar_end: $index + 1 }, script })
		$index = $index + 1
	}
	var $next = 0
	var $visits = 0
	$index = 0
	while $index < count {
		script = if ($index % 2 == 0) "Latn" else "Hani"
		advanced = advance_selected_script($runs, $next, $index, $index + 1, script, $index)?
		$next = advanced.next
		$visits = $visits + advanced.visits
		$index = $index + 1
	}
	Ok($visits)
}

## Script selection visits each entry once at both scales.
expect selected_script_scale(16) == Ok(16) and selected_script_scale(8192) == Ok(8192)

## Check script selection against the authored range order.
expect {
	latin = { range: { byte_start: 0, byte_end: 3, scalar_start: 0, scalar_end: 3 }, script: "Latn" }
	common = { range: { byte_start: 3, byte_end: 4, scalar_start: 3, scalar_end: 4 }, script: "Zyyy" }
	han = { range: { byte_start: 4, byte_end: 7, scalar_start: 4, scalar_end: 5 }, script: "Hani" }
	runs = [latin, common, han]
	first = advance_selected_script(runs, 0, 0, 1, "Latn", 0)?
	second = advance_selected_script(runs, first.next, 1, 4, "Latn", 1)?
	wrong = advance_selected_script(runs, second.next, 4, 5, "Latn", 2)
	unordered = [han, latin, common]
	match (selected_script_cursor(runs, 7, 5), selected_script_cursor(unordered, 7, 5), wrong) {
		(TrackScript(0), ScanScripts, Err(SelectedRequestInvalid({ reason: Script, request: 2 }))) => first.next == 0 and first.visits == 1 and second.next == 2 and second.visits == 2 and validate_selected_script(unordered, 0, 4, "Latn", 1) == Ok({})
		_ => False
	}
}

validate_scripts : List(KernelUnicode.ScriptRun), U64, U64, Str -> Try({}, KernelShape.Error)
validate_scripts = |runs, source_bytes, scalar_count, expected| {
	if runs.len() == 0 {
		return Err(AnalysisMismatch(ScriptFacts))
	}
	var $byte_cursor = 0
	var $scalar_cursor = 0
	var $index = 0
	while $index < runs.len() {
		run = list_at(runs, $index)
		if run.range.byte_start != $byte_cursor or run.range.scalar_start != $scalar_cursor or run.range.byte_end < run.range.byte_start or run.range.scalar_end < run.range.scalar_start {
			return Err(AnalysisMismatch(ScriptFacts))
		}
		if !script_compatible(run.script, expected) {
			return Err(UnsupportedScript({ actual: run.script, expected, run: $index }))
		}
		$byte_cursor = run.range.byte_end
		$scalar_cursor = run.range.scalar_end
		$index = $index + 1
	}
	if $byte_cursor != source_bytes or $scalar_cursor != scalar_count {
		return Err(AnalysisMismatch(ScriptFacts))
	}
	Ok({})
}

script_compatible : Str, Str -> Bool
script_compatible = |actual, expected| actual == expected or (expected == latin_script and (actual == common_script or actual == inherited_script))

AdvancedValidation := [Single({ context : KernelShape.AdvancedContext, font : KernelFont.Inspection }), Selected(KernelShape.SelectedContext)]

validate_advanced_store : KernelFont.Inspection, Str, Text.Store, KernelShape.AdvancedContext, KernelShape.AdvancedLimits -> Try(KernelShape.Validated, KernelShape.Error)
validate_advanced_store = |font, source, store, context, limits| validate_advanced_with_selection(Single({ context, font }), source, store, limits)

validate_advanced_selected_store : Str, Text.Store, KernelShape.SelectedContext, KernelShape.AdvancedLimits -> Try(KernelShape.Validated, KernelShape.Error)
validate_advanced_selected_store = |source, store, context, limits| validate_advanced_with_selection(Selected(context), source, store, limits)

validate_advanced_with_selection : AdvancedValidation, Str, Text.Store, KernelShape.AdvancedLimits -> Try(KernelShape.Validated, KernelShape.Error)
validate_advanced_with_selection = |selection, source, store, limits| {
	source_bytes = source.count_utf8_bytes()
	if source_bytes == 0 or store.runs.len() == 0 {
		return Err(EmptySource)
	}
	check_limit(source_bytes, limits.max_source_bytes, SourceBytes)?
	check_limit(store.runs.len(), limits.max_runs, Runs)?
	check_limit(store.glyphs.len(), limits.max_glyphs, Glyphs)?
	check_limit(store.clusters.len(), limits.max_clusters, Clusters)?
	check_limit(store.glyph_indices.len(), limits.max_glyph_indices, GlyphIndices)?
	check_limit(store.substitutions.len(), limits.max_substitutions, Substitutions)?
	check_limit(store.transformations.len(), limits.max_transformations, Transformations)?
	boundaries = scalar_boundaries(source, limits.max_scalars)?
	scalar_count = boundaries.len() - 1

	var $referenced = List.with_capacity(store.glyphs.len())
	var $glyph_index = 0
	while $glyph_index < store.glyphs.len() {
		$referenced = $referenced.append(zero_marker)
		$glyph_index = $glyph_index + 1
	}

	# Generated discretionary clusters allocate this marker only when the new
	# boundary is actually present. Its dense transformation index keeps
	# validation linear and rejects an orphaned zero-width presentation fact.
	var $generated_transformations = []

	var $source_scalar_cursor = 0
	var $source_byte_cursor = 0
	var $glyph_cursor = 0
	var $cluster_cursor = 0
	var $glyph_reference_cursor = 0
	var $substitution_cursor = 0
	var $transformation_cursor = 0
	var $cluster_visits = 0
	var $glyph_visits = 0
	var $glyph_reference_visits = 0
	var $auxiliary_visits = 0
	var $run_index = 0
	while $run_index < store.runs.len() {
		run = list_at(store.runs, $run_index)
		if run.id.index() != $run_index {
			return Err(AdvancedRunInvalid({ reason: RunId, run: $run_index }))
		}
		font = selected_font_for_run(selection, run, $run_index)?
		if run.writing_mode != Horizontal {
			return Err(UnsupportedWritingMode(run.writing_mode))
		}
		if run.size <= 0 {
			return Err(AdvancedRunInvalid({ reason: Size, run: $run_index }))
		}
		if !valid_text_range(run.source, boundaries, source_bytes, scalar_count) or run.source.scalars.start() != $source_scalar_cursor or run.source.utf8_bytes.start() != $source_byte_cursor {
			return Err(AdvancedRunInvalid({ reason: SourceRange, run: $run_index }))
		}
		run_scalar_end = range_end(run.source.scalars, scalar_count) ? |_| AdvancedRunInvalid({ reason: SourceRange, run: $run_index })
		run_byte_end = range_end(run.source.utf8_bytes, source_bytes) ? |_| AdvancedRunInvalid({ reason: SourceRange, run: $run_index })
		if !range_starts_and_fits(run.glyphs, $glyph_cursor, store.glyphs.len()) or run.glyphs.length() == 0 {
			return Err(AdvancedRunInvalid({ reason: GlyphRange, run: $run_index }))
		}
		if !range_starts_and_fits(run.clusters, $cluster_cursor, store.clusters.len()) or run.clusters.length() == 0 {
			return Err(AdvancedRunInvalid({ reason: ClusterRange, run: $run_index }))
		}
		if !range_starts_and_fits(run.substitutions, $substitution_cursor, store.substitutions.len()) or !range_starts_and_fits(run.transformations, $transformation_cursor, store.transformations.len()) {
			return Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: $run_index }))
		}
		run_glyph_end = range_end(run.glyphs, store.glyphs.len()) ? |_| AdvancedRunInvalid({ reason: GlyphRange, run: $run_index })
		run_cluster_end = range_end(run.clusters, store.clusters.len()) ? |_| AdvancedRunInvalid({ reason: ClusterRange, run: $run_index })
		transformation_end = range_end(run.transformations, store.transformations.len()) ? |_| AdvancedRunInvalid({ reason: AuxiliaryRange, run: $run_index })

		$glyph_index = $glyph_cursor
		while $glyph_index < run_glyph_end {
			glyph = list_at(store.glyphs, $glyph_index)
			glyph_id = glyph.id.raw()
			if glyph_id == 0 or glyph_id.to_u64() >= font.metrics.glyph_count {
				return Err(AdvancedGlyphInvalid({ glyph: $glyph_index, reason: GlyphId }))
			}
			if glyph.advance_x < 0 or glyph.advance_y.raw() != 0 {
				return Err(AdvancedGlyphInvalid({ glyph: $glyph_index, reason: Advance }))
			}
			$glyph_visits = $glyph_visits + 1
			$glyph_index = $glyph_index + 1
		}

		var $cluster_source_scalar = $source_scalar_cursor
		var $cluster_source_byte = $source_byte_cursor
		var $current_cluster = $cluster_cursor
		while $current_cluster < run_cluster_end {
			cluster = list_at(store.clusters, $current_cluster)
			if !valid_text_range(cluster.source, boundaries, source_bytes, scalar_count) or cluster.source.scalars.start() != $cluster_source_scalar or cluster.source.utf8_bytes.start() != $cluster_source_byte {
				return Err(AdvancedClusterInvalid({ cluster: $current_cluster, reason: SourceRange }))
			}
			cluster_scalar_end = range_end(cluster.source.scalars, scalar_count) ? |_| AdvancedClusterInvalid({ cluster: $current_cluster, reason: SourceRange })
			cluster_byte_end = range_end(cluster.source.utf8_bytes, source_bytes) ? |_| AdvancedClusterInvalid({ cluster: $current_cluster, reason: SourceRange })
			if cluster_scalar_end > run_scalar_end or cluster_byte_end > run_byte_end or !range_starts_and_fits(cluster.glyphs, $glyph_reference_cursor, store.glyph_indices.len()) or cluster.glyphs.length() == 0 {
				return Err(AdvancedClusterInvalid({ cluster: $current_cluster, reason: GlyphIndexRange }))
			}
			if !valid_cluster_cardinality(cluster.kind, cluster.source.scalars.length(), cluster.glyphs.length()) {
				return Err(AdvancedClusterInvalid({ cluster: $current_cluster, reason: Cardinality }))
			}
			cluster_reference_end = range_end(cluster.glyphs, store.glyph_indices.len()) ? |_| AdvancedClusterInvalid({ cluster: $current_cluster, reason: GlyphIndexRange })
			while $glyph_reference_cursor < cluster_reference_end {
				referenced_glyph = list_at(store.glyph_indices, $glyph_reference_cursor)
				if referenced_glyph < $glyph_cursor or referenced_glyph >= run_glyph_end {
					return Err(GlyphOutsideRun({ glyph: referenced_glyph, run: $run_index }))
				}
				if list_at($referenced, referenced_glyph) != zero_marker {
					return Err(DuplicateGlyphReference({ glyph: referenced_glyph, run: $run_index }))
				}
				$referenced = list_set($referenced, referenced_glyph, referenced_marker)
				$glyph_reference_visits = $glyph_reference_visits + 1
				$glyph_reference_cursor = $glyph_reference_cursor + 1
			}
			match cluster.kind {
				GeneratedDiscretionaryHyphen({ property: _, transformation }) => {
					if $generated_transformations.is_empty() {
						$generated_transformations = List.repeat(zero_marker, store.transformations.len())
					}
					if transformation < $transformation_cursor or transformation >= store.transformations.len() or transformation >= transformation_end {
						return Err(AdvancedClusterInvalid({ cluster: $current_cluster, reason: GeneratedDiscretionary }))
					}
					fact = list_at(store.transformations, transformation)
					glyph = list_at(store.glyph_indices, cluster.glyphs.start())
					if fact.kind != InsertedDiscretionaryHyphen or fact.glyphs.start() != glyph or fact.glyphs.length() != 1 or fact.source != cluster.source or fact.source.scalars.length() != 0 or fact.source.utf8_bytes.length() != 0 or list_at($generated_transformations, transformation) != zero_marker {
						return Err(AdvancedClusterInvalid({ cluster: $current_cluster, reason: GeneratedDiscretionary }))
					}
					$generated_transformations = list_set($generated_transformations, transformation, referenced_marker)
				}
				_ => {}
			}
			$cluster_source_scalar = cluster_scalar_end
			$cluster_source_byte = cluster_byte_end
			$cluster_visits = $cluster_visits + 1
			$current_cluster = $current_cluster + 1
		}
		if $cluster_source_scalar != run_scalar_end or $cluster_source_byte != run_byte_end {
			return Err(AdvancedRunInvalid({ reason: SourceRange, run: $run_index }))
		}
		$glyph_index = $glyph_cursor
		while $glyph_index < run_glyph_end {
			if list_at($referenced, $glyph_index) == zero_marker {
				return Err(UnreferencedGlyph({ glyph: $glyph_index, run: $run_index }))
			}
			$glyph_index = $glyph_index + 1
		}

		substitution_end = range_end(run.substitutions, store.substitutions.len()) ? |_| AdvancedRunInvalid({ reason: AuxiliaryRange, run: $run_index })
		while $substitution_cursor < substitution_end {
			substitution = list_at(store.substitutions, $substitution_cursor)
			if !range_within(substitution.glyphs, run.glyphs) or substitution.glyphs.length() == 0 or substitution.source.scalars.length() == 0 or !valid_text_range(substitution.source, boundaries, source_bytes, scalar_count) or !text_range_within(substitution.source, run.source) {
				return Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: $run_index }))
			}
			$auxiliary_visits = $auxiliary_visits + 1
			$substitution_cursor = $substitution_cursor + 1
		}
		while $transformation_cursor < transformation_end {
			transformation = list_at(store.transformations, $transformation_cursor)
			generated = transformation.kind == InsertedDiscretionaryHyphen and transformation.source.scalars.length() == 0 and transformation.source.utf8_bytes.length() == 0
			if !range_within(transformation.glyphs, run.glyphs) or transformation.glyphs.length() == 0 or !valid_text_range(transformation.source, boundaries, source_bytes, scalar_count) or !text_range_within(transformation.source, run.source) or (generated and ($generated_transformations.is_empty() or list_at($generated_transformations, $transformation_cursor) == zero_marker)) or (!generated and transformation.source.scalars.length() == 0) {
				return Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: $run_index }))
			}
			$auxiliary_visits = $auxiliary_visits + 1
			$transformation_cursor = $transformation_cursor + 1
		}

		$source_scalar_cursor = run_scalar_end
		$source_byte_cursor = run_byte_end
		$glyph_cursor = run_glyph_end
		$cluster_cursor = run_cluster_end
		$run_index = $run_index + 1
	}
	if $source_scalar_cursor != scalar_count or $source_byte_cursor != source_bytes or $glyph_cursor != store.glyphs.len() or $cluster_cursor != store.clusters.len() or $glyph_reference_cursor != store.glyph_indices.len() or $substitution_cursor != store.substitutions.len() or $transformation_cursor != store.transformations.len() {
		return Err(AdvancedRunInvalid({ reason: SourceRange, run: store.runs.len() }))
	}
	Ok({
		store,
		work: {
			auxiliary_visits: $auxiliary_visits,
			cluster_visits: $cluster_visits,
			glyph_index_visits: $glyph_reference_visits,
			glyph_visits: $glyph_visits,
			run_visits: store.runs.len(),
			scalar_visits: scalar_count,
			utf8_bytes: source_bytes,
		},
	})
}

selected_font_for_run : AdvancedValidation, Text.Run, U64 -> Try(KernelFont.Inspection, KernelShape.Error)
selected_font_for_run = |selection, run, run_index| match selection {
	Single({ context, font }) => {
		if run.instance != context.instance {
			Err(InstanceMismatch({ actual: run.instance, expected: context.instance, run: run_index }))
		} else {
			match run.unicode {
				OccurrenceText(occurrence) => if occurrence != context.occurrence {
					Err(OccurrenceMismatch({ actual: occurrence, expected: context.occurrence, run: run_index }))
				} else {
					Ok(font)
				}
				ArtifactText(_) => Err(ArtifactRunUnsupported({ run: run_index }))
			}
		}
	}
	Selected(context) => {
		match run.unicode {
			OccurrenceText(occurrence) => if occurrence != context.occurrence {
				return Err(OccurrenceMismatch({ actual: occurrence, expected: context.occurrence, run: run_index }))
			}
			ArtifactText(_) => return Err(ArtifactRunUnsupported({ run: run_index }))
		}
		var $index = 0
		var $matching_instance = False
		while $index < context.faces.len() {
			selected = list_at(context.faces, $index)
			if selected.range.instance == run.instance {
				$matching_instance = True
				if selected.range.clusters == run.clusters {
					return Ok(selected.font)
				}
			}
			$index = $index + 1
		}
		if $matching_instance {
			Err(SelectedFaceRangeMismatch({ run: run_index }))
		} else {
			Err(SelectedFaceMissing({ instance: run.instance, run: run_index }))
		}
	}
}

## Prove that one validated store paints exactly the resolved visual cluster
## order, that every run's declared direction is the resolved level's
## direction, and that every scalar UAX #9 marks for mirroring paints its
## mirrored partner's glyph from the same face.
validate_bidi_order : KernelFont.Inspection, Text.Store, KernelBidiBoundary.LineOrder -> Try({}, KernelShape.Error)
validate_bidi_order = |font, store, order| {
	visual = order.visual_clusters
	cluster_start = order.logical_clusters.start()
	cluster_count = order.logical_clusters.length()
	if visual.len() != cluster_count or order.mirrors.len() != cluster_count or cluster_start + cluster_count > store.clusters.len() {
		return Err(BidiOrderInvalid({ reason: ClusterCoverage, visual: visual.len() }))
	}

	## A run's declared direction must be the direction the resolution gives
	## its scalars. A run inside one resolved directional run takes that
	## run's direction; a run spanning several takes the paragraph
	## direction, which is the only direction defined for the whole span.
	## Either way the direction is read from the resolved fact, never from
	## the order glyphs happen to sit in.
	paragraph_direction = if (order.paragraph_level % 2 == 0) LeftToRight else RightToLeft
	var $run_index = 0
	while $run_index < store.runs.len() {
		run = list_at(store.runs, $run_index)
		run_scalar_end = range_end(run.source.scalars, U64.highest) ? |_| BidiOrderInvalid({ reason: SourceRange, visual: $run_index })
		var $overlaps = 0
		var $containing = False
		var $contained_direction = paragraph_direction
		var $visual_run = 0
		while $visual_run < order.visual_runs.len() {
			fact = list_at(order.visual_runs, $visual_run)
			fact_end = fact.logical_scalars.start() + fact.logical_scalars.length()
			if run.source.scalars.start() < fact_end and run_scalar_end > fact.logical_scalars.start() {
				$overlaps = $overlaps + 1
				if run.source.scalars.start() >= fact.logical_scalars.start() and run_scalar_end <= fact_end {
					$containing = True
					$contained_direction = fact.direction
				}
			}
			$visual_run = $visual_run + 1
		}
		if $overlaps == 0 {
			return Err(BidiOrderInvalid({ reason: SourceRange, visual: $run_index }))
		}
		expected_direction = if ($containing) $contained_direction else paragraph_direction
		directions_agree = match (run.direction, expected_direction) {
			(LeftToRight, LeftToRight) => True
			(RightToLeft, RightToLeft) => True
			_ => False
		}
		if !directions_agree {
			return Err(BidiOrderInvalid({ reason: RunDirection, visual: $run_index }))
		}
		$run_index = $run_index + 1
	}

	# The paint sequence is read from the store's own glyph references: a
	# cluster's painted position is where its glyphs sit in the dense glyph
	# buffer. Visual position v must be owned by the resolved cluster.
	var $visual_index = 0
	while $visual_index < visual.len() {
		logical_cluster = list_at(visual, $visual_index)
		if logical_cluster < cluster_start or logical_cluster >= cluster_start + cluster_count {
			return Err(BidiOrderInvalid({ reason: ClusterCoverage, visual: $visual_index }))
		}
		cluster = list_at(store.clusters, logical_cluster)
		if cluster.glyphs.length() != 1 {
			return Err(BidiOrderInvalid({ reason: PaintPosition, visual: $visual_index }))
		}
		reference = cluster.glyphs.start()
		if reference >= store.glyph_indices.len() {
			return Err(BidiOrderInvalid({ reason: PaintPosition, visual: $visual_index }))
		}
		painted = list_at(store.glyph_indices, reference)
		if painted != $visual_index {
			return Err(BidiOrderInvalid({ reason: PaintPosition, visual: $visual_index }))
		}

		mirror = list_at(order.mirrors, $visual_index)
		if painted >= store.glyphs.len() {
			return Err(BidiOrderInvalid({ reason: PaintPosition, visual: $visual_index }))
		}
		painted_glyph = list_at(store.glyphs, painted).id.raw()
		match mirror.glyph {
			Some(mirrored_scalar) => {
				if !mirror.needs_glyph {
					return Err(BidiOrderInvalid({ reason: MirrorNotRequired, visual: $visual_index }))
				}
				expected = match KernelFont.glyph_for_scalar(font, mirrored_scalar) {
					None => return Err(BidiOrderInvalid({ reason: MirrorGlyphMissing, visual: $visual_index }))
					Some(0) => return Err(BidiOrderInvalid({ reason: MirrorGlyphMissing, visual: $visual_index }))
					Some(value) => value
				}
				if painted_glyph != expected {
					return Err(BidiOrderInvalid({ reason: MirrorGlyphMismatch, visual: $visual_index }))
				}
			}
			None => {
				if mirror.needs_glyph {
					return Err(BidiOrderInvalid({ reason: MirrorGlyphMissing, visual: $visual_index }))
				}
			}
		}
		$visual_index = $visual_index + 1
	}
	Ok({})
}

validate_ligature_fact : Text.Store, KernelGsub.Fact -> Try({}, KernelShape.Error)
validate_ligature_fact = |store, fact| {
	var $cluster_index = 0
	while $cluster_index < store.clusters.len() {
		cluster = list_at(store.clusters, $cluster_index)
		if cluster.kind == Ligature and cluster.source.scalars.length() == fact.input.len() {
			var $substitution_index = 0
			while $substitution_index < store.substitutions.len() {
				substitution = list_at(store.substitutions, $substitution_index)
				same_source = substitution.source.scalars.start() == cluster.source.scalars.start() and substitution.source.scalars.length() == cluster.source.scalars.length() and substitution.source.utf8_bytes.start() == cluster.source.utf8_bytes.start() and substitution.source.utf8_bytes.length() == cluster.source.utf8_bytes.length()
				if substitution.feature.raw() == fact.feature and same_source {
					if substitution.glyphs.length() != 1 {
						return Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: 0 }))
					}
					glyph = list_at(store.glyphs, substitution.glyphs.start())
					if glyph.id.raw() == fact.output {
						return Ok({})
					} else {
						return Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: 0 }))
					}
				}
				$substitution_index = $substitution_index + 1
			}
			return Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: 0 }))
		}
		$cluster_index = $cluster_index + 1
	}
	Err(AdvancedRunInvalid({ reason: AuxiliaryRange, run: 0 }))
}

scalar_boundaries : Str, U64 -> Try(List(U64), KernelShape.Error)
scalar_boundaries = |source, limit| {
	var $boundaries = [0]
	var $count = 0
	for located in Scalar.iter(source) {
		required = $count + 1
		check_limit(required, limit, Scalars)?
		$boundaries = $boundaries.append(ByteRange.end(located.byte_range))
		$count = required
	}
	Ok($boundaries)
}

valid_text_range : Semantics.TextRange, List(U64), U64, U64 -> Bool
valid_text_range = |range, boundaries, source_bytes, scalar_count| {
	scalar_start = range.scalars.start()
	byte_start = range.utf8_bytes.start()
	if scalar_start > scalar_count or range.scalars.length() > scalar_count - scalar_start or byte_start > source_bytes or range.utf8_bytes.length() > source_bytes - byte_start {
		return False
	}
	scalar_end = scalar_start + range.scalars.length()
	byte_end = byte_start + range.utf8_bytes.length()
	list_at(boundaries, scalar_start) == byte_start and list_at(boundaries, scalar_end) == byte_end
}

text_range_within : Semantics.TextRange, Semantics.TextRange -> Bool
text_range_within = |inner, outer| range_within(inner.scalars, outer.scalars) and range_within(inner.utf8_bytes, outer.utf8_bytes)

range_starts_and_fits : Semantics.IndexRange, U64, U64 -> Bool
range_starts_and_fits = |range, expected_start, available| range.start() == expected_start and range.start() <= available and range.length() <= available - range.start()

range_within : Semantics.IndexRange, Semantics.IndexRange -> Bool
range_within = |inner, outer| {
	inner_start = inner.start()
	outer_start = outer.start()
	if inner_start < outer_start or outer_start > U64.highest - outer.length() or inner_start > U64.highest - inner.length() {
		False
	} else {
		inner_start + inner.length() <= outer_start + outer.length()
	}
}

range_end : Semantics.IndexRange, U64 -> Try(U64, [OutOfRange])
range_end = |range, available| if (range.start() > available or range.length() > available - range.start()) Err(OutOfRange) else Ok(range.start() + range.length())

valid_cluster_cardinality : Text.ClusterKind, U64, U64 -> Bool
valid_cluster_cardinality = |kind, scalars, glyphs| match kind {
	OneToOne => scalars == 1 and glyphs == 1
	OneToMany => scalars == 1 and glyphs > 1
	ManyToOne => scalars > 1 and glyphs == 1
	Ligature => scalars > 1 and glyphs == 1
	ManyToMany => scalars > 1 and glyphs > 1
	Reordered => scalars > 0 and glyphs > 0
	Contextual => scalars > 0 and glyphs > 0
	GeneratedDiscretionaryHyphen(_) => scalars == 0 and glyphs == 1
}

inter_entry : KernelLatinShape.Glyph, I64, U16, U64 -> Try({ glyph : Text.Glyph, cluster : Text.Cluster }, KernelShape.Error)
inter_entry = |shaped, size, units_per_em, index| {
	advance = scale_nonnegative(shaped.advance.to_u64_wrap(), size, units_per_em)?
	offset = scale_offset(shaped.offset, size, units_per_em)?
	Ok({
		glyph: {
			advance_x: Layout.Unit.from_raw(advance.to_i64_wrap()),
			advance_y: zero_unit,
			id: Text.GlyphId.from_raw(shaped.id),
			offset_x: Layout.Unit.from_raw(offset),
			offset_y: zero_unit,
		},
		cluster: {
			glyphs: Semantics.IndexRange.from_start_and_length({ start: index, length: 1 }),
			kind: shaped.kind,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: shaped.range.scalar_start, length: KernelLatinShape.span_length({ start: shaped.range.scalar_start, end: shaped.range.scalar_end }) }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: shaped.range.byte_start, length: KernelLatinShape.span_length({ start: shaped.range.byte_start, end: shaped.range.byte_end }) }),
			},
		},
	})
}

scale_advance : U16, I64, U16 -> Try(U64, KernelShape.Error)
scale_advance = |width, size, units_per_em| scale_nonnegative(width.to_u64(), size, units_per_em)

scale_offset : I32, I64, U16 -> Try(I64, KernelShape.Error)
scale_offset = |offset, size, units_per_em| {
	signed = offset.to_i64()
	magnitude = if (signed < 0) -signed else signed
	scaled = scale_nonnegative(magnitude.to_u64_wrap(), size, units_per_em)?
	value = scaled.to_i64_wrap()
	Ok(if (signed < 0) -value else value)
}

scale_nonnegative : U64, I64, U16 -> Try(U64, KernelShape.Error)
scale_nonnegative = |width, size, units_per_em| {
	if size <= 0 or units_per_em == 0 {
		return Err(InvalidSize(size))
	}
	product = checked_times(width, size.to_u64_wrap())?
	rounded = checked_add(product, units_per_em.to_u64() / 2)?
	result = U64.div_by(rounded, units_per_em.to_u64())
	if result > I64.highest.to_u64_wrap() {
		Err(ArithmeticOverflow)
	} else {
		Ok(result)
	}
}

check_limit : U64, U64, KernelShape.Dimension -> Try({}, KernelShape.Error)
check_limit = |attempted, limit, dimension| if (attempted > limit) Err(LimitExceeded({ attempted, dimension, limit })) else Ok({})

checked_add : U64, U64 -> Try(U64, KernelShape.Error)
checked_add = |left, right| match U64.plus_try(left, right) {
	Err(Overflow) => Err(ArithmeticOverflow)
	Ok(value) => Ok(value)
}

checked_times : U64, U64 -> Try(U64, KernelShape.Error)
checked_times = |left, right| match U64.times_try(left, right) {
	Err(Overflow) => Err(ArithmeticOverflow)
	Ok(value) => Ok(value)
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Err(OutOfBounds) => {
		crash "validated shaping index escaped"
	}
	Ok(value) => value
}

list_set : List(a), U64, a -> List(a)
list_set = |items, index, value| match items.set(index, value) {
	Err(OutOfBounds) => {
		crash "validated shaping update escaped"
	}
	Ok(updated) => updated
}

latin_script : Str
latin_script = "Latn"

common_script : Str
common_script = "Zyyy"

inherited_script : Str
inherited_script = "Zinh"

zero_unit : Layout.Unit
zero_unit = Layout.Unit.from_raw(0)

zero_marker : U8
zero_marker = 0

referenced_marker : U8
referenced_marker = 1

## Scale a glyph advance to millipoints with rounding.
expect scale_advance(1413, 11000, 2048)? == 7589

## Reject advances that overflow during scaling.
expect match scale_advance(2, I64.highest, 1) {
	Err(ArithmeticOverflow) => True
	_ => False
}

## Reuse a source split across repeated shaping requests.
expect {
	# Three requests build the first source's split. A repeated split reuses
	# its template, while a later split can diverge midway through a request.
	unicode = "ABCD"
	analysis = KernelUnicode.analyze(unicode, KernelUnicode.default_limits)?
	font = KernelFont.inspect(BuiltInFaces.sans_bytes, KernelFont.Limits.make({ max_bytes: 2000000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 }))?
	request = |start, length, face, occurrence| {
		clusters: Semantics.IndexRange.from_start_and_length({ start, length }),
		instance: Font.InstanceId.from_index(face),
		language: Language("en"),
		occurrence: Semantics.OccurrenceId.from_index(occurrence),
		script: Font.Script.from_iso15924("Latn"),
		size: Layout.Unit.from_raw(11000),
		source: Semantics.TextSourceId.from_index(0),
	}
	requests = [
		request(0, 1, 0, 0),
		request(1, 2, 1, 1),
		request(3, 1, 0, 2),
		request(0, 1, 0, 3),
		request(1, 2, 1, 4),
		request(3, 1, 0, 5),
		request(0, 2, 0, 6),
		request(2, 2, 1, 7),
	]
	batch = KernelShape.shape_selected_batch([font, font], [{ analysis, unicode }], { direction: LeftToRight, language: Language("en"), writing_mode: Horizontal }, requests, KernelShape.Limits.make({ max_clusters: 12, max_glyphs: 12, max_scalars: 12, max_source_bytes: 12 }))?
	batch.work.metric_reads == 8 and batch.store.runs.map(|run| (run.instance.index(), run.clusters.length())) == [(0, 1), (1, 2), (0, 1), (0, 1), (1, 2), (0, 1), (0, 2), (1, 2)]
}
