import star.Target
import star.Solve
import pdf.Font
import pdf.KernelBidiBoundary
import pdf.KernelInternationalLine
import pdf.KernelUnicode
import pdf.Layout
import pdf.Semantics
import pdf.Text

InternationalAdvanceProof :: [].{
	advance_limit_target : Target
	advance_limit_target = Solve.prove_target(advance_limit)

	advance_overflow_target : Target
	advance_overflow_target = Solve.find_target(advance_overflow)
}

## Both increments are representable nonnegative Layout.Unit values.
## Their U64 sum is exact, so an I64 overflow is detected precisely by
## comparing it with the largest representable positioned advance.
advance_limit : Solve.ProofTarget({ used : Solve.Uint, next : Solve.Uint })
advance_limit = {
	name: "roc-pdf-solve-advance-limit",
	variable_names: ["used", "next"],
	vars: { used: Solve.u64, next: Solve.u64 }.Solve,
	claim: |{ used, next }| {
		max = 9223372036854775807
		within = Solve.all([used.lte(max), next.lte(max)])
		sum = used.plus_wrap(next)
		exact = Solve.all([used.plus_overflows(next).not(), next.lte(max - used).iff(sum.lte(max))])
		Solve.any([within.not(), exact])
	},
	budget: 5000,
}

## The remaining advance test detects exactly the sums beyond the signed limit.
expect Solve.prove_within(advance_limit.vars, advance_limit.claim, advance_limit.budget) == Ok(Proved)

advance_overflow : Solve.FindTarget({ used : Solve.Uint, next : Solve.Uint })
advance_overflow = {
	name: "roc-pdf-solve-advance-overflow",
	variable_names: ["used", "next"],
	vars: { used: Solve.u64, next: Solve.u64 }.Solve,
	claim: |{ used, next }| {
		max = 9223372036854775807
		Solve.all([used.lte(max), next.lte(max), used.plus_wrap(next).gt(max)])
	},
	budget: 1000,
	expect_mode: Satisfiable,
}

## Replay the solver witness for advance overflow.
expect match Solve.find_within(advance_overflow.vars, advance_overflow.claim, advance_overflow.budget) {
	Ok(Found({ used: used_model, next: next_model })) => {
		first = used_model.value().to_i64_wrap()
		next = next_model.value().to_i64_wrap()
		match (position({ first, next }), position({ first, next: I64.highest - first })) {
			(Err(ArithmeticOverflow), Ok(accepted)) => accepted.pieces.len() == 1 and accepted.work.glyphs == 2
			_ => False
		}
	}
	_ => False
}

position : { first : I64, next : I64 } -> Try(KernelInternationalLine.Positioned, KernelInternationalLine.Error)
position = |{ first, next }| {
	source = "AB"
	limits = KernelBidiBoundary.Limits.make({ max_scalars: 2, max_clusters: 2, max_visual_order: 2 })
	analysis = KernelUnicode.analyze(source, KernelUnicode.default_limits) ? |_| InvalidStore
	bidi = KernelBidiBoundary.analyze_paragraph(source, analysis, Auto, limits) ? Bidi
	whole = Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 })
	empty = Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 })
	source_range = { scalars: whole, utf8_bytes: whole }
	clusters : List(Text.Cluster)
	clusters = [0, 1].map(
		|index| {
			one = Semantics.IndexRange.from_start_and_length({ start: index, length: 1 })
			{ glyphs: one, kind: OneToOne, source: { scalars: one, utf8_bytes: one } }
		},
	)
	store : Text.Store
	store = {
		clusters,
		glyphs: [first, next].map(
			|x| {
				id: Text.GlyphId.from_raw(1),
				advance_x: Layout.Unit.from_raw(x),
				advance_y: 0,
				offset_x: 0,
				offset_y: 0,
			},
		),
		glyph_indices: [0, 1],
		runs: [
			{
				actual_text: FromOccurrence,
				clusters: whole,
				direction: LeftToRight,
				glyphs: whole,
				id: Text.RunId.from_index(0),
				instance: Font.InstanceId.from_index(0),
				language: Language("en"),
				script: Font.Script.from_iso15924("Latn"),
				size: 11,
				source: source_range,
				substitutions: empty,
				transformations: empty,
				unicode: OccurrenceText(Semantics.OccurrenceId.from_index(0)),
				writing_mode: Horizontal,
			},
		],
		substitutions: [],
		transformations: [],
	}
	owners = KernelInternationalLine.cluster_owners(store)?
	KernelInternationalLine.position(bidi, store, owners, { advance: Layout.Unit.from_raw(I64.highest), clusters: whole, source: source_range }, limits)
}
