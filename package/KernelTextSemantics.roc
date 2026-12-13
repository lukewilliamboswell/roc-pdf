import KernelSemantics
import KernelSpan
import Semantics
import unicode.ByteRange
import unicode.Scalar

KernelTextSemantics :: [].{
	Dimension : [TextProperties, TextPropertyBytes, TextSourceBytes, TextSourceScalars, TextSources]
	Error : [
		ArithmeticOverflow,
		DuplicateTextPropertyOwnership({ property : U64 }),
		LimitExceeded({ attempted : U64, dimension : Dimension, limit : U64 }),
		OrphanTextProperty({ property : U64 }),
		Semantic(KernelSemantics.Error),
		TextPropertySpanOutOfRange({ available : U64, length : U64, owner : U64, start : U64 }),
	]

	Limits :: {
		max_text_properties : U64,
		max_text_property_bytes : U64,
		max_text_source_bytes : U64,
		max_text_source_scalars : U64,
		max_text_sources : U64,
	}.{
		make : {
			max_text_properties : U64,
			max_text_property_bytes : U64,
			max_text_source_bytes : U64,
			max_text_source_scalars : U64,
			max_text_sources : U64,
		} -> Limits
		make = |limits| Limits.(limits)
	}

	Work : {
		property_bytes : U64,
		property_visits : U64,
		source_bytes : U64,
		source_scalars : U64,
		source_visits : U64,
	}

	Plan :: { semantics : KernelSemantics.Plan, source_facts : List(KernelSemantics.TextSourceFact), work : Work }.{
		build : Semantics.Store, U64, U64, KernelSemantics.Limits, Limits -> Try(Plan, Error)
		build = |store, page_count, content_stream_count, semantic_limits, limits| build_plan(store, page_count, content_stream_count, semantic_limits, limits, False)

		## The navigation-enabled variant accepts Link roles and, after
		## layout, annotation spine occurrences; source-fact preparation is
		## identical.
		build_navigation : Semantics.Store, U64, U64, KernelSemantics.Limits, Limits -> Try(Plan, Error)
		build_navigation = |store, page_count, content_stream_count, semantic_limits, limits| build_plan(store, page_count, content_stream_count, semantic_limits, limits, True)

		## Layout attaches final fragments after source validation. Reuse the
		## exact scalar/byte facts produced by `build`; do not rescan source text.
		attach_fragments : Plan, List(Semantics.LayoutFragment), U64, U64, KernelSemantics.Limits -> Try(Plan, Error)
		attach_fragments = |plan, fragments, page_count, content_stream_count, semantic_limits| attach_fragment_plan(plan, fragments, page_count, content_stream_count, semantic_limits)

		## The post-layout navigation attach: fragments join together with the
		## patched content spine, nodes, and annotation records the navigation
		## stage derived from pagination, and the store revalidates on the
		## navigation path. Source facts are reused exactly.
		attach_fragments_navigation : Plan, { annotations : List(Semantics.Annotation), content_spine : List(Semantics.ContentSpineItem), nodes : List(Semantics.Node) }, List(Semantics.LayoutFragment), U64, U64, KernelSemantics.Limits -> Try(Plan, Error)
		attach_fragments_navigation = |plan, patch, fragments, page_count, content_stream_count, semantic_limits| attach_fragment_navigation_plan(plan, patch, fragments, page_count, content_stream_count, semantic_limits)

		## Append artifact text sources (page furniture resolved after
		## pagination) to the dense Unicode store with their exact facts.
		## They belong to no occurrence and no structure element; only
		## artifact runs index them. Earlier sources and facts are unchanged.
		attach_artifact_sources : Plan, List(Str), Limits -> Try(Plan, Error)
		attach_artifact_sources = |plan, sources, limits| attach_artifact_plan(plan, sources, limits)

		## Direction is a semantic attribute of an authored block. Reuse its
		## validated source facts while attaching the analysis stage's modes.
		with_writing_modes : Plan, List(Bool), KernelSemantics.Limits -> Try(Plan, Error)
		with_writing_modes = |plan, rtl_nodes, semantic_limits| attach_writing_modes(plan, rtl_nodes, semantic_limits)

		semantics : Plan -> KernelSemantics.Plan
		semantics = |plan| plan.semantics

		source_facts : Plan -> List(KernelSemantics.TextSourceFact)
		source_facts = |plan| plan.source_facts

		work : Plan -> Work
		work = |plan| plan.work
	}
}

Prepared := {
	property_bytes : U64,
	property_visits : U64,
	source_bytes : U64,
	source_facts : List(KernelSemantics.TextSourceFact),
	source_scalars : U64,
	source_visits : U64,
}

build_plan : Semantics.Store, U64, U64, KernelSemantics.Limits, KernelTextSemantics.Limits, Bool -> Try(KernelTextSemantics.Plan, KernelTextSemantics.Error)
build_plan = |store, page_count, content_stream_count, semantic_limits, limits, navigation| {
	prepared = prepare(store, limits)?
	semantics = (
		if navigation {
			KernelSemantics.Plan.build_text_navigation(store, prepared.source_facts, page_count, content_stream_count, semantic_limits)
		} else {
			KernelSemantics.Plan.build_text_validated(store, prepared.source_facts, page_count, content_stream_count, semantic_limits)
		}
	) ? Semantic
	Ok(
		KernelTextSemantics.Plan.{
			semantics,
			source_facts: prepared.source_facts,
			work: {
				property_bytes: prepared.property_bytes,
				property_visits: prepared.property_visits,
				source_bytes: prepared.source_bytes,
				source_scalars: prepared.source_scalars,
				source_visits: prepared.source_visits,
			},
		},
	)
}

attach_fragment_plan : KernelTextSemantics.Plan, List(Semantics.LayoutFragment), U64, U64, KernelSemantics.Limits -> Try(KernelTextSemantics.Plan, KernelTextSemantics.Error)
attach_fragment_plan = |plan, fragments, page_count, content_stream_count, semantic_limits| {
	preliminary = KernelSemantics.Plan.store(plan.semantics)
	store = { ..preliminary, fragments, occurrence_fragments: [] }
	semantics = KernelSemantics.Plan.build_text_validated(store, plan.source_facts, page_count, content_stream_count, semantic_limits) ? Semantic
	Ok(KernelTextSemantics.Plan.{ semantics, source_facts: plan.source_facts, work: plan.work })
}

attach_fragment_navigation_plan : KernelTextSemantics.Plan, { annotations : List(Semantics.Annotation), content_spine : List(Semantics.ContentSpineItem), nodes : List(Semantics.Node) }, List(Semantics.LayoutFragment), U64, U64, KernelSemantics.Limits -> Try(KernelTextSemantics.Plan, KernelTextSemantics.Error)
attach_fragment_navigation_plan = |plan, patch, fragments, page_count, content_stream_count, semantic_limits| {
	preliminary = KernelSemantics.Plan.store(plan.semantics)
	store = { ..preliminary, annotations: patch.annotations, content_spine: patch.content_spine, fragments, nodes: patch.nodes, occurrence_fragments: [] }
	semantics = KernelSemantics.Plan.build_text_navigation(store, plan.source_facts, page_count, content_stream_count, semantic_limits) ? Semantic
	Ok(KernelTextSemantics.Plan.{ semantics, source_facts: plan.source_facts, work: plan.work })
}

attach_writing_modes : KernelTextSemantics.Plan, List(Bool), KernelSemantics.Limits -> Try(KernelTextSemantics.Plan, KernelTextSemantics.Error)
attach_writing_modes = |plan, rtl_nodes, limits| {
	preliminary = KernelSemantics.Plan.store(plan.semantics)
	var $count = 0
	for rtl in rtl_nodes {
		if rtl {
			$count = $count + 1
		}
	}
	if $count == 0 {
		return Ok(plan)
	}
	total = checked_add(preliminary.attributes.len(), $count)?
	max_attributes = KernelSemantics.Limits.attribute_limit(limits)
	if total > max_attributes {
		return Err(Semantic(LimitExceeded({ attempted: total, dimension: Attributes, limit: max_attributes })))
	}
	writing_mode = { applicability: AllRoles, name: Standard("WritingMode"), owner: Layout, value: Name("RlTb") }
	var $attributes = List.with_capacity(total)
	var $nodes = List.with_capacity(preliminary.nodes.len())
	for node in preliminary.nodes {
		start = $attributes.len()
		var $attribute = node.attributes.start()
		end = $attribute + node.attributes.length()
		while $attribute < end {
			$attributes = $attributes.append(list_at(preliminary.attributes, $attribute))
			$attribute = $attribute + 1
		}
		if list_at(rtl_nodes, node.id.index()) {
			$attributes = $attributes.append(writing_mode)
		}
		stored = { ..node, attributes: Semantics.IndexRange.from_start_and_length({ start, length: $attributes.len() - start }) }
		$nodes = $nodes.append(stored)
	}
	var $artifacts = List.with_capacity(preliminary.contextual_artifacts.len())
	for artifact in preliminary.contextual_artifacts {
		start = $attributes.len()
		var $attribute = artifact.attributes.start()
		end = $attribute + artifact.attributes.length()
		while $attribute < end {
			$attributes = $attributes.append(list_at(preliminary.attributes, $attribute))
			$attribute = $attribute + 1
		}
		stored = { ..artifact, attributes: Semantics.IndexRange.from_start_and_length({ start, length: $attributes.len() - start }) }
		$artifacts = $artifacts.append(stored)
	}
	store = { ..preliminary, attributes: $attributes, contextual_artifacts: $artifacts, nodes: $nodes }
	semantics = KernelSemantics.Plan.build_text_navigation(store, plan.source_facts, 0, 0, limits) ? Semantic
	Ok(KernelTextSemantics.Plan.{ semantics, source_facts: plan.source_facts, work: plan.work })
}

attach_artifact_plan : KernelTextSemantics.Plan, List(Str), KernelTextSemantics.Limits -> Try(KernelTextSemantics.Plan, KernelTextSemantics.Error)
attach_artifact_plan = |plan, sources, limits| {
	store = KernelSemantics.Plan.store(plan.semantics)
	total = checked_add(store.text_sources.len(), sources.len())?
	check_limit(total, limits.max_text_sources, TextSources)?
	var $text_sources = List.with_capacity(total)
	for existing in store.text_sources {
		$text_sources = $text_sources.append(existing)
	}
	var $facts = List.with_capacity(total)
	for fact in plan.source_facts {
		$facts = $facts.append(fact)
	}
	var $bytes = plan.work.source_bytes
	var $scalar_total = plan.work.source_scalars
	for source in sources {
		byte_count = source.count_utf8_bytes()
		$bytes = checked_add($bytes, byte_count)?
		check_limit($bytes, limits.max_text_source_bytes, TextSourceBytes)?

		## A source has at most one scalar per byte, so its offsets never regrow.
		var $offsets = List.with_capacity(byte_count + 1).append(0)
		var $scalars = 0
		for located in Scalar.iter(source) {
			$scalars = checked_add($scalars, 1)?
			$offsets = $offsets.append(ByteRange.end(located.byte_range))
		}
		$scalar_total = checked_add($scalar_total, $scalars)?
		check_limit($scalar_total, limits.max_text_source_scalars, TextSourceScalars)?
		$facts = $facts.append({ byte_count, scalar_byte_offsets: $offsets, scalar_count: $scalars })
		$text_sources = $text_sources.append({ unicode: source })
	}
	semantics = KernelSemantics.Plan.with_text_sources(plan.semantics, $text_sources)
	Ok(KernelTextSemantics.Plan.{ semantics, source_facts: $facts, work: { ..plan.work, source_bytes: $bytes, source_scalars: $scalar_total, source_visits: total } })
}

prepare : Semantics.Store, KernelTextSemantics.Limits -> Try(Prepared, KernelTextSemantics.Error)
prepare = |store, limits| {
	check_limit(store.text_sources.len(), limits.max_text_sources, TextSources)?
	check_limit(store.text_properties.len(), limits.max_text_properties, TextProperties)?
	var $facts = List.with_capacity(store.text_sources.len())
	var $source_bytes = 0
	var $source_scalars = 0
	var $source_index = 0
	while $source_index < store.text_sources.len() {
		source = list_at(store.text_sources, $source_index).unicode
		byte_count = source.count_utf8_bytes()
		$source_bytes = checked_add($source_bytes, byte_count)?
		check_limit($source_bytes, limits.max_text_source_bytes, TextSourceBytes)?
		var $offsets = List.with_capacity(byte_count + 1).append(0)
		var $scalars = 0
		for located in Scalar.iter(source) {
			$scalars = checked_add($scalars, 1)?
			attempted = checked_add($source_scalars, $scalars)?
			check_limit(attempted, limits.max_text_source_scalars, TextSourceScalars)?
			$offsets = $offsets.append(ByteRange.end(located.byte_range))
		}
		$source_scalars = checked_add($source_scalars, $scalars)?
		$facts = $facts.append({ byte_count, scalar_byte_offsets: $offsets, scalar_count: $scalars })
		$source_index = $source_index + 1
	}
	properties = validate_property_ownership(store, limits.max_text_property_bytes)?
	Ok({
		property_bytes: properties.bytes,
		property_visits: properties.visits,
		source_bytes: $source_bytes,
		source_facts: $facts,
		source_scalars: $source_scalars,
		source_visits: store.text_sources.len(),
	})
}

validate_property_ownership : Semantics.Store, U64 -> Try({ bytes : U64, visits : U64 }, KernelTextSemantics.Error)
validate_property_ownership = |store, byte_limit| {
	var $owners = List.repeat(0, store.text_properties.len())
	var $bytes = 0
	var $visits = 0
	var $node_index = 0
	while $node_index < store.nodes.len() {
		range = list_at(store.nodes, $node_index).text_properties
		if range.length() == 0 {
			if range.start() > store.text_properties.len() {
				return Err(TextPropertySpanOutOfRange({ available: store.text_properties.len(), length: 0, owner: $node_index, start: range.start() }))
			}
		} else {
			marked = mark_property_range(range, $node_index, $owners, store.text_properties, $bytes, byte_limit)?
			$owners = marked.owners
			$bytes = marked.bytes
			$visits = checked_add($visits, marked.visits)?
		}
		$node_index = $node_index + 1
	}
	var $occurrence_index = 0
	while $occurrence_index < store.occurrences.len() {
		range = list_at(store.occurrences, $occurrence_index).text_properties
		if store.nodes.len() > U64.highest - $occurrence_index {
			return Err(ArithmeticOverflow)
		}
		owner = store.nodes.len() + $occurrence_index
		if range.length() == 0 {
			if range.start() > store.text_properties.len() {
				return Err(TextPropertySpanOutOfRange({ available: store.text_properties.len(), length: 0, owner, start: range.start() }))
			}
		} else {
			marked = mark_property_range(range, owner, $owners, store.text_properties, $bytes, byte_limit)?
			$owners = marked.owners
			$bytes = marked.bytes
			$visits = checked_add($visits, marked.visits)?
		}
		$occurrence_index = $occurrence_index + 1
	}
	var $index = 0
	while $index < $owners.len() {
		if list_at($owners, $index) == 0 {
			return Err(OrphanTextProperty({ property: $index }))
		}
		$index = $index + 1
	}
	Ok({ bytes: $bytes, visits: $visits })
}

mark_property_range : Semantics.IndexRange, U64, List(U8), List(Semantics.TextProperty), U64, U64 -> Try({ bytes : U64, owners : List(U8), visits : U64 }, KernelTextSemantics.Error)
mark_property_range = |range, owner, owners, properties, used_bytes, byte_limit| {
	start = range.start()
	length = range.length()
	available = properties.len()
	end = match KernelSpan.end_within(start, length, available) {
		Ok(ending) => ending
		Err(Outside) => return Err(TextPropertySpanOutOfRange({ available, length, owner, start }))
	}
	var $owners = owners
	var $bytes = used_bytes
	var $index = start
	while $index < end {
		if list_at($owners, $index) != 0 {
			return Err(DuplicateTextPropertyOwnership({ property: $index }))
		}
		$owners = list_set($owners, $index, 1)
		$bytes = checked_add($bytes, text_property_bytes(list_at(properties, $index)))?
		check_limit($bytes, byte_limit, TextPropertyBytes)?
		$index = $index + 1
	}
	Ok({ bytes: $bytes, owners: $owners, visits: length })
}

text_property_bytes : Semantics.TextProperty -> U64
text_property_bytes = |property| match property {
	ActualText(value) => value.count_utf8_bytes()
	AlternativeText(value) => value.count_utf8_bytes()
	ExpandedText(value) => value.count_utf8_bytes()
	Phoneme(value) => value.count_utf8_bytes()
	PhoneticAlphabet(value) => value.count_utf8_bytes()
	ReplacementText(value) => value.count_utf8_bytes()
	SourceToPresentation({ kind: _, presentation, source: _ }) => presentation.count_utf8_bytes()
}

check_limit : U64, U64, KernelTextSemantics.Dimension -> Try({}, KernelTextSemantics.Error)
check_limit = |attempted, limit, dimension| if (attempted > limit) Err(LimitExceeded({ attempted, dimension, limit })) else Ok({})

checked_add : U64, U64 -> Try(U64, KernelTextSemantics.Error)
checked_add = |left, right| match U64.plus_try(left, right) {
	Ok(value) => Ok(value)
	Err(_) => Err(ArithmeticOverflow)
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => {
		crash "validated text-semantic index escaped"
	}
}

list_set : List(a), U64, a -> List(a)
list_set = |items, index, value| match items.set(index, value) {
	Ok(next) => next
	Err(OutOfBounds) => {
		crash "validated text-semantic update escaped"
	}
}

empty_range : Semantics.IndexRange
empty_range = Semantics.IndexRange.from_start_and_length({ start: 0, length: 0 })

full_range : Semantics.TextRange
full_range = { scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 3 }) }

test_store : Semantics.Store
test_store = {
	annotations: [],
	assertions: [],
	attribute_roles: [],
	attributes: [],
	content_spine: [ChildNode(Semantics.NodeId.from_index(1)), ContentOccurrence(Semantics.OccurrenceId.from_index(0))],
	contextual_artifacts: [],
	document_root: Semantics.NodeId.from_index(0),
	element_identifiers: [],
	fragments: [{ content_stream: Semantics.ContentStreamId.from_index(0), continuation_index: 0, id: Semantics.FragmentId.from_index(0), occurrence: Semantics.OccurrenceId.from_index(0), page: Semantics.PageId.from_index(0), source_range: UnicodeRange(full_range) }],
	mathml_subtrees: [],
	namespaces: [{ id: Semantics.NamespaceId.from_index(0), kind: Pdf20, uri: "http://iso.org/pdf2/ssn" }],
	nodes: [
		{ attributes: empty_range, content: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), element_identifier: NoElementIdentifier, id: Semantics.NodeId.from_index(0), language: Inherited, parent: DocumentRoot, role: { local_name: "Document", namespace: Semantics.NamespaceId.from_index(0) }, structure_element: Semantics.StructureElementId.from_index(0), text_properties: empty_range },
		{ attributes: empty_range, content: Semantics.IndexRange.from_start_and_length({ start: 1, length: 1 }), element_identifier: NoElementIdentifier, id: Semantics.NodeId.from_index(1), language: Inherited, parent: ParentNode(Semantics.NodeId.from_index(0)), role: { local_name: "P", namespace: Semantics.NamespaceId.from_index(0) }, structure_element: Semantics.StructureElementId.from_index(1), text_properties: empty_range },
	],
	non_text_sources: [],
	occurrence_fragments: [],
	occurrences: [{ fragments: empty_range, id: Semantics.OccurrenceId.from_index(0), language: Inherited, source: Text(Semantics.TextSourceId.from_index(0), UnicodeRange(full_range)), text_properties: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) }],
	relationships: [],
	role_mappings: [],
	text_properties: [ActualText("é")],
	text_sources: [{ unicode: "éA" }],
}

test_semantic_limits : KernelSemantics.Limits
test_semantic_limits = KernelSemantics.Limits.make({ max_attributes: 0, max_content_spine: 2, max_fragments: 1, max_namespaces: 1, max_nodes: 2, max_occurrences: 1, max_semantic_depth: 2 })

text_limits : KernelTextSemantics.Limits
text_limits = KernelTextSemantics.Limits.make({ max_text_properties: 1, max_text_property_bytes: 2, max_text_source_bytes: 3, max_text_source_scalars: 2, max_text_sources: 1 })

## text-layout text semantics retain exact scalar-to-byte boundaries and bounded work.
expect {
	plan = KernelTextSemantics.Plan.build(test_store, 1, 1, test_semantic_limits, text_limits)?
	fact = list_at(KernelTextSemantics.Plan.source_facts(plan), 0)
	work = KernelTextSemantics.Plan.work(plan)
	fact.byte_count == 3 and fact.scalar_count == 2 and fact.scalar_byte_offsets == [0, 2, 3] and work.source_bytes == 3 and work.source_scalars == 2 and work.property_visits == 1 and work.property_bytes == 2
}

## tagged-visual cannot silently accept a text semantic store.
expect match KernelSemantics.Plan.build(test_store, 1, 1, test_semantic_limits) {
	Err(UnsupportedStoreContent) => True
	_ => False
}

## Scalar and UTF-8 occurrence coordinates must name the same boundaries.
expect {
	occurrence = list_at(test_store.occurrences, 0)
	bad_range = { ..full_range, utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 2 }) }
	bad = { ..test_store, occurrences: [{ ..occurrence, source: Text(Semantics.TextSourceId.from_index(0), UnicodeRange(bad_range)) }] }
	match KernelTextSemantics.Plan.build(bad, 1, 1, test_semantic_limits, text_limits) {
		Err(Semantic(UnsupportedTextOccurrence({ occurrence: 0 }))) => True
		_ => False
	}
}

## Fragment text coordinates are validated against their occurrence and source.
expect {
	fragment = list_at(test_store.fragments, 0)
	bad_range = { scalars: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }), utf8_bytes: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) }
	bad = { ..test_store, fragments: [{ ..fragment, source_range: UnicodeRange(bad_range) }] }
	match KernelTextSemantics.Plan.build(bad, 1, 1, test_semantic_limits, text_limits) {
		Err(Semantic(FragmentRangeOutsideOccurrence({ fragment: 0 }))) => True
		_ => False
	}
}

## Text-property ownership stays unique across nodes and occurrences.
expect {
	node = list_at(test_store.nodes, 0)
	bad = { ..test_store, nodes: list_set(test_store.nodes, 0, { ..node, text_properties: Semantics.IndexRange.from_start_and_length({ start: 0, length: 1 }) }) }
	match KernelTextSemantics.Plan.build(bad, 1, 1, test_semantic_limits, text_limits) {
		Err(DuplicateTextPropertyOwnership({ property: 0 })) => True
		_ => False
	}
}

## Cumulative Unicode work is rejected at the exact configured limit.
expect {
	too_small = KernelTextSemantics.Limits.make({ max_text_properties: 1, max_text_property_bytes: 2, max_text_source_bytes: 3, max_text_source_scalars: 1, max_text_sources: 1 })
	match KernelTextSemantics.Plan.build(test_store, 1, 1, test_semantic_limits, too_small) {
		Err(LimitExceeded({ attempted: 2, dimension: TextSourceScalars, limit: 1 })) => True
		_ => False
	}
}

## Empty property ranges still validate their cursor without allocating a
## per-owner marking result.
expect {
	node = list_at(test_store.nodes, 0)
	bad = { ..test_store, nodes: list_set(test_store.nodes, 0, { ..node, text_properties: Semantics.IndexRange.from_start_and_length({ start: 2, length: 0 }) }) }
	match KernelTextSemantics.Plan.build(bad, 1, 1, test_semantic_limits, text_limits) {
		Err(TextPropertySpanOutOfRange({ available: 1, length: 0, owner: 0, start: 2 })) => True
		_ => False
	}
}
