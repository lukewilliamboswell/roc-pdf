import Color
import Image
import KernelFixture
import KernelResourceName
import KernelLex
import KernelScene
import KernelSemantics
import KernelTagged
import Layout
import Scene
import Semantics
import Text

KernelContent :: [].{
	Dimension : [ContentBytes, ContentStreams]
	Error : [
		ArithmeticOverflow,
		ContentStreamCountMismatch({ pages : U64, streams : U64 }),
		FormPlacementInvalid({ form : U64, prepared : U64 }),
		FragmentStreamMismatch({ fragment : U64, page : U64, stream : U64 }),
		LimitExceeded({ attempted : U64, dimension : Dimension, limit : U64 }),
		MissingMarkedFragment({ fragment : U64 }),
		TextRunInvalid({ prepared : U64, run : U64 }),
		UnsupportedValidatedCommand({ command : U64 }),
	]

	Limits :: { max_content_bytes : U64, max_content_streams : U64 }.{
		make : { max_content_bytes : U64, max_content_streams : U64 } -> Limits
		make = |limits| Limits.(limits)
	}

	ContentStream : { bytes : List(U8), page : Semantics.PageId, stream : Semantics.ContentStreamId }

	## One lowered physical Form XObject content stream, identified by its
	## dense canonical form ordinal.
	FormStream : { bytes : List(U8), form : U64 }

	## One lowered physical tiling-pattern cell content stream, identified by
	## its dense canonical pattern ordinal.
	PatternStream : { bytes : List(U8), pattern : U64 }

	## The normalized form-lowering facts the serializer consumes: the flat
	## form-command arena, each authored resource's canonical name ordinal per
	## kind, one representative command range per canonical (deduplicated)
	## physical form in canonical order, and the dense per-command canonical
	## graphics-state ordinals for both arenas (`U64.highest` meaning the
	## command emits no graphics state). Lowering never re-derives sharing,
	## resource use, or effective opacity; deduplicated color spaces, images,
	## and graphics states are named by the same canonical ordinals their
	## emitted objects receive.
	## The paint stores extend the context: pattern cells lower from the flat
	## pattern-command arena (one stream per canonical pattern, no graphics
	## states — pattern content is fully opaque by validation), and shading
	## paints and pattern fills name canonical `Sh`/`Pt` ordinals through the
	## same authored-to-canonical maps colors and images use.
	FormContext : {
		arena : List(Scene.Command),
		color_names : List(U64),
		font_names : List(U64),
		form_names : List(U64),
		form_states : List(U64),
		image_names : List(U64),
		page_states : List(U64),
		pattern_arena : List(Scene.Command),
		pattern_names : List(U64),
		pattern_streams : List(Semantics.IndexRange),
		shading_names : List(U64),
		streams : List(Semantics.IndexRange),
	}

	Work : {
		bytes_emitted : U64,
		command_visits : U64,
		form_placements : U64,
		form_stream_bytes : U64,
		form_streams : U64,
		graphics_state_pairs : U64,
		group_visits : U64,
		image_placements : U64,
		marked_artifact_groups : U64,
		marked_fragment_groups : U64,
		mask_groups : U64,
		max_frame_depth : U64,
		opacity_groups : U64,
		path_segments : U64,
		pattern_fills : U64,
		pattern_stream_bytes : U64,
		pattern_streams : U64,
		shading_paints : U64,
		text_placements : U64,
	}

	## One prepared local-coordinate run: the glyph operators plus the
	## authored font ordinal and exact size its `Tf` selection needs. The
	## selection itself is emitted here through the naming map, so prepared
	## bodies stay independent of resource naming.
	TextRun : { actual_text_begin : List(U8), body : List(U8), close_actual_text : Bool, font : U64, size : Layout.Unit }

	TextPlan :: { runs : List(TextRun) }.{
		make : List(TextRun) -> TextPlan
		make = |runs| TextPlan.{ runs }

		run : TextPlan, U64 -> TextRun
		run = |plan, input_run| list_at(plan.runs, input_run)

		run_count : TextPlan -> U64
		run_count = |plan| plan.runs.len()
	}

	Plan :: { form_streams : List(FormStream), pattern_streams : List(PatternStream), streams : List(ContentStream), work : Work }.{
		build : KernelTagged.Plan, Limits -> Try(Plan, Error)
		build = |tagged, limits| build_plan(tagged, NoText, NoForms, limits)

		build_with_text : KernelTagged.Plan, TextPlan, Limits -> Try(Plan, Error)
		build_with_text = |tagged, text, limits| build_plan(tagged, WithText(text), NoForms, limits)

		build_with_forms : KernelTagged.Plan, FormContext, Limits -> Try(Plan, Error)
		build_with_forms = |tagged, forms, limits| build_plan(tagged, NoText, WithForms(forms), limits)

		build_with_forms_and_text : KernelTagged.Plan, TextPlan, FormContext, Limits -> Try(Plan, Error)
		build_with_forms_and_text = |tagged, text, forms, limits| build_plan(tagged, WithText(text), WithForms(forms), limits)

		form_stream : Plan, U64 -> FormStream
		form_stream = |plan, form| list_at(plan.form_streams, form)

		form_stream_count : Plan -> U64
		form_stream_count = |plan| plan.form_streams.len()

		pattern_stream : Plan, U64 -> PatternStream
		pattern_stream = |plan, pattern| list_at(plan.pattern_streams, pattern)

		pattern_stream_count : Plan -> U64
		pattern_stream_count = |plan| plan.pattern_streams.len()

		stream : Plan, Semantics.ContentStreamId -> ContentStream
		stream = |plan, input_stream| list_at(plan.streams, input_stream.index())

		stream_count : Plan -> U64
		stream_count = |plan| plan.streams.len()

		work : Plan -> Work
		work = |plan| plan.work
	}
}

MarkedSlot := [HasMarked(KernelTagged.MarkedContentReference), MissingMarked]

TextLowering := [NoText, WithText(KernelContent.TextPlan)]

FormEmission := [NoForms, WithForms(KernelContent.FormContext)]

## How content operators name color-space and image resources. The tagged-visual/3
## paths name authored dense ordinals directly; the production-visual form path names the
## canonical ordinal each authored resource deduplicated to. Shading and
## pattern operators exist only on the canonical path, so their maps carry no
## authored fallback.
Naming := [AuthoredNames, CanonicalNames({ colors : List(U64), fonts : List(U64), images : List(U64), patterns : List(U64), shadings : List(U64) })]

color_ordinal : Naming, U64 -> U64
color_ordinal = |naming, index| match naming {
	AuthoredNames => index
	CanonicalNames(maps) => list_at(maps.colors, index)
}

font_ordinal : Naming, U64 -> U64
font_ordinal = |naming, index| match naming {
	AuthoredNames => index
	CanonicalNames(maps) => list_at(maps.fonts, index)
}

image_ordinal : Naming, U64 -> U64
image_ordinal = |naming, index| match naming {
	AuthoredNames => index
	CanonicalNames(maps) => list_at(maps.images, index)
}

pattern_ordinal : Naming, U64 -> [NoPaints, PaintOrdinal(U64)]
pattern_ordinal = |naming, index| match naming {
	AuthoredNames => NoPaints
	CanonicalNames(maps) => if (index < maps.patterns.len()) PaintOrdinal(list_at(maps.patterns, index)) else NoPaints
}

shading_ordinal : Naming, U64 -> [NoPaints, PaintOrdinal(U64)]
shading_ordinal = |naming, index| match naming {
	AuthoredNames => NoPaints
	CanonicalNames(maps) => if (index < maps.shadings.len()) PaintOrdinal(list_at(maps.shadings, index)) else NoPaints
}

Frame := { close_graphics : Bool, end : U64, next : U64 }

EmitWork := { bytes : List(U8), command_visits : U64, form_placements : U64, graphics_state_pairs : U64, image_placements : U64, mask_groups : U64, max_frame_depth : U64, opacity_groups : U64, path_segments : U64, pattern_fills : U64, shading_paints : U64, text_placements : U64 }

## Dense per-command state entries use this sentinel for every command that
## emits no graphics state.
no_state : U64
no_state = U64.highest

build_plan : KernelTagged.Plan, TextLowering, FormEmission, KernelContent.Limits -> Try(KernelContent.Plan, KernelContent.Error)
build_plan = |tagged, text, forms, limits| {
	scenes = KernelTagged.Plan.scenes(tagged)
	semantics = KernelTagged.Plan.semantics(tagged)
	stream_count = KernelTagged.Plan.parent_rows(tagged).len()
	if stream_count > limits.max_content_streams {
		Err(LimitExceeded({ attempted: stream_count, dimension: ContentStreams, limit: limits.max_content_streams }))
	} else if stream_count != scenes.pages.len() {
		Err(ContentStreamCountMismatch({ pages: scenes.pages.len(), streams: stream_count }))
	} else {
		marked = index_marked(KernelTagged.Plan.marked_fragments(tagged), semantics.fragments.len())?
		naming = match forms {
			NoForms => AuthoredNames
			WithForms(context) => CanonicalNames({ colors: context.color_names, fonts: context.font_names, images: context.image_names, patterns: context.pattern_names, shadings: context.shading_names })
		}
		page_states = match forms {
			NoForms => []
			WithForms(context) => context.page_states
		}
		var $streams = List.with_capacity(stream_count)
		var $page_index = 0
		var $total_bytes = 0
		var $command_visits = 0
		var $form_placements = 0
		var $graphics_pairs = 0
		var $group_visits = 0
		var $image_placements = 0
		var $max_frame_depth = 0
		var $artifact_groups = 0
		var $fragment_groups = 0
		var $mask_groups = 0
		var $opacity_groups = 0
		var $path_segments = 0
		var $pattern_fills = 0
		var $shading_paints = 0
		var $text_placements = 0
		while $page_index < scenes.pages.len() {
			page = list_at(scenes.pages, $page_index)
			page_limit = limits.max_content_bytes - $total_bytes
			var $bytes = List.with_capacity(U64.min(page_limit, initial_content_capacity))
			var $edge = page.paint_order.start()
			end = $edge + page.paint_order.length()
			while $edge < end {
				group = list_at(scenes.groups, list_at(scenes.page_groups, $edge).index())
				match group.owner {
					Fragment(_) => {
						$fragment_groups = $fragment_groups + 1
					}
					PageArtifact(_) => {
						$artifact_groups = $artifact_groups + 1
					}
				}
				match open_group($bytes, group.owner, marked, $page_index, page_limit) {
					Err(error) => {
						return Err(aggregate_stream_error(error, $total_bytes, limits.max_content_bytes))
					}
					Ok(opened) => match emit_commands(opened, group.commands, scenes.commands, scenes, text, forms, naming, page_states, page_limit) {
						Err(error) => {
							return Err(aggregate_stream_error(error, $total_bytes, limits.max_content_bytes))
						}
						Ok(emitted) => {
							## Every scalar is read out of the result before its
							## stream is appended to: a record still read after
							## the append keeps a second reference to the stream,
							## which the append then copies.
							{ bytes: emitted_bytes, command_visits, form_placements, graphics_state_pairs, image_placements, mask_groups, max_frame_depth, opacity_groups, path_segments, pattern_fills, shading_paints, text_placements } = emitted
							$command_visits = $command_visits + command_visits
							$form_placements = $form_placements + form_placements
							$graphics_pairs = $graphics_pairs + graphics_state_pairs
							$image_placements = $image_placements + image_placements
							$mask_groups = $mask_groups + mask_groups
							$max_frame_depth = U64.max($max_frame_depth, max_frame_depth)
							$opacity_groups = $opacity_groups + opacity_groups
							$path_segments = $path_segments + path_segments
							$pattern_fills = $pattern_fills + pattern_fills
							$shading_paints = $shading_paints + shading_paints
							$text_placements = $text_placements + text_placements
							match append_literal(emitted_bytes, "EMC\n", page_limit) {
								Err(error) => {
									return Err(aggregate_stream_error(error, $total_bytes, limits.max_content_bytes))
								}
								Ok(closed) => {
									$bytes = closed
								}
							}
						}
					}
				}
				$edge = $edge + 1
				$group_visits = $group_visits + 1
			}
			match checked_add($total_bytes, $bytes.len()) {
				Err(error) => {
					return Err(error)
				}
				Ok(total) => if total > limits.max_content_bytes {
					return Err(LimitExceeded({ attempted: total, dimension: ContentBytes, limit: limits.max_content_bytes }))
				} else {
					$total_bytes = total
					$streams = $streams.append({ bytes: $bytes, page: page.id, stream: Semantics.ContentStreamId.from_index($page_index) })
				}
			}
			$page_index = $page_index + 1
		}

		## Each canonical physical form lowers exactly once, in canonical
		## order, from its representative's validated command range. Form
		## content receives no ownership wrapper: marked-content wrappers are
		## placement-site facts of the consuming page stream.
		form_stream_ranges = match forms {
			NoForms => []
			WithForms(context) => context.streams
		}
		var $form_streams = List.with_capacity(form_stream_ranges.len())
		var $form_bytes = 0
		var $form_index = 0
		while $form_index < form_stream_ranges.len() {
			range = list_at(form_stream_ranges, $form_index)
			form_limit = limits.max_content_bytes - $total_bytes
			arena = match forms {
				NoForms => []
				WithForms(context) => context.arena
			}
			form_states = match forms {
				NoForms => []
				WithForms(context) => context.form_states
			}
			match emit_commands(List.with_capacity(U64.min(form_limit, initial_content_capacity)), range, arena, scenes, text, forms, naming, form_states, form_limit) {
				Err(error) => {
					return Err(aggregate_stream_error(error, $total_bytes, limits.max_content_bytes))
				}
				Ok(emitted) => match checked_add($total_bytes, emitted.bytes.len()) {
					Err(error) => {
						return Err(error)
					}
					Ok(total) => if total > limits.max_content_bytes {
						return Err(LimitExceeded({ attempted: total, dimension: ContentBytes, limit: limits.max_content_bytes }))
					} else {
						$total_bytes = total
						$form_bytes = $form_bytes + emitted.bytes.len()
						$form_streams = $form_streams.append({ bytes: emitted.bytes, form: $form_index })
						$command_visits = $command_visits + emitted.command_visits
						$form_placements = $form_placements + emitted.form_placements
						$graphics_pairs = $graphics_pairs + emitted.graphics_state_pairs
						$image_placements = $image_placements + emitted.image_placements
						$mask_groups = $mask_groups + emitted.mask_groups
						$max_frame_depth = U64.max($max_frame_depth, emitted.max_frame_depth)
						$opacity_groups = $opacity_groups + emitted.opacity_groups
						$path_segments = $path_segments + emitted.path_segments
						$pattern_fills = $pattern_fills + emitted.pattern_fills
						$shading_paints = $shading_paints + emitted.shading_paints
						$text_placements = $text_placements + emitted.text_placements
					}
				}
			}
			$form_index = $form_index + 1
		}

		## Each canonical pattern cell lowers exactly once, in canonical
		## order, from its representative's validated command range over the
		## pattern arena. Cell content is fully opaque by validation, so no
		## graphics-state map exists for the arena, and cells receive no
		## ownership wrapper: pattern streams stay ownership-neutral.
		pattern_stream_ranges = match forms {
			NoForms => []
			WithForms(context) => context.pattern_streams
		}
		var $pattern_streams = List.with_capacity(pattern_stream_ranges.len())
		var $pattern_bytes = 0
		var $pattern_index = 0
		while $pattern_index < pattern_stream_ranges.len() {
			range = list_at(pattern_stream_ranges, $pattern_index)
			pattern_limit = limits.max_content_bytes - $total_bytes
			pattern_arena = match forms {
				NoForms => []
				WithForms(context) => context.pattern_arena
			}
			match emit_commands(List.with_capacity(U64.min(pattern_limit, initial_content_capacity)), range, pattern_arena, scenes, text, forms, naming, [], pattern_limit) {
				Err(error) => {
					return Err(aggregate_stream_error(error, $total_bytes, limits.max_content_bytes))
				}
				Ok(emitted) => match checked_add($total_bytes, emitted.bytes.len()) {
					Err(error) => {
						return Err(error)
					}
					Ok(total) => if total > limits.max_content_bytes {
						return Err(LimitExceeded({ attempted: total, dimension: ContentBytes, limit: limits.max_content_bytes }))
					} else {
						$total_bytes = total
						$pattern_bytes = $pattern_bytes + emitted.bytes.len()
						$pattern_streams = $pattern_streams.append({ bytes: emitted.bytes, pattern: $pattern_index })
						$command_visits = $command_visits + emitted.command_visits
						$form_placements = $form_placements + emitted.form_placements
						$graphics_pairs = $graphics_pairs + emitted.graphics_state_pairs
						$image_placements = $image_placements + emitted.image_placements
						$max_frame_depth = U64.max($max_frame_depth, emitted.max_frame_depth)
						$path_segments = $path_segments + emitted.path_segments
						$shading_paints = $shading_paints + emitted.shading_paints
					}
				}
			}
			$pattern_index = $pattern_index + 1
		}

		Ok(
			KernelContent.Plan.{
				form_streams: $form_streams,
				pattern_streams: $pattern_streams,
				streams: $streams,
				work: {
					bytes_emitted: $total_bytes,
					command_visits: $command_visits,
					form_placements: $form_placements,
					form_stream_bytes: $form_bytes,
					form_streams: $form_streams.len(),
					graphics_state_pairs: $graphics_pairs,
					group_visits: $group_visits,
					image_placements: $image_placements,
					marked_artifact_groups: $artifact_groups,
					marked_fragment_groups: $fragment_groups,
					mask_groups: $mask_groups,
					max_frame_depth: $max_frame_depth,
					opacity_groups: $opacity_groups,
					path_segments: $path_segments,
					pattern_fills: $pattern_fills,
					pattern_stream_bytes: $pattern_bytes,
					pattern_streams: $pattern_streams.len(),
					shading_paints: $shading_paints,
					text_placements: $text_placements,
				},
			},
		)
	}
}

index_marked : List(KernelTagged.MarkedContentReference), U64 -> Try(List(MarkedSlot), KernelContent.Error)
index_marked = |references, fragment_count| {
	var $slots = List.repeat(MissingMarked, fragment_count)
	var $index = 0
	while $index < references.len() {
		reference = list_at(references, $index)
		$slots = list_set($slots, reference.fragment.index(), HasMarked(reference))
		$index = $index + 1
	}
	Ok($slots)
}

open_group : List(U8), Scene.GroupOwner, List(MarkedSlot), U64, U64 -> Try(List(U8), KernelContent.Error)
open_group = |bytes, owner, marked, page, limit| match owner {
	Fragment(fragment) => match list_at(marked, fragment.index()) {
		MissingMarked => Err(MissingMarkedFragment({ fragment: fragment.index() }))
		HasMarked(reference) => {
			stream = reference.content_stream.index()
			if stream != page {
				Err(FragmentStreamMismatch({ fragment: fragment.index(), page, stream }))
			} else {
				with_tag = append_literal(bytes, "/P <</MCID ", limit)?
				with_mcid = append_unsigned(with_tag, reference.mcid, limit)?
				append_literal(with_mcid, ">> BDC\n", limit)
			}
		}
	}
	PageArtifact(kind) => {
		prefix = match kind {
			Background => "/Artifact <</Type /Background>> BDC\n"
			Decoration => "/Artifact <</Type /Layout>> BDC\n"
			Footer => "/Artifact <</Type /Pagination /Subtype /Footer>> BDC\n"
			Header => "/Artifact <</Type /Pagination /Subtype /Header>> BDC\n"
			PageNumber => "/Artifact <</Type /Pagination /Subtype /PageNum>> BDC\n"
			RepeatedHeader => "/Artifact <</Type /Pagination>> BDC\n"
			Watermark => "/Artifact <</Type /Pagination /Subtype /Watermark>> BDC\n"
		}
		append_literal(bytes, prefix, limit)
	}
}

emit_commands : List(U8), Semantics.IndexRange, List(Scene.Command), Scene.Store, TextLowering, FormEmission, Naming, List(U64), U64 -> Try(EmitWork, KernelContent.Error)
emit_commands = |initial, root, arena, scenes, text, forms, naming, states, limit| {
	var $bytes = initial
	var $frames = []
	var $current = Frame.{ close_graphics: False, end: root.start() + root.length(), next: root.start() }
	var $active = 0
	var $done = False
	var $command_visits = 0
	var $form_placements = 0
	var $graphics_pairs = 0
	var $image_placements = 0
	var $mask_groups = 0
	var $max_frame_depth = 1
	var $opacity_groups = 0
	var $path_segments = 0
	var $pattern_fills = 0
	var $shading_paints = 0
	var $text_placements = 0
	while $done == False {
		if $current.next >= $current.end {
			if $current.close_graphics {
				match append_literal($bytes, "Q\n", limit) {
					Err(error) => {
						return Err(error)
					}
					Ok(bytes) => {
						$bytes = bytes
					}
				}
			}
			if $active == 0 {
				$done = True
			} else {
				$active = $active - 1
				$current = list_at($frames, $active)
			}
		} else {
			command_index = $current.next
			$current = { ..$current, next: $current.next + 1 }
			command = list_at(arena, command_index)
			match command {
				Clip({ children, path }) => match emit_clip_open($bytes, path, scenes, limit) {
					Err(error) => {
						return Err(error)
					}
					Ok(opened) => {
						$bytes = opened
						$path_segments = $path_segments + path_segment_count(scenes, path)
						$frames = push_frame($frames, $active, $current)
						$active = $active + 1
						$current = Frame.{ close_graphics: True, end: children.start() + children.length(), next: children.start() }
						$max_frame_depth = U64.max($max_frame_depth, $active + 1)
						$graphics_pairs = $graphics_pairs + 1
					}
				}
				DrawImage({ image, placement }) => {
					ordinal = image_ordinal(naming, image.index())
					required = image_length(ordinal, placement)
					if $bytes.len() > limit or required > limit - $bytes.len() {
						attempted = match U64.plus_try($bytes.len(), required) {
							Err(Overflow) => U64.highest
							Ok(total) => total
						}
						return Err(LimitExceeded({ attempted, dimension: ContentBytes, limit }))
					} else {
						$bytes = emit_image_unchecked($bytes, ordinal, placement)
						$graphics_pairs = $graphics_pairs + 1
						$image_placements = $image_placements + 1
					}
				}
				DrawPath({ path, style }) => match emit_draw_path($bytes, path, style, scenes, naming, command_index, limit) {
					Err(error) => {
						return Err(error)
					}
					Ok(emitted) => {
						$bytes = emitted
						$path_segments = $path_segments + path_segment_count(scenes, path)
						$pattern_fills = $pattern_fills + match style.fill {
							PatternFill(_) => 1
							NoFill | SolidFill(_) => 0
						}
					}
				}
				DrawText({ paint, run }) => match text {
					NoText => {
						return Err(UnsupportedValidatedCommand({ command: command_index }))
					}
					WithText(plan) => if run.index() >= KernelContent.TextPlan.run_count(plan) {
						return Err(TextRunInvalid({ prepared: KernelContent.TextPlan.run_count(plan), run: run.index() }))
					} else {
						match emit_text($bytes, paint, KernelContent.TextPlan.run(plan, run.index()), naming, limit) {
							Err(error) => {
								return Err(error)
							}
							Ok(bytes) => {
								$bytes = bytes
								$text_placements = $text_placements + 1
							}
						}
					}
				}

				## A non-opaque group opens `q`, selects its canonical effective
				## graphics state, and closes with the frame's `Q`; the opaque
				## identity lowers its children with no operators at all. The
				## normalized state maps come from the form plan, so lowering
				## never recomputes effective opacity.
				Opacity({ children, opacity: _ }) => if command_index >= states.len() {
					return Err(UnsupportedValidatedCommand({ command: command_index }))
				} else {
					command_state = list_at(states, command_index)
					if command_state == no_state {
						$frames = push_frame($frames, $active, $current)
						$active = $active + 1
						$current = Frame.{ close_graphics: False, end: children.start() + children.length(), next: children.start() }
						$max_frame_depth = U64.max($max_frame_depth, $active + 1)
					} else {
						match emit_opacity_open($bytes, command_state, limit) {
							Err(error) => {
								return Err(error)
							}
							Ok(bytes) => {
								$bytes = bytes
								$frames = push_frame($frames, $active, $current)
								$active = $active + 1
								$current = Frame.{ close_graphics: True, end: children.start() + children.length(), next: children.start() }
								$max_frame_depth = U64.max($max_frame_depth, $active + 1)
								$graphics_pairs = $graphics_pairs + 1
								$opacity_groups = $opacity_groups + 1
							}
						}
					}
				}

				## A soft-mask group opens `q`, selects its canonical mask
				## graphics state, and closes with the frame's `Q`. Every
				## soft-mask command carries a state: there is no identity
				## mask, so a missing entry is the same structural rejection
				## as an unplanned command.
				SoftMask({ children, mask: _ }) => if command_index >= states.len() or list_at(states, command_index) == no_state {
					return Err(UnsupportedValidatedCommand({ command: command_index }))
				} else {
					match emit_opacity_open($bytes, list_at(states, command_index), limit) {
						Err(error) => {
							return Err(error)
						}
						Ok(bytes) => {
							$bytes = bytes
							$frames = push_frame($frames, $active, $current)
							$active = $active + 1
							$current = Frame.{ close_graphics: True, end: children.start() + children.length(), next: children.start() }
							$max_frame_depth = U64.max($max_frame_depth, $active + 1)
							$graphics_pairs = $graphics_pairs + 1
							$mask_groups = $mask_groups + 1
						}
					}
				}

				## A shading paint is one operator: the canonical `Sh` ordinal
				## resolved by the consuming stream's direct /Shading
				## dictionary. The paint covers the current clip region, so no
				## graphics pair is opened here; authors clip explicitly.
				PaintShading({ shading }) => match shading_ordinal(naming, shading.index()) {
					NoPaints => {
						return Err(UnsupportedValidatedCommand({ command: command_index }))
					}
					PaintOrdinal(ordinal) => match emit_paint_shading($bytes, ordinal, limit) {
						Err(error) => {
							return Err(error)
						}
						Ok(bytes) => {
							$bytes = bytes
							$shading_paints = $shading_paints + 1
						}
					}
				}
				PlaceForm({ form, transform }) => match forms {
					NoForms => {
						return Err(UnsupportedValidatedCommand({ command: command_index }))
					}
					WithForms(context) => if form.index() >= context.form_names.len() {
						return Err(FormPlacementInvalid({ form: form.index(), prepared: context.form_names.len() }))
					} else {
						match emit_place_form($bytes, transform, list_at(context.form_names, form.index()), limit) {
							Err(error) => {
								return Err(error)
							}
							Ok(bytes) => {
								$bytes = bytes
								$graphics_pairs = $graphics_pairs + 1
								$form_placements = $form_placements + 1
							}
						}
					}
				}
				Transform({ children, matrix }) => match emit_transform_open($bytes, matrix, limit) {
					Err(error) => {
						return Err(error)
					}
					Ok(bytes) => {
						$bytes = bytes
						$frames = push_frame($frames, $active, $current)
						$active = $active + 1
						$current = Frame.{ close_graphics: True, end: children.start() + children.length(), next: children.start() }
						$max_frame_depth = U64.max($max_frame_depth, $active + 1)
						$graphics_pairs = $graphics_pairs + 1
					}
				}
			}
			$command_visits = $command_visits + 1
		}
	}
	Ok({ bytes: $bytes, command_visits: $command_visits, form_placements: $form_placements, graphics_state_pairs: $graphics_pairs, image_placements: $image_placements, mask_groups: $mask_groups, max_frame_depth: $max_frame_depth, opacity_groups: $opacity_groups, path_segments: $path_segments, pattern_fills: $pattern_fills, shading_paints: $shading_paints, text_placements: $text_placements })
}

## An opacity group is always balanced: save, then select the canonical
## effective graphics state. The name is the canonical state ordinal under
## the deterministic `GS` prefix, resolved by the consuming stream's direct
## dictionary; the group's frame closes with `Q`.
emit_opacity_open : List(U8), U64, U64 -> Try(List(U8), KernelContent.Error)
emit_opacity_open = |bytes, ordinal, limit| {
	var $out = append_literal(bytes, "q\n/GS", limit)?
	$out = append_resource_index($out, ordinal, limit)?
	append_literal($out, " gs\n", limit)
}

## A form invocation is always balanced: save, placement transform, `Do`,
## restore. The name is the canonical form ordinal under the deterministic
## `XO` prefix, resolved by the consuming stream's direct dictionary.
emit_place_form : List(U8), Scene.Matrix, U64, U64 -> Try(List(U8), KernelContent.Error)
emit_place_form = |bytes, transform, ordinal, limit| {
	var $out = append_literal(bytes, "q\n", limit)?
	$out = append_layout($out, transform.a, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, transform.b, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, transform.c, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, transform.d, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, transform.e, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, transform.f, limit)?
	$out = append_literal($out, " cm\n/XO", limit)?
	$out = append_resource_index($out, ordinal, limit)?
	append_literal($out, " Do\nQ\n", limit)
}

emit_text : List(U8), Scene.TextPaint, KernelContent.TextRun, Naming, U64 -> Try(List(U8), KernelContent.Error)
emit_text = |bytes, paint, run, naming, limit| {
	var $out = append_bytes(bytes, run.actual_text_begin, limit)?
	$out = emit_color($out, paint.fill, False, naming, limit)?
	$out = match paint.mode {
		Fill => append_literal($out, "BT\n0 Tr\n", limit)?
		FillAndStroke => match paint.stroke {
			NoStroke => {
				crash "validated fill-and-stroke text lost its stroke"
			}
			Stroke({ color, width }) => {
				stroke = { cap: ButtCap, color, dash: SolidLine, join: MiterJoin, miter_limit: Layout.Unit.from_raw(10000), width }
				stroked = emit_stroke($out, stroke, [], naming, limit)?
				append_literal(stroked, "BT\n2 Tr\n", limit)?
			}
		}
	}

	## The font selection: the canonical `F` ordinal the run's authored font
	## resolved to, under the deterministic resource-name policy, ahead of
	## the prepared glyph operators.
	$out = append_literal($out, "/F", limit)?
	$out = append_resource_index($out, font_ordinal(naming, run.font), limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, run.size, limit)?
	$out = append_literal($out, " Tf\n", limit)?
	$out = append_bytes($out, run.body, limit)?
	$out = append_literal($out, "ET\n", limit)?
	if (run.close_actual_text) append_literal($out, "EMC\n", limit) else Ok($out)
}

push_frame : List(Frame), U64, Frame -> List(Frame)
push_frame = |frames, index, frame| if (index < frames.len()) list_set(frames, index, frame) else frames.append(frame)

emit_transform_open : List(U8), Scene.Matrix, U64 -> Try(List(U8), KernelContent.Error)
emit_transform_open = |bytes, matrix, limit| {
	var $out = append_literal(bytes, "q\n", limit)?
	$out = append_layout($out, matrix.a, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, matrix.b, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, matrix.c, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, matrix.d, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, matrix.e, limit)?
	$out = append_literal($out, " ", limit)?
	$out = append_layout($out, matrix.f, limit)?
	append_literal($out, " cm\n", limit)
}

## The emission helpers return the stream alone. A helper that returned the
## stream in a record beside a count kept the record, and with it a second
## reference to the stream, live until the count was read after the next
## append, and that append copied the whole stream: once per path, style,
## and group on a page. Callers derive the counts from the command instead.
emit_clip_open : List(U8), Scene.PathId, Scene.Store, U64 -> Try(List(U8), KernelContent.Error)
emit_clip_open = |bytes, path, scenes, limit| {
	opened = append_literal(bytes, "q\n", limit)?
	emitted = emit_path(opened, path, scenes, limit)?
	append_literal(emitted, "W n\n", limit)
}

path_segment_count : Scene.Store, Scene.PathId -> U64
path_segment_count = |scenes, path| list_at(scenes.paths, path.index()).segments.length()

emit_image_unchecked : List(U8), U64, Layout.Rect -> List(U8)
emit_image_unchecked = |bytes, ordinal, placement| {
	var $out = append_all_unchecked(bytes, image_open_bytes)
	$out = append_thousandths_unchecked($out, placement.size.width.raw())
	$out = append_all_unchecked($out, image_matrix_middle_bytes)
	$out = append_thousandths_unchecked($out, placement.size.height.raw())
	$out = append_all_unchecked($out, space_bytes)
	$out = append_thousandths_unchecked($out, placement.origin.x.raw())
	$out = append_all_unchecked($out, space_bytes)
	$out = append_thousandths_unchecked($out, placement.origin.y.raw())
	$out = append_all_unchecked($out, image_name_prefix_bytes)
	$out = KernelResourceName.append($out, ordinal)
	append_all_unchecked($out, image_close_bytes)
}

image_length : U64, Layout.Rect -> U64
image_length = |ordinal, placement| {
	image_open_bytes.len() +
		decimal_length(placement.size.width.raw(), 3) +
		image_matrix_middle_bytes.len() +
		decimal_length(placement.size.height.raw(), 3) +
		space_bytes.len() +
		decimal_length(placement.origin.x.raw(), 3) +
		space_bytes.len() +
		decimal_length(placement.origin.y.raw(), 3) +
		image_name_prefix_bytes.len() +
		KernelResourceName.suffix_length(ordinal) +
		image_close_bytes.len()
}

image_open_bytes : List(U8)
image_open_bytes = [113, 10]

image_matrix_middle_bytes : List(U8)
image_matrix_middle_bytes = [32, 48, 32, 48, 32]

space_bytes : List(U8)
space_bytes = [32]

image_name_prefix_bytes : List(U8)
image_name_prefix_bytes = [32, 99, 109, 10, 47, 73, 109]

image_close_bytes : List(U8)
image_close_bytes = [32, 68, 111, 10, 81, 10]

append_all_unchecked : List(U8), List(U8) -> List(U8)
append_all_unchecked = |target, source| {
	var $out = target
	var $index = 0
	while $index < source.len() {
		$out = $out.append(list_at(source, $index))
		$index = $index + 1
	}
	$out
}

append_thousandths_unchecked : List(U8), I64 -> List(U8)
append_thousandths_unchecked = |output, coefficient| {
	if coefficient == 0 {
		output.append(48)
	} else {
		magnitude = if (coefficient < 0) U64.minus_wrap(0, coefficient.to_u64_wrap()) else coefficient.to_u64_wrap()
		var $normalized = magnitude
		var $scale = 3
		while $scale > 0 and U64.mod_by($normalized, 10) == 0 {
			$normalized = U64.div_by($normalized, 10)
			$scale = $scale - 1
		}

		## The sign is bound once and each branch consumes it, as in
		## `KernelLex.append_decimal`.
		signed = if (coefficient < 0) output.append(45) else output
		if $scale == 0 {
			append_whole_unchecked(signed, $normalized)
		} else {
			append_fraction_unchecked(signed, $normalized, $scale)
		}
	}
}

append_whole_unchecked : List(U8), U64 -> List(U8)
append_whole_unchecked = |output, value| {
	var $remaining = value
	var $divisor = 1
	while $remaining >= 10 {
		$remaining = U64.div_by($remaining, 10)
		$divisor = $divisor * 10
	}
	var $out = output
	while $divisor > 0 {
		digit = U64.mod_by(U64.div_by(value, $divisor), 10)
		$out = $out.append((48 + digit).to_u8_wrap())
		$divisor = U64.div_by($divisor, 10)
	}
	$out
}

append_fraction_unchecked : List(U8), U64, U64 -> List(U8)
append_fraction_unchecked = |output, normalized, scale| {
	power = match scale {
		1 => 10
		2 => 100
		_ => 1000
	}
	var $out = append_whole_unchecked(output, U64.div_by(normalized, power))
	$out = $out.append(46)
	fraction = U64.mod_by(normalized, power)
	var $fraction_divisor = U64.div_by(power, 10)
	while $fraction_divisor > 0 {
		digit = U64.mod_by(U64.div_by(fraction, $fraction_divisor), 10)
		$out = $out.append((48 + digit).to_u8_wrap())
		$fraction_divisor = U64.div_by($fraction_divisor, 10)
	}
	$out
}

## The hot layout writer is byte-identical to the general lexical boundary.
expect {
	values = [I64.lowest, -25, 0, 1, 1200, I64.highest]
	var $index = 0
	var $same = True
	while $index < values.len() and $same {
		value = list_at(values, $index)
		$same = append_thousandths_unchecked([], value) == KernelLex.append_thousandths([], value)
		$index = $index + 1
	}
	$same
}

emit_draw_path : List(U8), Scene.PathId, Scene.PathStyle, Scene.Store, Naming, U64, U64 -> Try(List(U8), KernelContent.Error)
emit_draw_path = |bytes, path, style, scenes, naming, command_index, limit| {
	styled = emit_style(bytes, style, scenes.dash_lengths, naming, command_index, limit)?
	emitted = emit_path(styled, path, scenes, limit)?
	operator = match style.fill {
		NoFill => "S\n"
		PatternFill({ pattern: _, rule }) | SolidFill({ color: _, rule }) => match style.stroke {
			NoStroke => match rule {
				EvenOdd => "f*\n"
				Nonzero => "f\n"
			}
			SolidStroke(_) => match rule {
				EvenOdd => "B*\n"
				Nonzero => "B\n"
			}
		}
	}
	append_literal(emitted, operator, limit)
}

emit_style : List(U8), Scene.PathStyle, List(Layout.Unit), Naming, U64, U64 -> Try(List(U8), KernelContent.Error)
emit_style = |bytes, style, dash_lengths, naming, command_index, limit| {
	with_fill = match style.fill {
		NoFill => Ok(bytes)

		## A pattern fill selects the Pattern color space and names the
		## canonical `Pt` ordinal as the nonstroking paint, resolved by the
		## consuming stream's direct /Pattern dictionary.
		PatternFill({ pattern, rule: _ }) => match pattern_ordinal(naming, pattern.index()) {
			NoPaints => Err(UnsupportedValidatedCommand({ command: command_index }))
			PaintOrdinal(ordinal) => {
				var $out = append_literal(bytes, "/Pattern cs\n/Pt", limit)?
				$out = append_resource_index($out, ordinal, limit)?
				append_literal($out, " scn\n", limit)
			}
		}
		SolidFill({ color, rule: _ }) => emit_color(bytes, color, False, naming, limit)
	}?
	match style.stroke {
		NoStroke => Ok(with_fill)
		SolidStroke(stroke) => emit_stroke(with_fill, stroke, dash_lengths, naming, limit)
	}
}

## The `sh` paint: the canonical shading ordinal under the deterministic `Sh`
## prefix, resolved by the consuming stream's direct /Shading dictionary.
emit_paint_shading : List(U8), U64, U64 -> Try(List(U8), KernelContent.Error)
emit_paint_shading = |bytes, ordinal, limit| {
	var $out = append_literal(bytes, "/Sh", limit)?
	$out = append_resource_index($out, ordinal, limit)?
	append_literal($out, " sh\n", limit)
}

emit_stroke : List(U8), Scene.StrokeStyle, List(Layout.Unit), Naming, U64 -> Try(List(U8), KernelContent.Error)
emit_stroke = |bytes, stroke, dash_lengths, naming, limit| {
	var $out = emit_color(bytes, stroke.color, True, naming, limit)?
	$out = append_layout($out, stroke.width, limit)?
	$out = append_literal($out, " w\n", limit)?
	cap = match stroke.cap {
		ButtCap => 0
		ProjectingSquareCap => 2
		RoundCap => 1
	}
	$out = append_unsigned($out, cap, limit)?
	$out = append_literal($out, " J\n", limit)?
	join = match stroke.join {
		BevelJoin => 2
		MiterJoin => 0
		RoundJoin => 1
	}
	$out = append_unsigned($out, join, limit)?
	$out = append_literal($out, " j\n", limit)?
	$out = append_layout($out, stroke.miter_limit, limit)?
	$out = append_literal($out, " M\n", limit)?
	match stroke.dash {
		SolidLine => append_literal($out, "[] 0 d\n", limit)
		Dashed({ lengths, phase }) => emit_dash($out, lengths, phase, dash_lengths, limit)
	}
}

## The dash array lives in its own helper so that no arm of the dash `match`
## both reassigns the stream `var` and passes it on as the arm's value. When
## one did, the join after the `match` carried the `var` beside the arm's
## result, the other arm's call saw a second reference, and it copied the
## whole stream once per stroke (docs/contributor-output.adoc#contributor-emission-linearity).
emit_dash : List(U8), Semantics.IndexRange, Layout.Unit, List(Layout.Unit), U64 -> Try(List(U8), KernelContent.Error)
emit_dash = |bytes, lengths, phase, dash_lengths, limit| {
	var $out = append_literal(bytes, "[", limit)?
	var $index = lengths.start()
	end = $index + lengths.length()
	while $index < end {
		if $index > lengths.start() {
			$out = append_literal($out, " ", limit)?
		}
		$out = append_layout($out, list_at(dash_lengths, $index), limit)?
		$index = $index + 1
	}
	$out = append_literal($out, "] ", limit)?
	$out = append_layout($out, phase, limit)?
	append_literal($out, " d\n", limit)
}

emit_color : List(U8), Color.Value, Bool, Naming, U64 -> Try(List(U8), KernelContent.Error)
emit_color = |bytes, color, stroking, naming, limit| {
	var $out = append_literal(bytes, "/CS", limit)?
	$out = append_resource_index($out, color_ordinal(naming, color.space.index()), limit)?
	$out = append_literal($out, if (stroking) " CS\n" else " cs\n", limit)?

	## The arms consume the stream without reassigning `$out`; see
	## `emit_dash` for why an arm must not do both.
	$out = match color.channels {
		Gray(gray) => append_channel($out, gray, limit)?
		Rgb({ blue, green, red }) => {
			with_red = append_channel($out, red, limit)?
			with_red_space = append_literal(with_red, " ", limit)?
			with_green = append_channel(with_red_space, green, limit)?
			with_green_space = append_literal(with_green, " ", limit)?
			append_channel(with_green_space, blue, limit)?
		}
	}
	append_literal($out, if (stroking) " SCN\n" else " scn\n", limit)
}

emit_path : List(U8), Scene.PathId, Scene.Store, U64 -> Try(List(U8), KernelContent.Error)
emit_path = |bytes, path_id, scenes, limit| {
	path = list_at(scenes.paths, path_id.index())
	var $out = bytes
	var $index = path.segments.start()
	end = $index + path.segments.length()
	while $index < end {
		match list_at(scenes.path_segments, $index) {
			Close => {
				$out = append_literal($out, "h\n", limit)?
			}
			CubicTo({ control_1, control_2, end: endpoint }) => {
				$out = append_point($out, control_1, limit)?
				$out = append_literal($out, " ", limit)?
				$out = append_point($out, control_2, limit)?
				$out = append_literal($out, " ", limit)?
				$out = append_point($out, endpoint, limit)?
				$out = append_literal($out, " c\n", limit)?
			}
			LineTo(point) => {
				$out = append_point($out, point, limit)?
				$out = append_literal($out, " l\n", limit)?
			}
			MoveTo(point) => {
				$out = append_point($out, point, limit)?
				$out = append_literal($out, " m\n", limit)?
			}
			Rectangle(rectangle) => {
				$out = append_point($out, rectangle.origin, limit)?
				$out = append_literal($out, " ", limit)?
				$out = append_layout($out, rectangle.size.width, limit)?
				$out = append_literal($out, " ", limit)?
				$out = append_layout($out, rectangle.size.height, limit)?
				$out = append_literal($out, " re\n", limit)?
			}
		}
		$index = $index + 1
	}
	Ok($out)
}

append_point : List(U8), Layout.Point, U64 -> Try(List(U8), KernelContent.Error)
append_point = |bytes, point, limit| {
	with_x = append_layout(bytes, point.x, limit)?
	with_space = append_literal(with_x, " ", limit)?
	append_layout(with_space, point.y, limit)
}

append_layout : List(U8), Layout.Unit, U64 -> Try(List(U8), KernelContent.Error)
append_layout = |bytes, value, limit| {
	coefficient = value.raw()
	check_room(bytes.len(), decimal_length(coefficient, 3), limit)?
	Ok(KernelLex.append_thousandths(bytes, coefficient))
}

append_channel : List(U8), U16, U64 -> Try(List(U8), KernelContent.Error)
append_channel = |bytes, value, limit| {
	numerator = value.to_u64() * 1000000000
	coefficient = round_half_even(numerator, 65535)
	coefficient_i64 = coefficient.to_i64_wrap()
	check_room(bytes.len(), decimal_length(coefficient_i64, 9), limit)?
	Ok(KernelLex.append_billionths(bytes, coefficient_i64))
}

round_half_even : U64, U64 -> U64
round_half_even = |numerator, denominator| {
	quotient = U64.div_by(numerator, denominator)
	remainder = U64.mod_by(numerator, denominator)
	twice = remainder * 2
	if (twice > denominator or (twice == denominator and U64.mod_by(quotient, 2) == 1)) quotient + 1 else quotient
}

append_unsigned : List(U8), U64, U64 -> Try(List(U8), KernelContent.Error)
append_unsigned = |bytes, value, limit| {
	check_room(bytes.len(), unsigned_length(value), limit)?
	Ok(KernelLex.append_unsigned(bytes, value))
}

append_resource_index : List(U8), U64, U64 -> Try(List(U8), KernelContent.Error)
append_resource_index = |bytes, value, limit| {
	check_room(bytes.len(), KernelResourceName.suffix_length(value), limit)?
	Ok(KernelResourceName.append(bytes, value))
}

append_literal : List(U8), Str, U64 -> Try(List(U8), KernelContent.Error)

## Iterates the literal's bytes in place: `Str.to_utf8` allocated a fresh
## list for every literal on every call.
append_literal = |bytes, value, limit| {
	check_room(bytes.len(), Str.count_utf8_bytes(value), limit)?
	var $out = bytes
	for byte in Str.iter_utf8(value) {
		$out = $out.append(byte)
	}
	Ok($out)
}

append_bytes : List(U8), List(U8), U64 -> Try(List(U8), KernelContent.Error)
append_bytes = |bytes, addition, limit| {
	check_room(bytes.len(), addition.len(), limit)?
	var $out = bytes
	var $index = 0
	while $index < addition.len() {
		$out = $out.append(list_at(addition, $index))
		$index = $index + 1
	}
	Ok($out)
}

## A stream receives the budget remaining after its predecessors. Report
## an overflow against the document limit without changing that local check.
aggregate_stream_error : KernelContent.Error, U64, U64 -> KernelContent.Error
aggregate_stream_error = |error, consumed, limit| match error {
	LimitExceeded({ attempted, dimension: ContentBytes, .. }) => LimitExceeded({ attempted: consumed.plus_saturated(attempted), dimension: ContentBytes, limit })
	_ => error
}

## Checks that `additional` more bytes fit the stream limit. It takes only
## the length: the stream itself never passes through a `Try`, because a list
## returned through `?` and then appended to by a plain function was copied
## on every token by the pinned dev backend, and it reserves nothing, because
## an explicit `List.reserve` sizes the allocation exactly and reserving
## before every token reallocated the whole stream once per token
## (docs/contributor-output.adoc#contributor-lowering-uniqueness).
check_room : U64, U64, U64 -> Try({}, KernelContent.Error)
check_room = |length, additional, limit| {
	attempted = checked_add(length, additional)?
	if attempted > limit {
		Err(LimitExceeded({ attempted, dimension: ContentBytes, limit }))
	} else {
		Ok({})
	}
}

initial_content_capacity : U64
initial_content_capacity = 4096

unsigned_length : U64 -> U64
unsigned_length = |value| {
	var $remaining = value
	var $digits = 1
	while $remaining >= 10 {
		$remaining = U64.div_by($remaining, 10)
		$digits = $digits + 1
	}
	$digits
}

decimal_length : I64, U8 -> U64
decimal_length = |coefficient, original_scale| {
	if coefficient == 0 {
		1
	} else {
		var $magnitude = if (coefficient < 0) U64.minus_wrap(0, coefficient.to_u64_wrap()) else coefficient.to_u64_wrap()
		var $scale = original_scale.to_u64()
		while $scale > 0 and U64.mod_by($magnitude, 10) == 0 {
			$magnitude = U64.div_by($magnitude, 10)
			$scale = $scale - 1
		}
		sign = if (coefficient < 0) 1 else 0
		if $scale == 0 {
			sign + unsigned_length($magnitude)
		} else {
			power = power_of_ten($scale)
			whole = U64.div_by($magnitude, power)
			sign + unsigned_length(whole) + 1 + $scale
		}
	}
}

power_of_ten : U64 -> U64
power_of_ten = |exponent| {
	var $value = 1
	var $index = 0
	while $index < exponent {
		$value = $value * 10
		$index = $index + 1
	}
	$value
}

checked_add : U64, U64 -> Try(U64, KernelContent.Error)
checked_add = |left, right| match U64.plus_try(left, right) {
	Err(Overflow) => Err(ArithmeticOverflow)
	Ok(value) => Ok(value)
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => {
		crash "validated content index escaped"
	}
}

list_set : List(a), U64, a -> List(a)
list_set = |items, index, value| match items.set(index, value) {
	Ok(next) => next
	Err(OutOfBounds) => {
		crash "validated content update escaped"
	}
}

## Content lowering preserves paint order, nesting, marked ownership, and exact fixed-point numbers.
expect {
	tagged = KernelFixture.tagged_plan(1)?
	plan = KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: 512, max_content_streams: 1 }))?
	stream = KernelContent.Plan.stream(plan, Semantics.ContentStreamId.from_index(0))
	expected =
		\\/P <</MCID 0>> BDC
		\\/CS1_0 cs
		\\0.50000763 scn
		\\0 0 1 1 re
		\\f
		\\EMC
		\\/Artifact <</Type /Background>> BDC
		\\q
		\\1 0 0 1 2 3 cm
		\\q
		\\2 0 0 1 4 5 cm
		\\/Im1_0 Do
		\\Q
		\\Q
		\\EMC
	stream.bytes == Str.to_utf8("${expected}\n")
}

## Content work counts each arena command and balanced graphics pair once.
expect {
	tagged = KernelFixture.tagged_plan(1)?
	plan = KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: 512, max_content_streams: 1 }))?
	work = KernelContent.Plan.work(plan)
	work.command_visits == 3 and work.group_visits == 2 and work.graphics_state_pairs == 2 and work.image_placements == 1 and work.max_frame_depth == 2 and work.path_segments == 1 and work.marked_fragment_groups == 1 and work.marked_artifact_groups == 1 and work.bytes_emitted == KernelContent.Plan.stream(plan, Semantics.ContentStreamId.from_index(0)).bytes.len()
}

## Clip, stroke, cap, join, miter, and dash operators lower from typed values.
expect {
	stroke : Scene.StrokeStyle
	stroke = {
		cap: ProjectingSquareCap,
		color: { channels: Gray(65535), space: Color.SpaceId.from_index(0) },
		dash: Dashed({ lengths: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }), phase: KernelFixture.unit(250) }),
		join: BevelJoin,
		miter_limit: KernelFixture.unit(10000),
		width: KernelFixture.unit(500),
	}
	scenes = {
		..KernelFixture.scene,
		commands: [
			Clip({ children: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }), path: Scene.PathId.from_index(0) }),
			DrawPath({ path: Scene.PathId.from_index(0), style: { fill: NoFill, stroke: SolidStroke(stroke) } }),
		],
		dash_lengths: [KernelFixture.unit(1000), KernelFixture.unit(500)],
	}
	emitted = emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), scenes.commands, scenes, NoText, NoForms, AuthoredNames, [], 512)?
	expected =
		\\q
		\\0 0 1 1 re
		\\W n
		\\/CS1_0 CS
		\\1 SCN
		\\0.5 w
		\\2 J
		\\2 j
		\\10 M
		\\[1 0.5] 0.25 d
		\\0 0 1 1 re
		\\S
		\\Q
	emitted.bytes == Str.to_utf8("${expected}\n") and emitted.command_visits == 2 and emitted.graphics_state_pairs == 1 and emitted.path_segments == 2
}

## A non-opaque opacity group opens a balanced graphics pair and selects its
## canonical effective state; the opaque identity lowers its children with no
## operators; a command outside the state map stays rejected.
expect {
	scenes = {
		..KernelFixture.scene,
		commands: [
			Opacity({ children: Semantics.IndexRange.from_start_and_length({ start: 1, length: 2 }), opacity: 32768 }),
			DrawPath({ path: Scene.PathId.from_index(0), style: { fill: SolidFill({ color: { channels: Gray(65535), space: Color.SpaceId.from_index(0) }, rule: Nonzero }), stroke: NoStroke } }),
			Opacity({ children: Semantics.IndexRange.from_start_and_length({ start: 3, length: 1 }), opacity: 65535 }),
			DrawPath({ path: Scene.PathId.from_index(0), style: { fill: SolidFill({ color: { channels: Gray(0), space: Color.SpaceId.from_index(0) }, rule: Nonzero }), stroke: NoStroke } }),
		],
	}
	states = [1, U64.highest, U64.highest, U64.highest]
	emitted = emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), scenes.commands, scenes, NoText, NoForms, AuthoredNames, states, 512)?
	expected =
		\\q
		\\/GS1_1 gs
		\\/CS1_0 cs
		\\1 scn
		\\0 0 1 1 re
		\\f
		\\/CS1_0 cs
		\\0 scn
		\\0 0 1 1 re
		\\f
		\\Q
	rejected = match emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), scenes.commands, scenes, NoText, NoForms, AuthoredNames, [], 512) {
		Err(UnsupportedValidatedCommand({ command: 0 })) => True
		_ => False
	}
	emitted.bytes == Str.to_utf8("${expected}\n") and emitted.opacity_groups == 1 and emitted.graphics_state_pairs == 1 and emitted.command_visits == 4 and rejected
}

## A soft-mask group opens a balanced graphics pair and selects its
## canonical mask state through the same state map as opacity groups.
expect {
	scenes = {
		..KernelFixture.scene,
		commands: [
			SoftMask({ children: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }), mask: Scene.FormId.from_index(0) }),
			DrawPath({ path: Scene.PathId.from_index(0), style: { fill: SolidFill({ color: { channels: Gray(65535), space: Color.SpaceId.from_index(0) }, rule: Nonzero }), stroke: NoStroke } }),
		],
	}
	states = [2, U64.highest]
	emitted = emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), scenes.commands, scenes, NoText, NoForms, AuthoredNames, states, 512)?
	expected =
		\\q
		\\/GS1_2 gs
		\\/CS1_0 cs
		\\1 scn
		\\0 0 1 1 re
		\\f
		\\Q
	emitted.bytes == Str.to_utf8("${expected}\n") and emitted.mask_groups == 1 and emitted.opacity_groups == 0 and emitted.graphics_state_pairs == 1
}

## RGB channel order and every tagged-visual path segment have canonical operators.
expect {
	segments = [
		MoveTo({ x: KernelFixture.unit(0), y: KernelFixture.unit(0) }),
		LineTo({ x: KernelFixture.unit(1000), y: KernelFixture.unit(0) }),
		CubicTo({ control_1: { x: KernelFixture.unit(1000), y: KernelFixture.unit(500) }, control_2: { x: KernelFixture.unit(500), y: KernelFixture.unit(1000) }, end: { x: KernelFixture.unit(0), y: KernelFixture.unit(1000) } }),
		Close,
	]
	scenes = {
		..KernelFixture.scene,
		commands: [DrawPath({ path: Scene.PathId.from_index(0), style: { fill: SolidFill({ color: { channels: Rgb({ blue: 0, green: 32768, red: 65535 }), space: Color.SpaceId.from_index(0) }, rule: EvenOdd }), stroke: NoStroke } })],
		path_segments: segments,
		paths: [{ id: Scene.PathId.from_index(0), segments: Semantics.IndexRange.from_start_and_length({ start: 0, length: segments.len() }) }],
	}
	emitted = emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), scenes.commands, scenes, NoText, NoForms, AuthoredNames, [], 512)?
	expected =
		\\/CS1_0 cs
		\\1 0.50000763 0 scn
		\\0 0 m
		\\1 0 l
		\\1 0.5 0.5 1 0 1 c
		\\h
		\\f*
	emitted.bytes == Str.to_utf8("${expected}\n") and emitted.command_visits == 1 and emitted.path_segments == 4
}

## tagged-visual currently requires one deterministic content stream per page.
expect {
	tagged = KernelFixture.tagged_plan(2)?
	match KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: 512, max_content_streams: 2 })) {
		Err(ContentStreamCountMismatch({ pages: 1, streams: 2 })) => True
		_ => False
	}
}

## A content limit rejects the plan instead of returning a partial stream.
expect {
	tagged = KernelFixture.tagged_plan(1)?
	match KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: 32, max_content_streams: 1 })) {
		Err(LimitExceeded({ attempted: _, dimension: ContentBytes, limit: 32 })) => True
		_ => False
	}
}

## The second page fits at the exact document budget. Its final operator
## crosses a budget one byte smaller and reports totals across both streams.
expect {
	original = KernelFixture.scene
	first = list_at(original.pages, 0)
	group = Scene.GroupId.from_index(2)
	store = {
		..original,
		commands: original.commands.append(DrawImage({ image: Image.Id.from_index(0), placement: KernelFixture.rect(0, 0, 1000, 1000) })),
		groups: original.groups.append({ id: group, commands: Semantics.IndexRange.from_start_and_length({ start: 3, length: 1 }), owner: PageArtifact(Background) }),
		page_groups: original.page_groups.append(group),
		pages: original.pages.append({ ..first, id: Semantics.PageId.from_index(1), paint_order: Semantics.IndexRange.from_start_and_length({ start: 2, length: 1 }) }),
	}
	scenes = KernelScene.Plan.build(store, KernelScene.Resources.make({ color_spaces: 1, images: 1 }), KernelScene.Limits.make({ max_commands: 4, max_dash_lengths: 0, max_graphics_depth: 2, max_groups: 3, max_pages: 2, max_path_segments: 1, max_paths: 1 }))?
	semantics = KernelSemantics.Plan.build(KernelFixture.semantics, 2, 2, KernelSemantics.Limits.make({ max_attributes: 0, max_content_spine: 2, max_fragments: 1, max_namespaces: 1, max_nodes: 2, max_occurrences: 1, max_semantic_depth: 2 }))?
	tagged = KernelTagged.Plan.build(semantics, scenes)?
	baseline = KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: 512, max_content_streams: 2 }))?
	needed = KernelContent.Plan.work(baseline).bytes_emitted
	limit = needed - 1
	exact = KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: needed, max_content_streams: 2 }))?
	KernelContent.Plan.work(exact) == KernelContent.Plan.work(baseline) and match KernelContent.Plan.build(tagged, KernelContent.Limits.make({ max_content_bytes: limit, max_content_streams: 2 })) {
		Err(LimitExceeded({ attempted, dimension: ContentBytes, limit: reported })) => attempted == needed and reported == limit
		_ => False
	}
}

## The font selection is emitted by lowering, not baked into prepared run
## bodies: the authored map is the identity on the tagged-visual/3 paths and the
## canonical map renames on the production-visual path, ahead of the same body bytes.
expect {
	run : KernelContent.TextRun
	run = { actual_text_begin: [], body: Str.to_utf8("1 0 0 1 0 0 Tm\n<0001> Tj\n"), close_actual_text: False, font: 2, size: KernelFixture.unit(11000) }
	paint : Scene.TextPaint
	paint = { fill: { channels: Gray(0), space: Color.SpaceId.from_index(0) }, mode: Fill, opacity: 65535, stroke: NoStroke }
	authored = emit_text([], paint, run, AuthoredNames, 512)?
	canonical = emit_text([], paint, run, CanonicalNames({ colors: [0], fonts: [9, 9, 7], images: [], patterns: [], shadings: [] }), 512)?
	expected = |ordinal| Str.to_utf8("/CS1_0 cs\n0 scn\nBT\n0 Tr\n/F1_${ordinal} 11 Tf\n1 0 0 1 0 0 Tm\n<0001> Tj\nET\n")
	authored == expected("2") and canonical == expected("7")
}

## The text transform saves a copy of the preceding path state. A glyph
## stroke must establish its own style inside that saved scope.
expect {
	unit = KernelFixture.unit
	span = |start, length| Semantics.IndexRange.from_start_and_length({ start, length })
	black = { channels: Gray(0), space: Color.SpaceId.from_index(0) }
	white = { channels: Gray(65535), space: Color.SpaceId.from_index(0) }
	stroke = { cap: RoundCap, color: black, dash: Dashed({ lengths: span(0, 2), phase: unit(750) }), join: BevelJoin, miter_limit: unit(1000), width: unit(1000) }
	paint = { fill: white, mode: FillAndStroke, opacity: 65535, stroke: Stroke({ color: black, width: unit(2000) }) }
	scenes = {
		..KernelFixture.scene,
		commands: [
			DrawPath({ path: Scene.PathId.from_index(0), style: { fill: NoFill, stroke: SolidStroke(stroke) } }),
			Transform({ children: span(2, 1), matrix: { a: unit(1000), b: unit(0), c: unit(0), d: unit(1000), e: unit(2000), f: unit(3000) } }),
			DrawText({ paint, run: Text.RunId.from_index(0) }),
		],
		dash_lengths: [unit(1000), unit(2000)],
	}
	text = WithText(KernelContent.TextPlan.make([{ actual_text_begin: [], body: Str.to_utf8("<0001> Tj\n"), close_actual_text: False, font: 0, size: unit(11000) }]))
	expected =
		\\/CS1_0 CS
		\\0 SCN
		\\1 w
		\\1 J
		\\2 j
		\\1 M
		\\[1 2] 0.75 d
		\\0 0 1 1 re
		\\S
		\\q
		\\1 0 0 1 2 3 cm
		\\/CS1_0 cs
		\\1 scn
		\\/CS1_0 CS
		\\0 SCN
		\\2 w
		\\0 J
		\\0 j
		\\10 M
		\\[] 0 d
		\\BT
		\\2 Tr
		\\/F1_0 11 Tf
		\\<0001> Tj
		\\ET
		\\Q
	bytes = Str.to_utf8("${expected}\n")
	emitted = emit_commands([], span(0, 2), scenes.commands, scenes, text, NoForms, AuthoredNames, [], bytes.len())?
	limited = emit_commands([], span(0, 2), scenes.commands, scenes, text, NoForms, AuthoredNames, [], bytes.len() - 1)
	emitted.bytes == bytes and (
		match limited {
			Err(LimitExceeded({ attempted, dimension: ContentBytes, limit })) => attempted == bytes.len() and limit == bytes.len() - 1
			_ => False
		}
	)
}

## A shading paint lowers to its canonical `Sh` name with the bare `sh`
## operator, and a pattern fill to the exact `/Pattern cs` + canonical `Pt`
## `scn` selection ahead of the path and fill operator; both resolve
## through the canonical name maps.
expect {
	scenes = {
		..KernelFixture.scene,
		commands: [
			Clip({ children: Semantics.IndexRange.from_start_and_length({ start: 2, length: 1 }), path: Scene.PathId.from_index(0) }),
			DrawPath({ path: Scene.PathId.from_index(0), style: { fill: PatternFill({ pattern: Scene.PatternId.from_index(1), rule: EvenOdd }), stroke: NoStroke } }),
			PaintShading({ shading: Scene.ShadingId.from_index(0) }),
		],
	}
	naming = CanonicalNames({ colors: [0], fonts: [], images: [], patterns: [7, 3], shadings: [5] })
	emitted = emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }), scenes.commands, scenes, NoText, NoForms, naming, [], 512)?
	expected =
		\\q
		\\0 0 1 1 re
		\\W n
		\\/Sh1_5 sh
		\\Q
		\\/Pattern cs
		\\/Pt1_3 scn
		\\0 0 1 1 re
		\\f*
	rejected = match emit_commands([], Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }), scenes.commands, scenes, NoText, NoForms, AuthoredNames, [], 512) {
		Err(UnsupportedValidatedCommand({ command: 2 })) => True
		_ => False
	}
	emitted.bytes == Str.to_utf8("${expected}\n") and emitted.shading_paints == 1 and emitted.pattern_fills == 1 and rejected
}
