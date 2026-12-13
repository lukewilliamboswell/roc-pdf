import Semantics

Layout :: [].{
	Unit :: I64.{
		is_eq : _
		to_hash : _

		## A bare number literal where a `Unit` is expected means points:
		## `size: 12.5` is 12,500 units. The literal is stored exactly, so it
		## may have at most three significant decimal places (`0.0005` is a
		## compile-time error, `12.5000` is not), and it must fit the I64
		## raw range; either violation is rejected at compile time, never
		## rounded or clamped.
		from_numeral : Numeral -> Try(Unit, [InvalidNumeral(Str)])
		from_numeral = |numeral| {
			range_error = InvalidNumeral("a layout unit literal is points and must fit the I64 range of millipoints")
			var $whole = 0.U128
			for digit in numeral.digits_before_pt() {
				if $whole > 1_000_000_000_000_000_000_000 {
					return Err(range_error)
				}
				$whole = $whole * 256 + digit.to_u128()
			}
			var $fraction = 0.U128
			for digit in numeral.digits_after_pt() {
				if $fraction > 1_000_000_000_000_000_000_000_000_000_000_000 {
					return Err(InvalidNumeral("a layout unit literal has too many decimal digits to check exactly"))
				}
				$fraction = $fraction * 256 + digit.to_u128()
			}
			var $places = numeral.digits_after_pt_count()
			while $places > 3 {
				if $fraction % 10 != 0 {
					return Err(InvalidNumeral("a layout unit literal is points in whole thousandths: at most three decimal places"))
				}
				$fraction = $fraction // 10
				$places = $places - 1
			}
			while $places < 3 {
				$fraction = $fraction * 10
				$places = $places + 1
			}
			magnitude = $whole * 1000 + $fraction
			if numeral.is_negative() {
				if magnitude == 9_223_372_036_854_775_808 {
					Ok(Unit.(-9_223_372_036_854_775_808))
				} else if magnitude < 9_223_372_036_854_775_808 {
					Ok(Unit.(0 - magnitude.to_i64_wrap()))
				} else {
					Err(range_error)
				}
			} else if magnitude <= 9_223_372_036_854_775_807 {
				Ok(Unit.(magnitude.to_i64_wrap()))
			} else {
				Err(range_error)
			}
		}

		## One point is exactly 1,000 layout units. The full I64 raw range is valid;
		## arithmetic introduced by later capabilities must report overflow explicitly.
		units_per_point : U64
		units_per_point = 1000

		from_raw : I64 -> Unit
		from_raw = |input_raw| Unit.(input_raw)

		## Convert whole PDF points to the package's fixed-point unit.
		points : I64 -> Unit
		points = |value| Unit.(value * 1000)

		## Construct a unit from the native 1/1000-point scale.
		millipoints : I64 -> Unit
		millipoints = |value| Unit.(value)

		raw : Unit -> I64
		raw = |Unit.(input_raw)| input_raw

		## Units are ordered by their raw value, so `<`, `<=`, `>`, and `>=`
		## compare two units (or a unit and a literal in points, such as
		## `width <= 0`). Ordering is exact and never overflows; `Unit`
		## still has no arithmetic operators.
		is_lt : Unit, Unit -> Bool
		is_lt = |Unit.(a), Unit.(b)| a < b

		is_lte : Unit, Unit -> Bool
		is_lte = |Unit.(a), Unit.(b)| a <= b

		is_gt : Unit, Unit -> Bool
		is_gt = |Unit.(a), Unit.(b)| a > b

		is_gte : Unit, Unit -> Bool
		is_gte = |Unit.(a), Unit.(b)| a >= b
	}

	ComponentId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> ComponentId
		from_index = |input_index| ComponentId.(input_index)

		index : ComponentId -> U64
		index = |ComponentId.(input_index)| input_index
	}

	SourceId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> SourceId
		from_index = |input_index| SourceId.(input_index)

		index : SourceId -> U64
		index = |SourceId.(input_index)| input_index
	}

	ReferenceStateId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> ReferenceStateId
		from_index = |input_index| ReferenceStateId.(input_index)

		index : ReferenceStateId -> U64
		index = |ReferenceStateId.(input_index)| input_index
	}

	StyleId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> StyleId
		from_index = |input_index| StyleId.(input_index)

		index : StyleId -> U64
		index = |StyleId.(input_index)| input_index
	}

	ResourceStateId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> ResourceStateId
		from_index = |input_index| ResourceStateId.(input_index)

		index : ResourceStateId -> U64
		index = |ResourceStateId.(input_index)| input_index
	}

	HyphenationDataId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> HyphenationDataId
		from_index = |input_index| HyphenationDataId.(input_index)

		index : HyphenationDataId -> U64
		index = |HyphenationDataId.(input_index)| input_index
	}

	ReferenceId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> ReferenceId
		from_index = |input_index| ReferenceId.(input_index)

		index : ReferenceId -> U64
		index = |ReferenceId.(input_index)| input_index
	}

	Point : { x : Unit, y : Unit }
	Size : { height : Unit, width : Unit }
	Rect : { origin : Point, size : Size }

	## Construct a point from whole PDF points.
	point : { x : I64, y : I64 } -> Point
	point = |{ x: x_points, y: y_points }| { x: Unit.points(x_points), y: Unit.points(y_points) }

	## Construct a rectangle from whole-point x, y, width, and height values.
	rect : { x : I64, y : I64, width : I64, height : I64 } -> Rect
	rect = |{ x: x_points, y: y_points, width: width_points, height: height_points }| {
		origin: point({ x: x_points, y: y_points }),
		size: { height: Unit.points(height_points), width: Unit.points(width_points) },
	}

	Constraints : {
		available : Size,
		column : U64,
		page : Semantics.PageId,
	}

	## Measurement and hyphenation caches include every fact that can affect
	## their result. Resource state is an interned identity of exact inputs.
	MeasurementKey : {
		constraints : Constraints,
		resources : ResourceStateId,
		source : SourceId,
		style : StyleId,
	}
	HyphenationKey : {
		language : Semantics.Language,
		patterns : HyphenationDataId,
		source : SourceId,
		source_range : Semantics.TextRange,
	}

	Measurement : {
		break_candidates : List(Unit),
		minimum : Size,
		preferred : Size,
		work : Work,
	}

	Work : {
		cache_hits : U64,
		cache_misses : U64,
		candidate_visits : U64,
		comparison_work : U64,
		continuation_steps : U64,
		materialized_fragments : U64,
		reference_visits : U64,
		retained_cache_bytes : U64,
		source_visits : U64,
	}

	## Continuations use scalar cursors and caller-defined compact state. They
	## never contain source suffixes or previously materialized scenes.
	Continuation(state) : {
		component : ComponentId,
		source : SourceId,
		source_cursor : U64,
		state : state,
	}

	Fragment : {
		geometry : Rect,
		occurrence : Semantics.OccurrenceId,
		source_range : Semantics.SourceRange,
	}

	Placement : {
		fragment : Semantics.FragmentId,
		geometry : Rect,
	}

	ReferenceValue : [Counter(I64), Page(Semantics.PageId), Text(Str), TotalPages(U64)]
	ResolvedReference : { id : ReferenceId, value : ReferenceValue }
	ResolvedReferences : {
		entries : List(ResolvedReference),
		state : ReferenceStateId,
	}

	FragmentResult(state) : [
		Complete({ fragment : Fragment, work : Work }),
		Continue({ continuation : Continuation(state), fragment : Fragment, work : Work }),
	]

	## Custom handlers are supplied to layout as a separate value. A document,
	## continuation, and PreparedDocument retain only data, never these functions.
	Handlers(state, err) : {
		fragment : Constraints, Continuation(state) -> Try(FragmentResult(state), err),
		measure : Constraints, SourceId -> Try(Measurement, err),
	}

	Stabilization(state) : [
		BudgetExhausted({ attempted : state, passes : U64, work : U64 }),
		Cycle({ first_seen_pass : U64, repeated : state, repeated_at_pass : U64 }),
		Stable({ passes : U64, state : state, work : U64 }),
	]
}

## The fixed-point scale is exactly 1,000 units per point.
expect Layout.Unit.units_per_point == 1000

## Opaque layout units preserve signed raw values.
expect Layout.Unit.from_raw(-25).raw() == -25

## Units order by their raw value, and a bare literal compares as points.
expect {
	half : Layout.Unit
	half = 0.5
	Layout.Unit.millipoints(499) < half and half <= 0.5 and half > 0 and half >= Layout.Unit.millipoints(500) and !(Layout.Unit.from_raw(-1) >= 0)
}

## Layout component IDs preserve their dense index.
expect Layout.ComponentId.from_index(3).index() == 3

## Reference state IDs preserve their dense index.
expect Layout.ReferenceStateId.from_index(9).index() == 9

## Exact layout cache identities remain compact dense IDs.
expect Layout.ResourceStateId.from_index(11).index() == 11

## Nested public type modules construct opaque layout units directly.
expect Layout.Unit.from_raw(25).raw() == 25

## Nested public type modules construct opaque component IDs directly.
expect Layout.ComponentId.from_index(12).index() == 12

## A bare literal is points, stored exactly in millipoints.
expect {
	size : Layout.Unit
	size = 12.5
	size.raw() == 12500
}

## Interpret fractional layout literals in points at millipoint precision.
expect {
	fine : Layout.Unit
	fine = -0.25
	width : Layout.Unit
	width = 12.5000
	fine.raw() == -250 and width.raw() == 12500 and width == Layout.Unit.millipoints(12500)
}
