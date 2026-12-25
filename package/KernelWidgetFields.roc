import KernelSort
import KernelFont
import KernelPdfFont
import KernelSpan
import Layout

## Authored fixed-page field widgets. Each dense field identity relates its
## visible label group to a checked page rectangle and one initial value.
## ISO 32000-2:2020 12.5.6.19 and 12.7.4. Authoring policy independently
## bounds names, labels and the repertoire that the editable face covers.
KernelWidgetFields :: [].{
	InitialText := [Blank, Prefilled(Str)]

	TextFieldProps := {
		id : Str,
		label : Str,
		width : Layout.Unit,
		value : InitialText ?? Blank,
	}

	CheckState := [Checked, Unchecked]

	CheckboxProps := {
		id : Str,
		label : Str,
		state : CheckState ?? Unchecked,
	}

	Input : [TextWidget(TextFieldProps), CheckboxWidget(CheckboxProps)]
	InitialValue : [Text(Str), Checkbox(CheckState)]
	Kind : [TextKind, CheckboxKind]
	Located : { kind : Kind, location : Location }
	EditableResources : [NoEditableFont, WithEditableFont(EditableFont)]

	kind : Input -> Kind
	kind = |input| match input {
		TextWidget(_) => TextKind
		CheckboxWidget(_) => CheckboxKind
	}

	label : Input -> Str
	label = |input| match input {
		TextWidget(field) => field.label
		CheckboxWidget(field) => field.label
	}

	Geometry : { label : Layout.Rect, widget : Layout.Rect }
	Location : { page : U64, placement : U64 }
	Authored : { field : Input, geometry : Geometry, group : U64, location : Location }
	Field : { group : U64, id : Str, label : Str, location : Location, value : InitialValue, widget : Layout.Rect }

	EditableFont : {
		bytes : List(U8),
		name : Str,
		flags : I64,
		metrics : { ascent : I64, bbox : List(I64), cap_height : I64, descent : I64 },
		widths : List(I64),
	}

	## The face for editable text. The whole face goes into the file, because a
	## reader types new characters with it.
	FormFont : [NoFormFont, FormFont(KernelFont.Inspection)]

	Error : [
		FontMissing(Location),
		FontUnsuitable,
		CountLimit({ actual : U64, maximum : U64, has_checkbox : Bool }),
		DuplicateId(Located),
		InvalidId(Located),
		InvalidLabel(Located),
		TextLimit({ attempted : U64, dimension : [Identifier, Label], kind : Kind, limit : U64, location : Location }),
		InvalidValue(Location),
		ValueDoesNotFit({ width : I64, required : I64, location : Location }),
	]

	Plan :: { fields : List(Field), font : EditableResources }.{
		fields : Plan -> List(Field)
		fields = |plan| plan.fields

		font : Plan -> EditableResources
		font = |plan| plan.font
	}

	Budgets := {
		max_field_id_bytes : U64 ?? 64,
		max_field_label_bytes : U64 ?? 256,
		max_fields : U64 ?? 128,
	}.{
		default : Budgets
		default = Budgets.{}
	}

	max_characters : U64
	max_characters = 64

	## A fixed record retains the widget frame and its distinct, visible label
	## frame. Both within-page range checks precede the additions. The widget
	## is 22 pt high and the label has 24 pt of space above a 2 pt gap.
	geometry : Layout.Point, Input, Layout.Size -> [Frames(Geometry), InvalidFrames]
	geometry = |origin, input, page| {
		match input {
			TextWidget(field) => text_frames(origin, field.width, page)
			CheckboxWidget(_) => checkbox_frames(origin, page)
		}
	}

	prepare : List(Authored), FormFont, Budgets -> Try(Plan, Error)
	prepare = |fields, form_font, budgets| {
		max_fields = budgets.max_fields
		if fields.len() > max_fields {
			return Err(CountLimit({ actual: fields.len(), maximum: max_fields, has_checkbox: fields.any(|input| kind(input.field) == CheckboxKind) }))
		}
		font = match fields.find_first(|input| KernelWidgetFields.kind(input.field) == TextKind) {
			Ok(text_field) => match form_font {
				FormFont(inspection) => WithEditableFont(editable_font(inspection)?)
				NoFormFont => return Err(FontMissing(text_field.location))
			}
			Err(_) => NoEditableFont
		}
		var $prepared = List.with_capacity(fields.len())
		for input in fields {
			resolved = validate_field(input, font, budgets)?
			$prepared = $prepared.append(resolved)
		}
		check_unique_ids($prepared)?
		Ok(Plan.{ fields: $prepared, font })
	}
}

text_frames : Layout.Point, Layout.Unit, Layout.Size -> [Frames(KernelWidgetFields.Geometry), InvalidFrames]
text_frames = |origin, width, page| {
	x = origin.x.raw()
	y = origin.y.raw()
	w = width.raw()
	if w < 48000 or w > 1024000 or x < 0 or y < 0 or page.width.raw() < 0 or page.height.raw() < 0
		or !KernelSpan.end_within(x.to_u64_wrap(), w.to_u64_wrap(), page.width.raw().to_u64_wrap()).is_ok()
		or !KernelSpan.end_within(y.to_u64_wrap(), 48000, page.height.raw().to_u64_wrap()).is_ok() {
		return InvalidFrames
	}
	Frames({
		widget: { origin, size: { width, height: 22 } },
		label: { origin: { x: origin.x, y: Layout.Unit.from_raw(y + 24000) }, size: { width, height: 24 } },
	})
}

## The 22-point checkbox is followed by a four-point gap and a 240-point
## wide label. Check the complete horizontal span before offsetting it.
checkbox_frames : Layout.Point, Layout.Size -> [Frames(KernelWidgetFields.Geometry), InvalidFrames]
checkbox_frames = |origin, page| {
	x = origin.x.raw()
	y = origin.y.raw()
	if x < 0 or y < 0 or page.width.raw() < 0 or page.height.raw() < 0
		or !KernelSpan.end_within(x.to_u64_wrap(), 266000, page.width.raw().to_u64_wrap()).is_ok()
		or !KernelSpan.end_within(y.to_u64_wrap(), 24000, page.height.raw().to_u64_wrap()).is_ok() {
		return InvalidFrames
	}
	Frames({
		widget: { origin, size: { width: 22, height: 22 } },
		label: { origin: { x: Layout.Unit.from_raw(x + 26000), y: origin.y }, size: { width: 240, height: 24 } },
	})
}

validate_field : KernelWidgetFields.Authored, KernelWidgetFields.EditableResources, KernelWidgetFields.Budgets -> Try(KernelWidgetFields.Field, KernelWidgetFields.Error)
validate_field = |{ field, geometry, group, location }, font, budgets| {
	{ id, label } = match field {
		TextWidget(props) => { id: props.id, label: props.label }
		CheckboxWidget(props) => { id: props.id, label: props.label }
	}
	kind = KernelWidgetFields.kind(field)
	id_bytes = id.count_utf8_bytes()
	if id_bytes > budgets.max_field_id_bytes {
		return Err(TextLimit({ attempted: id_bytes, dimension: Identifier, kind, limit: budgets.max_field_id_bytes, location }))
	}
	if !valid_id(id) {
		return Err(InvalidId({ kind, location }))
	}
	label_bytes = label.count_utf8_bytes()
	if label_bytes > budgets.max_field_label_bytes {
		return Err(TextLimit({ attempted: label_bytes, dimension: Label, kind, limit: budgets.max_field_label_bytes, location }))
	}
	if label.trim().is_empty() or Str.to_utf8(label).any(|byte| byte < 32 or byte == 127) {
		return Err(InvalidLabel({ kind, location }))
	}
	value = match field {
		CheckboxWidget(props) => Checkbox(props.state)
		TextWidget(props) => {
			widths = match font {
				WithEditableFont(editable) => editable.widths
				NoEditableFont => return Err(FontMissing(location))
			}
			Text(validate_value(props.value, location, geometry.widget.size.width.raw() - 8000, widths)?)
		}
	}
	Ok({ group, id, label, location, value, widget: geometry.widget })
}

validate_value : KernelWidgetFields.InitialText, KernelWidgetFields.Location, I64, List(I64) -> Try(Str, KernelWidgetFields.Error)
validate_value = |initial, location, room, widths| {
	value = match initial {
		Blank => ""
		Prefilled(text) => text
	}
	bytes = Str.to_utf8(value)
	if bytes.len() > KernelWidgetFields.max_characters {
		return Err(InvalidValue(location))
	}
	var $required = 0
	for byte in bytes {
		if byte < 32 or byte > 126 {
			return Err(InvalidValue(location))
		}

		## The simple TrueType font's /Widths are integer thousandths of an
		## em. Ten points per em makes each width 10 millipoints.
		$required = $required + list_at(widths, (byte - 32).to_u64()) * 10
	}
	if $required > room {
		return Err(ValueDoesNotFit({ width: room, required: $required, location }))
	}
	Ok(value)
}

valid_id : Str -> Bool
valid_id = |id| {
	bytes = Str.to_utf8(id)
	if bytes.is_empty() {
		return False
	}
	for byte in bytes {
		if !((byte >= 48 and byte <= 57) or (byte >= 65 and byte <= 90) or (byte >= 97 and byte <= 122) or byte == 45 or byte == 95) {
			return False
		}
	}
	True
}

## Sort only the bounded identities; physical and logical order remain the
## original field order. A collision identifies its later authored input.
check_unique_ids : List(KernelWidgetFields.Field) -> Try({}, KernelWidgetFields.Error)
check_unique_ids = |fields| {
	var $identities = List.with_capacity(fields.len())
	var $order = 0
	for field in fields {
		$identities = $identities.append({ bytes: Str.to_utf8(field.id), location: field.location, order: $order, kind: field_kind(field.value) })
		$order = $order + 1
	}
	sorted = KernelSort.sort_with(
		$identities,
		|left, right| match compare_ids(left.bytes, right.bytes) {
			Same => if (left.order < right.order) Before else if (left.order > right.order) After else Same
			order => order
		},
	)
	var $index = 1
	while $index < sorted.len() {
		current = list_at(sorted, $index)
		if list_at(sorted, $index - 1).bytes == current.bytes {
			return Err(DuplicateId({ kind: current.kind, location: current.location }))
		}
		$index = $index + 1
	}
	Ok({})
}

field_kind : KernelWidgetFields.InitialValue -> KernelWidgetFields.Kind
field_kind = |value| match value {
	Text(_) => TextKind
	Checkbox(_) => CheckboxKind
}

compare_ids : List(U8), List(U8) -> [After, Before, Same]
compare_ids = |left, right| {
	common = U64.min(left.len(), right.len())
	var $index = 0
	while $index < common {
		a = list_at(left, $index)
		b = list_at(right, $index)
		if a != b {
			return if (a < b) Before else After
		}
		$index = $index + 1
	}
	if (left.len() < right.len()) Before else if (left.len() > right.len()) After else Same
}

editable_font : KernelFont.Inspection -> Try(KernelWidgetFields.EditableFont, KernelWidgetFields.Error)
editable_font = |font| {
	## The descriptor of an editable face has an italic angle of zero.
	if font.embedding_rights == PreviewAndPrint or font.style.italic_angle != 0 {
		return Err(FontUnsuitable)
	}
	metrics = font.metrics
	scale = |dimension| {
		upem = metrics.units_per_em.to_i64()
		if dimension < 0 {
			0 - (-dimension * 1000 + upem // 2) // upem
		} else {
			(dimension * 1000 + upem // 2) // upem
		}
	}
	var $widths = List.with_capacity(95)
	var $code = 32
	while $code <= 126 {
		glyph = match KernelFont.glyph_for_scalar(font, $code) {
			None => return Err(FontUnsuitable)
			Some(id) => id
		}
		width = KernelFont.advance_width(font, glyph) ? |_| FontUnsuitable
		$widths = $widths.append(scale(width.to_i64()))
		$code = $code + 1
	}
	Ok({
		bytes: font.bytes,
		flags: KernelPdfFont.source_descriptor(font, { flags: 32, italic_angle: 0, stem_v: 80 }).flags,
		name: Str.from_utf8(KernelFont.postscript_name(font)) ? |_| FontUnsuitable,
		metrics: { ascent: scale(metrics.ascent), bbox: [scale(metrics.x_min), scale(metrics.y_min), scale(metrics.x_max), scale(metrics.y_max)], cap_height: scale(metrics.cap_height), descent: scale(metrics.descent) },
		widths: $widths,
	})
}

list_at : List(a), U64 -> a
list_at = |list, index| list.get(index) ?? crash "validated editable form field index escaped its store"
