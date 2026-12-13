import Font
import KernelShape
import KernelUnicode
import Layout
import Semantics
import Text

KernelLineLayout :: [].{
	Dimension : [Boundaries, Candidates, Clusters, GlyphIndices, Glyphs, KeyProbes, Lines, Runs, TableSlots, Templates]
	Error : [
		ArithmeticOverflow,
		InvalidAnalysis,
		InvalidCluster({ cluster : U64 }),
		InvalidGlyphAdvance({ glyph : U64 }),
		InvalidRun({ run : U64 }),
		InvalidWidth(I64),
		LimitExceeded({ attempted : U64, dimension : Dimension, limit : U64 }),
		TableExhausted,
		Unbreakable({ cluster_end : U64, cluster_start : U64 }),
		SourceUnbreakable({ request : U64, cluster_end : U64, cluster_start : U64 }),
	]

	Limits :: {
		max_boundaries : U64,
		max_candidates : U64,
		max_clusters : U64,
		max_glyph_indices : U64,
		max_glyphs : U64,
		max_lines : U64,
	}.{
		make : {
			max_boundaries : U64,
			max_candidates : U64,
			max_clusters : U64,
			max_glyph_indices : U64,
			max_glyphs : U64,
			max_lines : U64,
		} -> Limits
		make = |limits| Limits.(limits)
	}

	Line : {
		advance : Layout.Unit,
		clusters : Semantics.IndexRange,
		source : Semantics.TextRange,
	}

	Work : {
		boundary_visits : U64,
		candidate_visits : U64,
		cluster_visits : U64,
		glyph_index_visits : U64,
		glyph_visits : U64,
		line_writes : U64,
	}
	RunRequest : { source : Semantics.TextSourceId, width : Layout.Unit }
	BatchLimits :: { line : Limits, max_key_probes : U64, max_lines : U64, max_runs : U64, max_table_slots : U64, max_templates : U64 }.{
		make : { line : Limits, max_key_probes : U64, max_lines : U64, max_runs : U64, max_table_slots : U64, max_templates : U64 } -> BatchLimits
		make = |limits| BatchLimits.(limits)

		max_lines : BatchLimits -> U64
		max_lines = |limits| limits.max_lines
		max_items : BatchLimits -> U64
		max_items = |limits| limits.line.max_clusters

		line : BatchLimits -> Limits
		line = |BatchLimits.(limits)| limits.line
	}
	BatchWork : {
		boundary_visits : U64,
		cache_hits : U64,
		candidate_visits : U64,
		cluster_visits : U64,
		glyph_index_visits : U64,
		glyph_visits : U64,
		key_probes : U64,
		line_writes : U64,
		run_visits : U64,
		table_slots : U64,
		templates : U64,
	}

	## One logical layout request may span several adjacent physical shaped
	## runs produced by ordered multi-face selection or by the occurrences of
	## a rich paragraph. Line selection measures the merged contiguous
	## cluster range of the one source, so a line may legally cross a face or
	## occurrence boundary, with UAX #14 opportunities taken from the whole
	## paragraph's analysis; the later text materializer splits paint runs
	## again.
	LogicalRunRequest : { runs : Semantics.IndexRange, source : Semantics.TextSourceId, width : Layout.Unit }

	## Width facts of one whole-source logical request, independent of any
	## line width: `max_content` is its widest line between mandatory
	## breaks, and `min_content` its widest unbreakable piece between break
	## opportunities (with any trailing space the line would carry), whose
	## global cluster range is `token`. Laying the request out at any width
	## of at least `min_content` never meets an unbreakable piece, and at
	## `max_content` every mandatory-break line takes exactly one line.
	SourceMode : [WholeSource, SourceRange([Wrap, RejectOverflow])]

	Measure : { max_content : I64, min_content : I64, token : Semantics.IndexRange }

	## Measure one logical request with the same boundary and advance
	## validation as line selection, in O(clusters + boundaries).
	measure_logical : List(KernelShape.SimpleSource), Text.Store, LogicalRunRequest, Limits -> Try({ measure : Measure, work : Work }, Error)
	measure_logical = |sources, store, request, limits| measure_request(sources, store, request, no_holds, limits)

	## A hold is a scalar range of a request's source whose interior break
	## opportunities are withheld: every `Allowed` boundary strictly inside
	## it whose UAX #14 authority is `Tailorable` becomes `Prohibited`.
	## Boundaries at its edges, mandatory boundaries, and non-tailorable
	## ones are untouched. Holds are sorted by start and do not overlap.
	## They are how the facade keeps a code span's words whole; the kernel
	## gives them no other meaning.
	Hold : { request : U64, scalars : Semantics.IndexRange }

	## `measure_logical` under the given holds (the `request` field of each
	## is ignored).
	measure_logical_held : List(KernelShape.SimpleSource), Text.Store, LogicalRunRequest, List(Hold), Limits -> Try({ measure : Measure, work : Work }, Error)
	measure_logical_held = |sources, store, request, holds, limits| measure_request(sources, store, request, { holds, length: holds.len(), start: 0 }, limits)

	## A measured paragraph and the next uncommitted cluster. The ranges
	## refer to the original shaped source and the prefix buffer is shared
	## across lines. The layout caller chooses each line's frame width.
	LineCursor :: {
		boundaries : List(KernelUnicode.LineBoundary),
		clusters : List(Text.Cluster),
		limits : Limits,
		paragraph : Semantics.IndexRange,
		prefix : List(I64),
		next_cluster : U64,
		work : Work,
	}.{
		start : KernelUnicode.UnicodeAnalysis, Text.Store, Semantics.IndexRange, Limits -> Try(LineCursor, Error)
		start = |analysis, store, runs, limits| {
			logical = logical_bounds(store, runs, runs.start())?
			start_cursor(analysis, store, logical.bounds, limits)
		}

		next : LineCursor, Layout.Unit -> Try([Complete, Line({ line : Line, remaining : LineCursor })], Error)
		next = |cursor, width| next_cursor_line(cursor, width)

		is_complete : LineCursor -> Bool
		is_complete = |LineCursor.(cursor)| cursor.next_cluster == cursor.paragraph.start() + cursor.paragraph.length()

		work : LineCursor -> Work
		work = |LineCursor.(cursor)| cursor.work
	}

	BatchPlan :: { lines : List(Line), run_lines : List(Semantics.IndexRange), work : BatchWork }.{
		build : List(KernelShape.SimpleSource), List(KernelShape.SimpleRequest), Text.Store, List(RunRequest), BatchLimits -> Try(BatchPlan, Error)
		build = |sources, shape_requests, store, requests, limits| build_batch(sources, shape_requests, store, requests, [], limits)

		build_variants : List(KernelShape.SimpleSource), List(KernelShape.SimpleRequest), Text.Store, List(RunRequest), List(Bool), BatchLimits -> Try(BatchPlan, Error)
		build_variants = |sources, shape_requests, store, requests, variants, limits| build_batch(sources, shape_requests, store, requests, variants, limits)

		## A wholly contentless source still has visual rows for pagination.
		empty : {} -> BatchPlan
		empty = |_| BatchPlan.{ lines: [], run_lines: [], work: { boundary_visits: 0, cache_hits: 0, candidate_visits: 0, cluster_visits: 0, glyph_index_visits: 0, glyph_visits: 0, key_probes: 0, line_writes: 0, run_visits: 0, table_slots: 0, templates: 0 } }

		## The logical (rich paragraph and multi-face) batch. One interned
		## source can be split differently by different occurrences (plain
		## text beside the same text inside a strong run with its own face),
		## so the template cache key is the source and width together with
		## the exact sequence of the logical run's physical runs: each run's
		## instance, size, and cluster count. A signature over that sequence
		## narrows probes, and equal signatures are confirmed run by run.
		build_logical : List(KernelShape.SimpleSource), Text.Store, List(LogicalRunRequest), BatchLimits -> Try(BatchPlan, Error)
		build_logical = |sources, store, requests, limits| build_logical_batch(sources, store, requests, [], [], [], True, limits)

		## `build_logical` with holds, sorted by request and then by start.
		## A request with holds is laid out on its own: its template is
		## neither found in nor added to the template cache, so it never
		## shares lines with an equal request that has none.
		build_logical_held : List(KernelShape.SimpleSource), Text.Store, List(LogicalRunRequest), List(Hold), BatchLimits -> Try(BatchPlan, Error)
		build_logical_held = |sources, store, requests, holds, limits| build_logical_batch(sources, store, requests, holds, [], [], True, limits)

		## A source-aware batch: aligned request modes mark exact canonical
		## logical-line ranges. Source requests bypass whole-source caching;
		## prose preserves its usual holds and cache contract.
		build_source_mixed : List(KernelShape.SimpleSource), Text.Store, List(LogicalRunRequest), List(Hold), List(SourceMode), BatchLimits -> Try(BatchPlan, Error)
		build_source_mixed = |sources, store, requests, holds, modes, limits| build_logical_batch(sources, store, requests, holds, modes, [], True, limits)

		## A shaping variant uses a separate cache namespace without duplicating
		## its Unicode analysis. Only whole single-run paragraphs are eligible.
		build_logical_variants : List(KernelShape.SimpleSource), Text.Store, List(LogicalRunRequest), List(Hold), List(SourceMode), List(Bool), BatchLimits -> Try(BatchPlan, Error)
		build_logical_variants = |sources, store, requests, holds, modes, variants, limits| build_logical_batch(sources, store, requests, holds, modes, variants, True, limits)

		## International items retain resolved direction and authored language.
		## A width template is local to that shaped paragraph occurrence.
		build_international : List(KernelShape.SimpleSource), Text.Store, List(LogicalRunRequest), List(Hold), BatchLimits -> Try(BatchPlan, Error)
		build_international = |sources, store, requests, holds, limits| build_logical_batch(sources, store, requests, holds, [], [], False, limits)

		lines : BatchPlan -> List(Line)
		lines = |plan| plan.lines

		run_lines : BatchPlan -> List(Semantics.IndexRange)
		run_lines = |plan| plan.run_lines

		work : BatchPlan -> BatchWork
		work = |plan| plan.work
	}

	Plan :: { lines : List(Line), work : Work }.{

		## Both entry points require the shaped-stage wrapper. The line planner
		## consumes its cluster/source facts; it never reconstructs clusters from
		## Unicode text or assumes one glyph per scalar.
		build_simple : KernelUnicode.UnicodeAnalysis, KernelShape.Shape, Layout.Unit, Limits -> Try(Plan, Error)
		build_simple = |analysis, shaped, width, limits| build_plan(analysis, shaped.store, width, limits)

		build_advanced : KernelUnicode.UnicodeAnalysis, KernelShape.Validated, Layout.Unit, Limits -> Try(Plan, Error)
		build_advanced = |analysis, shaped, width, limits| build_plan(analysis, shaped.store, width, limits)

		## Batch facade layout selects one already-validated global run range.
		## Returned line cluster ranges remain global store ranges; source ranges
		## remain relative to the run's immutable Unicode source.
		build_run : KernelUnicode.UnicodeAnalysis, Text.Store, Text.RunId, Layout.Unit, Limits -> Try(Plan, Error)
		build_run = |analysis, store, run, width, limits| build_run_plan(analysis, store, run, width, limits)

		lines : Plan -> List(Line)
		lines = |plan| plan.lines

		work : Plan -> Work
		work = |plan| plan.work
	}
}

BatchKey := { instance : U64, size : I64, source : U64, width : I64 }.{
	is_eq : _
}

## The logical batch key: the source and width, the signature over the
## physical-run sequence (which covers each run's instance and size), and
## the first run and run count of the logical run that defines the split.
## It stays four words, the size of `BatchKey`.
LogicalKey := { run_count : U32, run_start : U64, signature : U64, source : U32, width : I64 }

Template := { cluster_length : U64, cluster_start : U64, lines : Semantics.IndexRange }

## Keep a selected run's dense-store bounds together across the internal
## layout boundary. The planner validates this range before consuming it.
RangeBounds := { cluster_end : U64, cluster_start : U64, glyph_end : U64, glyph_start : U64 }

empty_slot : U64
empty_slot = U64.highest

build_batch : List(KernelShape.SimpleSource), List(KernelShape.SimpleRequest), Text.Store, List(KernelLineLayout.RunRequest), List(Bool), KernelLineLayout.BatchLimits -> Try(KernelLineLayout.BatchPlan, KernelLineLayout.Error)
build_batch = |sources, shape_requests, store, requests, variants, limits| {
	if requests.len() == 0 or requests.len() != store.runs.len() or shape_requests.len() != requests.len() {
		return Err(InvalidAnalysis)
	}
	if !variants.is_empty() and variants.len() != store.runs.len() {
		return Err(InvalidAnalysis)
	}
	check_limit(requests.len(), limits.max_runs, Runs)?
	capacity = table_capacity(requests.len(), limits.max_table_slots)?
	var $assignments = List.repeat(empty_slot, requests.len())
	var $slots = List.repeat(empty_slot, capacity)
	var $keys = []
	var $templates = []
	var $template_lines = []
	var $total_lines = 0
	var $boundary_visits = 0
	var $cache_hits = 0
	var $candidate_visits = 0
	var $template_cluster_visits = 0
	var $glyph_index_visits = 0
	var $glyph_visits = 0
	var $key_probes = 0
	var $previous_template = empty_slot
	var $run_index = 0
	while $run_index < requests.len() {
		request = list_at(requests, $run_index)
		shape_request = list_at(shape_requests, $run_index)
		run = list_at(store.runs, $run_index)
		source_index = request.source.index()
		same_occurrence = match run.unicode {
			OccurrenceText(occurrence) => occurrence == shape_request.occurrence
			ArtifactText(_) => False
		}
		if source_index >= sources.len() or shape_request.source.index() != source_index or !same_occurrence or shape_request.size != run.size or request.width <= 0 {
			return Err(InvalidRun({ run: $run_index }))
		}
		key = { instance: run.instance.index(), size: run.size.raw(), source: cache_source(sources.len(), source_index, variants, $run_index)?, width: request.width.raw() }
		var $template_index = empty_slot
		var $insertion_slot = empty_slot
		if $previous_template != empty_slot {
			$key_probes = checked_add($key_probes, 1)?
			check_limit($key_probes, limits.max_key_probes, KeyProbes)?
			if key == list_at($keys, $previous_template) {
				$template_index = $previous_template
				$cache_hits = checked_add($cache_hits, 1)?
			}
		}
		if $template_index == empty_slot {
			hashed = hash_key(key)
			var $probe = 0
			while $probe < capacity and $template_index == empty_slot and $insertion_slot == empty_slot {
				$key_probes = checked_add($key_probes, 1)?
				check_limit($key_probes, limits.max_key_probes, KeyProbes)?
				slot_index = (hashed + $probe) % capacity
				candidate = list_at($slots, slot_index)
				if candidate == empty_slot {
					$insertion_slot = slot_index
				} else if key == list_at($keys, candidate) {
					$template_index = candidate
					$cache_hits = checked_add($cache_hits, 1)?
				}
				$probe = $probe + 1
			}
			if $template_index == empty_slot and $insertion_slot == empty_slot {
				return Err(TableExhausted)
			}
		}
		if $template_index == empty_slot {
			template_count = checked_add($templates.len(), 1)?
			check_limit(template_count, limits.max_templates, Templates)?
			source = list_at(sources, source_index)
			selected = build_run_plan(source.analysis, store, Text.RunId.from_index($run_index), request.width, limits.line)?
			line_start = $template_lines.len()
			var $line_index = 0
			while $line_index < selected.lines.len() {
				$template_lines = $template_lines.append(list_at(selected.lines, $line_index))
				$line_index = $line_index + 1
			}
			$template_index = $templates.len()
			$keys = $keys.append(key)
			$slots = list_set($slots, $insertion_slot, $template_index)
			$templates = $templates.append({
				cluster_length: run.clusters.length(),
				cluster_start: run.clusters.start(),
				lines: Semantics.IndexRange.from_start_and_length({ start: line_start, length: selected.lines.len() }),
			})
			$boundary_visits = checked_add($boundary_visits, selected.work.boundary_visits)?
			$candidate_visits = checked_add($candidate_visits, selected.work.candidate_visits)?

			## The batch accepts the simple shaped store, whose representative run
			## owns this exact cluster range. build_run_plan has already measured
			## and validated every cluster in it.
			$template_cluster_visits = checked_add($template_cluster_visits, run.clusters.length())?
			$glyph_index_visits = checked_add($glyph_index_visits, selected.work.glyph_index_visits)?
			$glyph_visits = checked_add($glyph_visits, selected.work.glyph_visits)?
		}
		line_count = list_at($templates, $template_index).lines.length()
		$total_lines = checked_add($total_lines, line_count)?
		check_limit($total_lines, limits.max_lines, Lines)?
		$assignments = match $assignments.set($run_index, $template_index) {
			Err(OutOfBounds) => return Err(InvalidRun({ run: $run_index }))
			Ok(updated) => updated
		}
		$previous_template = $template_index
		$run_index = $run_index + 1
	}
	var $lines = List.with_capacity($total_lines)
	var $run_lines = List.repeat(Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }), requests.len())
	$run_index = 0
	while $run_index < requests.len() {
		run = list_at(store.runs, $run_index)
		template = list_at($templates, list_at($assignments, $run_index))
		if run.clusters.length() != template.cluster_length or run.clusters.start() < template.cluster_start {
			return Err(InvalidRun({ run: $run_index }))
		}
		cluster_delta = run.clusters.start() - template.cluster_start
		run_cluster_end = range_end(run.clusters)?
		line_start = $lines.len()
		line_end = checked_add(template.lines.start(), template.lines.length())?
		var $template_line = template.lines.start()
		while $template_line < line_end {
			line = list_at($template_lines, $template_line)
			shifted_start = checked_add(line.clusters.start(), cluster_delta)?
			shifted_end = checked_add(shifted_start, line.clusters.length())?
			if shifted_end > run_cluster_end {
				return Err(InvalidRun({ run: $run_index }))
			}
			$lines = $lines.append({
				advance: line.advance,
				clusters: Semantics.IndexRange.from_start_and_length({ start: shifted_start, length: line.clusters.length() }),
				source: line.source,
			})
			$template_line = $template_line + 1
		}
		$run_lines = match $run_lines.set($run_index, Semantics.IndexRange.from_start_and_length({ start: line_start, length: template.lines.length() })) {
			Err(OutOfBounds) => return Err(InvalidRun({ run: $run_index }))
			Ok(updated) => updated
		}
		$run_index = $run_index + 1
	}
	Ok(
		KernelLineLayout.BatchPlan.{
			lines: $lines,
			run_lines: $run_lines,
			work: {
				boundary_visits: $boundary_visits,
				cache_hits: $cache_hits,
				candidate_visits: $candidate_visits,
				cluster_visits: $template_cluster_visits,
				glyph_index_visits: $glyph_index_visits,
				glyph_visits: $glyph_visits,
				key_probes: $key_probes,
				line_writes: $lines.len(),
				run_visits: requests.len(),
				table_slots: capacity,
				templates: $templates.len(),
			},
		},
	)
}

## The merged dense-store bounds and identity facts of one logical request's
## adjacent physical runs, proven contiguous before any measurement.
LogicalBounds := { bounds : RangeBounds, glyph_length : U64, instance : U64, signature : U64, size : I64 }

build_logical_batch : List(KernelShape.SimpleSource), Text.Store, List(KernelLineLayout.LogicalRunRequest), List(KernelLineLayout.Hold), List(KernelLineLayout.SourceMode), List(Bool), Bool, KernelLineLayout.BatchLimits -> Try(KernelLineLayout.BatchPlan, KernelLineLayout.Error)
build_logical_batch = |sources, store, requests, holds, modes, variants, use_cache, limits| {
	if requests.len() == 0 or store.runs.len() == 0 {
		return Err(InvalidAnalysis)
	}
	if !modes.is_empty() and modes.len() != requests.len() {
		return Err(InvalidAnalysis)
	}
	if !variants.is_empty() and variants.len() != store.runs.len() {
		return Err(InvalidAnalysis)
	}
	check_limit(requests.len(), limits.max_runs, Runs)?
	cacheable = if !use_cache {
		0
	} else if (modes.is_empty()) requests.len() else modes.count_if(|mode| mode == WholeSource)
	capacity = if (cacheable == 0) 0 else table_capacity(cacheable, limits.max_table_slots)?
	var $assignments = List.repeat(empty_slot, requests.len())
	var $slots = List.repeat(empty_slot, capacity)
	var $keys = []
	var $templates = []
	var $template_lines = []
	var $total_lines = 0
	var $boundary_visits = 0
	var $cache_hits = 0
	var $candidate_visits = 0
	var $template_cluster_visits = 0
	var $glyph_index_visits = 0
	var $glyph_visits = 0
	var $key_probes = 0
	var $run_cursor = 0
	var $previous_template = empty_slot
	var $hold_cursor = 0
	var $request_index = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		source_index = request.source.index()

		## This request's holds, if any: a held request bypasses the cache.
		hold_start = $hold_cursor
		while $hold_cursor < holds.len() and list_at(holds, $hold_cursor).request == $request_index {
			$hold_cursor = $hold_cursor + 1
		}
		mode = if (modes.is_empty()) WholeSource else list_at(modes, $request_index)
		held = !use_cache or $hold_cursor > hold_start or mode != WholeSource
		if source_index >= sources.len() or request.width <= 0 {
			return Err(InvalidRun({ run: $request_index }))
		}
		logical = logical_bounds(store, request.runs, $run_cursor)?
		$run_cursor = range_end(request.runs)?
		variant_source = if (request.runs.length() == 1) cache_source(sources.len(), source_index, variants, request.runs.start())? else source_index
		if variant_source > u32_max or request.runs.length() > u32_max {
			return Err(InvalidRun({ run: $request_index }))
		}
		key = { run_count: request.runs.length().to_u32_wrap(), run_start: request.runs.start(), signature: logical.signature, source: variant_source.to_u32_wrap(), width: request.width.raw() }
		var $template_index = empty_slot
		var $insertion_slot = empty_slot
		if $previous_template != empty_slot and !held {
			$key_probes = checked_add($key_probes, 1)?
			check_limit($key_probes, limits.max_key_probes, KeyProbes)?
			if logical_key_equal(store, key, list_at($keys, $previous_template)) {
				$template_index = $previous_template
				$cache_hits = checked_add($cache_hits, 1)?
			}
		}
		if $template_index == empty_slot and !held {
			hashed = hash_logical_key(key, logical.instance, logical.size)
			var $probe = 0
			while $probe < capacity and $template_index == empty_slot and $insertion_slot == empty_slot {
				$key_probes = checked_add($key_probes, 1)?
				check_limit($key_probes, limits.max_key_probes, KeyProbes)?
				slot_index = (hashed + $probe) % capacity
				candidate = list_at($slots, slot_index)
				if candidate == empty_slot {
					$insertion_slot = slot_index
				} else if logical_key_equal(store, key, list_at($keys, candidate)) {
					$template_index = candidate
					$cache_hits = checked_add($cache_hits, 1)?
				}
				$probe = $probe + 1
			}
			if $template_index == empty_slot and $insertion_slot == empty_slot {
				return Err(TableExhausted)
			}
		}
		if $template_index == empty_slot {
			template_count = checked_add($templates.len(), 1)?
			check_limit(template_count, limits.max_templates, Templates)?
			source = list_at(sources, source_index)
			bounds = logical.bounds
			selected = match mode {
				WholeSource => build_range(source.analysis, store, bounds, request.width, { holds, length: $hold_cursor - hold_start, start: hold_start }, limits.line)?
				SourceRange(policy) => build_source_range(source.analysis, store, bounds, request.width, policy, limits.line) ? |error| match error {
					Unbreakable({ cluster_end, cluster_start }) => SourceUnbreakable({ request: $request_index, cluster_end, cluster_start })
					_ => error
				}
			}
			if selected.work.glyph_index_visits != logical.glyph_length {
				return Err(InvalidRun({ run: $request_index }))
			}
			line_start = $template_lines.len()
			var $line_index = 0
			while $line_index < selected.lines.len() {
				$template_lines = $template_lines.append(list_at(selected.lines, $line_index))
				$line_index = $line_index + 1
			}
			$template_index = $templates.len()
			$keys = $keys.append(key)
			if !held {
				$slots = list_set($slots, $insertion_slot, $template_index)
			}
			$templates = $templates.append({
				cluster_length: bounds.cluster_end - bounds.cluster_start,
				cluster_start: bounds.cluster_start,
				lines: Semantics.IndexRange.from_start_and_length({ start: line_start, length: selected.lines.len() }),
			})
			$boundary_visits = checked_add($boundary_visits, selected.work.boundary_visits)?
			$candidate_visits = checked_add($candidate_visits, selected.work.candidate_visits)?
			$template_cluster_visits = checked_add($template_cluster_visits, bounds.cluster_end - bounds.cluster_start)?
			$glyph_index_visits = checked_add($glyph_index_visits, selected.work.glyph_index_visits)?
			$glyph_visits = checked_add($glyph_visits, selected.work.glyph_visits)?
		}
		line_count = list_at($templates, $template_index).lines.length()
		$total_lines = checked_add($total_lines, line_count)?
		check_limit($total_lines, limits.max_lines, Lines)?
		$assignments = match $assignments.set($request_index, $template_index) {
			Err(OutOfBounds) => return Err(InvalidRun({ run: $request_index }))
			Ok(updated) => updated
		}
		$previous_template = if (held) empty_slot else $template_index
		$request_index = $request_index + 1
	}
	if $hold_cursor != holds.len() {
		return Err(InvalidAnalysis)
	}
	if $run_cursor != store.runs.len() {
		return Err(InvalidAnalysis)
	}
	var $lines = List.with_capacity($total_lines)
	var $run_lines = List.repeat(Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }), requests.len())
	$request_index = 0
	$run_cursor = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		logical = logical_bounds(store, request.runs, $run_cursor)?
		$run_cursor = range_end(request.runs)?
		bounds = logical.bounds
		template = list_at($templates, list_at($assignments, $request_index))
		merged_length = bounds.cluster_end - bounds.cluster_start
		if merged_length != template.cluster_length or bounds.cluster_start < template.cluster_start {
			return Err(InvalidRun({ run: $request_index }))
		}
		cluster_delta = bounds.cluster_start - template.cluster_start
		line_start = $lines.len()
		line_end = checked_add(template.lines.start(), template.lines.length())?
		var $template_line = template.lines.start()
		while $template_line < line_end {
			line = list_at($template_lines, $template_line)
			shifted_start = checked_add(line.clusters.start(), cluster_delta)?
			shifted_end = checked_add(shifted_start, line.clusters.length())?
			if shifted_end > bounds.cluster_end {
				return Err(InvalidRun({ run: $request_index }))
			}
			$lines = $lines.append({
				advance: line.advance,
				clusters: Semantics.IndexRange.from_start_and_length({ start: shifted_start, length: line.clusters.length() }),
				source: line.source,
			})
			$template_line = $template_line + 1
		}
		$run_lines = match $run_lines.set($request_index, Semantics.IndexRange.from_start_and_length({ start: line_start, length: template.lines.length() })) {
			Err(OutOfBounds) => return Err(InvalidRun({ run: $request_index }))
			Ok(updated) => updated
		}
		$request_index = $request_index + 1
	}
	Ok(
		KernelLineLayout.BatchPlan.{
			lines: $lines,
			run_lines: $run_lines,
			work: {
				boundary_visits: $boundary_visits,
				cache_hits: $cache_hits,
				candidate_visits: $candidate_visits,
				cluster_visits: $template_cluster_visits,
				glyph_index_visits: $glyph_index_visits,
				glyph_visits: $glyph_visits,
				key_probes: $key_probes,
				line_writes: $lines.len(),
				run_visits: requests.len(),
				table_slots: capacity,
				templates: $templates.len(),
			},
		},
	)
}

## Validates one logical request's physical runs: dense IDs and adjacency of
## cluster and glyph ranges over one contiguous source span. Runs may differ
## in size (a scaled inline role); their advances already carry it, and the
## template key's run signature includes every run's size.
## A rich paragraph's adjacent runs belong to different occurrences of the
## same source; line selection depends only on clusters and advances, so
## occurrence identity is not a line-layout fact. The
## returned merged bounds cover the whole logical range.
logical_bounds : Text.Store, Semantics.IndexRange, U64 -> Try(LogicalBounds, KernelLineLayout.Error)
logical_bounds = |store, run_range, expected_start| {
	run_start = run_range.start()
	run_count = run_range.length()
	run_end = range_end(run_range)?
	if run_count == 0 or run_start != expected_start or run_end > store.runs.len() {
		return Err(InvalidRun({ run: run_start }))
	}
	first = list_at(store.runs, run_start)
	first_cluster_end = range_end(first.clusters)?
	first_glyph_end = range_end(first.glyphs)?
	if first.id.index() != run_start or first.clusters.length() == 0 or first.glyphs.length() == 0 or first_cluster_end > store.clusters.len() or first_glyph_end > store.glyphs.len() {
		return Err(InvalidRun({ run: run_start }))
	}
	var $cluster_end = first_cluster_end
	var $glyph_end = first_glyph_end
	var $glyph_length = first.glyphs.length()
	var $signature = run_signature(14695981039346656037, first)
	var $index = run_start + 1
	while $index < run_end {
		run = list_at(store.runs, $index)
		cluster_end = range_end(run.clusters)?
		glyph_end = range_end(run.glyphs)?
		if run.id.index() != $index or run.clusters.length() == 0 or run.glyphs.length() == 0 or run.clusters.start() != $cluster_end or run.glyphs.start() != $glyph_end or cluster_end > store.clusters.len() or glyph_end > store.glyphs.len() {
			return Err(InvalidRun({ run: $index }))
		}
		$cluster_end = cluster_end
		$glyph_end = glyph_end
		$glyph_length = checked_add($glyph_length, run.glyphs.length())?
		$signature = run_signature($signature, run)
		$index = $index + 1
	}
	Ok({
		bounds: { cluster_end: $cluster_end, cluster_start: first.clusters.start(), glyph_end: $glyph_end, glyph_start: first.glyphs.start() },
		glyph_length: $glyph_length,
		instance: first.instance.index(),
		signature: $signature,
		size: first.size.raw(),
	})
}

measure_request : List(KernelShape.SimpleSource), Text.Store, KernelLineLayout.LogicalRunRequest, HeldRange, KernelLineLayout.Limits -> Try({ measure : KernelLineLayout.Measure, work : KernelLineLayout.Work }, KernelLineLayout.Error)
measure_request = |sources, store, request, holds, limits| {
	source_index = request.source.index()
	if source_index >= sources.len() {
		return Err(InvalidRun({ run: request.runs.start() }))
	}
	logical = logical_bounds(store, request.runs, request.runs.start())?
	bounds = logical.bounds
	analysis = list_at(sources, source_index).analysis
	cluster_start = bounds.cluster_start
	cluster_end = bounds.cluster_end
	scalars = analysis.work.scalar_visits
	if scalars == 0 or analysis.line_boundaries.len() != scalars + 1 or cluster_end <= cluster_start {
		return Err(InvalidAnalysis)
	}
	check_limit(analysis.line_boundaries.len(), limits.max_boundaries, Boundaries)?
	check_limit(cluster_end - cluster_start, limits.max_clusters, Clusters)?
	boundary_work = validate_boundaries(analysis.line_boundaries, store.clusters, cluster_start, cluster_end, scalars)?
	measure = measure_clusters(store.clusters, store.glyph_indices, store.glyphs, cluster_start, cluster_end, bounds.glyph_start, bounds.glyph_end, scalars)?
	if measure.glyph_index_visits != logical.glyph_length {
		return Err(InvalidRun({ run: request.runs.start() }))
	}
	var $max_content = 0
	var $min_content = 0
	var $token_start = cluster_start
	var $token_end = cluster_start
	var $line_start = cluster_start
	var $piece_start = cluster_start
	var $candidate = cluster_start + 1
	while $candidate <= cluster_end {
		cluster = list_at(store.clusters, $candidate - 1)
		boundary_index = range_end(cluster.source.scalars)?
		boundary = list_at(analysis.line_boundaries, boundary_index)
		match held_decision(boundary, boundary_index, holds) {
			Prohibited => {}
			decision => {
				piece = list_at(measure.prefix, $candidate - cluster_start) - list_at(measure.prefix, $piece_start - cluster_start)
				if piece > $min_content {
					$min_content = piece
					$token_start = $piece_start
					$token_end = $candidate
				}
				$piece_start = $candidate
				if decision == Mandatory {
					line = list_at(measure.prefix, $candidate - cluster_start) - list_at(measure.prefix, $line_start - cluster_start)
					$max_content = I64.max($max_content, line)
					$line_start = $candidate
				}
			}
		}
		$candidate = $candidate + 1
	}
	Ok({
		measure: { max_content: $max_content, min_content: $min_content, token: Semantics.IndexRange.from_start_and_length({ start: $token_start, length: $token_end - $token_start }) },
		work: {
			boundary_visits: boundary_work.visits,
			candidate_visits: cluster_end - cluster_start,
			cluster_visits: cluster_end - cluster_start,
			glyph_index_visits: measure.glyph_index_visits,
			glyph_visits: measure.glyph_index_visits,
			line_writes: 0,
		},
	})
}

## One physical run's contribution to a logical key: the facts that decide
## its advances (instance and size) and its extent (cluster count).
run_signature : U64, Text.Run -> U64
run_signature = |hash, run| mix_hash(mix_hash(mix_hash(hash, run.instance.index()), run.size.raw().to_u64_wrap()), run.clusters.length())

## Equal logical keys: the scalar fields and signature, then the physical
## runs compared one by one, so a signature collision never shares lines.
logical_key_equal : Text.Store, LogicalKey, LogicalKey -> Bool
logical_key_equal = |store, left, right| {
	if left.source != right.source or left.width != right.width or left.signature != right.signature or left.run_count != right.run_count {
		return False
	}
	var $index = 0
	while $index < left.run_count.to_u64() {
		a = list_at(store.runs, left.run_start + $index)
		b = list_at(store.runs, right.run_start + $index)
		if a.instance != b.instance or a.size != b.size or a.clusters.length() != b.clusters.length() {
			return False
		}
		$index = $index + 1
	}
	True
}

## The probe hash of the base fields only, exactly as `hash_key`: splits
## that agree on them share a probe sequence and are told apart by
## `logical_key_equal`, so documents with one split per source probe as
## before.
## The probe hash over the same fields, in the same order, as `hash_key`
## hashed a logical run's first instance and size: documents with one split
## per source probe exactly as before, and differing splits are told apart
## by `logical_key_equal`.
hash_logical_key : LogicalKey, U64, I64 -> U64
hash_logical_key = |key, instance, size| hash_key({ instance, size, source: key.source.to_u64(), width: key.width })

cache_source : U64, U64, List(Bool), U64 -> Try(U64, KernelLineLayout.Error)
cache_source = |source_count, source, variants, run| {
	if !variants.is_empty() and list_at(variants, run) {
		checked_add(source_count, source)
	} else {
		Ok(source)
	}
}

hash_key : BatchKey -> U64
hash_key = |key| {
	first = mix_hash(14695981039346656037, key.source)
	second = mix_hash(first, key.instance)
	third = mix_hash(second, key.size.to_u64_wrap())
	mix_hash(third, key.width.to_u64_wrap())
}

mix_hash : U64, U64 -> U64
mix_hash = |hash, value| {
	mixed = hash.bitwise_xor(value)
	left = mixed.bitwise_xor(mixed.shl_wrap(13))
	right = left.bitwise_xor(left.shr_wrap(7))
	right.bitwise_xor(right.shl_wrap(17))
}

table_capacity : U64, U64 -> Try(U64, KernelLineLayout.Error)
table_capacity = |requests, limit| {
	required = checked_mul(requests, 2)?
	var $capacity = 8
	while $capacity < required {
		$capacity = checked_mul($capacity, 2)?
	}
	check_limit($capacity, limit, TableSlots)?
	Ok($capacity)
}

build_plan : KernelUnicode.UnicodeAnalysis, Text.Store, Layout.Unit, KernelLineLayout.Limits -> Try(KernelLineLayout.Plan, KernelLineLayout.Error)
build_plan = |analysis, store, width, limits| build_range(analysis, store, { cluster_end: store.clusters.len(), cluster_start: 0, glyph_end: store.glyphs.len(), glyph_start: 0 }, width, no_holds, limits)

build_run_plan : KernelUnicode.UnicodeAnalysis, Text.Store, Text.RunId, Layout.Unit, KernelLineLayout.Limits -> Try(KernelLineLayout.Plan, KernelLineLayout.Error)
build_run_plan = |analysis, store, run_id, width, limits| {
	run_index = run_id.index()
	if run_index >= store.runs.len() {
		return Err(InvalidRun({ run: run_index }))
	}
	run = list_at(store.runs, run_index)
	cluster_end = range_end(run.clusters)?
	glyph_end = range_end(run.glyphs)?
	if run.id.index() != run_index or run.clusters.length() == 0 or run.glyphs.length() == 0 or cluster_end > store.clusters.len() or glyph_end > store.glyphs.len() {
		return Err(InvalidRun({ run: run_index }))
	}
	plan = build_range(analysis, store, { cluster_end, cluster_start: run.clusters.start(), glyph_end, glyph_start: run.glyphs.start() }, width, no_holds, limits)?
	if plan.work.glyph_index_visits != run.glyphs.length() {
		Err(InvalidRun({ run: run_index }))
	} else {
		Ok(plan)
	}
}

build_range : KernelUnicode.UnicodeAnalysis, Text.Store, RangeBounds, Layout.Unit, HeldRange, KernelLineLayout.Limits -> Try(KernelLineLayout.Plan, KernelLineLayout.Error)
build_range = |analysis, store, bounds, width, holds, limits| {
	cluster_start = bounds.cluster_start
	cluster_end = bounds.cluster_end
	glyph_start = bounds.glyph_start
	glyph_end = bounds.glyph_end
	max_width = width.raw()
	if max_width <= 0 {
		return Err(InvalidWidth(max_width))
	}
	scalars = analysis.work.scalar_visits
	cluster_count = if (cluster_end >= cluster_start) cluster_end - cluster_start else 0
	glyph_count = if (glyph_end >= glyph_start) glyph_end - glyph_start else 0
	if scalars == 0 or analysis.line_boundaries.len() != scalars + 1 or cluster_count == 0 or glyph_count == 0 or cluster_end > store.clusters.len() or glyph_end > store.glyphs.len() {
		return Err(InvalidAnalysis)
	}
	check_limit(analysis.line_boundaries.len(), limits.max_boundaries, Boundaries)?
	check_limit(cluster_count, limits.max_clusters, Clusters)?
	check_limit(glyph_count, limits.max_glyph_indices, GlyphIndices)?
	check_limit(glyph_count, limits.max_glyphs, Glyphs)?
	boundary_work = validate_boundaries(analysis.line_boundaries, store.clusters, cluster_start, cluster_end, scalars)?
	measure = measure_clusters(store.clusters, store.glyph_indices, store.glyphs, cluster_start, cluster_end, glyph_start, glyph_end, scalars)?
	if measure.glyph_index_visits != glyph_count {
		return Err(InvalidAnalysis)
	}
	var $lines = []
	var $line_start = cluster_start
	var $candidate = cluster_start + 1
	var $last_break = cluster_start
	var $candidate_visits = 0
	while $line_start < cluster_end {
		if $candidate > cluster_end {
			return Err(InvalidAnalysis)
		}
		$candidate_visits = checked_add($candidate_visits, 1)?
		check_limit($candidate_visits, limits.max_candidates, Candidates)?
		cluster = list_at(store.clusters, $candidate - 1)
		boundary_index = range_end(cluster.source.scalars)?
		boundary = list_at(analysis.line_boundaries, boundary_index)
		decision = held_decision(boundary, boundary_index, holds)
		line_width = list_at(measure.prefix, $candidate - cluster_start) - list_at(measure.prefix, $line_start - cluster_start)
		if line_width > max_width {
			if $last_break == $line_start {
				return Err(Unbreakable({ cluster_end: $candidate, cluster_start: $line_start }))
			}
			$lines = append_line($lines, store.clusters, measure.prefix, cluster_start, $line_start, $last_break, limits.max_lines)?
			$line_start = $last_break
			$candidate = $line_start + 1
			$last_break = $line_start
		} else {
			match decision {
				Allowed => {
					$last_break = $candidate
					$candidate = $candidate + 1
				}
				Mandatory => {
					$lines = append_line($lines, store.clusters, measure.prefix, cluster_start, $line_start, $candidate, limits.max_lines)?
					$line_start = $candidate
					$candidate = $line_start + 1
					$last_break = $line_start
				}
				Prohibited => {
					$candidate = $candidate + 1
				}
			}
		}
	}
	Ok(
		KernelLineLayout.Plan.{
			lines: $lines,
			work: {
				boundary_visits: boundary_work.visits,
				candidate_visits: $candidate_visits,
				cluster_visits: cluster_count,
				glyph_index_visits: measure.glyph_index_visits,
				glyph_visits: measure.glyph_index_visits,
				line_writes: $lines.len(),
			},
		},
	)
}

start_cursor : KernelUnicode.UnicodeAnalysis, Text.Store, RangeBounds, KernelLineLayout.Limits -> Try(KernelLineLayout.LineCursor, KernelLineLayout.Error)
start_cursor = |analysis, store, bounds, limits| {
	scalars = analysis.work.scalar_visits
	clusters = bounds.cluster_end - bounds.cluster_start
	glyphs = bounds.glyph_end - bounds.glyph_start
	if scalars == 0 or analysis.line_boundaries.len() != scalars + 1 {
		return Err(InvalidAnalysis)
	}
	check_limit(analysis.line_boundaries.len(), limits.max_boundaries, Boundaries)?
	check_limit(clusters, limits.max_clusters, Clusters)?
	check_limit(glyphs, limits.max_glyph_indices, GlyphIndices)?
	check_limit(glyphs, limits.max_glyphs, Glyphs)?
	boundary_work = validate_boundaries(analysis.line_boundaries, store.clusters, bounds.cluster_start, bounds.cluster_end, scalars)?
	measure = measure_clusters(store.clusters, store.glyph_indices, store.glyphs, bounds.cluster_start, bounds.cluster_end, bounds.glyph_start, bounds.glyph_end, scalars)?
	if measure.glyph_index_visits != glyphs {
		return Err(InvalidAnalysis)
	}
	Ok(
		KernelLineLayout.LineCursor.{
			boundaries: analysis.line_boundaries,
			clusters: store.clusters,
			limits,
			paragraph: Semantics.IndexRange.from_start_and_length({ start: bounds.cluster_start, length: clusters }),
			prefix: measure.prefix,
			next_cluster: bounds.cluster_start,
			work: {
				boundary_visits: boundary_work.visits,
				candidate_visits: 0,
				cluster_visits: measure.cluster_visits,
				glyph_index_visits: measure.glyph_index_visits,
				glyph_visits: measure.glyph_index_visits,
				line_writes: 0,
			},
		},
	)
}

next_cursor_line : KernelLineLayout.LineCursor, Layout.Unit -> Try([Complete, Line({ line : KernelLineLayout.Line, remaining : KernelLineLayout.LineCursor })], KernelLineLayout.Error)
next_cursor_line = |KernelLineLayout.LineCursor.(cursor), width| {
	end = cursor.paragraph.start() + cursor.paragraph.length()
	start = cursor.next_cluster
	if start == end {
		return Ok(Complete)
	}
	if width.raw() <= 0 {
		return Err(InvalidWidth(width.raw()))
	}

	prefix_start = cursor.paragraph.start()
	start_advance = list_at(cursor.prefix, start - prefix_start)
	var $last_break = start
	var $cut = 0
	var $candidate = start + 1
	var $visits = cursor.work.candidate_visits
	while $candidate <= end {
		$visits = checked_add($visits, 1)?
		check_limit($visits, cursor.limits.max_candidates, Candidates)?
		advance = list_at(cursor.prefix, $candidate - prefix_start) - start_advance
		if advance > width.raw() {
			if $last_break == start {
				return Err(Unbreakable({ cluster_end: $candidate, cluster_start: start }))
			}
			$cut = $last_break
			break
		}
		cluster = list_at(cursor.clusters, $candidate - 1)
		boundary = list_at(cursor.boundaries, range_end(cluster.source.scalars)?)
		match boundary.decision {
			Allowed => {
				$last_break = $candidate
			}
			Mandatory => {
				$cut = $candidate
				break
			}
			Prohibited => {}
		}
		$candidate = $candidate + 1
	}
	required = checked_add(cursor.work.line_writes, 1)?
	check_limit(required, cursor.limits.max_lines, Lines)?
	line = source_line(cursor.clusters, cursor.prefix, prefix_start, start, $cut)?
	remaining = KernelLineLayout.LineCursor.{
		..cursor,
		next_cluster: $cut,
		work: { ..cursor.work, candidate_visits: $visits, line_writes: required },
	}
	Ok(Line({ line, remaining }))
}

build_source_range : KernelUnicode.UnicodeAnalysis, Text.Store, RangeBounds, Layout.Unit, [Wrap, RejectOverflow], KernelLineLayout.Limits -> Try(KernelLineLayout.Plan, KernelLineLayout.Error)
build_source_range = |analysis, store, bounds, width, policy, limits| {
	cluster_start = bounds.cluster_start
	cluster_end = bounds.cluster_end
	glyph_start = bounds.glyph_start
	glyph_end = bounds.glyph_end
	max_width = width.raw()
	if max_width <= 0 {
		return Err(InvalidWidth(max_width))
	}
	cluster_count = if (cluster_end >= cluster_start) cluster_end - cluster_start else 0
	if cluster_count == 0 or cluster_end > store.clusters.len() or glyph_end > store.glyphs.len() {
		return Err(InvalidAnalysis)
	}
	first = list_at(store.clusters, cluster_start)
	last = list_at(store.clusters, cluster_end - 1)
	scalar_end = range_end(last.source.scalars)?
	if analysis.line_boundaries.len() != analysis.work.scalar_visits + 1 or scalar_end > analysis.work.scalar_visits {
		return Err(InvalidAnalysis)
	}
	check_limit(cluster_count, limits.max_boundaries, Boundaries)?
	check_limit(cluster_count, limits.max_clusters, Clusters)?
	check_limit(glyph_end - glyph_start, limits.max_glyph_indices, GlyphIndices)?
	check_limit(glyph_end - glyph_start, limits.max_glyphs, Glyphs)?
	measure = measure_source_clusters(store.clusters, store.glyph_indices, store.glyphs, cluster_start, cluster_end, glyph_start, glyph_end, scalar_end)?
	var $boundary = cluster_start
	while $boundary < cluster_end {
		cluster = list_at(store.clusters, $boundary)
		index = range_end(cluster.source.scalars)?
		if index >= analysis.line_boundaries.len() {
			return Err(InvalidAnalysis)
		}
		boundary = list_at(analysis.line_boundaries, index)
		if boundary.scalar_offset != index or boundary.byte_offset != range_end(cluster.source.utf8_bytes)? or (index < scalar_end and boundary.decision == Mandatory) {
			return Err(InvalidAnalysis)
		}
		$boundary = $boundary + 1
	}
	if first.source.scalars.start() >= scalar_end {
		return Err(InvalidAnalysis)
	}
	var $lines = []
	var $line_start = cluster_start
	var $candidate = cluster_start + 1
	var $last_break = cluster_start
	var $candidate_visits = 0
	while $line_start < cluster_end {
		if $candidate > cluster_end {
			return Err(InvalidAnalysis)
		}
		$candidate_visits = checked_add($candidate_visits, 1)?
		check_limit($candidate_visits, limits.max_candidates, Candidates)?
		cluster = list_at(store.clusters, $candidate - 1)
		boundary_index = range_end(cluster.source.scalars)?
		boundary = list_at(analysis.line_boundaries, boundary_index)
		decision = if ($candidate == cluster_end) Mandatory else boundary.decision
		line_width = list_at(measure.prefix, $candidate - cluster_start) - list_at(measure.prefix, $line_start - cluster_start)
		if line_width > max_width {
			selected = if $last_break > $line_start {
				$last_break
			} else if policy == Wrap and $candidate > $line_start + 1 {
				$candidate - 1
			} else {
				return Err(Unbreakable({ cluster_end: $candidate, cluster_start: $line_start }))
			}
			line = source_line(store.clusters, measure.prefix, cluster_start, $line_start, selected)?
			check_limit(checked_add($lines.len(), 1)?, limits.max_lines, Lines)?
			$lines = $lines.append(line)
			$line_start = selected
			$candidate = $line_start + 1
			$last_break = $line_start
		} else {
			match decision {
				Allowed => {
					$last_break = $candidate
					$candidate = $candidate + 1
				}
				Mandatory => {
					line = source_line(store.clusters, measure.prefix, cluster_start, $line_start, $candidate)?
					check_limit(checked_add($lines.len(), 1)?, limits.max_lines, Lines)?
					$lines = $lines.append(line)
					$line_start = $candidate
					$candidate = $line_start + 1
					$last_break = $line_start
				}
				Prohibited => {
					$candidate = $candidate + 1
				}
			}
		}
	}
	Ok(
		KernelLineLayout.Plan.{
			lines: $lines,
			work: {
				boundary_visits: cluster_count,
				candidate_visits: $candidate_visits,
				cluster_visits: cluster_count,
				glyph_index_visits: measure.glyph_index_visits,
				glyph_visits: measure.glyph_index_visits,
				line_writes: $lines.len(),
			},
		},
	)
}

## A boundary's decision under holds: an `Allowed`, `Tailorable` boundary
## strictly inside a hold is `Prohibited`. Holds are sorted and disjoint,
## so the last hold starting before the boundary is the only candidate;
## a binary search finds it in O(log holds), and no hold costs nothing.
held_decision : KernelUnicode.LineBoundary, U64, HeldRange -> [Allowed, Mandatory, Prohibited]
held_decision = |boundary, index, held| match (boundary.decision, boundary.authority) {
	(Allowed, Tailorable) => if held.length == 0 {
		Allowed
	} else {
		var $low = held.start
		var $high = held.start + held.length
		while $low < $high {
			middle = $low + ($high - $low) // 2
			if list_at(held.holds, middle).scalars.start() < index {
				$low = middle + 1
			} else {
				$high = middle
			}
		}
		if $low == held.start {
			Allowed
		} else {
			hold = list_at(held.holds, $low - 1).scalars
			if (index < hold.start() + hold.length()) Prohibited else Allowed
		}
	}
	(decision, _) => decision
}

## One request's holds: `length` holds of `holds` from `start`, borrowed
## rather than copied out of the batch's list.
HeldRange : { holds : List(KernelLineLayout.Hold), length : U64, start : U64 }

no_holds : HeldRange
no_holds = { holds: [], length: 0, start: 0 }

validate_boundaries : List(KernelUnicode.LineBoundary), List(Text.Cluster), U64, U64, U64 -> Try({ visits : U64 }, KernelLineLayout.Error)
validate_boundaries = |boundaries, clusters, cluster_start, cluster_end, scalars| {
	var $index = 0
	var $previous_byte = 0
	var $cluster_index = cluster_start
	while $index < boundaries.len() {
		boundary = list_at(boundaries, $index)
		if boundary.scalar_offset != $index or boundary.byte_offset < $previous_byte {
			return Err(InvalidAnalysis)
		}
		if $index == 0 and boundary.byte_offset != 0 {
			return Err(InvalidAnalysis)
		}
		if $index < scalars and boundary.decision == Mandatory {
			return Err(InvalidAnalysis)
		}
		while $cluster_index < cluster_end and range_end(list_at(clusters, $cluster_index).source.scalars)? < $index {
			$cluster_index = $cluster_index + 1
		}
		if boundary.decision != Prohibited {
			if $cluster_index >= cluster_end {
				return Err(InvalidAnalysis)
			}
			cluster = list_at(clusters, $cluster_index)
			if range_end(cluster.source.scalars)? != $index or range_end(cluster.source.utf8_bytes)? != boundary.byte_offset {
				return Err(InvalidAnalysis)
			}
		}
		$previous_byte = boundary.byte_offset
		$index = $index + 1
	}
	if list_at(boundaries, scalars).decision != Mandatory {
		Err(InvalidAnalysis)
	} else {
		Ok({ visits: boundaries.len() })
	}
}

measure_clusters : List(Text.Cluster), List(U64), List(Text.Glyph), U64, U64, U64, U64, U64 -> Try({ cluster_visits : U64, glyph_index_visits : U64, prefix : List(I64) }, KernelLineLayout.Error)
measure_clusters = |clusters, glyph_indices, glyphs, cluster_start, cluster_end, glyph_start, glyph_end, scalars| {
	var $prefix = [0]
	var $total = 0
	var $scalar_cursor = 0
	var $byte_cursor = 0
	var $cluster_index = cluster_start
	var $glyph_index_visits = 0
	while $cluster_index < cluster_end {
		cluster = list_at(clusters, $cluster_index)
		if cluster.source.scalars.start() != $scalar_cursor or cluster.source.utf8_bytes.start() != $byte_cursor or cluster.source.scalars.length() == 0 or cluster.glyphs.length() == 0 {
			return Err(InvalidCluster({ cluster: $cluster_index }))
		}
		$scalar_cursor = range_end(cluster.source.scalars)?
		$byte_cursor = range_end(cluster.source.utf8_bytes)?
		cluster_glyph_end = range_end(cluster.glyphs)?
		if cluster_glyph_end > glyph_indices.len() {
			return Err(InvalidCluster({ cluster: $cluster_index }))
		}
		var $reference = cluster.glyphs.start()
		while $reference < cluster_glyph_end {
			glyph_index = list_at(glyph_indices, $reference)
			if glyph_index < glyph_start or glyph_index >= glyph_end {
				return Err(InvalidCluster({ cluster: $cluster_index }))
			}
			advance = list_at(glyphs, glyph_index).advance_x.raw()
			if advance < 0 {
				return Err(InvalidGlyphAdvance({ glyph: glyph_index }))
			}
			$total = match I64.plus_try($total, advance) {
				Err(_) => return Err(ArithmeticOverflow)
				Ok(value) => value
			}
			$glyph_index_visits = checked_add($glyph_index_visits, 1)?
			$reference = $reference + 1
		}
		$prefix = $prefix.append($total)
		$cluster_index = $cluster_index + 1
	}
	if $scalar_cursor != scalars {
		Err(InvalidAnalysis)
	} else {
		Ok({ cluster_visits: cluster_end - cluster_start, glyph_index_visits: $glyph_index_visits, prefix: $prefix })
	}
}

measure_source_clusters : List(Text.Cluster), List(U64), List(Text.Glyph), U64, U64, U64, U64, U64 -> Try({ cluster_visits : U64, glyph_index_visits : U64, prefix : List(I64) }, KernelLineLayout.Error)
measure_source_clusters = |clusters, glyph_indices, glyphs, cluster_start, cluster_end, glyph_start, glyph_end, scalars| {
	var $prefix = [0]
	var $total = 0
	var $scalar_cursor = list_at(clusters, cluster_start).source.scalars.start()
	var $byte_cursor = list_at(clusters, cluster_start).source.utf8_bytes.start()
	var $cluster_index = cluster_start
	var $glyph_index_visits = 0
	while $cluster_index < cluster_end {
		cluster = list_at(clusters, $cluster_index)
		if cluster.source.scalars.start() != $scalar_cursor or cluster.source.utf8_bytes.start() != $byte_cursor or cluster.source.scalars.length() == 0 or cluster.glyphs.length() == 0 {
			return Err(InvalidCluster({ cluster: $cluster_index }))
		}
		$scalar_cursor = range_end(cluster.source.scalars)?
		$byte_cursor = range_end(cluster.source.utf8_bytes)?
		cluster_glyph_end = range_end(cluster.glyphs)?
		if cluster_glyph_end > glyph_indices.len() {
			return Err(InvalidCluster({ cluster: $cluster_index }))
		}
		var $reference = cluster.glyphs.start()
		while $reference < cluster_glyph_end {
			glyph_index = list_at(glyph_indices, $reference)
			if glyph_index < glyph_start or glyph_index >= glyph_end {
				return Err(InvalidCluster({ cluster: $cluster_index }))
			}
			advance = list_at(glyphs, glyph_index).advance_x.raw()
			if advance < 0 {
				return Err(InvalidGlyphAdvance({ glyph: glyph_index }))
			}
			$total = match I64.plus_try($total, advance) {
				Err(_) => return Err(ArithmeticOverflow)
				Ok(value) => value
			}
			$glyph_index_visits = checked_add($glyph_index_visits, 1)?
			$reference = $reference + 1
		}
		$prefix = $prefix.append($total)
		$cluster_index = $cluster_index + 1
	}
	if $scalar_cursor != scalars {
		Err(InvalidAnalysis)
	} else {
		Ok({ cluster_visits: cluster_end - cluster_start, glyph_index_visits: $glyph_index_visits, prefix: $prefix })
	}
}

## Validate one source visual-line value before consuming its growing line
## buffer. No Try carries an accumulator back to a caller that grows it.
source_line : List(Text.Cluster), List(I64), U64, U64, U64 -> Try(KernelLineLayout.Line, KernelLineLayout.Error)
source_line = |clusters, prefix, prefix_start, start, end| {
	if end <= start {
		return Err(InvalidAnalysis)
	}
	first = list_at(clusters, start)
	last = list_at(clusters, end - 1)
	scalar_end = range_end(last.source.scalars)?
	byte_end = range_end(last.source.utf8_bytes)?
	Ok({
		advance: Layout.Unit.from_raw(list_at(prefix, end - prefix_start) - list_at(prefix, start - prefix_start)),
		clusters: Semantics.IndexRange.from_start_and_length({ start: start, length: end - start }),
		source: { scalars: Semantics.IndexRange.from_start_and_length({ start: first.source.scalars.start(), length: scalar_end - first.source.scalars.start() }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: first.source.utf8_bytes.start(), length: byte_end - first.source.utf8_bytes.start() }) },
	})
}

append_line : List(KernelLineLayout.Line), List(Text.Cluster), List(I64), U64, U64, U64, U64 -> Try(List(KernelLineLayout.Line), KernelLineLayout.Error)
append_line = |lines, clusters, prefix, prefix_start, start, end, limit| {
	if end <= start {
		return Err(InvalidAnalysis)
	}
	required = checked_add(lines.len(), 1)?
	check_limit(required, limit, Lines)?
	first = list_at(clusters, start)
	last = list_at(clusters, end - 1)
	scalar_end = range_end(last.source.scalars)?
	byte_end = range_end(last.source.utf8_bytes)?
	Ok(
		lines.append({
			advance: Layout.Unit.from_raw(list_at(prefix, end - prefix_start) - list_at(prefix, start - prefix_start)),
			clusters: Semantics.IndexRange.from_start_and_length({ start: start, length: end - start }),
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: first.source.scalars.start(), length: scalar_end - first.source.scalars.start() }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: first.source.utf8_bytes.start(), length: byte_end - first.source.utf8_bytes.start() }),
			},
		}),
	)
}

range_end : Semantics.IndexRange -> Try(U64, KernelLineLayout.Error)
range_end = |range| checked_add(range.start(), range.length())

check_limit : U64, U64, KernelLineLayout.Dimension -> Try({}, KernelLineLayout.Error)
check_limit = |attempted, limit, dimension| if (attempted > limit) Err(LimitExceeded({ attempted, dimension, limit })) else Ok({})

checked_add : U64, U64 -> Try(U64, KernelLineLayout.Error)
checked_add = |left, right| match U64.plus_try(left, right) {
	Err(_) => Err(ArithmeticOverflow)
	Ok(value) => Ok(value)
}

checked_mul : U64, U64 -> Try(U64, KernelLineLayout.Error)
checked_mul = |left, right| {
	if left == 0 or right == 0 {
		return Ok(0)
	}
	if left > U64.highest / right {
		Err(ArithmeticOverflow)
	} else {
		Ok(left * right)
	}
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Err(OutOfBounds) => {
		crash "validated line layout index escaped"
	}
	Ok(value) => value
}

list_set : List(a), U64, a -> List(a)
list_set = |items, index, value| match items.set(index, value) {
	Err(OutOfBounds) => {
		crash "validated line layout table index escaped"
	}
	Ok(updated) => updated
}

test_analysis : KernelUnicode.UnicodeAnalysis
test_analysis = {
	graphemes: [],
	line_boundaries: [
		{ authority: Tailorable, byte_offset: 0, decision: Prohibited, scalar_offset: 0 },
		{ authority: Tailorable, byte_offset: 1, decision: Prohibited, scalar_offset: 1 },
		{ authority: Tailorable, byte_offset: 2, decision: Allowed, scalar_offset: 2 },
		{ authority: Tailorable, byte_offset: 3, decision: Prohibited, scalar_offset: 3 },
		{ authority: Tailorable, byte_offset: 4, decision: Allowed, scalar_offset: 4 },
		{ authority: Tailorable, byte_offset: 5, decision: Prohibited, scalar_offset: 5 },
		{ authority: NonTailorable, byte_offset: 6, decision: Mandatory, scalar_offset: 6 },
	],
	script_runs: [],
	work: { grapheme_visits: 0, line_boundary_visits: 7, scalar_visits: 6, script_run_visits: 0 },
}

test_store : Text.Store
test_store = {
	clusters: List.map(
		[0, 1, 2, 3, 4, 5],
		|index| {
			glyphs: Semantics.IndexRange.from_start_and_length({ start: index, length: 1 }),
			kind: OneToOne,
			source: {
				scalars: Semantics.IndexRange.from_start_and_length({ start: index, length: 1 }),
				utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: index, length: 1 }),
			},
		},
	),
	glyph_indices: [0, 1, 2, 3, 4, 5],
	glyphs: List.map(
		[1, 2, 3, 4, 5, 6],
		|id| {
			advance_x: Layout.Unit.from_raw(1000),
			advance_y: Layout.Unit.from_raw(0),
			id: Text.GlyphId.from_raw(id),
			offset_x: Layout.Unit.from_raw(0),
			offset_y: Layout.Unit.from_raw(0),
		},
	),
	runs: [],
	substitutions: [],
	transformations: [],
}

test_limits : KernelLineLayout.Limits
test_limits = KernelLineLayout.Limits.make({ max_boundaries: 7, max_candidates: 10, max_clusters: 6, max_glyph_indices: 6, max_glyphs: 6, max_lines: 3 })

## Count the exact visits and writes for a three-line paragraph.
expect {
	plan = build_plan(test_analysis, test_store, Layout.Unit.from_raw(3000), test_limits)?
	lines = KernelLineLayout.Plan.lines(plan)
	work = KernelLineLayout.Plan.work(plan)
	lines.len() == 3 and
		list_at(lines, 0).source.scalars.length() == 2 and
			list_at(lines, 1).clusters.start() == 2 and
				list_at(lines, 2).source.utf8_bytes.start() == 4 and
					work.boundary_visits == 7 and
						work.candidate_visits == 10 and
							work.cluster_visits == 6 and
								work.glyph_index_visits == 6 and
									work.glyph_visits == 6 and
										work.line_writes == 3
}

## Identify the full unbreakable cluster range when the line is too narrow.
expect {
	boundaries = List.map(test_analysis.line_boundaries, |boundary| if (boundary.scalar_offset == 6) { ..boundary, decision: Mandatory } else { ..boundary, decision: Prohibited })
	analysis = { ..test_analysis, line_boundaries: boundaries }
	match build_plan(analysis, test_store, Layout.Unit.from_raw(3000), test_limits) {
		Err(Unbreakable({ cluster_end: 4, cluster_start: 0 })) => True
		_ => False
	}
}

## The continuation retains the earlier source cut when the next frame gets
## narrower. Its measurement work is charged once, and its scan budget follows
## the cursor across the transition.
expect {
	cursor = start_cursor(test_analysis, test_store, { cluster_start: 0, cluster_end: 6, glyph_start: 0, glyph_end: 6 }, test_limits)?
	match cursor.next(Layout.Unit.from_raw(4500))? {
		Complete => False
		Line(first) => match first.remaining.next(Layout.Unit.from_raw(2000))? {
			Complete => False
			Line(second) => {
				work = second.remaining.work()
				complete = match second.remaining.next(Layout.Unit.from_raw(2000))? {
					Complete => True
					Line(_) => False
				}
				first.line.source.scalars.length() == 4 and
					first.line.advance.raw() == 4000 and
						second.line.source.utf8_bytes.start() == 4 and
							second.line.source.utf8_bytes.length() == 2 and
								work.boundary_visits == 7 and
									work.candidate_visits == 7 and
										work.cluster_visits == 6 and
											work.line_writes == 2 and complete
			}
		}
	}
}

## An allowed scalar boundary inside one multi-scalar cluster is not silently
## treated as a legal cluster break.
expect {
	cluster = {
		glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
		kind: Ligature,
		source: {
			scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }),
			utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }),
		},
	}
	store = { ..test_store, clusters: [cluster], glyph_indices: [0], glyphs: [list_at(test_store.glyphs, 0)] }
	boundaries = [
		{ authority: Tailorable, byte_offset: 0, decision: Prohibited, scalar_offset: 0 },
		{ authority: Tailorable, byte_offset: 1, decision: Allowed, scalar_offset: 1 },
		{ authority: NonTailorable, byte_offset: 2, decision: Mandatory, scalar_offset: 2 },
	]
	analysis = { ..test_analysis, line_boundaries: boundaries, work: { ..test_analysis.work, line_boundary_visits: 3, scalar_visits: 2 } }
	limits = KernelLineLayout.Limits.make({ max_boundaries: 3, max_candidates: 1, max_clusters: 1, max_glyph_indices: 1, max_glyphs: 1, max_lines: 1 })
	match build_plan(analysis, store, Layout.Unit.from_raw(3000), limits) {
		Err(InvalidAnalysis) => True
		_ => False
	}
}

## Width facts: the widest piece between break opportunities is the
## min-content width with its cluster range, and the whole line the
## max-content width.
expect {
	run = {
		actual_text: FromOccurrence,
		clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: 6 }),
		direction: LeftToRight,
		glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 6 }),
		id: Text.RunId.from_index(0),
		instance: Font.InstanceId.from_index(0),
		language: Inherited,
		script: Font.Script.from_iso15924("Latn"),
		size: Layout.Unit.from_raw(1000),
		source: { scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 6 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 6 }) },
		substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
		transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
		unicode: OccurrenceText(Semantics.OccurrenceId.from_index(0)),
		writing_mode: Horizontal,
	}
	store = { ..test_store, runs: [run] }
	sources = [{ analysis: test_analysis, unicode: "abcdef" }]
	measured = KernelLineLayout.measure_logical(sources, store, { runs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), source: Semantics.TextSourceId.from_index(0), width: Layout.Unit.from_raw(1) }, test_limits)?
	measured.measure.max_content == 6000 and measured.measure.min_content == 2000 and measured.measure.token.start() == 0 and measured.measure.token.length() == 2
}

u32_max : U64
u32_max = 4294967295

## Ranged source layout consumes exactly a canonical middle span; it never
## requires or emits a source prefix/suffix or a delimiter glyph.
expect {
	boundaries = test_analysis.line_boundaries.map(|boundary| if (boundary.scalar_offset == 6) { ..boundary, decision: Mandatory } else { ..boundary, decision: Prohibited })
	analysis = { ..test_analysis, line_boundaries: boundaries }
	plan = build_source_range(analysis, test_store, { cluster_start: 2, cluster_end: 5, glyph_start: 2, glyph_end: 5 }, Layout.Unit.from_raw(2000), Wrap, test_limits)?
	lines = KernelLineLayout.Plan.lines(plan)
	work = KernelLineLayout.Plan.work(plan)
	lines.len() == 2 and list_at(lines, 0).source.scalars == Semantics.IndexRange.from_start_and_length({ start: 2, length: 2 }) and list_at(lines, 1).source.scalars == Semantics.IndexRange.from_start_and_length({ start: 4, length: 1 }) and work.cluster_visits == 3 and work.boundary_visits == 3 and work.candidate_visits == 4
}

## The same measured token rejects under the no-grapheme-fallback policy.
expect {
	boundaries = test_analysis.line_boundaries.map(|boundary| if (boundary.scalar_offset == 6) { ..boundary, decision: Mandatory } else { ..boundary, decision: Prohibited })
	analysis = { ..test_analysis, line_boundaries: boundaries }
	match build_source_range(analysis, test_store, { cluster_start: 2, cluster_end: 5, glyph_start: 2, glyph_end: 5 }, Layout.Unit.from_raw(2000), RejectOverflow, test_limits) {
		Err(Unbreakable({ cluster_start: 2, cluster_end: 5 })) => True
		_ => False
	}
}

## Natural opportunities remain available when grapheme fallback is forbidden.
expect {
	plan = build_source_range(test_analysis, test_store, { cluster_start: 2, cluster_end: 5, glyph_start: 2, glyph_end: 5 }, Layout.Unit.from_raw(2000), RejectOverflow, test_limits)?
	lines = KernelLineLayout.Plan.lines(plan)
	lines.len() == 2 and list_at(lines, 0).source.scalars == Semantics.IndexRange.from_start_and_length({ start: 2, length: 2 }) and list_at(lines, 1).source.scalars == Semantics.IndexRange.from_start_and_length({ start: 4, length: 1 })
}
