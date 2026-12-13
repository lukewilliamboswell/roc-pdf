import Search
import star.Target
import star.Model
import pdf.Document

DocumentBuilderModel :: [].{
	target : Target
	target = search.target()
}

Action : [
	AddTitle,
	AddHeading,
	AddParagraph,
	AddParagraphs,
	AddEmptyParagraphs,
	AddBullets,
	AddEmptyBullets,
	AddUriLink,
	AddInternalLink,
	AddDestinationHeading(U8),
	AddDestinationParagraph,
]

Kind : [
	Title,
	Heading(U8),
	Paragraph,
	Bullet({ item : U64, list : U64 }),
	Link(Str),
	InternalLink(Str),
	DestinationHeading({ level : U8, name : Str }),
	DestinationParagraph(Str),
	Other,
]

Leaf : { kind : Kind, parent : U64, text : Str }

Reference : { empty_lists : List(U64), leaves : List(Leaf), authored : U64, sources : U64, next_list : U64 }

metadata = { language: "en-AU", title: "Builder model" }

choices : List(Action)
choices = [
	AddTitle,
	AddHeading,
	AddParagraph,
	AddParagraphs,
	AddEmptyParagraphs,
	AddBullets,
	AddEmptyBullets,
	AddUriLink,
	AddInternalLink,
	AddDestinationHeading(1),
	AddDestinationHeading(9),
	AddDestinationHeading(255),
	AddDestinationParagraph,
]

# A complete action trace can rebuild both the opaque builder and the
# independent reference. Every prefix is checked, including the empty one.
machine : Model.Machine(List(Action), Action)
machine = {
	init: [],
	enabled: |history| if (history.len() < 3) choices else [],
	step: |history, action| history.append(action),
	rules: [
		Model.always("normalized leaves preserve order, text, and identity", same_leaves),
		Model.always(
			"compact counts match the authored blocks and strings",
			|history| {
				expected = reference_for(history)
				history.fold(Document.builder(metadata), apply_builder).stats() == { blocks: expected.authored, text_sources: expected.sources }
			},
		),
		Model.sometimes("a paragraph batch precedes bullets", |history| history == [AddParagraphs, AddBullets]),
		Model.sometimes("empty bullets precede a populated list", |history| history == [AddEmptyBullets, AddBullets]),
		Model.sometimes("links and destinations share the string store", |history| history == [AddUriLink, AddInternalLink, AddDestinationHeading(1)]),
	],
}

reference_for : List(Action) -> Reference
reference_for = |history| history.fold({ empty_lists: [], leaves: [], authored: 0, sources: 0, next_list: 0 }, apply_reference)

apply_builder : Document.Builder, Action -> Document.Builder
apply_builder = |builder, action| match action {
	AddTitle => builder.add_title("Title")
	AddHeading => builder.add_heading({ level: 6, text: "Heading" })
	AddParagraph => builder.add_paragraph("Paragraph")
	AddParagraphs => builder.add_paragraphs(["Batch first", "Batch second"])
	AddEmptyParagraphs => builder.add_paragraphs([])
	AddBullets => builder.add_bullets(["Bullet first", "Bullet second"])
	AddEmptyBullets => builder.add_bullets([])
	AddUriLink => builder.add_link({ text: "Link", uri: "https://example.com/model" })
	AddInternalLink => builder.add_internal_link({ text: "Jump", destination: "local" })
	AddDestinationHeading(level) => builder.add_destination_heading({ level, name: "section", text: "Section" })
	AddDestinationParagraph => builder.add_destination_paragraph({ name: "detail", text: "Detail" })
}

apply_reference : Reference, Action -> Reference
apply_reference = |reference, action| match action {
	AddTitle => append_leaf(reference, Title, "Title", 1)
	AddHeading => append_leaf(reference, Heading(6), "Heading", 1)
	AddParagraph => append_leaf(reference, Paragraph, "Paragraph", 1)
	AddParagraphs => append_leaf(append_leaf(reference, Paragraph, "Batch first", 1), Paragraph, "Batch second", 1)
	AddEmptyParagraphs => reference
	AddBullets => {
		list = reference.next_list
		{
			authored: reference.authored + 1,
			empty_lists: reference.empty_lists,
			leaves: reference.leaves.append(leaf(Bullet({ item: 0, list }), "Bullet first")).append(leaf(Bullet({ item: 1, list }), "Bullet second")),
			next_list: list + 1,
			sources: reference.sources + 2,
		}
	}
	AddEmptyBullets => { ..reference, authored: reference.authored + 1, empty_lists: reference.empty_lists.append(reference.authored) }
	AddUriLink => append_leaf(reference, Link("https://example.com/model"), "Link", 2)
	AddInternalLink => append_leaf(reference, InternalLink("local"), "Jump", 2)
	AddDestinationHeading(level) => append_leaf(reference, DestinationHeading({ level, name: "section" }), "Section", 2)
	AddDestinationParagraph => append_leaf(reference, DestinationParagraph("detail"), "Detail", 2)
}

append_leaf : Reference, Kind, Str, U64 -> Reference
append_leaf = |reference, kind, text, sources| {
	..reference,
	authored: reference.authored + 1,
	leaves: reference.leaves.append(leaf(kind, text)),
	sources: reference.sources + sources,
}

leaf : Kind, Str -> Leaf
leaf = |kind, text| { kind, parent: 0, text }

same_leaves : List(Action) -> Bool
same_leaves = |history| {
	normalized = Document.normalize(history.fold(Document.builder(metadata), apply_builder).finish())
	expected = reference_for(history)
	normalized.language == metadata.language and normalized.metadata_title == metadata.title and
		normalized.blocks.map(observe) == expected.leaves and
			normalized.groups.map(|group| group.position) == expected.empty_lists and
				normalized.lists.map(|list| list.items) == List.repeat(0, expected.empty_lists.len())
}

observe : Document.NormalizedBlock -> Leaf
observe = |block| {
	kind = match block.kind {
		Title => Title
		Heading(level) => Heading(level)
		Paragraph => Paragraph
		Bullet(position) => Bullet(position)
		Link({ uri }) => Link(uri)
		InternalLink({ destination }) => InternalLink(destination)
		DestinationHeading(facts) => DestinationHeading(facts)
		DestinationParagraph({ name }) => DestinationParagraph(name)
		_ => Other
	}
	{ kind, parent: block.parent, text: block.text }
}

search : Search(List(Action), Action)
search = { name: "roc-pdf-model-document-builder", machine, depth: 4 }

## Every builder history preserves authored leaf order, identity and compact counts.
expect search.coverage() == { states: 2380, steps: 2379, depth: 3, goals: 3 }
