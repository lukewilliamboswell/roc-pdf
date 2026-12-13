import Color
import Image
import Layout
import Semantics
import Text

Scene :: [].{

	## The stable authoring boundary is ownership-neutral. A drawing becomes
	## meaningful only when wrapped in a document Figure, or decorative only
	## when attached through an explicit page-artifact API.
	## Ownership-neutral commands retained by an authoring drawing.
	AuthorCommand : [
		AuthorImage({ image : Image.Source, placement : Layout.Rect }),
		AuthorPath({ path : AuthorPath, style : AuthorPathStyle }),
		AuthorGroup({ kind : AuthorGroupKind, value : U16 }),

		## A text label and the face it is set in, boxed so the command
		## union keeps its size.
		AuthorText(Box({ face : LabelFace, label : Label })),

		## The next `commands` commands (counted after flattening, so nested
		## groups are included) form one group translated by `offset`.
		AuthorTranslate({ commands : U64, offset : Layout.Point }),
	]

	## A single line of text inside a drawing: its Unicode text, the
	## baseline point it is aligned to in drawing-local coordinates, its
	## size, fill color, and how it aligns to that point (`Start` begins
	## there, `Center` centers on it, `End` ends there). A label is shaped
	## in the document's body face, or with `Drawing.text_in` in the face
	## of an inline role, by the same pipeline as body text, never outlined
	## or rasterized, and must lie inside its drawing.
	##
	## Labels in a figure belong to its Figure structure element in drawing
	## order. Provide alternative text that explains the figure and any
	## labels needed to understand it. Labels on a custom block's panel are
	## decoration artifacts. Both kinds have searchable Unicode text.
	##
	## `align` is `Start` and `color` black unless given.
	Label := {
		align : LabelAlign ?? Start,
		color : Color.SourceValue ?? Srgb(Rgb({ blue: 0, green: 0, red: 0 })),
		origin : Layout.Point,
		size : Layout.Unit,
		text : Str,
	}

	LabelAlign : [Center, End, Start]

	## The face a label is set in: the body face, or the face the theme
	## gives an inline role (its `inline` style's `font`), such as a bold
	## face for `Strong`. A role without a face in the theme sets the label in
	## the body face, as it does inline text.
	LabelFace : [BodyFace, RoleFace([Code, Emphasis, Quote, Strong])]

	## Stable group vocabulary reserved for validated drawing composition.
	AuthorGroupKind : [ClipGroup, OpacityGroup, SoftMaskGroup, TransformGroup]

	## Explicit fill and stroke paint for an authored path: no fill and no
	## stroke unless given (a path with neither is rejected when the
	## document is prepared), so `{ fill: AuthorSolidFill(color) }` is a
	## filled path.
	AuthorPathStyle := {
		fill : [AuthorNoFill, AuthorSolidFill(Color.SourceValue)] ?? AuthorNoFill,
		stroke : [AuthorNoStroke, AuthorSolidStroke({ color : Color.SourceValue, width : Layout.Unit })] ?? AuthorNoStroke,
	}

	## Ordered path segments produced by `PathBuilder.finish`.
	AuthorPath : List(PathSegment)

	## An opaque persistent drawing. It acquires semantic or artifact ownership
	## only when attached to a document.
	Drawing :: { commands : List(AuthorCommand) }.{

		## The empty drawing every drawing starts from.
		empty : Drawing
		empty = Drawing.({ commands: [] })

		path : Drawing, { path : AuthorPath, style : AuthorPathStyle } -> Drawing
		path = |Drawing.(state), { path: path_value, style }| Drawing.({ commands: flat_commands(state.commands).append(AuthorPath({ path: path_value, style })) })

		## Place a replayable image source in drawing-local fixed-point geometry.
		## Pixel dimensions remain independent of this authored display rectangle.
		image : Drawing, { image : Image.Source, placement : Layout.Rect } -> Drawing
		image = |Drawing.(state), { image: image_value, placement }| Drawing.({ commands: flat_commands(state.commands).append(AuthorImage({ image: image_value, placement })) })

		## Append another drawing's commands as one group translated by
		## `offset` in this drawing's coordinates. Nested groups stay flat.
		## Facade preparation uses `budgets.max_drawing_group_depth` to bound
		## their depth, with a default of eight.
		group : Drawing, { offset : Layout.Point, drawing : Drawing } -> Drawing
		group = |Drawing.(state), { offset, drawing: Drawing.(child) }| {
			if state.commands.is_empty() {
				groups = outer_group_count(child.commands)
				return Drawing.({ commands: child.commands.append(AuthorTranslate({ commands: groups + 1, offset })) })
			}
			prefix = flat_commands(state.commands).append(AuthorTranslate({ commands: child.commands.len(), offset }))
			Drawing.({ commands: append_drawing_commands(prefix, child.commands, outer_group_count(child.commands)) })
		}

		## Add a text label (see `Label`) in the body face.
		text : Drawing, Label -> Drawing
		text = |Drawing.(state), label| Drawing.({ commands: flat_commands(state.commands).append(AuthorText(Box.box({ face: BodyFace, label }))) })

		## Add a text label in the theme's face for an inline role, such as
		## a chart title in the `Strong` face: `drawing.text_in({ role: Strong,
		## label })`. The label's face joins the document's output fonts even
		## when no body text uses it.
		text_in : Drawing, { role : [Code, Emphasis, Quote, Strong], label : Label } -> Drawing
		text_in = |Drawing.(state), { role, label }| Drawing.({ commands: flat_commands(state.commands).append(AuthorText(Box.box({ face: RoleFace(role), label }))) })

		## Append a solid filled rectangle: `Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 40, height: 2 }), color: ink })`.
		rectangle : Drawing, { bounds : Layout.Rect, color : Color.SourceValue } -> Drawing
		rectangle = |drawing_value, { bounds, color }| {
			path_value = PathBuilder.start.rectangle(bounds).finish()
			drawing_value.path({ path: path_value, style: { fill: AuthorSolidFill(color), stroke: AuthorNoStroke } })
		}

		command_count : Drawing -> U64
		command_count = |Drawing.(state)| state.commands.len()

		## Inspect retained commands during validated preparation.
		commands : Drawing -> List(AuthorCommand)
		commands = |Drawing.(state)| flat_commands(state.commands)
	}

	## Persistent builder for an ordered path in PDF user-space coordinates.
	PathBuilder :: { segments : List(PathSegment) }.{

		## The empty path every path starts from.
		start : PathBuilder
		start = PathBuilder.({ segments: [] })

		move_to : PathBuilder, Layout.Point -> PathBuilder
		move_to = |PathBuilder.(state), point| PathBuilder.({ segments: state.segments.append(MoveTo(point)) })

		line_to : PathBuilder, Layout.Point -> PathBuilder
		line_to = |PathBuilder.(state), point| PathBuilder.({ segments: state.segments.append(LineTo(point)) })

		cubic_to : PathBuilder, { control_1 : Layout.Point, control_2 : Layout.Point, end : Layout.Point } -> PathBuilder
		cubic_to = |PathBuilder.(state), curve| PathBuilder.({ segments: state.segments.append(CubicTo(curve)) })

		rectangle : PathBuilder, Layout.Rect -> PathBuilder
		rectangle = |PathBuilder.(state), bounds| PathBuilder.({ segments: state.segments.append(Rectangle(bounds)) })

		close : PathBuilder -> PathBuilder
		close = |PathBuilder.(state)| PathBuilder.({ segments: state.segments.append(Close) })

		finish : PathBuilder -> AuthorPath
		finish = |PathBuilder.(state)| state.segments
	}

	## Paint a path fill with an explicit source color and no stroke.
	solid_fill : Color.SourceValue -> AuthorPathStyle
	solid_fill = |color| { fill: AuthorSolidFill(color), stroke: AuthorNoStroke }

	## Paint a path stroke with an explicit width and no fill.
	solid_stroke : Color.SourceValue, Layout.Unit -> AuthorPathStyle
	solid_stroke = |color, width| { fill: AuthorNoFill, stroke: AuthorSolidStroke({ color, width }) }

	GroupId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> GroupId
		from_index = |input_index| GroupId.(input_index)

		index : GroupId -> U64
		index = |GroupId.(input_index)| input_index
	}

	PathId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> PathId
		from_index = |input_index| PathId.(input_index)

		index : PathId -> U64
		index = |PathId.(input_index)| input_index
	}

	FormId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> FormId
		from_index = |input_index| FormId.(input_index)

		index : FormId -> U64
		index = |FormId.(input_index)| input_index
	}

	ShadingId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> ShadingId
		from_index = |input_index| ShadingId.(input_index)

		index : ShadingId -> U64
		index = |ShadingId.(input_index)| input_index
	}

	PatternId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> PatternId
		from_index = |input_index| PatternId.(input_index)

		index : PatternId -> U64
		index = |PatternId.(input_index)| input_index
	}

	Matrix : {
		a : Layout.Unit,
		b : Layout.Unit,
		c : Layout.Unit,
		d : Layout.Unit,
		e : Layout.Unit,
		f : Layout.Unit,
	}

	CoordinateOrigin : [BottomLeft]
	CoordinateDirection : [Upward]
	CoordinateModel : {
		origin : CoordinateOrigin,
		transform_coefficient_scale : U64,
		units_per_point : U64,
		y_direction : CoordinateDirection,
	}

	## tagged-visual geometry uses PDF user space: a bottom-left origin, an upward Y
	## axis, 1,000 layout units per point, and matrix coefficients scaled by
	## 1,000. Translation entries use ordinary layout units.
	coordinate_model : CoordinateModel
	coordinate_model = {
		origin: BottomLeft,
		transform_coefficient_scale: 1000,
		units_per_point: Layout.Unit.units_per_point,
		y_direction: Upward,
	}

	Rotation : [Rotate0, Rotate90, Rotate180, Rotate270]
	PageBoxes : {
		art : Layout.Rect,
		bleed : Layout.Rect,
		crop : Layout.Rect,
		media : Layout.Rect,
		trim : Layout.Rect,
	}

	## `RepeatedHeader` repaints a continued table's header rows on a later
	## page: a pagination aid whose content is already part of the logical
	## structure once, at the table's first page.
	PageArtifactKind : [
		Background,
		Decoration,
		Footer,
		Header,
		PageNumber,
		RepeatedHeader,
		Watermark,
	]

	## Contextual Artifact elements are intentionally absent from this union;
	## they live in the semantic content spine, not page-artifact ownership.
	GroupOwner : [
		Fragment(Semantics.FragmentId),
		PageArtifact(PageArtifactKind),
	]

	FillRule : [EvenOdd, Nonzero]
	LineCap : [ButtCap, ProjectingSquareCap, RoundCap]
	LineJoin : [BevelJoin, MiterJoin, RoundJoin]
	DashPattern : [
		Dashed({ lengths : Semantics.IndexRange, phase : Layout.Unit }),
		SolidLine,
	]
	StrokeStyle : {
		cap : LineCap,
		color : Color.Value,
		dash : DashPattern,
		join : LineJoin,
		miter_limit : Layout.Unit,
		width : Layout.Unit,
	}

	## `PatternFill` fills the path with a colored tiling pattern selected as
	## the nonstroking paint. Stroke patterns are not representable: a stroke
	## keeps its solid typed color, so a patterned outline is outside the
	## supported subset by construction.
	PathStyle : {
		fill : [
			NoFill,
			PatternFill({ pattern : PatternId, rule : FillRule }),
			SolidFill({ color : Color.Value, rule : FillRule }),
		],
		stroke : [NoStroke, SolidStroke(StrokeStyle)],
	}

	PathSegment : [
		Close,
		CubicTo({ control_1 : Layout.Point, control_2 : Layout.Point, end : Layout.Point }),
		LineTo(Layout.Point),
		MoveTo(Layout.Point),
		Rectangle(Layout.Rect),
	]
	Path : { id : PathId, segments : Semantics.IndexRange }

	TextRenderingMode : [Fill, FillAndStroke]

	## Fill-and-stroke glyph outlines use a solid line, butt caps, and miter
	## joins with limit 10. The stroke supplies its own color and width.
	TextPaint : {
		fill : Color.Value,
		mode : TextRenderingMode,
		opacity : U16,
		stroke : [NoStroke, Stroke({ color : Color.Value, width : Layout.Unit })],
	}

	## Child ranges point into the same command arena, preserving balanced
	## graphics-state nesting without allocating recursive command values.
	## `PlaceForm` invokes a Form XObject at an explicit placement transform;
	## its ownership is inherited from the containing owned scene group, and a
	## placement inside form content inherits transitively through the
	## outermost page-level placement.
	## `Opacity` applies a constant fill-and-stroke alpha to its children with
	## Normal blending. The effective alpha of a painted element is the product
	## of every enclosing opacity group within its content stream, computed in
	## exact `U16` fixed point (65535 is fully opaque and an exact identity;
	## the identity value normalizes away entirely). An isolated-group form
	## resets that ambient product at its boundary; see `Form`.
	## `SoftMask` applies a per-sample alpha soft mask to its children's
	## painting operations. The mask is the alpha channel of the referenced
	## mask form, which must be an `IsolatedGroup` form rendered against a
	## fully transparent backdrop. Constant alpha and the mask multiply
	## natively (they are independent graphics-state parameters). One stream
	## context supports at most one active mask: nesting a `SoftMask` under
	## another within a stream is rejected, and mask composition is expressed
	## explicitly by masking an isolated-group form whose content applies the
	## inner mask (the group boundary resets the ambient mask; see `Form`).
	## `PaintShading` paints the referenced shading across the current clip
	## region with the `sh` operator. The shading's geometry is expressed in
	## the user space active at the paint site, so authors bound the painted
	## area with an enclosing `Clip` and position it with `Transform`.
	Command : [
		Clip({ children : Semantics.IndexRange, path : PathId }),
		DrawImage({ image : Image.Id, placement : Layout.Rect }),
		DrawPath({ path : PathId, style : PathStyle }),
		DrawText({ paint : TextPaint, run : Text.RunId }),
		Opacity({ children : Semantics.IndexRange, opacity : U16 }),
		PaintShading({ shading : ShadingId }),
		PlaceForm({ form : FormId, transform : Matrix }),
		SoftMask({ children : Semantics.IndexRange, mask : FormId }),
		Transform({ children : Semantics.IndexRange, matrix : Matrix }),
	]

	OwnedGroup : {
		commands : Semantics.IndexRange,
		id : GroupId,
		owner : GroupOwner,
	}

	Page : {
		boxes : PageBoxes,
		id : Semantics.PageId,
		paint_order : Semantics.IndexRange,
		rotation : Rotation,
	}

	## Pages index `page_groups`; groups index roots in `commands`; nested
	## commands index further ranges. Payload resources remain in their own
	## stores and repeated placements carry only scalar IDs.
	Store : {
		commands : List(Command),
		dash_lengths : List(Layout.Unit),
		groups : List(OwnedGroup),
		page_groups : List(GroupId),
		pages : List(Page),
		path_segments : List(PathSegment),
		paths : List(Path),
	}

	## Whether a form is an isolated PDF 2.0 transparency group. An isolated
	## group composites as a unit: constant alpha applied at a placement site
	## multiplies the group's rendered result exactly once, and the ambient
	## constant alpha and soft mask inside the group reset to their identity
	## values (ISO 32000-2, 11.6.6). `NoGroup` forms stay transparent to the
	## graphics state, so their painted elements each compose with the ambient
	## alpha and mask individually. A form referenced as a soft mask must be
	## an isolated group. Knockout groups are not representable.
	FormGroup : [IsolatedGroup, NoGroup]

	## A Form XObject's content is a range into the flat form-command arena;
	## its `/Matrix` is the documented canonical identity because placement
	## transforms are entirely placement-side facts. Paths, dash values, and
	## text runs are shared with the page store; only the command arena is
	## separate so page and form content each keep dense once-each ownership.
	Form : {
		bbox : Layout.Rect,
		commands : Semantics.IndexRange,
		group : FormGroup,
		id : FormId,
	}

	FormStore : {
		commands : List(Command),
		forms : List(Form),
	}

	no_forms : FormStore
	no_forms = { commands: [], forms: [] }

	## One ordered gradient color stop. `offset` is an exact `U16` domain
	## position: 0 is domain 0.0 and 65535 is domain 1.0, with the canonical
	## PDF number derived by the identical fixed-width mapping color channels
	## use. Channel arity must match the owning shading's color space.
	GradientStop : { channels : Color.Channels, offset : U16 }

	## Explicit shading geometry in the user space of the paint site. An
	## axial shading interpolates along the start-to-end axis; a radial
	## shading interpolates between the two circles. Radii must be
	## non-negative; a single zero radius is a supported cone endpoint.
	ShadingGeometry : [
		Axial({ end : Layout.Point, start : Layout.Point }),
		Radial({ end_center : Layout.Point, end_radius : Layout.Unit, start_center : Layout.Point, start_radius : Layout.Unit }),
	]

	## A typed linear or radial gradient. Stops are an exact range into the
	## flat stop list: at least two, strictly increasing offsets, first
	## exactly 0 and last exactly 65535. All stops share the declared color
	## space. `extend_start`/`extend_end` extend the boundary colors beyond
	## the geometry exactly as PDF `/Extend` does. Adjacent equal colors are
	## retained as authored; they are a visually meaningful flat band.
	Shading : {
		extend_end : Bool,
		extend_start : Bool,
		geometry : ShadingGeometry,
		id : ShadingId,
		space : Color.SpaceId,
		stops : Semantics.IndexRange,
	}

	ShadingStore : { shadings : List(Shading), stops : List(GradientStop) }

	no_shadings : ShadingStore
	no_shadings = { shadings: [], stops: [] }

	## A colored tiling pattern cell: an ownership-neutral reusable visual
	## resource. The cell's content is a range into the flat pattern-command
	## arena and may clip, transform, draw solid paths, place alpha-free
	## images, paint shadings, and place text-free, transparency-free forms.
	## Text, transparency, soft masks, and nested pattern invocation are
	## rejected. `matrix` maps pattern space to the default space of the
	## stream that uses the pattern (a placement transform of a consuming
	## form composes on top); the identity matrix is retained and emitted
	## explicitly. `x_step`/`y_step` are the positive tile advances.
	PatternCell : {
		bbox : Layout.Rect,
		commands : Semantics.IndexRange,
		id : PatternId,
		matrix : Matrix,
		x_step : Layout.Unit,
		y_step : Layout.Unit,
	}

	PatternStore : { cells : List(PatternCell), commands : List(Command) }

	no_patterns : PatternStore
	no_patterns = { cells: [], commands: [] }
}

## A translation at the end of a projected list can only span zero
## commands. A positive count at the tail marks that many wrapping
## translations, stored in inside-out order in the same list.
outer_group_count : List(Scene.AuthorCommand) -> U64
outer_group_count = |commands| match commands.last() {
	Ok(AuthorTranslate({ commands: count, .. })) => count
	_ => 0
}

flat_commands : List(Scene.AuthorCommand) -> List(Scene.AuthorCommand)
flat_commands = |commands| {
	groups = outer_group_count(commands)
	if (groups == 0) commands else append_drawing_commands(List.with_capacity(commands.len()), commands, groups)
}

append_drawing_commands : List(Scene.AuthorCommand), List(Scene.AuthorCommand), U64 -> List(Scene.AuthorCommand)
append_drawing_commands = |initial, commands, groups| {
	body_count = commands.len() - groups
	var $commands = initial
	var $end = commands.len()
	while $end > body_count {
		$end = $end - 1
		offset = match commands.get($end) {
			Ok(AuthorTranslate({ offset: translation, .. })) => translation
			_ => crash "drawing wraps must end in translations"
		}
		$commands = $commands.append(AuthorTranslate({ commands: $end, offset }))
	}
	for command in commands.sublist({ start: 0, len: body_count }) {
		$commands = $commands.append(command)
	}
	$commands
}

## Combining drawings preserves command order and count.
expect {
	inner = Layout.point({ x: 1, y: 2 })
	outer = Layout.point({ x: 3, y: 4 })
	third = Layout.point({ x: 5, y: 6 })
	bounds = Layout.rect({ x: 0, y: 0, width: 4, height: 5 })
	marked = Scene.Drawing.empty.rectangle({ bounds, color: "#123456" })
	grouped = Scene.Drawing.empty.group({ offset: inner, drawing: marked })
	combined = Scene.Drawing.empty.group({ offset: outer, drawing: grouped }).group({ offset: third, drawing: grouped })
	empty_group = Scene.Drawing.empty.group({ offset: inner, drawing: Scene.Drawing.empty })
	commands = match combined.commands() {
		[AuthorTranslate(first), AuthorTranslate(second), AuthorPath(_), AuthorTranslate(fourth), AuthorTranslate(fifth), AuthorPath(_)] =>
			first == { commands: 2, offset: outer } and second == { commands: 1, offset: inner } and fourth == { commands: 2, offset: third } and fifth == second
		_ => False
	}
	empty = match empty_group.commands() {
		[AuthorTranslate({ commands: 0, offset })] => offset == inner
		_ => False
	}
	commands and combined.command_count() == 6 and empty
}

## Scene group IDs preserve their dense index.
expect Scene.GroupId.from_index(2).index() == 2

## Path IDs preserve their dense index.
expect Scene.PathId.from_index(4).index() == 4

## The public coordinate model matches the fixed-point layout scale.
expect Scene.coordinate_model.units_per_point == 1000

## Nested public type modules construct opaque scene group IDs directly.
expect Scene.GroupId.from_index(10).index() == 10

## Form IDs preserve their dense index and the empty store carries no forms.
expect Scene.FormId.from_index(3).index() == 3 and Scene.no_forms.forms.len() == 0

## Shading and pattern IDs preserve their dense indices, and the empty paint
## stores carry no resources.
expect Scene.ShadingId.from_index(5).index() == 5 and Scene.PatternId.from_index(7).index() == 7 and Scene.no_shadings.shadings.len() == 0 and Scene.no_patterns.cells.len() == 0
