import Search
import star.Target
import star.Model
import star.Solve
import pdf.KernelBuiltInFontInspections
import pdf.KernelBuiltInFonts
import pdf.KernelLatinShape
import pdf.KernelUnicode
import pdf.Text

InterLatinModel :: [].{
	latin_span_target : Target
	latin_span_target = Solve.prove_target(latin_span)

	target : Target
	target = search.target()
}

Piece : [AsciiArrow, KernedPair, LiteralArrow, UnsafeCut]

Expected : { advance : I32, bytes : U64, glyph : U32, kind : Text.ClusterKind, scalars : U64 }

choices : List(Piece)
choices = [AsciiArrow, KernedPair, LiteralArrow, UnsafeCut]

## Each history is a sequence of independently authored pieces separated by
## one space. The fixture model describes the cluster source length without
## reading any provider offsets or Unicode boundary output.
machine : Model.Machine(List(Piece), Piece)
machine = {
	init: [],
	enabled: |pieces| if (pieces.len() < 3) choices else [],
	step: |pieces, piece| pieces.append(piece),
	rules: [
		Model.always("provider preserves the independent cluster partition and advance", has_expected_shape),
		Model.sometimes("a later ligature keeps its nonzero byte offset", |pieces| pieces == [LiteralArrow, AsciiArrow]),
		Model.sometimes("an unsafe legal cut shapes its independent pieces", |pieces| pieces == [UnsafeCut]),
	],
}

search : Search(List(Piece), Piece)
search = { name: "roc-pdf-model-inter-latin", machine, depth: 4 }

## Latin shaping preserves cluster boundaries and advances within the scalar budget.
expect search.coverage() == { states: 85, steps: 84, depth: 3, goals: 2 }

has_expected_shape : List(Piece) -> Bool
has_expected_shape = |pieces| {
	if pieces.is_empty() {
		return True
	}
	text = Str.join_with(pieces.map(spell), " ")
	# The arrow is one scalar encoded in three bytes. The budget applies to
	# source scalars before substitutions, even when -> becomes one glyph.
	count = pieces.fold(
		pieces.len() - 1,
		|sum, piece| sum + match piece {
			AsciiArrow | KernedPair => 2
			LiteralArrow => 1
			UnsafeCut => 4
		},
	)
	analysis = KernelUnicode.analyze(text, KernelUnicode.default_limits) ?? crash "Latin model generated invalid Unicode"
	over = KernelLatinShape.input(text, { analysis, max_run_scalars: count - 1 })
	match over {
		Err(SourceBudget(details)) if details == { scalars: count, limit: count - 1 } => {}
		_ => return False
	}
	font = KernelBuiltInFontInspections.inspection(KernelBuiltInFonts.Slot.from_index(0)) ?? crash "Inter Regular fixture inspection failed"
	plan = KernelLatinShape.prepare(font) ?? crash "Inter Regular fixture planning failed"
	match KernelLatinShape.input(text, { analysis, max_run_scalars: count }) {
		Ok(Eligible(scalars)) if scalars.len() == count => match KernelLatinShape.shape(plan, { inspection: font, scalars, analysis }) {
			Err(_) => False
			Ok(result) => {
				# In Inter Regular, AV on both sides of either arrow also
				# requires isolation. The ligature itself stays intact.
				visits = match pieces {
					[KernedPair, AsciiArrow, KernedPair] | [KernedPair, LiteralArrow, KernedPair] => 2 * count
					_ if pieces.contains(UnsafeCut) => 2 * count
					_ => count
				}
				result.glyphs == expected_glyphs(pieces) and result.scalar_visits == visits
			}
		}
		_ => False
	}
}

## An out-of-policy scalar after the limit still routes to ordinary coverage.
expect {
	text = "ABé"
	analysis = KernelUnicode.analyze(text, KernelUnicode.default_limits)?
	match KernelLatinShape.input(text, { analysis, max_run_scalars: 1 }) {
		Ok(OutsidePolicy) => True
		_ => False
	}
}

spell : Piece -> Str
spell = |piece| match piece {
	AsciiArrow => "->"
	KernedPair => "AV"
	LiteralArrow => "→"
	UnsafeCut => "a->b"
}

expected_piece : Piece -> List(Expected)
expected_piece = |piece| match piece {
	AsciiArrow => [{ advance: 1954, bytes: 2, glyph: 1805, kind: Ligature, scalars: 2 }]
	KernedPair => [
		{ advance: 1273, bytes: 1, glyph: 2, kind: OneToOne, scalars: 1 },
		{ advance: 1413, bytes: 1, glyph: 456, kind: OneToOne, scalars: 1 },
	]
	LiteralArrow => [{ advance: 1954, bytes: 3, glyph: 1805, kind: OneToOne, scalars: 1 }]
	UnsafeCut => [
		{ advance: 1150, bytes: 1, glyph: 507, kind: OneToOne, scalars: 1 },
		{ advance: 942, bytes: 1, glyph: 1459, kind: OneToOne, scalars: 1 },
		{ advance: 1355, bytes: 1, glyph: 1517, kind: OneToOne, scalars: 1 },
		{ advance: 1254, bytes: 1, glyph: 578, kind: OneToOne, scalars: 1 },
	]
}

expected_glyphs : List(Piece) -> List(KernelLatinShape.Glyph)
expected_glyphs = |pieces| {
	var $expected = []
	var $first = True
	for piece in pieces {
		if !$first {
			$expected = $expected.append({ advance: 576, bytes: 1, glyph: 1777, kind: OneToOne, scalars: 1 })
		}
		for glyph in expected_piece(piece) {
			$expected = $expected.append(glyph)
		}
		$first = False
	}
	var $byte = 0
	var $scalar = 0
	var $result = []
	for glyph in $expected {
		end_byte = $byte + glyph.bytes
		end_scalar = $scalar + glyph.scalars
		$result = $result.append({
			advance: glyph.advance,
			id: glyph.glyph,
			kind: glyph.kind,
			offset: 0,
			range: { byte_end: end_byte, byte_start: $byte, scalar_end: end_scalar, scalar_start: $scalar },
		})
		$byte = end_byte
		$scalar = end_scalar
	}
	$result
}

## The checked endpoints consumed by the glyph and cluster adapters define
## a compact length. Ordered endpoints give a non-underflowing difference
## that reconstructs the endpoint when added to the start.
latin_span : Solve.ProofTarget({ start : Solve.Uint, end : Solve.Uint })
latin_span = {
	name: "roc-pdf-solve-latin-span",
	variable_names: ["start", "end"],
	vars: { start: Solve.u64, end: Solve.u64 }.Solve,
	claim: |{ start, end }| {
		length = KernelLatinShape.span_length({ start, end })
		ordered = start.lte(end)
		Solve.all([
			ordered.iff(end.minus_overflows(start).not()),
			Solve.any([ordered.not(), start.plus_wrap(length).eq(end)]),
		])
	},
	budget: 5000,
}

## Ordered endpoints yield a length that recovers the end from the start.
expect Solve.prove_within(latin_span.vars, latin_span.claim, latin_span.budget) == Ok(Proved)
