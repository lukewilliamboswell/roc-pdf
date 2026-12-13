import Color
import Document
import KernelFacadeSemantics
import Font
import KernelBidiBoundary
import KernelInternationalLine
import KernelFacadeFurniture
import KernelFacadeLines
import KernelFacadePages
import KernelFacadeShape
import KernelLineLayout
import KernelPageLayout
import Layout
import Scene
import Semantics
import Text

KernelFacadeText :: [].{
	Dimension : [Clusters, GlyphIndices, Glyphs, Pages, Placements, Runs]
	Error : [
		ArithmeticOverflow,
		InternationalPlacement({ line : U64, cause : KernelInternationalLine.Error }),
		InvalidCluster({ cluster : U64, line : U64 }),
		InvalidGlyph({ glyph : U64, line : U64 }),
		InvalidLine({ line : U64, run : U64 }),
		InvalidPage({ page : U64 }),
		InvalidPlacement({ placement : U64 }),
		InvalidRun({ run : U64 }),
		LimitExceeded({ attempted : U64, dimension : Dimension, limit : U64 }),
		UnsupportedRunEvidence({ run : U64 }),
	]
	Limits :: {
		max_clusters : U64,
		max_glyph_indices : U64,
		max_glyphs : U64,
		max_pages : U64,
		max_placements : U64,
		max_runs : U64,
	}.{
		make : {
			max_clusters : U64,
			max_glyph_indices : U64,
			max_glyphs : U64,
			max_pages : U64,
			max_placements : U64,
			max_runs : U64,
		} -> Limits
		make = |limits| Limits.(limits)

		max_pages : Limits -> U64
		max_pages = |limits| limits.max_pages

		max_placements : Limits -> U64
		max_placements = |limits| limits.max_placements
	}
	Page : { id : Semantics.PageId, runs : Semantics.IndexRange }
	Placement : { origin : Layout.Point, page : Semantics.PageId, run : Text.RunId }
	Prepared : {
		blank_rows : U64,
		fragment_count : U64,
		label_rows : U64,
		lines : List(KernelLineLayout.Line),
		origins : KernelFacadeShape.Origins,
		page_placements : List(KernelPageLayout.PlacedLine),
		pages : List(KernelPageLayout.Page),
		rows : List(KernelFacadePages.Row),
		shape : Text.Store,
		styles : List(KernelFacadeShape.RunStyle),
	}
	PositionedPiece : { artifact : Bool, line : U64, origin : Layout.Point, page : Semantics.PageId, source_runs : KernelFacadeShape.LogicalRun }
	Positioned : { shape : Text.Store, styles : List(KernelFacadeShape.RunStyle), lines : List(KernelLineLayout.Line), origins : KernelFacadeShape.Origins, pages : U64, pieces : List(PositionedPiece) }

	Work : {
		cluster_visits : U64,
		glyph_index_visits : U64,
		glyph_writes : U64,
		page_visits : U64,
		placement_visits : U64,
		run_writes : U64,
	}

	## The artifact kind of each artifact run. Without page templates every
	## artifact run repaints a continued table's header rows; with them,
	## `Kinds` holds one kind per artifact run, in `artifact_runs` order.
	ArtifactKinds : [Kinds(List(Scene.PageArtifactKind)), RepeatedHeaders]

	## `artifact_runs` names, in ascending order, the final runs that paint
	## page artifacts and belong to no layout fragment: repainted table
	## header rows and page furniture. `rules` are the table rules to paint
	## as decoration. `furniture` carries the resolved page furniture whose
	## text runs are interleaved here and whose drawings scenes paint.
	## One placed drawing-label text piece: a shaped label run of the
	## label store, its baseline origin on `page`, and its paint.
	LabelPiece : { color : Color.SourceValue, origin : Layout.Point, page : U64, run : U64, size : Layout.Unit }

	Plan :: {
		paint_phases : List(Text.PaintPhase),
		paint_work : { clusters : U64, ranges : U64 },
		artifact_kinds : ArtifactKinds,
		artifact_runs : List(U64),
		flow : KernelFacadePages.FlowPaints,
		furniture : [NoFurniture, WithFurniture(KernelFacadeFurniture.Plan)],
		label_sources : List(Str),
		pages : List(Page),
		placements : List(Placement),
		rules : List(KernelFacadePages.Rule),
		styles : List(KernelFacadeShape.RunStyle),
		text : Text.Store,
		work : Work,
	}.{
		paint_phases : Plan -> List(Text.PaintPhase)
		paint_phases = |plan| plan.paint_phases

		paint_work : Plan -> { clusters : U64, ranges : U64 }
		paint_work = |plan| plan.paint_work

		with_source_foregrounds : Plan, Document.NormalizedAuthoring, List(KernelFacadeSemantics.BlockOwnership), Limits -> Try(Plan, Error)
		with_source_foregrounds = |plan, authoring, owners, limits| paint_source_foregrounds(plan, authoring, owners, limits)

		build : KernelFacadeShape.Plan, KernelFacadeLines.Plan, KernelFacadePages.Plan, Limits -> Try(Plan, Error)
		build = |shape, lines, input_pages, limits| build_plan(shape, lines, input_pages, limits)

		## Focused phase evidence may supply the same flat typed boundary directly.
		## The production facade uses `build`, which extracts it from validated
		## preceding plans without exposing this internal module publicly.
		build_prepared : Prepared, Limits -> Try(Plan, Error)
		build_prepared = |prepared, limits| build_prepared_plan(prepared, [], [], { decorations: [], figure_scales: [], panels: [] }, NoInternational, limits)

		## Exact Unicode runs placed against previously committed geometry.
		## Every piece names real final clusters; this entry never wraps text.
		build_positioned : Positioned, List(KernelFacadePages.Rule), KernelFacadePages.FlowPaints, Limits -> Try(Plan, Error)
		build_positioned = |positioned, input_rules, input_flow, limits| build_positioned_plan(positioned, input_rules, input_flow, limits)

		## Apply earlier semantic authored-break facts after physical run
		## splitting. Each byte interval is explicit, and the final interval
		## alone owns the separator; artifacts retain no semantic override.
		with_occurrence_separators : Plan, List(Text.OccurrenceSeparator), U64, Limits -> Try({ plan : Plan, work : { run_visits : U64, override_writes : U64 } }, Error)
		with_occurrence_separators = |plan, separators, occurrences, limits| apply_occurrence_separators(plan, separators, occurrences, limits)

		## Interleave resolved page furniture into a built plan: on every
		## page, header furniture runs precede the page's body runs and footer
		## furniture runs follow them. Body runs keep their clusters and
		## glyphs; furniture clusters and glyphs are appended.
		with_furniture : Plan, KernelFacadeFurniture.Plan, Limits -> Try(Plan, Error)
		with_furniture = |plan, input_furniture, limits| interleave_furniture(plan, input_furniture, limits)

		## Append prepared drawing-label runs after each page's other runs.
		## The runs carry Figure occurrences or panel artifact sources.
		## Panel sources follow the furniture sources.
		with_labels : Plan, List(LabelPiece), Text.Store, List(Str), Limits -> Try(Plan, Error)
		with_labels = |plan, pieces, store, sources, limits| append_labels(plan, pieces, store, sources, limits)

		## The label Unicode sources, after the furniture sources.
		label_sources : Plan -> List(Str)
		label_sources = |plan| plan.label_sources

		artifact_kinds : Plan -> ArtifactKinds
		artifact_kinds = |plan| plan.artifact_kinds

		furniture : Plan -> [NoFurniture, WithFurniture(KernelFacadeFurniture.Plan)]
		furniture = |plan| plan.furniture

		artifact_runs : Plan -> List(U64)
		artifact_runs = |plan| plan.artifact_runs

		rules : Plan -> List(KernelFacadePages.Rule)
		rules = |plan| plan.rules

		## Replace the decoration rules, in ascending page order; the
		## post-layout link stage adds link underlines this way.
		with_rules : Plan, List(KernelFacadePages.Rule) -> Plan
		with_rules = |plan, replacement| { ..plan, rules: replacement }

		## Figure scales and placed decorations from pagination.
		flow : Plan -> KernelFacadePages.FlowPaints
		flow = |plan| plan.flow

		pages : Plan -> List(Page)
		pages = |plan| plan.pages

		placements : Plan -> List(Placement)
		placements = |plan| plan.placements

		styles : Plan -> List(KernelFacadeShape.RunStyle)
		styles = |plan| plan.styles

		text : Plan -> Text.Store
		text = |plan| plan.text

		work : Plan -> Work
		work = |plan| plan.work
	}
}

build_plan : KernelFacadeShape.Plan, KernelFacadeLines.Plan, KernelFacadePages.Plan, KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
build_plan = |shape_plan, line_plan, page_plan, limits| {
	pagination = KernelFacadePages.Plan.page(page_plan)
	build_prepared_plan(
		{
			blank_rows: KernelFacadePages.Plan.work(page_plan).blank_rows,
			fragment_count: KernelPageLayout.Plan.fragments(pagination).len(),
			label_rows: KernelFacadePages.Plan.work(page_plan).label_rows,
			lines: KernelLineLayout.BatchPlan.lines(KernelFacadeLines.Plan.line(line_plan)),
			origins: KernelFacadeShape.Plan.origins(shape_plan),
			page_placements: KernelFacadePages.Plan.placements(page_plan),
			pages: KernelFacadePages.Plan.pages(page_plan),
			rows: KernelFacadePages.Plan.rows(page_plan),
			shape: KernelFacadeShape.Plan.shape(shape_plan).store,
			styles: KernelFacadeShape.Plan.styles(shape_plan),
		},
		KernelFacadePages.Plan.artifact_rows(page_plan),
		KernelFacadePages.Plan.rules(page_plan),
		KernelFacadePages.Plan.flow(page_plan),
		KernelFacadeShape.Plan.international(shape_plan),
		limits,
	)
}

## `artifact_rows` names the rows (ascending) that repaint header rows as
## page artifacts. Their runs duplicate shaped clusters already painted by
## the header's own occurrence, so the once-each coverage proof counts only
## the other runs, and the artifact runs are reported for scene ownership.
build_prepared_plan : KernelFacadeText.Prepared, List(U64), List(KernelFacadePages.Rule), KernelFacadePages.FlowPaints, [International(KernelFacadeShape.International), NoInternational], KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
build_prepared_plan = |prepared, artifact_rows, rules, flow, international, limits| {
	shape = prepared.shape
	styles = prepared.styles
	lines = prepared.lines
	rows = prepared.rows
	pages = prepared.pages
	page_placements = prepared.page_placements
	if styles.len() != shape.runs.len() {
		return Err(InvalidRun({ run: shape.runs.len() }))
	}
	if shape.substitutions.len() != 0 or shape.transformations.len() != 0 {
		return Err(UnsupportedRunEvidence({ run: 0 }))
	}
	if rows.len() != page_placements.len() {
		return Err(InvalidPlacement({ placement: page_placements.len() }))
	}
	if prepared.blank_rows > rows.len() {
		return Err(InvalidPlacement({ placement: rows.len() }))
	}
	run_count = checked_add(rows.len() - prepared.blank_rows, prepared.label_rows)?
	check_limit(shape.clusters.len(), limits.max_clusters, Clusters)?
	check_limit(shape.glyph_indices.len(), limits.max_glyph_indices, GlyphIndices)?
	check_limit(shape.glyphs.len(), limits.max_glyphs, Glyphs)?
	check_limit(pages.len(), limits.max_pages, Pages)?
	check_limit(run_count, limits.max_placements, Placements)?
	check_limit(run_count, limits.max_runs, Runs)?
	var $requests = List.with_capacity(run_count)
	var $artifact_cursor = 0
	var $placement_cursor = 0
	var $blank_rows = 0
	var $page_index = 0
	while $page_index < pages.len() {
		page = list_at(pages, $page_index)
		if page.id.index() != $page_index or page.placements.start() != $placement_cursor or !range_fits(page.placements, page_placements.len()) {
			return Err(InvalidPage({ page: $page_index }))
		}
		page_placement_end = range_end(page.placements)?
		while $placement_cursor < page_placement_end {
			placement = list_at(page_placements, $placement_cursor)
			if placement.line != $placement_cursor or placement.line >= rows.len() or placement.fragment.index() >= prepared.fragment_count {
				return Err(InvalidPlacement({ placement: $placement_cursor }))
			}
			row = list_at(rows, placement.line)
			match row.kind {
				EmptySourceRow(_) => {
					# An empty authored source line reserves a row of geometry;
					# it never becomes a synthetic glyph or semantic paint.
					has_label = match row.label {
						NoLabel => False
						Label(_) => True
					}
					if row.body_runs.physical.length() != 0 or has_label or ($artifact_cursor < artifact_rows.len() and list_at(artifact_rows, $artifact_cursor) == $placement_cursor) {
						return Err(InvalidPlacement({ placement: $placement_cursor }))
					}
					$blank_rows = $blank_rows + 1
				}
				ContentRow => {
					match row.label {
						NoLabel => {}
						Label(label) => {
							if label.offset < 0 {
								return Err(InvalidPlacement({ placement: $placement_cursor }))
							}
							label_x = checked_i64_add(placement.baseline.x.raw(), label.offset.raw())?
							$requests = $requests.append({ artifact: False, line: label.line, origin: { x: Layout.Unit.from_raw(label_x), y: placement.baseline.y }, page: page.id, source_runs: label.runs })
						}
					}
					if row.body_offset < 0 {
						return Err(InvalidPlacement({ placement: $placement_cursor }))
					}
					body_x = checked_i64_add(placement.baseline.x.raw(), row.body_offset.raw())?
					body_origin = { x: Layout.Unit.from_raw(body_x), y: placement.baseline.y }
					artifact = $artifact_cursor < artifact_rows.len() and list_at(artifact_rows, $artifact_cursor) == $placement_cursor
					if artifact {
						$artifact_cursor = $artifact_cursor + 1
					}
					$requests = $requests.append({ artifact, line: row.body_line, origin: body_origin, page: page.id, source_runs: row.body_runs })
				}
			}
			$placement_cursor = $placement_cursor + 1
		}
		$page_index = $page_index + 1
	}
	if $placement_cursor != rows.len() or $requests.len() != run_count or $blank_rows != prepared.blank_rows {
		return Err(InvalidPlacement({ placement: $placement_cursor }))
	}
	if $artifact_cursor != artifact_rows.len() {
		return Err(InvalidPlacement({ placement: $placement_cursor }))
	}
	materialize_requests({ shape, styles, lines, origins: prepared.origins, pages: pages.len(), placements: page_placements.len() }, $requests, rules, flow, international, limits)
}

MaterializeInput : { shape : Text.Store, styles : List(KernelFacadeShape.RunStyle), lines : List(KernelLineLayout.Line), origins : KernelFacadeShape.Origins, pages : U64, placements : U64 }

materialize_requests : MaterializeInput, List(KernelFacadeText.PositionedPiece), List(KernelFacadePages.Rule), KernelFacadePages.FlowPaints, [International(KernelFacadeShape.International), NoInternational], KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
materialize_requests = |at, requests, rules, flow, international, limits| {
	shape = at.shape
	styles = at.styles
	lines = at.lines
	run_count = requests.len()
	var $clusters = List.with_capacity(shape.clusters.len())
	var $glyph_indices = List.with_capacity(shape.glyph_indices.len())
	var $glyphs = List.with_capacity(shape.glyphs.len())
	var $placements = List.with_capacity(run_count)
	var $runs = List.with_capacity(run_count)
	var $final_styles = List.with_capacity(run_count)

	# Page run ranges are counted over the final materialized runs, because
	# one paint request may split into several physical face runs.
	var $page_records = List.with_capacity(at.pages)
	var $page_cursor = 0
	var $page_run_start = 0
	var $artifact_runs = []
	var $artifact_clusters = 0
	var $artifact_glyphs = 0
	var $artifact_references = 0
	var $natural_ranges = Unchecked
	var $request_index = 0
	while $request_index < requests.len() {
		request = list_at(requests, $request_index)
		runs_before = $runs.len()
		clusters_before = $clusters.len()
		glyphs_before = $glyphs.len()
		references_before = $glyph_indices.len()
		while $page_cursor < request.page.index() {
			$page_records = $page_records.append({
				id: Semantics.PageId.from_index($page_cursor),
				runs: Semantics.IndexRange.from_start_and_length({ start: $page_run_start, length: $runs.len() - $page_run_start }),
			})
			$page_cursor = $page_cursor + 1
			$page_run_start = $runs.len()
		}
		arrangement = match international {
			NoInternational => {
				if request.source_runs.physical.length() > 1 and $natural_ranges == Unchecked {
					$natural_ranges = if (ordered_natural_runs(shape)) Ordered else Unordered
				}
				Natural($natural_ranges == Ordered)
			}
			International(facts) => Mixed(resolve_placements(facts, shape, lines, request, limits)?)
		}
		if request.source_runs.physical.length() != 1 or match arrangement {
			Natural(_) => False
			Mixed(_) => True
		} {
			split = paint_split_logical(
				{
					clusters: $clusters,
					glyph_indices: $glyph_indices,
					glyphs: $glyphs,
					placements: $placements,
					runs: $runs,
					styles: $final_styles,
				},
				shape,
				styles,
				lines,
				at.origins,
				request,
				arrangement,
				limits,
			)?
			$clusters = split.clusters
			$glyph_indices = split.glyph_indices
			$glyphs = split.glyphs
			$placements = split.placements
			$runs = split.runs
			$final_styles = split.styles
			if request.artifact {
				var $artifact_run = runs_before
				while $artifact_run < $runs.len() {
					$artifact_runs = $artifact_runs.append($artifact_run)
					$artifact_run = $artifact_run + 1
				}
				$artifact_clusters = $artifact_clusters + ($clusters.len() - clusters_before)
				$artifact_glyphs = $artifact_glyphs + ($glyphs.len() - glyphs_before)
				$artifact_references = $artifact_references + ($glyph_indices.len() - references_before)
			}
			$request_index = $request_index + 1
		} else {
			source_run_index = single_run_index(request.source_runs)?
			if source_run_index >= shape.runs.len() or request.line >= lines.len() {
				return Err(InvalidLine({ line: request.line, run: source_run_index }))
			}
			run = list_at(shape.runs, source_run_index)
			line = list_at(lines, request.line)
			origin = origin_of(at.origins, source_run_index)
			offset_source = origin.byte != 0 or origin.scalar != 0
			if run.id.index() != source_run_index or !range_fits(run.clusters, shape.clusters.len()) or !range_fits(run.glyphs, shape.glyphs.len()) or run.clusters.length() == 0 or run.glyphs.length() == 0 {
				return Err(InvalidRun({ run: source_run_index }))
			}
			if run.substitutions.length() != 0 or run.transformations.length() != 0 {
				return Err(UnsupportedRunEvidence({ run: source_run_index }))
			}
			if line.clusters.length() == 0 or !range_within(line.clusters, run.clusters) or !text_range_within(line.source, run.source) {
				return Err(InvalidLine({ line: request.line, run: source_run_index }))
			}
			cluster_start = $clusters.len()
			glyph_start = $glyphs.len()
			var $source_scalar = line.source.scalars.start()
			var $source_byte = line.source.utf8_bytes.start()
			var $cluster_index = line.clusters.start()
			cluster_end = range_end(line.clusters)?
			while $cluster_index < cluster_end {
				cluster = list_at(shape.clusters, $cluster_index)
				if cluster.source.scalars.start() != $source_scalar or cluster.source.utf8_bytes.start() != $source_byte or !range_fits(cluster.glyphs, shape.glyph_indices.len()) or cluster.glyphs.length() == 0 {
					return Err(InvalidCluster({ cluster: $cluster_index, line: request.line }))
				}
				$source_scalar = range_end(cluster.source.scalars)?
				$source_byte = range_end(cluster.source.utf8_bytes)?
				if $source_scalar > range_end(line.source.scalars)? or $source_byte > range_end(line.source.utf8_bytes)? {
					return Err(InvalidCluster({ cluster: $cluster_index, line: request.line }))
				}
				new_references = $glyph_indices.len()
				var $reference = cluster.glyphs.start()
				reference_end = range_end(cluster.glyphs)?
				while $reference < reference_end {
					glyph_index = list_at(shape.glyph_indices, $reference)
					if glyph_index < run.glyphs.start() or glyph_index >= range_end(run.glyphs)? {
						return Err(InvalidGlyph({ glyph: glyph_index, line: request.line }))
					}
					check_limit(checked_add($glyphs.len(), 1)?, limits.max_glyphs, Glyphs)?
					check_limit(checked_add($glyph_indices.len(), 1)?, limits.max_glyph_indices, GlyphIndices)?
					$glyph_indices = $glyph_indices.append($glyphs.len())
					$glyphs = $glyphs.append(list_at(shape.glyphs, glyph_index))
					$reference = $reference + 1
				}
				check_limit(checked_add($clusters.len(), 1)?, limits.max_clusters, Clusters)?
				$clusters = $clusters.append({
					..cluster,
					glyphs: Semantics.IndexRange.from_start_and_length({ start: new_references, length: $glyph_indices.len() - new_references }),
					source: if (offset_source) rebase(cluster.source, origin, source_run_index)? else cluster.source,
				})
				$cluster_index = $cluster_index + 1
			}
			if $source_scalar != range_end(line.source.scalars)? or $source_byte != range_end(line.source.utf8_bytes)? {
				return Err(InvalidLine({ line: request.line, run: source_run_index }))
			}
			new_run_id = Text.RunId.from_index($runs.len())
			$runs = $runs.append({
				..run,
				clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start, length: $clusters.len() - cluster_start }),
				glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start, length: $glyphs.len() - glyph_start }),
				id: new_run_id,
				source: if (offset_source) rebase(line.source, origin, source_run_index)? else line.source,
				substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
				transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			})
			$placements = $placements.append({ origin: request.origin, page: request.page, run: new_run_id })
			$final_styles = $final_styles.append(list_at(styles, source_run_index))
			if request.artifact {
				$artifact_runs = $artifact_runs.append(runs_before)
				$artifact_clusters = $artifact_clusters + ($clusters.len() - clusters_before)
				$artifact_glyphs = $artifact_glyphs + ($glyphs.len() - glyphs_before)
				$artifact_references = $artifact_references + ($glyph_indices.len() - references_before)
			}
			$request_index = $request_index + 1
		}
	}
	while $page_cursor < at.pages {
		$page_records = $page_records.append({
			id: Semantics.PageId.from_index($page_cursor),
			runs: Semantics.IndexRange.from_start_and_length({ start: $page_run_start, length: $runs.len() - $page_run_start }),
		})
		$page_cursor = $page_cursor + 1
		$page_run_start = $runs.len()
	}
	if $clusters.len() - $artifact_clusters != shape.clusters.len() or $glyph_indices.len() - $artifact_references != shape.glyph_indices.len() or $glyphs.len() - $artifact_glyphs != shape.glyphs.len() {
		return Err(InvalidRun({ run: $runs.len() }))
	}
	text = {
		clusters: $clusters,
		glyph_indices: $glyph_indices,
		glyphs: $glyphs,
		runs: $runs,
		substitutions: [],
		transformations: [],
	}
	Ok(
		KernelFacadeText.Plan.{
			paint_phases: [],
			paint_work: { clusters: 0, ranges: 0 },
			artifact_kinds: RepeatedHeaders,
			artifact_runs: $artifact_runs,
			flow,
			furniture: NoFurniture,
			label_sources: [],
			pages: $page_records,
			placements: $placements,
			rules,
			styles: $final_styles,
			text,
			work: {
				cluster_visits: text.clusters.len(),
				glyph_index_visits: text.glyph_indices.len(),
				glyph_writes: text.glyphs.len(),
				page_visits: at.pages,
				placement_visits: at.placements,
				run_writes: text.runs.len(),
			},
		},
	)
}

## The lists a paint request appends to, moved through the split helper so
## every buffer keeps its unique in-place ownership.
PaintAccumulator : {
	clusters : List(Text.Cluster),
	glyph_indices : List(U64),
	glyphs : List(Text.Glyph),
	placements : List(KernelFacadeText.Placement),
	runs : List(Text.Run),
	styles : List(KernelFacadeShape.RunStyle),
}

## Materialize one line of a logical run that spans several physical face
## runs: one final run and placement per overlapped physical segment, with
## origins advanced by the accumulated widths of the preceding segments.
##
## Shaped and line ranges are source coordinates; every final run and
## cluster is rebased to its occurrence (a rich paragraph's occurrences begin
## inside their shared source), the text store's occurrence-relative
## contract.
Alignment : [Mixed(List(KernelInternationalLine.Piece)), Natural(Bool)]

valid_run_bounds : Text.Run, U64, U64, U64 -> Bool
valid_run_bounds = |run, index, cluster_count, glyph_count|
	run.id.index() == index and run.clusters.length() != 0 and run.glyphs.length() != 0 and range_fits(run.clusters, cluster_count) and range_fits(run.glyphs, glyph_count)

## Prove that a search can skip unpainted runs without skipping any error the
## full walk would report. A store that fails the proof takes the full walk,
## which still diagnoses malformed runs in the requested range and order.
## The proof visits the run store once per plan, then each line uses two
## bounded searches and a forward walk over the runs it intersects.
ordered_natural_runs : Text.Store -> Bool
ordered_natural_runs = |shape| {
	cluster_count = shape.clusters.len()
	glyph_count = shape.glyphs.len()
	var $index = 0
	var $previous_end = 0
	for run in shape.runs {
		if !valid_run_bounds(run, $index, cluster_count, glyph_count) or run.clusters.start() < $previous_end or run.substitutions.length() != 0 or run.transformations.length() != 0 {
			return False
		}
		$previous_end = run.clusters.start() + run.clusters.length()
		$index = $index + 1
	}
	True
}

first_run_ending_after : List(Text.Run), U64, U64, U64 -> U64
first_run_ending_after = |runs, start, end, cluster| {
	var $low = start
	var $high = end
	while $low < $high {
		middle = $low + ($high - $low) // 2
		clusters = list_at(runs, middle).clusters
		if clusters.start() + clusters.length() <= cluster {
			$low = middle + 1
		} else {
			$high = middle
		}
	}
	$low
}

resolve_placements : KernelFacadeShape.International, Text.Store, List(KernelLineLayout.Line), KernelFacadeText.PositionedPiece, KernelFacadeText.Limits -> Try(List(KernelInternationalLine.Piece), KernelFacadeText.Error)
resolve_placements = |facts, shape, lines, request, limits| {
	if request.line >= lines.len() {
		return Err(InvalidLine({ line: request.line, run: request.source_runs.physical.start() }))
	}
	line = list_at(lines, request.line)
	first = match facts.owners.get(line.clusters.start()) {
		Ok(owner) => owner
		Err(_) => return Err(InvalidLine({ line: request.line, run: request.source_runs.physical.start() }))
	}
	if first >= facts.requests.len() {
		return Err(InvalidLine({ line: request.line, run: first }))
	}
	source = list_at(facts.requests, first).source.index()
	if source >= facts.paragraphs.len() {
		return Err(InvalidLine({ line: request.line, run: first }))
	}
	paragraph = match list_at(facts.paragraphs, source) {
		Analyzed(analysis) => analysis
		Unseen => return Err(InvalidLine({ line: request.line, run: first }))
	}
	resolved = KernelInternationalLine.position(paragraph, shape, facts.owners, line, KernelBidiBoundary.Limits.make({ max_clusters: limits.max_clusters, max_scalars: limits.max_clusters, max_visual_order: limits.max_clusters })) ? |cause| InternationalPlacement({ line: request.line, cause })
	Ok(resolved.pieces)
}

paint_split_logical : PaintAccumulator, Text.Store, List(KernelFacadeShape.RunStyle), List(KernelLineLayout.Line), KernelFacadeShape.Origins, KernelFacadeText.PositionedPiece, Alignment, KernelFacadeText.Limits -> Try(PaintAccumulator, KernelFacadeText.Error)
paint_split_logical = |accumulator, shape, styles, lines, origins, request, alignment, limits| {
	var $clusters = accumulator.clusters
	var $glyph_indices = accumulator.glyph_indices
	var $glyphs = accumulator.glyphs
	var $placements = accumulator.placements
	var $runs = accumulator.runs
	var $final_styles = accumulator.styles
	physical_start = request.source_runs.physical.start()
	physical_end = range_end(request.source_runs.physical)?
	if physical_end > shape.runs.len() or physical_end <= physical_start or request.line >= lines.len() or physical_end > styles.len() {
		return Err(InvalidLine({ line: request.line, run: physical_start }))
	}
	line = list_at(lines, request.line)
	first = list_at(shape.runs, physical_start)
	last = list_at(shape.runs, physical_end - 1)
	last_cluster_end = range_end(last.clusters)?
	last_scalar_end = range_end(last.source.scalars)?
	last_byte_end = range_end(last.source.utf8_bytes)?
	if last_cluster_end < first.clusters.start() or last_scalar_end < first.source.scalars.start() or last_byte_end < first.source.utf8_bytes.start() {
		return Err(InvalidRun({ run: physical_start }))
	}
	merged_clusters = Semantics.IndexRange.from_start_and_length({ start: first.clusters.start(), length: last_cluster_end - first.clusters.start() })
	merged_source = {
		scalars: Semantics.IndexRange.from_start_and_length({ start: first.source.scalars.start(), length: last_scalar_end - first.source.scalars.start() }),
		utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: first.source.utf8_bytes.start(), length: last_byte_end - first.source.utf8_bytes.start() }),
	}
	if line.clusters.length() == 0 or !range_within(line.clusters, merged_clusters) or !text_range_within(line.source, merged_source) {
		return Err(InvalidLine({ line: request.line, run: physical_start }))
	}
	line_cluster_end = range_end(line.clusters)?
	line_scalar_end = range_end(line.source.scalars)?
	line_byte_end = range_end(line.source.utf8_bytes)?
	var $advance_offset = 0
	var $source_scalar = line.source.scalars.start()
	var $source_byte = line.source.utf8_bytes.start()
	var $mixed = []
	{ start, stop } = match alignment {
		Natural(False) => { start: physical_start, stop: physical_end }
		Natural(True) => {
			first_run = first_run_ending_after(shape.runs, physical_start, physical_end, line.clusters.start())
			last_run = first_run_ending_after(shape.runs, first_run, physical_end, line_cluster_end - 1)
			# In a gap the search may include the next run. The intersection
			# and coverage checks below still decide whether anything paints.
			{ start: first_run, stop: if (last_run == physical_end) physical_end else last_run + 1 }
		}
		Mixed(pieces) => {
			if pieces.is_empty() {
				return Err(InvalidLine({ line: request.line, run: physical_start }))
			}
			$mixed = pieces
			{ start: list_at(pieces, 0).run.index(), stop: list_at(pieces, pieces.len() - 1).run.index() + 1 }
		}
	}
	var $physical = start
	mixed_first = start
	if $physical < physical_start or stop > physical_end {
		return Err(InvalidLine({ line: request.line, run: physical_start }))
	}
	while $physical < stop {
		run = list_at(shape.runs, $physical)
		if !valid_run_bounds(run, $physical, shape.clusters.len(), shape.glyphs.len()) {
			return Err(InvalidRun({ run: $physical }))
		}
		if run.substitutions.length() != 0 or run.transformations.length() != 0 {
			return Err(UnsupportedRunEvidence({ run: $physical }))
		}
		run_cluster_end = range_end(run.clusters)?
		segment_start = if (line.clusters.start() > run.clusters.start()) line.clusters.start() else run.clusters.start()
		segment_end = if (line_cluster_end < run_cluster_end) line_cluster_end else run_cluster_end
		if segment_end > segment_start {
			origin = origin_of(origins, $physical)
			cluster_start_new = $clusters.len()
			glyph_start_new = $glyphs.len()
			segment_first = list_at(shape.clusters, segment_start)
			segment_scalar_start = segment_first.source.scalars.start()
			segment_byte_start = segment_first.source.utf8_bytes.start()
			var $raw_glyph_start = 0
			if !$mixed.is_empty() {
				piece_index = $physical - mixed_first
				if piece_index >= $mixed.len() {
					return Err(InvalidLine({ line: request.line, run: $physical }))
				}
				approved = list_at($mixed, piece_index)
				if approved.run.index() != $physical or approved.clusters.start() != segment_start or approved.clusters.length() != segment_end - segment_start {
					return Err(InvalidLine({ line: request.line, run: $physical }))
				}
				initial_cluster = if (run.direction == RightToLeft) list_at(shape.clusters, segment_end - 1) else segment_first
				if initial_cluster.glyphs.length() == 0 or !range_fits(initial_cluster.glyphs, shape.glyph_indices.len()) {
					return Err(InvalidCluster({ cluster: segment_start, line: request.line }))
				}
				$raw_glyph_start = list_at(shape.glyph_indices, initial_cluster.glyphs.start())
			}
			var $segment_glyphs = 0
			var $segment_advance = 0
			var $cluster_index = segment_start
			while $cluster_index < segment_end {
				cluster = list_at(shape.clusters, $cluster_index)
				if cluster.source.scalars.start() != $source_scalar or cluster.source.utf8_bytes.start() != $source_byte or !range_fits(cluster.glyphs, shape.glyph_indices.len()) or cluster.glyphs.length() == 0 {
					return Err(InvalidCluster({ cluster: $cluster_index, line: request.line }))
				}
				$source_scalar = range_end(cluster.source.scalars)?
				$source_byte = range_end(cluster.source.utf8_bytes)?
				if $source_scalar > line_scalar_end or $source_byte > line_byte_end {
					return Err(InvalidCluster({ cluster: $cluster_index, line: request.line }))
				}
				new_references = $glyph_indices.len()
				var $reference = cluster.glyphs.start()
				reference_end = range_end(cluster.glyphs)?
				while $reference < reference_end {
					glyph_index = list_at(shape.glyph_indices, $reference)
					if glyph_index < run.glyphs.start() or glyph_index >= range_end(run.glyphs)? {
						return Err(InvalidGlyph({ glyph: glyph_index, line: request.line }))
					}
					check_limit(checked_add($glyphs.len(), 1)?, limits.max_glyphs, Glyphs)?
					check_limit(checked_add($glyph_indices.len(), 1)?, limits.max_glyph_indices, GlyphIndices)?
					glyph = list_at(shape.glyphs, glyph_index)
					$segment_advance = checked_i64_add($segment_advance, glyph.advance_x.raw())?
					if $mixed.is_empty() {
						$glyph_indices = $glyph_indices.append($glyphs.len())
						$glyphs = $glyphs.append(glyph)
					} else {
						if glyph_index < $raw_glyph_start {
							return Err(InvalidGlyph({ glyph: glyph_index, line: request.line }))
						}
						$glyph_indices = $glyph_indices.append(glyph_start_new + glyph_index - $raw_glyph_start)
						$segment_glyphs = $segment_glyphs + 1
					}
					$reference = $reference + 1
				}
				check_limit(checked_add($clusters.len(), 1)?, limits.max_clusters, Clusters)?
				$clusters = $clusters.append({
					..cluster,
					glyphs: Semantics.IndexRange.from_start_and_length({ start: new_references, length: $glyph_indices.len() - new_references }),
					source: rebase(cluster.source, origin, $physical)?,
				})
				$cluster_index = $cluster_index + 1
			}
			if !$mixed.is_empty() {
				raw_end = checked_add($raw_glyph_start, $segment_glyphs)?
				if raw_end > range_end(run.glyphs)? or raw_end > shape.glyphs.len() {
					return Err(InvalidGlyph({ glyph: raw_end, line: request.line }))
				}
				var $visual = $raw_glyph_start
				while $visual < raw_end {
					check_limit(checked_add($glyphs.len(), 1)?, limits.max_glyphs, Glyphs)?
					$glyphs = $glyphs.append(list_at(shape.glyphs, $visual))
					$visual = $visual + 1
				}
			}
			check_limit(checked_add($runs.len(), 1)?, limits.max_runs, Runs)?
			check_limit(checked_add($placements.len(), 1)?, limits.max_placements, Placements)?
			new_run_id = Text.RunId.from_index($runs.len())
			x = if ($mixed.is_empty()) $advance_offset else list_at($mixed, $physical - mixed_first).origin.raw()
			origin_x = checked_i64_add(request.origin.x.raw(), x)?
			$runs = $runs.append({
				..run,
				clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start_new, length: $clusters.len() - cluster_start_new }),
				glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start_new, length: $glyphs.len() - glyph_start_new }),
				id: new_run_id,
				source: rebase(
					{
						scalars: Semantics.IndexRange.from_start_and_length({ start: segment_scalar_start, length: $source_scalar - segment_scalar_start }),
						utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: segment_byte_start, length: $source_byte - segment_byte_start }),
					},
					origin,
					$physical,
				)?,
				substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
				transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			})
			$placements = $placements.append({ origin: { x: Layout.Unit.from_raw(origin_x), y: request.origin.y }, page: request.page, run: new_run_id })
			$final_styles = $final_styles.append(list_at(styles, $physical))
			$advance_offset = checked_i64_add($advance_offset, $segment_advance)?
		}
		$physical = $physical + 1
	}
	if $source_scalar != line_scalar_end or $source_byte != line_byte_end {
		return Err(InvalidLine({ line: request.line, run: physical_start }))
	}
	Ok({
		clusters: $clusters,
		glyph_indices: $glyph_indices,
		glyphs: $glyphs,
		placements: $placements,
		runs: $runs,
		styles: $final_styles,
	})
}

interleave_furniture : KernelFacadeText.Plan, KernelFacadeFurniture.Plan, KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
interleave_furniture = |plan, furniture, limits| {
	body = plan.text
	pieces = KernelFacadeFurniture.Plan.pieces(furniture)
	source = KernelFacadeFurniture.Plan.store(furniture)
	style = KernelFacadeFurniture.Plan.style(furniture)
	furniture_style = { color: style.color, leading: style.leading, segment: 0 }
	run_count = checked_add(body.runs.len(), pieces.len())?
	check_limit(run_count, limits.max_runs, Runs)?
	check_limit(run_count, limits.max_placements, Placements)?
	var $runs = List.with_capacity(run_count)
	var $placements = List.with_capacity(run_count)
	var $styles = List.with_capacity(run_count)
	var $pages = List.with_capacity(plan.pages.len())
	var $artifact_runs = List.with_capacity(checked_add(plan.artifact_runs.len(), pieces.len())?)
	var $artifact_kinds = List.with_capacity(checked_add(plan.artifact_runs.len(), pieces.len())?)
	var $clusters = body.clusters
	var $glyph_indices = body.glyph_indices
	var $glyphs = body.glyphs
	var $artifact_cursor = 0
	var $piece_cursor = 0
	for page in plan.pages {
		page_index = page.id.index()
		page_start = $runs.len()
		piece_start = $piece_cursor
		while $piece_cursor < pieces.len() and list_at(pieces, $piece_cursor).page == page_index {
			$piece_cursor = $piece_cursor + 1
		}
		piece_end = $piece_cursor

		# Header furniture, the page's body runs, then footer furniture.
		var $band = 0
		while $band < 3 {
			if $band == 1 {
				var $body_run = page.runs.start()
				while $body_run < page.runs.start() + page.runs.length() {
					run = list_at(body.runs, $body_run)
					new_id = Text.RunId.from_index($runs.len())
					if $artifact_cursor < plan.artifact_runs.len() and list_at(plan.artifact_runs, $artifact_cursor) == $body_run {
						$artifact_runs = $artifact_runs.append($runs.len())
						$artifact_kinds = $artifact_kinds.append(RepeatedHeader)
						$artifact_cursor = $artifact_cursor + 1
					}
					$runs = $runs.append({ ..run, id: new_id })
					$placements = $placements.append({ ..list_at(plan.placements, $body_run), run: new_id })
					$styles = $styles.append(list_at(plan.styles, $body_run))
					$body_run = $body_run + 1
				}
			} else {
				band = if ($band == 0) Above else Below
				var $index = piece_start
				while $index < piece_end {
					piece = list_at(pieces, $index)
					if piece.band == band {
						shaped = list_at(source.runs, piece.run)
						cluster_start = $clusters.len()
						glyph_start = $glyphs.len()
						var $cluster = piece.clusters.start()
						while $cluster < piece.clusters.start() + piece.clusters.length() {
							record = list_at(source.clusters, $cluster)
							reference_start = $glyph_indices.len()
							var $reference = record.glyphs.start()
							while $reference < record.glyphs.start() + record.glyphs.length() {
								$glyph_indices = $glyph_indices.append($glyphs.len())
								$glyphs = $glyphs.append(list_at(source.glyphs, list_at(source.glyph_indices, $reference)))
								$reference = $reference + 1
							}
							$clusters = $clusters.append({ ..record, glyphs: Semantics.IndexRange.from_start_and_length({ start: reference_start, length: $glyph_indices.len() - reference_start }) })
							$cluster = $cluster + 1
						}
						check_limit($clusters.len(), limits.max_clusters, Clusters)?
						check_limit($glyphs.len(), limits.max_glyphs, Glyphs)?
						check_limit($glyph_indices.len(), limits.max_glyph_indices, GlyphIndices)?
						new_id = Text.RunId.from_index($runs.len())
						$artifact_runs = $artifact_runs.append($runs.len())
						$artifact_kinds = $artifact_kinds.append(piece.kind)
						$runs = $runs.append({
							..shaped,
							clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start, length: $clusters.len() - cluster_start }),
							glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start, length: $glyphs.len() - glyph_start }),
							id: new_id,
							source: piece.source,
							substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
							transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
						})
						$placements = $placements.append({ origin: piece.origin, page: page.id, run: new_id })
						$styles = $styles.append(furniture_style)
					}
					$index = $index + 1
				}
			}
			$band = $band + 1
		}
		$pages = $pages.append({ id: page.id, runs: Semantics.IndexRange.from_start_and_length({ start: page_start, length: $runs.len() - page_start }) })
	}
	if $piece_cursor != pieces.len() or $artifact_cursor != plan.artifact_runs.len() or $runs.len() != run_count {
		return Err(InvalidRun({ run: $runs.len() }))
	}
	text = { ..body, clusters: $clusters, glyph_indices: $glyph_indices, glyphs: $glyphs, runs: $runs }
	Ok(
		KernelFacadeText.Plan.{
			paint_phases: plan.paint_phases,
			paint_work: plan.paint_work,
			artifact_kinds: Kinds($artifact_kinds),
			artifact_runs: $artifact_runs,
			flow: plan.flow,
			furniture: WithFurniture(furniture),
			label_sources: [],
			pages: $pages,
			placements: $placements,
			rules: plan.rules,
			styles: $styles,
			text,
			work: { ..plan.work, cluster_visits: text.clusters.len(), glyph_index_visits: text.glyph_indices.len(), glyph_writes: text.glyphs.len(), run_writes: text.runs.len() },
		},
	)
}

append_labels : KernelFacadeText.Plan, List(KernelFacadeText.LabelPiece), Text.Store, List(Str), KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
append_labels = |plan, pieces, source, sources, limits| {
	body = plan.text
	run_count = checked_add(body.runs.len(), pieces.len())?
	check_limit(run_count, limits.max_runs, Runs)?
	check_limit(run_count, limits.max_placements, Placements)?
	var $artifact_count = plan.artifact_runs.len()
	for run in source.runs {
		match run.unicode {
			ArtifactText(_) => {
				$artifact_count = checked_add($artifact_count, 1)?
			}
			OccurrenceText(_) => {}
		}
	}
	var $runs = List.with_capacity(run_count)
	var $placements = List.with_capacity(run_count)
	var $styles = List.with_capacity(run_count)
	var $pages = List.with_capacity(plan.pages.len())
	var $artifact_runs = List.with_capacity($artifact_count)
	var $artifact_kinds = List.with_capacity($artifact_count)
	var $clusters = body.clusters
	var $glyph_indices = body.glyph_indices
	var $glyphs = body.glyphs
	var $artifact_cursor = 0
	var $piece_cursor = 0
	for page in plan.pages {
		page_index = page.id.index()
		page_start = $runs.len()
		var $body_run = page.runs.start()
		while $body_run < page.runs.start() + page.runs.length() {
			new_id = Text.RunId.from_index($runs.len())
			if $artifact_cursor < plan.artifact_runs.len() and list_at(plan.artifact_runs, $artifact_cursor) == $body_run {
				kind = match plan.artifact_kinds {
					RepeatedHeaders => RepeatedHeader
					Kinds(kinds) => list_at(kinds, $artifact_cursor)
				}
				$artifact_runs = $artifact_runs.append($runs.len())
				$artifact_kinds = $artifact_kinds.append(kind)
				$artifact_cursor = $artifact_cursor + 1
			}
			$runs = $runs.append({ ..list_at(body.runs, $body_run), id: new_id })
			$placements = $placements.append({ ..list_at(plan.placements, $body_run), run: new_id })
			$styles = $styles.append(list_at(plan.styles, $body_run))
			$body_run = $body_run + 1
		}
		while $piece_cursor < pieces.len() and list_at(pieces, $piece_cursor).page == page_index {
			piece = list_at(pieces, $piece_cursor)
			shaped = list_at(source.runs, piece.run)
			cluster_start = $clusters.len()
			glyph_start = $glyphs.len()
			var $cluster = shaped.clusters.start()
			while $cluster < shaped.clusters.start() + shaped.clusters.length() {
				record = list_at(source.clusters, $cluster)
				reference_start = $glyph_indices.len()
				var $reference = record.glyphs.start()
				while $reference < record.glyphs.start() + record.glyphs.length() {
					$glyph_indices = $glyph_indices.append($glyphs.len())
					$glyphs = $glyphs.append(list_at(source.glyphs, list_at(source.glyph_indices, $reference)))
					$reference = $reference + 1
				}
				$clusters = $clusters.append({ ..record, glyphs: Semantics.IndexRange.from_start_and_length({ start: reference_start, length: $glyph_indices.len() - reference_start }) })
				$cluster = $cluster + 1
			}
			check_limit($clusters.len(), limits.max_clusters, Clusters)?
			check_limit($glyphs.len(), limits.max_glyphs, Glyphs)?
			check_limit($glyph_indices.len(), limits.max_glyph_indices, GlyphIndices)?
			new_id = Text.RunId.from_index($runs.len())
			match shaped.unicode {
				ArtifactText(_) => {
					$artifact_runs = $artifact_runs.append($runs.len())
					$artifact_kinds = $artifact_kinds.append(Decoration)
				}
				OccurrenceText(_) => {}
			}
			$runs = $runs.append({
				..shaped,
				clusters: Semantics.IndexRange.from_start_and_length({ start: cluster_start, length: $clusters.len() - cluster_start }),
				glyphs: Semantics.IndexRange.from_start_and_length({ start: glyph_start, length: $glyphs.len() - glyph_start }),
				id: new_id,
				substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
				transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			})
			$placements = $placements.append({ origin: piece.origin, page: page.id, run: new_id })
			$styles = $styles.append({ color: piece.color, leading: piece.size, segment: 0 })
			$piece_cursor = $piece_cursor + 1
		}
		$pages = $pages.append({ id: page.id, runs: Semantics.IndexRange.from_start_and_length({ start: page_start, length: $runs.len() - page_start }) })
	}
	if $piece_cursor != pieces.len() or $artifact_cursor != plan.artifact_runs.len() or $runs.len() != run_count {
		return Err(InvalidRun({ run: $runs.len() }))
	}
	text = { ..body, clusters: $clusters, glyph_indices: $glyph_indices, glyphs: $glyphs, runs: $runs }
	Ok(
		KernelFacadeText.Plan.{
			paint_phases: plan.paint_phases,
			paint_work: plan.paint_work,
			artifact_kinds: Kinds($artifact_kinds),
			artifact_runs: $artifact_runs,
			flow: plan.flow,
			furniture: plan.furniture,
			label_sources: sources,
			pages: $pages,
			placements: $placements,
			rules: plan.rules,
			styles: $styles,
			text,
			work: { ..plan.work, cluster_visits: text.clusters.len(), glyph_index_visits: text.glyph_indices.len(), glyph_writes: text.glyphs.len(), run_writes: text.runs.len() },
		},
	)
}

origin_of : KernelFacadeShape.Origins, U64 -> KernelFacadeShape.Origin
origin_of = |origins, physical| match origins {
	WholeSources => { byte: 0, scalar: 0 }
	Origins(values) => list_at(values, physical)
}

## A source-coordinate range expressed relative to its occurrence origin.
rebase : Semantics.TextRange, KernelFacadeShape.Origin, U64 -> Try(Semantics.TextRange, KernelFacadeText.Error)
rebase = |range, origin, run| {
	if range.scalars.start() < origin.scalar or range.utf8_bytes.start() < origin.byte {
		return Err(InvalidRun({ run: run }))
	}
	Ok({
		scalars: Semantics.IndexRange.from_start_and_length({ start: range.scalars.start() - origin.scalar, length: range.scalars.length() }),
		utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: range.utf8_bytes.start() - origin.byte, length: range.utf8_bytes.length() }),
	})
}

single_run_index : KernelFacadeShape.LogicalRun -> Try(U64, KernelFacadeText.Error)
single_run_index = |logical| {
	physical = logical.physical
	if physical.length() != 1 {
		Err(InvalidRun({ run: physical.start() }))
	} else {
		Ok(physical.start())
	}
}

text_range_within : Semantics.TextRange, Semantics.TextRange -> Bool
text_range_within = |inner, outer| range_within(inner.scalars, outer.scalars) and range_within(inner.utf8_bytes, outer.utf8_bytes)

range_within : Semantics.IndexRange, Semantics.IndexRange -> Bool
range_within = |inner, outer| {
	if inner.start() < outer.start() {
		False
	} else {
		offset = inner.start() - outer.start()
		offset <= outer.length() and inner.length() <= outer.length() - offset
	}
}

range_fits : Semantics.IndexRange, U64 -> Bool
range_fits = |range, available| range.start() <= available and range.length() <= available - range.start()

range_end : Semantics.IndexRange -> Try(U64, KernelFacadeText.Error)
range_end = |range| checked_add(range.start(), range.length())

check_limit : U64, U64, KernelFacadeText.Dimension -> Try({}, KernelFacadeText.Error)
check_limit = |attempted, limit, dimension| if (attempted > limit) Err(LimitExceeded({ attempted, dimension, limit })) else Ok({})

checked_add : U64, U64 -> Try(U64, KernelFacadeText.Error)
checked_add = |left, right| match U64.plus_try(left, right) {
	Err(_) => Err(ArithmeticOverflow)
	Ok(value) => Ok(value)
}

checked_i64_add : I64, I64 -> Try(I64, KernelFacadeText.Error)
checked_i64_add = |left, right| match I64.plus_try(left, right) {
	Err(_) => Err(ArithmeticOverflow)
	Ok(value) => Ok(value)
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Err(OutOfBounds) => {
		crash "validated facade text index escaped"
	}
	Ok(value) => value
}

test_text : Text.Store
test_text = {
	clusters: [
		{
			glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
			kind: OneToOne,
			source: { scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) },
		},
		{
			glyphs: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }),
			kind: OneToOne,
			source: { scalars: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }) },
		},
	],
	glyph_indices: [0, 1],
	glyphs: [
		{ advance_x: Layout.Unit.from_raw(500), advance_y: Layout.Unit.from_raw(0), id: Text.GlyphId.from_raw(1), offset_x: Layout.Unit.from_raw(0), offset_y: Layout.Unit.from_raw(0) },
		{ advance_x: Layout.Unit.from_raw(500), advance_y: Layout.Unit.from_raw(0), id: Text.GlyphId.from_raw(2), offset_x: Layout.Unit.from_raw(0), offset_y: Layout.Unit.from_raw(0) },
	],
	runs: [
		{
			actual_text: FromOccurrence,
			clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }),
			direction: LeftToRight,
			glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }),
			id: Text.RunId.from_index(0),
			instance: Font.InstanceId.from_index(0),
			language: Language("en"),
			script: Font.Script.from_iso15924("Latn"),
			size: Layout.Unit.from_raw(1000),
			source: { scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }) },
			substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
			unicode: OccurrenceText(Semantics.OccurrenceId.from_index(0)),
			writing_mode: Horizontal,
		},
	],
	substitutions: [],
	transformations: [],
}

test_lines : List(KernelLineLayout.Line)
test_lines = [
	{
		advance: Layout.Unit.from_raw(500),
		clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
		source: { scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) },
	},
	{
		advance: Layout.Unit.from_raw(500),
		clusters: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }),
		source: { scalars: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }) },
	},
]

test_style : KernelFacadeShape.RunStyle
test_style = { color: Srgb(Rgb({ blue: 0, green: 0, red: 0 })), leading: Layout.Unit.from_raw(1200), segment: 0 }

test_limits : KernelFacadeText.Limits
test_limits = KernelFacadeText.Limits.make({ max_clusters: 2, max_glyph_indices: 2, max_glyphs: 2, max_pages: 1, max_placements: 2, max_runs: 2 })

## The second line paints only the second run. A malformed first run still
## rejects the whole positioned request, even though it is outside that line.
expect {
	first_line = list_at(test_lines, 0)
	second_line = list_at(test_lines, 1)
	run = list_at(test_text.runs, 0)
	first = { ..run, clusters: first_line.clusters, glyphs: first_line.clusters, source: first_line.source }
	second = {
		..run,
		clusters: second_line.clusters,
		glyphs: second_line.clusters,
		id: Text.RunId.from_index(1),
		source: second_line.source,
		unicode: OccurrenceText(Semantics.OccurrenceId.from_index(1)),
	}
	piece = {
		artifact: False,
		line: 1,
		origin: { x: Layout.Unit.from_raw(10), y: Layout.Unit.from_raw(20) },
		page: Semantics.PageId.from_index(0),
		source_runs: { physical: run.clusters },
	}
	input : KernelFacadeText.Positioned
	input = {
		lines: test_lines,
		origins: WholeSources,
		pages: 1,
		pieces: [piece, { ..piece, line: 0 }],
		shape: { ..test_text, runs: [first, second] },
		styles: [test_style, test_style],
	}
	flow = { decorations: [], figure_scales: [], panels: [] }
	plan = KernelFacadeText.Plan.build_positioned(input, [], flow, test_limits)?
	text = KernelFacadeText.Plan.text(plan)
	bad = { ..input, shape: { ..test_text, runs: [{ ..first, id: Text.RunId.from_index(1) }, second] } }
	rejects = match KernelFacadeText.Plan.build_positioned(bad, [], flow, test_limits) {
		Err(InvalidRun({ run: 0 })) => True
		_ => False
	}
	unsupported = { ..input, shape: { ..test_text, runs: [{ ..first, substitutions: first_line.clusters }, second] } }
	rejects_evidence = match KernelFacadeText.Plan.build_positioned(unsupported, [], flow, test_limits) {
		Err(UnsupportedRunEvidence({ run: 0 })) => True
		_ => False
	}
	text.runs.len() == 2 and list_at(text.runs, 0).unicode == second.unicode and list_at(text.runs, 1).unicode == first.unicode and text.glyphs == [list_at(test_text.glyphs, 1), list_at(test_text.glyphs, 0)] and rejects and rejects_evidence
}

test_prepared : Text.Store -> KernelFacadeText.Prepared
test_prepared = |shape| {
	blank_rows: 0,
	fragment_count: 1,
	label_rows: 1,
	lines: test_lines,
	origins: WholeSources,
	page_placements: [{ baseline: { x: Layout.Unit.from_raw(10), y: Layout.Unit.from_raw(20) }, fragment: Semantics.FragmentId.from_index(0), line: 0 }],
	pages: [{ fragments: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), id: Semantics.PageId.from_index(0), placements: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) }],
	rows: [
		{
			kind: ContentRow,
			body_line: 1,
			body_offset: Layout.Unit.from_raw(5),
			body_runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) },
			label: Label({ line: 0, offset: Layout.Unit.from_raw(0), runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) } }),
		},
	],
	shape,
	styles: [test_style],
}

## A label and indented body sharing one visual row become dense, independently
## owned final runs without duplicating their cluster or glyph payload.
expect {
	plan = KernelFacadeText.Plan.build_prepared(test_prepared(test_text), test_limits)?
	text = KernelFacadeText.Plan.text(plan)
	placements = KernelFacadeText.Plan.placements(plan)
	first_run = list_at(text.runs, 0)
	second_run = list_at(text.runs, 1)
	text.runs.len() == 2 and text.clusters.len() == 2 and text.glyph_indices == [0, 1] and text.glyphs.len() == 2 and first_run.source.scalars.start() == 0 and second_run.source.scalars.start() == 1 and list_at(placements, 1).run.index() == 1 and list_at(placements, 1).origin.x.raw() == 15
}

## The constrained facade never drops advanced substitution evidence while
## splitting a run.
expect {
	run = list_at(test_text.runs, 0)
	bad = { ..test_text, runs: [{ ..run, substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) }] }
	match KernelFacadeText.Plan.build_prepared(test_prepared(bad), test_limits) {
		Err(UnsupportedRunEvidence({ run: 0 })) => True
		_ => False
	}
}

## A cluster cannot smuggle a glyph from outside its source run.
expect {
	bad = { ..test_text, glyph_indices: [9, 1] }
	match KernelFacadeText.Plan.build_prepared(test_prepared(bad), test_limits) {
		Err(InvalidGlyph({ glyph: 9, line: 0 })) => True
		_ => False
	}
}

## The multi-face materializer accepts a widened logical range only when its
## physical runs actually exist; a range past the shaped store is rejected
## before it can emit a partial visual run.
expect {
	prepared = test_prepared(test_text)
	row = list_at(prepared.rows, 0)
	bad = {
		..prepared,
		rows: [{ ..row, body_runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }) } }],
	}
	match KernelFacadeText.Plan.build_prepared(bad, test_limits) {
		Err(InvalidLine({ line: 1, run: 0 })) => True
		_ => False
	}
}

## An explicit blank source row consumes its placement and vertical geometry,
## while the next content row retains its baseline and exact glyph payload.
## No space glyph or unowned semantic occurrence is invented for the blank.
expect {
	base = test_prepared(test_text)
	content = list_at(base.rows, 0)
	placement = list_at(base.page_placements, 0)
	prepared = {
		..base,
		blank_rows: 1,
		rows: [
			{ body_line: 0, body_offset: Layout.Unit.from_raw(0), body_runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }) }, kind: EmptySourceRow({ source: 0, line: 0 }), label: NoLabel },
			content,
		],
		page_placements: [{ ..placement, baseline: { x: Layout.Unit.from_raw(10), y: Layout.Unit.from_raw(1220) } }, { ..placement, line: 1 }],
		pages: [{ ..list_at(base.pages, 0), placements: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }) }],
	}
	plan = KernelFacadeText.Plan.build_prepared(prepared, test_limits)?
	text = KernelFacadeText.Plan.text(plan)
	placements = KernelFacadeText.Plan.placements(plan)
	text.runs.len() == 2 and text.clusters.len() == 2 and text.glyphs.len() == 2 and list_at(placements, 0).origin.y.raw() == 20 and list_at(placements, 1).origin.y.raw() == 20
}

## A fully blank source fragment is a real placed page with no glyph payload.
## Its layout fact is sufficient; a dummy text occurrence would violate this.
expect {
	prepared : KernelFacadeText.Prepared
	prepared = {
		blank_rows: 1,
		fragment_count: 1,
		label_rows: 0,
		lines: [],
		origins: WholeSources,
		page_placements: [{ baseline: { x: Layout.Unit.from_raw(80000), y: Layout.Unit.from_raw(750000) }, fragment: Semantics.FragmentId.from_index(0), line: 0 }],
		pages: [{ fragments: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), id: Semantics.PageId.from_index(0), placements: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) }],
		rows: [{ body_line: 0, body_offset: Layout.Unit.from_raw(0), body_runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }) }, kind: EmptySourceRow({ source: 0, line: 0 }), label: NoLabel }],
		shape: { clusters: [], glyph_indices: [], glyphs: [], runs: [], substitutions: [], transformations: [] },
		styles: [],
	}
	plan = KernelFacadeText.Plan.build_prepared(prepared, test_limits)?
	text = KernelFacadeText.Plan.text(plan)
	text.runs.is_empty() and text.glyphs.is_empty() and KernelFacadeText.Plan.pages(plan).len() == 1 and KernelFacadeText.Plan.work(plan).placement_visits == 1
}

## Paint subdivision consumes final layout, never feeds shaping or pagination.
## Glyphs and clusters remain in their existing arenas; only run spans and
## placements split. Explicit semantic owners locate source lines even when
## different blocks intern identical canonical strings.
paint_source_foregrounds : KernelFacadeText.Plan, Document.NormalizedAuthoring, List(KernelFacadeSemantics.BlockOwnership), KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
paint_source_foregrounds = |plan, authoring, owners, limits| {
	if authoring.source_foregrounds.is_empty() {
		return Ok(plan)
	}
	text = plan.text
	var $occurrences = 0
	for run in text.runs {
		match run.unicode {
			OccurrenceText(id) => {
				$occurrences = U64.max($occurrences, id.index() + 1)
			}
			ArtifactText(_) => {}
		}
	}
	var $line_sources = List.repeat(NoSource, $occurrences)
	var $source_index = 0
	for source in authoring.sources {
		if source.foregrounds.length() != 0 {
			group = list_at(authoring.groups, source.group)
			var $line = 0
			while $line < source.lines.length() {
				match list_at(owners, group.first_block + $line) {
					TextBlock({ body, .. }) => {
						line = list_at(authoring.source_lines, source.lines.start() + $line)
						$line_sources = list_set($line_sources, body.index(), SourceLine({ source: $source_index, byte: line.utf8_bytes.start() }))
					}
					EmptySourceLine => {}
					_ => return Err(InvalidRun({ run: group.first_block + $line }))
				}
				$line = $line + 1
			}
		}
		$source_index = $source_index + 1
	}
	var $paint_phases = []
	var $cluster_visits = 0
	var $range_visits = 0
	var $cursors = authoring.sources.map(|source| source.foregrounds.start())
	var $runs = List.with_capacity(text.runs.len())
	var $styles = List.with_capacity(text.runs.len())
	var $placements = List.with_capacity(text.runs.len())
	var $pages = List.with_capacity(plan.pages.len())
	var $artifacts = List.with_capacity(plan.artifact_runs.len())
	var $artifact = 0
	for page in plan.pages {
		page_start = $runs.len()
		var $index = page.runs.start()
		while $index < page.runs.start() + page.runs.length() {
			run = list_at(text.runs, $index)
			placement = list_at(plan.placements, $index)
			style = list_at(plan.styles, $index)
			is_artifact = $artifact < plan.artifact_runs.len() and list_at(plan.artifact_runs, $artifact) == $index
			if is_artifact {
				$artifacts = $artifacts.append($runs.len())
				$artifact = $artifact + 1
			}
			located = match run.unicode {
				OccurrenceText(id) if !is_artifact => list_at($line_sources, id.index())
				_ => NoSource
			}
			match located {
				NoSource => {
					id = Text.RunId.from_index($runs.len())
					$runs = $runs.append({ ..run, id })
					$styles = $styles.append(style)
					$placements = $placements.append({ ..placement, run: id })
				}
				SourceLine({ source, byte }) => {
					facts = list_at(authoring.sources, source)
					paint_end = facts.foregrounds.start() + facts.foregrounds.length()
					var $paint = list_at($cursors, source)
					var $cluster = run.clusters.start()
					cluster_end = run.clusters.start() + run.clusters.length()
					var $advance = 0
					initial = list_at(text.glyphs, run.glyphs.start())
					var $segment_origin = { x: initial.offset_x, y: initial.offset_y }
					while $cluster < cluster_end {
						first = list_at(text.clusters, $cluster)
						start = byte + first.source.utf8_bytes.start()
						while $paint < paint_end and list_at(authoring.source_foregrounds, $paint).end <= start {
							$paint = $paint + 1
							$range_visits = $range_visits + 1
						}
						paint = if $paint < paint_end {
							value = list_at(authoring.source_foregrounds, $paint)
							if (value.start <= start) { color: value.color, end: value.end } else { color: style.color, end: value.start }
						} else { color: style.color, end: byte + run.source.utf8_bytes.start() + run.source.utf8_bytes.length() }
						first_cluster = $cluster
						first_glyph = list_at(text.glyph_indices, first.glyphs.start())
						initial_glyph = list_at(text.glyphs, first_glyph)
						if initial_glyph.offset_y != $segment_origin.y {
							$segment_origin = { x: Layout.Unit.from_raw(checked_i64_add($advance, initial_glyph.offset_x.raw())?), y: initial_glyph.offset_y }
						}
						phase_origin = $segment_origin
						var $last = first
						var $width = 0
						while $cluster < cluster_end and byte + list_at(text.clusters, $cluster).source.utf8_bytes.start() < paint.end {
							cluster = list_at(text.clusters, $cluster)
							# A paint boundary must also be an accepted shaped-cluster
							# boundary; never colour only part of an indivisible glyph.
							if byte + cluster.source.utf8_bytes.start() + cluster.source.utf8_bytes.length() > paint.end {
								return Err(InvalidCluster({ cluster: $cluster, line: $index }))
							}
							var $reference = cluster.glyphs.start()
							while $reference < cluster.glyphs.start() + cluster.glyphs.length() {
								glyph = list_at(text.glyphs, list_at(text.glyph_indices, $reference))
								if glyph.offset_y != $segment_origin.y {
									$segment_origin = { x: Layout.Unit.from_raw(checked_i64_add(checked_i64_add($advance, $width)?, glyph.offset_x.raw())?), y: glyph.offset_y }
								}
								$width = checked_i64_add($width, glyph.advance_x.raw())?
								$reference = $reference + 1
							}
							$cluster_visits = $cluster_visits + 1
							$last = cluster
							$cluster = $cluster + 1
						}
						if $cluster == first_cluster {
							return Err(InvalidCluster({ cluster: $cluster, line: $index }))
						}
						last_glyph = list_at(text.glyph_indices, $last.glyphs.start() + $last.glyphs.length() - 1)
						check_limit($runs.len() + 1, limits.max_runs, Runs)?
						check_limit($placements.len() + 1, limits.max_placements, Placements)?
						id = Text.RunId.from_index($runs.len())
						if $advance != 0 {
							$paint_phases = $paint_phases.append({ run: id, advance: Layout.Unit.from_raw($advance), origin: phase_origin })
						}
						$runs = $runs.append({
							..run,
							id,
							clusters: Semantics.IndexRange.from_start_and_length({ start: first_cluster, length: $cluster - first_cluster }),
							glyphs: Semantics.IndexRange.from_start_and_length({ start: first_glyph, length: last_glyph + 1 - first_glyph }),
							source: { scalars: Semantics.IndexRange.from_start_and_length({ start: first.source.scalars.start(), length: $last.source.scalars.start() + $last.source.scalars.length() - first.source.scalars.start() }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: first.source.utf8_bytes.start(), length: $last.source.utf8_bytes.start() + $last.source.utf8_bytes.length() - first.source.utf8_bytes.start() }) },
						})
						$styles = $styles.append({ ..style, color: paint.color })
						x = checked_i64_add(placement.origin.x.raw(), $advance)?
						$placements = $placements.append({ ..placement, run: id, origin: { ..placement.origin, x: Layout.Unit.from_raw(x) } })
						$advance = checked_i64_add($advance, $width)?
					}
					$cursors = list_set($cursors, source, $paint)
				}
			}
			$index = $index + 1
		}
		$pages = $pages.append({ ..page, runs: Semantics.IndexRange.from_start_and_length({ start: page_start, length: $runs.len() - page_start }) })
	}
	Ok({ ..plan, paint_phases: $paint_phases, paint_work: { clusters: $cluster_visits, ranges: $range_visits }, text: { ..text, runs: $runs }, styles: $styles, placements: $placements, pages: $pages, artifact_runs: $artifacts, work: { ..plan.work, run_writes: $runs.len(), placement_visits: $placements.len() } })
}

list_set : List(a), U64, a -> List(a)
list_set = |items, index, value| match items.set(index, value) {
	Ok(updated) => updated
	Err(_) => crash "validated foreground owner index escaped"
}

build_positioned_plan : KernelFacadeText.Positioned, List(KernelFacadePages.Rule), KernelFacadePages.FlowPaints, KernelFacadeText.Limits -> Try(KernelFacadeText.Plan, KernelFacadeText.Error)
build_positioned_plan = |at, rules, flow, limits| {
	if at.pages == 0 {
		return Err(InvalidPage({ page: 0 }))
	}
	if at.styles.len() != at.shape.runs.len() {
		return Err(InvalidRun({ run: at.shape.runs.len() }))
	}
	if !at.shape.substitutions.is_empty() or !at.shape.transformations.is_empty() {
		return Err(UnsupportedRunEvidence({ run: 0 }))
	}
	check_limit(at.shape.clusters.len(), limits.max_clusters, Clusters)?
	check_limit(at.shape.glyph_indices.len(), limits.max_glyph_indices, GlyphIndices)?
	check_limit(at.shape.glyphs.len(), limits.max_glyphs, Glyphs)?
	check_limit(at.pages, limits.max_pages, Pages)?
	check_limit(at.pieces.len(), limits.max_placements, Placements)?
	check_limit(at.pieces.len(), limits.max_runs, Runs)?
	var $page = 0
	var $index = 0
	for piece in at.pieces {
		if piece.page.index() < $page or piece.page.index() >= at.pages {
			return Err(InvalidPlacement({ placement: $index }))
		}
		$page = piece.page.index()
		$index = $index + 1
	}
	materialize_requests({ shape: at.shape, styles: at.styles, lines: at.lines, origins: at.origins, pages: at.pages, placements: at.pieces.len() }, at.pieces, rules, flow, NoInternational, limits)
}

SeparatorSlot : [NoSeparator, WithSeparator({ property : Semantics.TextPropertyId, bytes : U64 })]

apply_occurrence_separators : KernelFacadeText.Plan, List(Text.OccurrenceSeparator), U64, KernelFacadeText.Limits -> Try({ plan : KernelFacadeText.Plan, work : { run_visits : U64, override_writes : U64 } }, KernelFacadeText.Error)
apply_occurrence_separators = |plan, separators, occurrences, limits| {
	if separators.is_empty() {
		return Ok({ plan, work: { run_visits: 0, override_writes: 0 } })
	}
	check_limit(occurrences, limits.max_runs, Runs)?
	var $slots = List.repeat(NoSeparator, occurrences)
	for separator in separators {
		index = separator.occurrence.index()
		if index >= occurrences or separator.source_utf8_bytes == 0 {
			return Err(InvalidRun({ run: index }))
		}
		match list_at($slots, index) {
			WithSeparator(_) => return Err(InvalidRun({ run: index }))
			NoSeparator => {}
		}
		$slots = list_set($slots, index, WithSeparator({ property: separator.property, bytes: separator.source_utf8_bytes }))
	}
	var $runs = List.with_capacity(plan.text.runs.len())
	var $artifact = 0
	var $overrides = 0
	for run in plan.text.runs {
		is_artifact = $artifact < plan.artifact_runs.len() and list_at(plan.artifact_runs, $artifact) == run.id.index()
		if is_artifact {
			$artifact = $artifact + 1
			$runs = $runs.append(run)
		} else {
			index = match run.unicode {
				OccurrenceText(id) if id.index() < occurrences => id.index()
				_ => return Err(InvalidRun({ run: run.id.index() }))
			}
			match list_at($slots, index) {
				NoSeparator => {
					$runs = $runs.append(run)
				}
				WithSeparator(separator) => {
					end = checked_add(run.source.utf8_bytes.start(), run.source.utf8_bytes.length())?
					if end > separator.bytes {
						return Err(InvalidRun({ run: run.id.index() }))
					}
					length = checked_add(run.source.utf8_bytes.length(), if (end == separator.bytes) 1 else 0)?
					fact = { property: separator.property, utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: run.source.utf8_bytes.start(), length: length }) }
					$runs = $runs.append({ ..run, actual_text: SemanticOverrideSlice(Text.ActualTextSlice.make(fact.property, fact.utf8_bytes)) })
					$overrides = $overrides + 1
				}
			}
		}
	}
	Ok({ plan: { ..plan, text: { ..plan.text, runs: $runs } }, work: { run_visits: $runs.len(), override_writes: $overrides } })
}

## Committed geometry paints exact final Unicode through the same materializer
## as ordinary flow, with no second line break or synthetic source range.
expect {
	prepared = test_prepared(test_text)
	base = KernelFacadeText.Plan.build_prepared(prepared, test_limits)?
	pieces = [
		{ artifact: False, line: 0, origin: { x: Layout.Unit.from_raw(10), y: Layout.Unit.from_raw(20) }, page: Semantics.PageId.from_index(0), source_runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) } },
		{ artifact: False, line: 1, origin: { x: Layout.Unit.from_raw(15), y: Layout.Unit.from_raw(20) }, page: Semantics.PageId.from_index(0), source_runs: { physical: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) } },
	]
	positioned = KernelFacadeText.Plan.build_positioned({ shape: prepared.shape, styles: prepared.styles, origins: prepared.origins, lines: prepared.lines, pages: 1, pieces }, [], { decorations: [], figure_scales: [], panels: [] }, test_limits)?
	KernelFacadeText.Plan.text(positioned) == KernelFacadeText.Plan.text(base) and KernelFacadeText.Plan.placements(positioned) == KernelFacadeText.Plan.placements(base)
}

## Semantic replacements are partitioned by final occurrence-relative byte
## ranges. Only the final physical run includes the authored separator.
expect {
	base = KernelFacadeText.Plan.build_prepared(test_prepared(test_text), test_limits)?
	fact = { occurrence: Semantics.OccurrenceId.from_index(0), property: Semantics.TextPropertyId.from_index(0), source_utf8_bytes: 2 }
	applied = KernelFacadeText.Plan.with_occurrence_separators(base, [fact], 1, test_limits)?
	slices = applied.plan.text.runs.map(
		|run| match run.actual_text {
			SemanticOverrideSlice(boxed) => {
				slice = Text.ActualTextSlice.value(boxed)
				(slice.utf8_bytes.start(), slice.utf8_bytes.length())
			}
			_ => (99, 99)
		},
	)
	duplicate = match KernelFacadeText.Plan.with_occurrence_separators(base, [fact, fact], 1, test_limits) {
		Err(InvalidRun(_)) => True
		_ => False
	}
	bad_range = match KernelFacadeText.Plan.with_occurrence_separators(base, [{ ..fact, source_utf8_bytes: 1 }], 1, test_limits) {
		Err(InvalidRun(_)) => True
		_ => False
	}
	slices == [(0, 1), (1, 2)] and applied.work == { run_visits: 2, override_writes: 2 } and duplicate and bad_range
}
