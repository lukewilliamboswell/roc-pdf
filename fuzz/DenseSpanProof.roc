import star.Target
import star.Solve
import pdf.KernelScene
import pdf.KernelSpan
import pdf.Layout
import pdf.Semantics

DenseSpanProof :: [].{
	dense_span_target : Target
	dense_span_target = Solve.prove_target(dense_span)

	wrapped_span_target : Target
	wrapped_span_target = Solve.find_target(wrapped_span)
}

## The production predicate accepts exactly the ranges with a representable
## sum inside the store, including empty ranges at the store's end. Solve
## checks all U64 starts, lengths, and store limits. The overflow guard
## protects the independent checked sum from evaluating on invalid inputs.
dense_span : Solve.ProofTarget({ start : Solve.Uint, length : Solve.Uint, available : Solve.Uint })
dense_span = {
	name: "roc-pdf-solve-dense-span",
	variable_names: ["start", "length", "available"],
	vars: { start: Solve.u64, length: Solve.u64, available: Solve.u64 }.Solve,
	claim: |{ start, length, available }| {
		ending = KernelSpan.Arithmetic.wrapped_end(start, length)
		fits = KernelSpan.Arithmetic.fits(start, ending, available, |left, right| left.lte(right), |left, right| Solve.all([left, right]))
		exact = Solve.all([start.plus_overflows(length).not(), (start + length).lte(available)])
		fits.iff(exact)
	},
	budget: 5000,
}

## A span fits exactly when the sum is representable and inside the store.
expect Solve.prove_within(dense_span.vars, dense_span.claim, dense_span.budget) == Ok(Proved)

## Compare the concrete dispatcher and returned endpoint against a wider
## addition, around zero, the top bit, and the U64 overflow boundary.
expect {
	edges = [0.U64, 1, 2, U64.highest // 2, U64.highest // 2 + 1, U64.highest - 1, U64.highest]
	edges.all(
		|start| edges.all(
			|length| edges.all(
				|available| {
					exact_end = start.to_u128() + length.to_u128()
					expected = if exact_end <= available.to_u128() {
						Ok(exact_end.to_u64_wrap())
					} else {
						Err(Outside)
					}
					KernelSpan.end_within(start, length, available) == expected
				},
			),
		),
	)
}

## Find a nonempty span that would pass an end-only check against an empty
## store. Pass the actual solver values to scene planning. If the validator
## accepted the wrapped end, its paint-order walk would do no work and
## the malformed scene would otherwise look like a valid blank page.
wrapped_span : Solve.FindTarget({ start : Solve.Uint, length : Solve.Uint })
wrapped_span = {
	name: "roc-pdf-solve-wrapped-span",
	variable_names: ["start", "length"],
	vars: { start: Solve.u64, length: Solve.u64 }.Solve,
	claim: |{ start, length }| Solve.all([start.neq(0), KernelSpan.Arithmetic.wrapped_end(start, length).eq(0)]),
	budget: 1000,
	expect_mode: Satisfiable,
}

## Replay the solver witness for wrapped span.
expect match Solve.find_within(wrapped_span.vars, wrapped_span.claim, wrapped_span.budget) {
	Ok(Found({ start: witness_start, length: witness_length })) => {
		start = witness_start.value()
		length = witness_length.value()
		match (plan_page_with_paint_range({ start, length }), plan_page_with_paint_range({ start: 0, length: 0 })) {
			(Err(SpanOutOfRange({ available: 0, kind: GroupIndex, owner: 0, start: reported_start, length: reported_length })), Ok(_)) =>
				reported_start == start and reported_length == length
			_ => False
		}
	}
	_ => False
}

plan_page_with_paint_range : { start : U64, length : U64 } -> Try(KernelScene.Plan, KernelScene.Error)
plan_page_with_paint_range = |{ start, length }| {
	box = Layout.rect({ x: 0, y: 0, width: 1, height: 1 })
	KernelScene.Plan.build(
		{
			commands: [],
			dash_lengths: [],
			groups: [],
			page_groups: [],
			pages: [
				{
					boxes: { art: box, bleed: box, crop: box, media: box, trim: box },
					id: Semantics.PageId.from_index(0),
					paint_order: Semantics.IndexRange.from_start_and_length({ start, length }),
					rotation: Rotate0,
				},
			],
			path_segments: [],
			paths: [],
		},
		KernelScene.Resources.make({ color_spaces: 0, images: 0 }),
		KernelScene.Limits.make({ max_commands: 0, max_dash_lengths: 0, max_graphics_depth: 0, max_groups: 0, max_pages: 1, max_path_segments: 0, max_paths: 0 }),
	)
}
