app [main!] {
	pdf: "../../package/main.roc",
	pf: platform "../platform/main.roc",
}

import pdf.Color
import pdf.Font
import pdf.Layout
import pdf.Scene
import pdf.Semantics
import pdf.Text

source_range : Semantics.TextRange
source_range = {
	scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }),
	utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 3 }),
}

## Font planning assigns complete grapheme clusters to exact static instances.
expect {
	plan : Font.PlanResult
	plan = Complete({
		face_ranges: [
			{
				clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
				instance: Font.InstanceId.from_index(2),
			},
		],
		work: { coverage_span_visits: 2, face_visits: 1, grapheme_visits: 1 },
	})

	match plan {
		Complete({ face_ranges, work }) => match face_ranges {
			[face] =>
				face.clusters.start() == 0 and face.clusters.length() == 1 and face.instance.index() == 2 and work == { coverage_span_visits: 2, face_visits: 1, grapheme_visits: 1 }
			_ => False
		}
		_ => False
	}
}

## Cluster evidence can explicitly represent many source scalars forming one glyph.
expect {
	cluster : Text.Cluster
	cluster = {
		glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
		kind: ManyToOne,
		source: source_range,
	}

	cluster.kind == ManyToOne and cluster.source.scalars.length() == 2
}

## A shaped run retains occurrence ownership and source-to-glyph evidence by ranges.
expect {
	run : Text.Run
	run = {
		actual_text: FromOccurrence,
		clusters: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
		direction: LeftToRight,
		glyphs: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }),
		id: Text.RunId.from_index(0),
		instance: Font.InstanceId.from_index(2),
		language: Language("en-AU"),
		script: Font.Script.from_iso15924("Latn"),
		size: Layout.Unit.from_raw(11000),
		source: source_range,
		substitutions: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
		transformations: Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 }),
		unicode: OccurrenceText(Semantics.OccurrenceId.from_index(4)),
		writing_mode: Horizontal,
	}

	occurrence_index = match run.unicode {
		OccurrenceText(occurrence) => occurrence.index()
		ArtifactText(_) => 0
	}
	occurrence_index == 4 and run.instance.index() == 2
}

## Text paint admits only the initial visible rendering modes.
expect {
	black : Color.Value
	black = {
		channels: Rgb({ blue: 0, green: 0, red: 0 }),
		space: Color.SpaceId.from_index(0),
	}
	paint : Scene.TextPaint
	paint = {
		fill: black,
		mode: Fill,
		opacity: 65535,
		stroke: NoStroke,
	}

	channels_are_black = match paint.fill.channels {
		Rgb({ blue, green, red }) => blue == 0 and green == 0 and red == 0
		_ => False
	}

	channels_are_black and paint.fill.space.index() == 0 and Layout.Unit.units_per_point == 1000
}

main! : List(Str) => { bytes : List(U8), work : List(U64) }
main! = |_args| { bytes: [], work: [] }
