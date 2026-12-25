import Semantics
import KernelFont

Font :: [].{

	## A family names a member of `Families`. It is an exact selection, never a
	## fallback preference.
	Family : [Sans, Serif, Mono]
	Style : [Regular, Bold, Italic, BoldItalic]
	StyleFace : [Available(FaceId), Unavailable]
	FamilyFaces := { regular : FaceId, bold : StyleFace ?? Unavailable, italic : StyleFace ?? Unavailable, bold_italic : StyleFace ?? Unavailable }.{
		is_eq : _
	}
	FamilySelection : [Named(Family), Registered(FamilyFaces)]
	SourceFace : [ThemeCode, Face(FaceId), Named({ family : Family, style : Style })]
	SourceDefault : [Face(FaceId), Named({ family : Family, style : Style })]

	## The bytes of one font and the facts that validation found in them. A
	## top-level `Asset` is checked when the application is compiled. The
	## application contains only the assets that it names.
	Asset :: KernelFont.Inspection.{

		## Check a font, for example the bytes of `import "x.ttf" as x : List(U8)`
		## or of a file that the application read.
		from_bytes : List(U8), ValidationLimits -> Try(Asset, ResourceError)
		from_bytes = |input, ValidationLimits.(limits)| {
			facts = KernelFont.inspect(input, KernelFont.Limits.make(limits)) ? map_font_error
			Ok(Asset.(facts))
		}

		bytes : Asset -> List(U8)
		bytes = |Asset.(facts)| facts.bytes

		inspection : Asset -> KernelFont.Inspection
		inspection = |Asset.(facts)| facts
	}

	## The faces of one family. A style that is not given is unavailable. No
	## other face is used for it.
	FamilyAssets : { regular ?: Asset, bold ?: Asset, italic ?: Asset, bold_italic ?: Asset }

	## The fonts behind the family names of a theme. Body text and headings use
	## `sans`, inline code and source blocks use `mono`, unless the theme selects
	## other families.
	Families : { sans ?: FamilyAssets, serif ?: FamilyAssets, mono ?: FamilyAssets }

	has_family_asset : Families, { family : Family, style : Style } -> Bool
	has_family_asset = |families, selection| match family_asset(families, selection) {
		Available(_) => True
		Unavailable => False
	}

	family_asset : Families, { family : Family, style : Style } -> [Available(Asset), Unavailable]
	family_asset = |families, { family, style }| {
		selected = match family {
			Sans => families.?sans
			Serif => families.?serif
			Mono => families.?mono
		}
		match selected {
			Err(_) => Unavailable
			Ok(faces) => {
				asset = match style {
					Regular => faces.?regular
					Bold => faces.?bold
					Italic => faces.?italic
					BoldItalic => faces.?bold_italic
				}
				match asset {
					Ok(value) => Available(value)
					Err(_) => Unavailable
				}
			}
		}
	}

	## An unavailable requested style never selects the regular face.
	style_face : FamilyFaces, Style -> StyleFace
	style_face = |faces, style| match style {
		Regular => Available(faces.regular)
		Bold => faces.bold
		Italic => faces.italic
		BoldItalic => faces.bold_italic
	}

	ResourceId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> ResourceId
		from_index = |input_index| ResourceId.(input_index)

		index : ResourceId -> U64
		index = |ResourceId.(input_index)| input_index
	}

	FaceId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> FaceId
		from_index = |input_index| FaceId.(input_index)

		index : FaceId -> U64
		index = |FaceId.(input_index)| input_index
	}

	InstanceId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> InstanceId
		from_index = |input_index| InstanceId.(input_index)

		index : InstanceId -> U64
		index = |InstanceId.(input_index)| input_index
	}

	PolicyId :: U64.{
		is_eq : _
		to_hash : _

		from_index : U64 -> PolicyId
		from_index = |input_index| PolicyId.(input_index)

		index : PolicyId -> U64
		index = |PolicyId.(input_index)| input_index
	}

	Script :: Str.{
		is_eq : _
		to_hash : _

		from_iso15924 : Str -> Script
		from_iso15924 = |value| Script.(value)

		## A quoted literal where a `Script` is expected is an ISO 15924
		## code, checked at compile time: `scripts: ["Latn"]`. Registration
		## accepts exactly the codes this accepts (one uppercase and three
		## lowercase ASCII letters), so a typo such as `"Latin"` or
		## `"latn"` is a compile error rather than an `InvalidScript`
		## registration error. Use `from_iso15924` for a runtime string.
		from_quote : Str -> Try(Script, [BadQuotedBytes(Str)])
		from_quote = |value| if (script_code_valid(value)) Ok(Script.(value)) else Err(BadQuotedBytes("an ISO 15924 script code is one uppercase and three lowercase ASCII letters, such as \"Latn\""))

		to_str : Script -> Str
		to_str = |Script.(value)| value
	}

	ScalarSpan : { first : U32, last : U32 }

	Format : [OpenTypeTrueType]

	EmbeddingRights : [Editable, Installable, PreviewAndPrint, Restricted]

	## These alternatives are capability facts, not fallback levels. Packaged
	## coverage does not imply that the built-in shaper supports the script.
	ShapingProvision : [
		AdvancedRunsRequired,
		BuiltIn,
		PackagedCoverageOnly,
	]

	Resource : {
		bytes : List(U8),
		id : ResourceId,
	}

	## Coverage and script fields are exact ranges into their respective flat
	## store buffers. A validated face never consults a system font registry.
	Face : {
		coverage : Semantics.IndexRange,
		embedding_rights : EmbeddingRights,
		format : Format,
		id : FaceId,
		postscript_name : List(U8),
		provision : ShapingProvision,
		resource : ResourceId,
		scripts : Semantics.IndexRange,
	}

	## contract-definition accepts only static instances. A future variable-font capability
	## can extend InstanceKind without changing face or plan identity.
	InstanceKind : [Static]
	Instance : {
		face : FaceId,
		id : InstanceId,
		kind : InstanceKind,
	}
	InstanceKey : { face : FaceId, kind : InstanceKind }

	Policy : {
		## Ordered exact instances are the complete selection search space.
		id : PolicyId,
		instances : List(InstanceId),
	}

	SourceCluster : {
		## These are the already-segmented scalar facts for exactly one grapheme
		## cluster. Font planning deliberately does not decode UTF-8 or rediscover
		## grapheme boundaries from a later source store.
		scalars : List(U32),

		## Script itemization is an earlier Unicode fact. A cluster does not borrow
		## a neighbouring run's provision merely because it shares one source.
		script : Script,
		source : Semantics.TextRange,
	}

	PlanRequest : {
		clusters : List(SourceCluster),
		language : Semantics.Language,
		policy : PolicyId,
		source : Semantics.TextSourceId,
	}

	## Resource and face identities are exact-byte and exact-face cache keys.
	ParseKey : { resource : ResourceId }
	CoverageKey : { face : FaceId }
	PlanKey : {
		language : Semantics.Language,
		policy : PolicyId,
		script : Script,
		source : Semantics.TextSourceId,
		source_range : Semantics.TextRange,
	}

	## A face range covers whole grapheme clusters; it cannot split one to
	## select a different font for an independent scalar.
	FaceRange : {
		clusters : Semantics.IndexRange,
		instance : InstanceId,
	}

	PlanWork : {
		coverage_span_visits : U64,
		face_visits : U64,
		grapheme_visits : U64,
	}

	Plan : {
		face_ranges : List(FaceRange),
		work : PlanWork,
	}

	PlanError : [
		EmptyCluster({ cluster : U64, source : Semantics.TextRange }),
		EmbeddingProhibited(FaceId),
		InvalidPolicy(PolicyId),
		MissingCoverage({ cluster : U64, source : Semantics.TextRange }),
		UnsupportedBuiltInShaping({ cluster : U64, script : Script }),
	]
	PolicyError : [
		AmbiguousFace(FaceId),
		EmptyPolicy,
		UnknownPolicy(PolicyId),
		UnknownPolicyFace(FaceId),
	]

	## Rejection is transactional and never carries a partial usable plan.
	PlanResult : [Complete(Plan), Rejected(List(PlanError))]

	ValidationDimension : [CmapMappings, FontBytes, Glyphs, Tables]
	ResourceError : [
		EmbeddingRightsProhibited({ fs_type : U16 }),
		InvalidFont,
		InvalidScript({ index : U64 }),
		LimitExceeded({ attempted : U64, dimension : ValidationDimension, limit : U64 }),
		UnknownFace(FaceId),
		UnsupportedFormat(U32),
	]
	ValidationLimits :: { max_bytes : U64, max_cmap_mappings : U64, max_glyphs : U64, max_tables : U64 }.{
		default : ValidationLimits
		default = ValidationLimits.({ max_bytes: 2000000, max_cmap_mappings: 1200000, max_glyphs: 65535, max_tables: 128 })

		make : { max_bytes : U64, max_cmap_mappings : U64, max_glyphs : U64, max_tables : U64 } -> ValidationLimits
		make = |limits| ValidationLimits.(limits)
	}

	Registration : { provision : ShapingProvision, scripts : List(Script) }
	RegistrationWork : {
		cmap_mapping_visits : U64,
		component_edge_visits : U64,
		copied_input_bytes : U64,
		glyph_visits : U64,
		input_bytes : U64,
		retained_input_bytes : U64,
		table_visits : U64,
	}

	Store : {
		coverage_spans : List(ScalarSpan),
		faces : List(Face),
		instances : List(Instance),
		policies : List(Policy),
		resources : List(Resource),
		scripts : List(Script),
	}

	Registry :: { inspections : List(KernelFont.Inspection), store : Store }.{
		empty : Registry
		empty = Registry.({ inspections: [], store: empty_store })

		register : Registry, { bytes : List(U8), registration : Registration, limits : ValidationLimits } -> Try({ face : FaceId, instance : InstanceId, policy : PolicyId, registry : Registry, work : RegistrationWork }, ResourceError)
		register = |registry, { bytes, registration, limits }| register_font(registry, bytes, registration, limits)

		## Register a font that `Asset.from_bytes` has checked. The facts of the
		## asset are used again, so the font is not read a second time.
		register_asset : Registry, Asset, Registration -> Try({ face : FaceId, instance : InstanceId, policy : PolicyId, registry : Registry, work : RegistrationWork }, ResourceError)
		register_asset = |registry, asset, registration| {
			validate_scripts(registration.scripts)?
			inspection = Asset.inspection(asset)
			add_inspected_font(registry, inspection.bytes, registration, inspection)
		}

		store : Registry -> Store
		store = |Registry.(state)| state.store

		## The advanced fixed-layout boundary consumes the validation facts
		## retained by registration. This never reparses or copies font bytes.
		prepared_face : Registry, FaceId -> Try(KernelFont.Inspection, ResourceError)
		prepared_face = |registry, face| registry_inspection(registry, face)

		## A policy is the finite, ordered search space for one text style. It is
		## constructed before planning, so selection never consults names, host
		## fonts, or registry insertion order as an implicit fallback.
		with_policy : Registry, List(FaceId) -> Try({ policy : PolicyId, registry : Registry }, PolicyError)
		with_policy = |registry, faces| add_policy(registry, faces)

		## The exact ordered face identities of one constructed policy. The
		## facade resolves a Theme policy selection through this boundary; it
		## never re-derives the order from instances or insertion history.
		policy_faces : Registry, PolicyId -> Try(List(FaceId), PolicyError)
		policy_faces = |registry, policy| registry_policy_faces(registry, policy)

		## Selection consumes caller-provided cluster facts and returns dense
		## instance ranges. It is intentionally separate from shaping and PDF
		## lowering: downstream stages receive the exact selected instance rather
		## than needing to infer it again from glyphs or coverage tables.
		plan : Registry, PlanRequest -> PlanResult
		plan = |registry, request| plan_clusters(registry, request)
	}
}

empty_store : Font.Store
empty_store = { coverage_spans: [], faces: [], instances: [], policies: [], resources: [], scripts: [] }

register_font : Font.Registry, List(U8), Font.Registration, Font.ValidationLimits -> Try({ face : Font.FaceId, instance : Font.InstanceId, policy : Font.PolicyId, registry : Font.Registry, work : Font.RegistrationWork }, Font.ResourceError)
register_font = |registry, bytes, registration, Font.ValidationLimits.(limits)| {
	validate_scripts(registration.scripts)?
	inspection = KernelFont.inspect(bytes, KernelFont.Limits.make(limits)) ? map_font_error
	add_inspected_font(registry, bytes, registration, inspection)
}

add_inspected_font : Font.Registry, List(U8), Font.Registration, KernelFont.Inspection -> Try({ face : Font.FaceId, instance : Font.InstanceId, policy : Font.PolicyId, registry : Font.Registry, work : Font.RegistrationWork }, Font.ResourceError)
add_inspected_font = |Font.Registry.(state), bytes, registration, inspection| {
	resource_index = state.store.resources.len()
	face_index = state.store.faces.len()
	instance_index = state.store.instances.len()
	policy_index = state.store.policies.len()

	# Resources, faces, instances, and retained inspections advance together,
	# one per registration, so a disagreement between them means the registry
	# is not the value this boundary produced. Policies deliberately do not
	# join that invariant: `with_policy` appends an explicit policy without a
	# resource, face, or instance, so requiring the policy count to match would
	# seal the registry against every later registration and report a
	# registry-state precondition as a fault in the caller's font bytes.
	if resource_index != face_index or face_index != instance_index or state.inspections.len() != face_index {
		return Err(InvalidFont)
	}
	resource = Font.ResourceId.from_index(resource_index)
	face = Font.FaceId.from_index(face_index)
	instance = Font.InstanceId.from_index(instance_index)
	policy = Font.PolicyId.from_index(policy_index)
	coverage_start = state.store.coverage_spans.len()
	var $coverage = state.store.coverage_spans
	var $coverage_index = 0
	while $coverage_index < inspection.coverage.len() {
		span = list_at(inspection.coverage, $coverage_index)
		$coverage = $coverage.append({ first: span.first, last: span.last })
		$coverage_index = $coverage_index + 1
	}
	script_start = state.store.scripts.len()
	var $scripts = state.store.scripts
	var $script_index = 0
	while $script_index < registration.scripts.len() {
		$scripts = $scripts.append(list_at(registration.scripts, $script_index))
		$script_index = $script_index + 1
	}
	font_rights = match inspection.embedding_rights {
		Editable => Editable
		Installable => Installable
		PreviewAndPrint => PreviewAndPrint
	}
	store = {
		coverage_spans: $coverage,
		faces: state.store.faces.append({
			coverage: Semantics.IndexRange.from_start_and_length({ start: coverage_start, length: inspection.coverage.len() }),
			embedding_rights: font_rights,
			format: OpenTypeTrueType,
			id: face,
			postscript_name: KernelFont.postscript_name(inspection),
			provision: registration.provision,
			resource,
			scripts: Semantics.IndexRange.from_start_and_length({ start: script_start, length: registration.scripts.len() }),
		}),
		instances: state.store.instances.append({ face, id: instance, kind: Static }),
		policies: state.store.policies.append({ id: policy, instances: [instance] }),
		resources: state.store.resources.append({ bytes, id: resource }),
		scripts: $scripts,
	}
	Ok({
		face,
		instance,
		policy,
		registry: Font.Registry.({ inspections: state.inspections.append(inspection), store }),
		work: {
			cmap_mapping_visits: inspection.work.cmap_mapping_visits,
			component_edge_visits: inspection.work.component_edge_visits,
			copied_input_bytes: 0,
			glyph_visits: inspection.work.glyph_visits,
			input_bytes: bytes.len(),
			retained_input_bytes: inspection.bytes.len(),
			table_visits: inspection.work.directory_entries,
		},
	})
}

registry_inspection : Font.Registry, Font.FaceId -> Try(KernelFont.Inspection, Font.ResourceError)
registry_inspection = |Font.Registry.(state), face| {
	index = face.index()
	if index >= state.inspections.len() or index >= state.store.faces.len() or list_at(state.store.faces, index).id.index() != index {
		Err(UnknownFace(face))
	} else {
		Ok(list_at(state.inspections, index))
	}
}

registry_policy_faces : Font.Registry, Font.PolicyId -> Try(List(Font.FaceId), Font.PolicyError)
registry_policy_faces = |Font.Registry.(state), policy| {
	index = policy.index()
	if index >= state.store.policies.len() {
		return Err(UnknownPolicy(policy))
	}
	record = list_at(state.store.policies, index)
	if record.id.index() != index or record.instances.is_empty() {
		return Err(UnknownPolicy(policy))
	}
	var $faces = List.with_capacity(record.instances.len())
	var $instance_index = 0
	while $instance_index < record.instances.len() {
		instance = list_at(record.instances, $instance_index)
		if instance.index() >= state.store.instances.len() {
			return Err(UnknownPolicy(policy))
		}
		$faces = $faces.append(list_at(state.store.instances, instance.index()).face)
		$instance_index = $instance_index + 1
	}
	Ok($faces)
}

add_policy : Font.Registry, List(Font.FaceId) -> Try({ policy : Font.PolicyId, registry : Font.Registry }, Font.PolicyError)
add_policy = |Font.Registry.(state), faces| {
	if faces.is_empty() {
		return Err(EmptyPolicy)
	}
	var $face_index = 0
	while $face_index < faces.len() {
		face = list_at(faces, $face_index)
		if face.index() >= state.store.faces.len() or list_at(state.store.faces, face.index()).id != face {
			return Err(UnknownPolicyFace(face))
		}
		var $previous = 0
		while $previous < $face_index {
			if list_at(faces, $previous) == face {
				return Err(AmbiguousFace(face))
			}
			$previous = $previous + 1
		}
		$face_index = $face_index + 1
	}
	policy = Font.PolicyId.from_index(state.store.policies.len())
	var $instances = []
	$face_index = 0
	while $face_index < faces.len() {
		face = list_at(faces, $face_index)

		## Static-instance identity is validated at registration and remains dense.
		$instances = $instances.append(Font.InstanceId.from_index(face.index()))
		$face_index = $face_index + 1
	}
	store = { ..state.store, policies: state.store.policies.append({ id: policy, instances: $instances }) }
	Ok({ policy, registry: Font.Registry.({ inspections: state.inspections, store }) })
}

plan_clusters : Font.Registry, Font.PlanRequest -> Font.PlanResult
plan_clusters = |Font.Registry.(state), request| {
	policy_index = request.policy.index()
	if policy_index >= state.store.policies.len() {
		return Rejected([InvalidPolicy(request.policy)])
	}
	policy = list_at(state.store.policies, policy_index)
	if policy.id != request.policy or policy.instances.is_empty() {
		return Rejected([InvalidPolicy(request.policy)])
	}
	var $ranges = []
	var $errors = []
	var $coverage_visits = 0
	var $face_visits = 0
	var $cluster_index = 0
	while $cluster_index < request.clusters.len() {
		cluster = list_at(request.clusters, $cluster_index)
		if cluster.scalars.is_empty() {
			$errors = $errors.append(EmptyCluster({ cluster: $cluster_index, source: cluster.source }))
		} else {
			match select_instance(state.store, policy, cluster, cluster.script, $coverage_visits, $face_visits) {
				Err(work) => {
					$coverage_visits = work.coverage_span_visits
					$face_visits = work.face_visits
					$errors = $errors.append(MissingCoverage({ cluster: $cluster_index, source: cluster.source }))
				}
				Ok(selected) => {
					$coverage_visits = selected.coverage_span_visits
					$face_visits = selected.face_visits
					$ranges = append_face_range($ranges, selected.instance, $cluster_index)
				}
			}
		}
		$cluster_index = $cluster_index + 1
	}
	if $errors.is_empty() == False {
		Rejected($errors)
	} else {
		Complete({ face_ranges: $ranges, work: { coverage_span_visits: $coverage_visits, face_visits: $face_visits, grapheme_visits: request.clusters.len() } })
	}
}

select_instance : Font.Store, Font.Policy, Font.SourceCluster, Font.Script, U64, U64 -> Try({ coverage_span_visits : U64, face_visits : U64, instance : Font.InstanceId }, { coverage_span_visits : U64, face_visits : U64 })
select_instance = |store, policy, cluster, script, prior_coverage, prior_faces| {
	var $instance_index = 0
	var $coverage_visits = prior_coverage
	var $face_visits = prior_faces
	while $instance_index < policy.instances.len() {
		instance = list_at(policy.instances, $instance_index)
		if instance.index() >= store.instances.len() {
			return Err({ coverage_span_visits: $coverage_visits, face_visits: $face_visits })
		}
		instance_record = list_at(store.instances, instance.index())
		face_index = instance_record.face.index()
		if instance_record.id != instance or face_index >= store.faces.len() {
			return Err({ coverage_span_visits: $coverage_visits, face_visits: $face_visits })
		}
		face = list_at(store.faces, face_index)
		$face_visits = $face_visits + 1

		if face.id == instance_record.face and (common_script(script) or face_supports_script(store, face, script)) {
			coverage = cluster_coverage(store, face, cluster.scalars, $coverage_visits)
			$coverage_visits = coverage.visits
			if coverage.covered {
				return Ok({ coverage_span_visits: $coverage_visits, face_visits: $face_visits, instance })
			}
		}
		$instance_index = $instance_index + 1
	}
	Err({ coverage_span_visits: $coverage_visits, face_visits: $face_visits })
}

## A cluster whose script stays Common (`Zyyy`) or Inherited (`Zinh`) after
## itemization belongs to no script a face declares. It takes the first
## face in policy order whose coverage holds it, exactly as every other
## cluster is selected by coverage, with no script-specific requirement.
common_script : Font.Script -> Bool
common_script = |script| script.to_str() == "Zyyy" or script.to_str() == "Zinh"

face_supports_script : Font.Store, Font.Face, Font.Script -> Bool
face_supports_script = |store, face, script| {
	var $index = 0
	while $index < face.scripts.length() {
		script_index = face.scripts.start() + $index
		if script_index >= store.scripts.len() {
			return False
		}
		if list_at(store.scripts, script_index).to_str() == script.to_str() {
			return True
		}
		$index = $index + 1
	}
	False
}

cluster_coverage : Font.Store, Font.Face, List(U32), U64 -> { covered : Bool, visits : U64 }
cluster_coverage = |store, face, scalars, prior_visits| {
	var $scalar_index = 0
	var $visits = prior_visits
	while $scalar_index < scalars.len() {
		scalar = list_at(scalars, $scalar_index)
		var $span_index = 0
		var $covered = False
		while $span_index < face.coverage.length() {
			coverage_index = face.coverage.start() + $span_index
			if coverage_index >= store.coverage_spans.len() {
				return { covered: False, visits: $visits }
			}
			span = list_at(store.coverage_spans, coverage_index)
			$visits = $visits + 1
			if scalar >= span.first and scalar <= span.last {
				$covered = True
			}
			$span_index = $span_index + 1
		}
		if $covered == False {
			return { covered: False, visits: $visits }
		}
		$scalar_index = $scalar_index + 1
	}
	{ covered: True, visits: $visits }
}

append_face_range : List(Font.FaceRange), Font.InstanceId, U64 -> List(Font.FaceRange)
append_face_range = |ranges, instance, cluster| {
	if ranges.is_empty() {
		return [{ clusters: Semantics.IndexRange.from_start_and_length({ start: cluster, length: 1 }), instance }]
	}
	last_index = ranges.len() - 1
	last = list_at(ranges, last_index)
	if last.instance == instance and last.clusters.start() + last.clusters.length() == cluster {
		match ranges.set(last_index, { clusters: Semantics.IndexRange.from_start_and_length({ start: last.clusters.start(), length: last.clusters.length() + 1 }), instance }) {
			Ok(updated) => updated
			Err(OutOfBounds) => crash "validated font plan range update escaped"
		}
	} else {
		ranges.append({ clusters: Semantics.IndexRange.from_start_and_length({ start: cluster, length: 1 }), instance })
	}
}

validate_scripts : List(Font.Script) -> Try({}, Font.ResourceError)
validate_scripts = |scripts| {
	if scripts.is_empty() {
		return Err(InvalidScript({ index: 0 }))
	}
	var $index = 0
	while $index < scripts.len() {
		if !script_code_valid(list_at(scripts, $index).to_str()) {
			return Err(InvalidScript({ index: $index }))
		}
		var $previous = 0
		while $previous < $index {
			if list_at(scripts, $previous).to_str() == list_at(scripts, $index).to_str() {
				return Err(InvalidScript({ index: $index }))
			}
			$previous = $previous + 1
		}
		$index = $index + 1
	}
	Ok({})
}

map_font_error : KernelFont.Error -> Font.ResourceError
map_font_error = |error| match error {
	InvalidEmbeddingRights(fs_type) => {
		problem : Font.ResourceError
		problem = EmbeddingRightsProhibited({ fs_type: fs_type })
		problem
	}
	LimitExceeded({ attempted, dimension, limit }) => LimitExceeded({ attempted, dimension, limit })
	CmapLimitExceeded({ attempted, limit }) => LimitExceeded({ attempted, dimension: CmapMappings, limit })
	UnsupportedFontProgram(signature) => UnsupportedFormat(signature)
	_ => InvalidFont
}

script_code_valid : Str -> Bool
script_code_valid = |value| {
	bytes = Str.to_utf8(value)
	bytes.len() == 4 and ascii_upper(list_at(bytes, 0)) and ascii_lower(list_at(bytes, 1)) and ascii_lower(list_at(bytes, 2)) and ascii_lower(list_at(bytes, 3))
}

ascii_upper : U8 -> Bool
ascii_upper = |byte| byte >= 0x41 and byte <= 0x5a

ascii_lower : U8 -> Bool
ascii_lower = |byte| byte >= 0x61 and byte <= 0x7a

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Err(OutOfBounds) => {
		crash "validated font registry index escaped"
	}
	Ok(value) => value
}

## Font resource IDs preserve their dense index.
expect Font.ResourceId.from_index(2).index() == 2

## Font face IDs preserve their dense index.
expect Font.FaceId.from_index(3).index() == 3

## Static font instance IDs preserve their dense index.
expect Font.InstanceId.from_index(5).index() == 5

## Font policy IDs preserve their dense index.
expect Font.PolicyId.from_index(6).index() == 6

## Script tags retain their exact source spelling for later validation.
expect Font.Script.from_iso15924("Latn").to_str() == "Latn"

## A quoted script literal is checked like a registered script code.
expect {
	scripts : List(Font.Script)
	scripts = ["Latn", "Hani"]
	scripts.map(|script| script.to_str()) == ["Latn", "Hani"] and Font.Script.from_quote("Latin").is_err() and Font.Script.from_quote("latn").is_err()
}
