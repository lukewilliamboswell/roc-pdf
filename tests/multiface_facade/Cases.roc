import pdf.Font
import pdf.Document
import pdf.Pdf
import pdf.Theme
import pdf.RocFont
import "../assets/CallerFont-Regular.ttf" as caller_font_bytes : List(U8)
import "../assets/NotoSansSC-CJK-Fixture.ttf" as cjk_font_bytes : List(U8)

## The multiface_facade family's typed cases and their dispatch, run by a
## fixture group app.
##
## The public ordered multi-face boundary: a Theme-selected finite policy
## over two caller faces, per-cluster coverage selection, and one mixed
## Latin/Han/Latin paragraph through the one-import facade, plus the shared
## and deliberately unique registry retention modes and the stable typed
## selection negatives, each of which emits zero PDF bytes.
##
## Each `context` is the runtime argument count (2) the fixtures validate, so
## the compiler cannot evaluate the evidence at compile time.
Cases :: [].{
	Case : [
		Positive({ context : U64 }),
		SharedRegistry({ context : U64 }),
		UniqueRegistries({ context : U64 }),
		MissingCoverage({ context : U64 }),
		UndeclaredScript({ context : U64 }),
		UnknownPolicy({ context : U64 }),
		BuiltinPolicy({ context : U64 }),
	]

	run : Case -> { bytes : List(U8), work : List(U64) }
	run = |case| {
		match case {
			Positive({ context }) => positive(context)
			SharedRegistry({ context }) => shared_registry(context)
			UniqueRegistries({ context }) => unique_registries(context)
			MissingCoverage({ context }) => rejected(context, "z", MissingCoverageExpected)
			UndeclaredScript({ context }) => rejected(context, "α", UndeclaredScriptExpected)
			UnknownPolicy({ context }) => unknown_policy(context)
			BuiltinPolicy({ context }) => builtin_policy(context)
		}
	}
}

Registered := {
	cjk : { face : Font.FaceId, work : Font.RegistrationWork },
	latin : { face : Font.FaceId, work : Font.RegistrationWork },
	policy : Font.PolicyId,
	registry : Font.Registry,
}

register_faces : U64 -> Registered
register_faces = |runtime_argument_count| {
	latin = match Font.Registry.empty.register({ bytes: caller_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: facade_limits(runtime_argument_count) }) {
		Err(_) => crash "multiface fixture Latin registration failed"
		Ok(value) => value
	}
	cjk = match latin.registry.register({ bytes: cjk_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Hani")] }, limits: facade_limits(runtime_argument_count) }) {
		Err(_) => crash "multiface fixture Han registration failed"
		Ok(value) => value
	}
	configured = match cjk.registry.with_policy([latin.face, cjk.face]) {
		Err(_) => crash "multiface fixture policy construction failed"
		Ok(value) => value
	}
	{
		cjk: { face: cjk.face, work: cjk.work },
		latin: { face: latin.face, work: latin.work },
		policy: configured.policy,
		registry: configured.registry,
	}
}

register_negative_faces : U64 -> Registered
register_negative_faces = |runtime_argument_count| {
	latin = match Font.Registry.empty.register({ bytes: caller_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: facade_limits(runtime_argument_count) }) {
		Err(_) => crash "multiface negative Latin registration failed"
		Ok(value) => value
	}
	cjk = match latin.registry.register({ bytes: cjk_font_bytes, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Hani")] }, limits: facade_limits(runtime_argument_count) }) {
		Err(_) => crash "multiface negative Han registration failed"
		Ok(value) => value
	}
	configured = match cjk.registry.with_policy([latin.face, cjk.face]) {
		Err(_) => crash "multiface negative policy construction failed"
		Ok(value) => value
	}
	{
		cjk: { face: cjk.face, work: cjk.work },
		latin: { face: latin.face, work: latin.work },
		policy: configured.policy,
		registry: configured.registry,
	}
}

mixed_document : {} -> Document
mixed_document = |_| Pdf.document({
	contents: [Pdf.paragraph("C中é")],
	language: "en-AU",
	title: "Multiface facade",
})

positive : U64 -> { bytes : List(U8), work : List(U64) }
positive = |runtime_argument_count| {
	if runtime_argument_count != 2 {
		crash "text-layout multiface facade argument count is invalid"
	}
	registered = register_faces(runtime_argument_count)
	theme = Theme.{ font_selection: Policy(registered.policy) }
	options = Pdf.Options.{ profile: AccessibleArchive, theme: theme, fonts: Registered(registered.registry) }
	document = mixed_document({})
	bytes = match Pdf.to_bytes_with(document, options) {
		Err(_) => crash "multiface facade output failed"
		Ok(value) => value
	}
	store = registered.registry.store()
	faces = match registered.registry.policy_faces(registered.policy) {
		Err(_) => crash "multiface fixture policy faces are unavailable"
		Ok(value) => value
	}
	{
		bytes,
		work: [
			registered.latin.work.input_bytes,
			registered.cjk.work.input_bytes,
			registered.latin.work.retained_input_bytes,
			registered.cjk.work.retained_input_bytes,
			registered.latin.work.copied_input_bytes + registered.cjk.work.copied_input_bytes,
			store.resources.len(),
			store.faces.len(),
			store.instances.len(),
			store.policies.len(),
			faces.len(),
			document.block_count(),
			bytes.len(),
		],
	}
}

## Two independently authored documents share one completed registry value:
## registration performs one inspection per face, both pipelines reuse the
## retained inspections, and the outputs are identical.
shared_registry : U64 -> { bytes : List(U8), work : List(U64) }
shared_registry = |runtime_argument_count| {
	if runtime_argument_count != 2 {
		crash "text-layout multiface facade shared-registry argument count is invalid"
	}
	registered = register_faces(runtime_argument_count)
	theme = Theme.{ font_selection: Policy(registered.policy) }
	first_options = Pdf.Options.{ profile: AccessibleArchive, theme: theme, fonts: Registered(registered.registry) }
	second_options = Pdf.Options.{ profile: AccessibleArchive, theme: theme, fonts: Registered(registered.registry) }
	first_bytes = match Pdf.to_bytes_with(mixed_document({}), first_options) {
		Err(_) => crash "multiface shared-registry first output failed"
		Ok(value) => value
	}
	second_bytes = match Pdf.to_bytes_with(mixed_document({}), second_options) {
		Err(_) => crash "multiface shared-registry second output failed"
		Ok(value) => value
	}
	if first_bytes != second_bytes {
		crash "multiface shared-registry outputs diverged"
	}
	latin_selected = match registered.registry.prepared_face(registered.latin.face) {
		Err(_) => crash "multiface shared-registry Latin face is unavailable"
		Ok(value) => value
	}
	cjk_selected = match registered.registry.prepared_face(registered.cjk.face) {
		Err(_) => crash "multiface shared-registry Han face is unavailable"
		Ok(value) => value
	}
	store = registered.registry.store()
	{
		bytes: second_bytes,
		work: [
			registered.latin.work.input_bytes + registered.cjk.work.input_bytes,
			registered.latin.work.retained_input_bytes + registered.cjk.work.retained_input_bytes,
			registered.latin.work.copied_input_bytes + registered.cjk.work.copied_input_bytes,
			store.resources.len(),
			store.faces.len(),
			store.instances.len(),
			store.policies.len(),
			2,
			first_bytes.len(),
			second_bytes.len(),
			latin_selected.bytes.len() + cjk_selected.bytes.len(),
		],
	}
}

## The deliberate control: identical font bytes copied into a second caller
## allocation and registered independently double every ownership dimension.
## No registry-level content deduplication is claimed.
unique_registries : U64 -> { bytes : List(U8), work : List(U64) }
unique_registries = |runtime_argument_count| {
	if runtime_argument_count != 2 {
		crash "text-layout multiface facade unique-registries argument count is invalid"
	}
	first = register_faces(runtime_argument_count)
	second_caller = copy_bytes(caller_font_bytes)
	second_cjk = copy_bytes(cjk_font_bytes)
	second_latin = match Font.Registry.empty.register({ bytes: second_caller, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }, limits: facade_limits(runtime_argument_count) }) {
		Err(_) => crash "multiface unique-registry Latin registration failed"
		Ok(value) => value
	}
	second_han = match second_latin.registry.register({ bytes: second_cjk, registration: { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Hani")] }, limits: facade_limits(runtime_argument_count) }) {
		Err(_) => crash "multiface unique-registry Han registration failed"
		Ok(value) => value
	}
	second_configured = match second_han.registry.with_policy([second_latin.face, second_han.face]) {
		Err(_) => crash "multiface unique-registry policy construction failed"
		Ok(value) => value
	}
	first_theme = Theme.{ font_selection: Policy(first.policy) }
	second_theme = Theme.{ font_selection: Policy(second_configured.policy) }
	first_options = Pdf.Options.{ profile: AccessibleArchive, theme: first_theme, fonts: Registered(first.registry) }
	second_options = Pdf.Options.{ profile: AccessibleArchive, theme: second_theme, fonts: Registered(second_configured.registry) }
	first_bytes = match Pdf.to_bytes_with(mixed_document({}), first_options) {
		Err(_) => crash "multiface unique-registry first output failed"
		Ok(value) => value
	}
	second_bytes = match Pdf.to_bytes_with(mixed_document({}), second_options) {
		Err(_) => crash "multiface unique-registry second output failed"
		Ok(value) => value
	}
	if first_bytes != second_bytes {
		crash "multiface unique-registry outputs diverged"
	}
	first_store = first.registry.store()
	second_store = second_configured.registry.store()
	{
		bytes: second_bytes,
		work: [
			2,
			first.latin.work.input_bytes + first.cjk.work.input_bytes + second_latin.work.input_bytes + second_han.work.input_bytes,
			first.latin.work.retained_input_bytes + first.cjk.work.retained_input_bytes + second_latin.work.retained_input_bytes + second_han.work.retained_input_bytes,
			first.latin.work.copied_input_bytes + first.cjk.work.copied_input_bytes + second_latin.work.copied_input_bytes + second_han.work.copied_input_bytes,
			second_caller.len() + second_cjk.len(),
			first_store.resources.len() + second_store.resources.len(),
			first_store.faces.len() + second_store.faces.len(),
			first_store.instances.len() + second_store.instances.len(),
			first_store.policies.len() + second_store.policies.len(),
			2,
			first_bytes.len(),
			second_bytes.len(),
		],
	}
}

copy_bytes : List(U8) -> List(U8)
copy_bytes = |source| {
	var $copy = List.with_capacity(source.len())
	var $index = 0
	while $index < source.len() {
		$copy = $copy.append(list_at(source, $index))
		$index = $index + 1
	}
	$copy
}

facade_limits : U64 -> Font.ValidationLimits
facade_limits = |runtime_argument_count| {
	if runtime_argument_count == 2 {
		Font.ValidationLimits.default
	} else {
		Font.ValidationLimits.make({ max_bytes: 0, max_cmap_mappings: 0, max_glyphs: 0, max_tables: 0 })
	}
}

ExpectedRejection := [MissingCoverageExpected, UndeclaredScriptExpected]

## A stable typed selection error carries no PDF bytes: the zero-byte output
## is the transactional negative result, not a blank fallback.
rejected : U64, Str, ExpectedRejection -> { bytes : List(U8), work : List(U64) }
rejected = |runtime_argument_count, text, expected| {
	if runtime_argument_count != 2 {
		crash "text-layout multiface facade negative argument count is invalid"
	}
	registered = register_negative_faces(runtime_argument_count)
	theme = Theme.{ font_selection: Policy(registered.policy) }
	options = Pdf.Options.{ profile: Archive, theme: theme, fonts: Registered(registered.registry) }
	document = Pdf.document({
		contents: [Pdf.paragraph(text)],
		language: "en-AU",
		title: "Multiface rejection",
	})
	matched = match (expected, Pdf.to_bytes_with(document, options)) {
		(MissingCoverageExpected, Err(InvalidDocument({ diagnostics: [{ code: FontCoverageMissing, details: ["contents[0]"], feature: Feature("text.coverage_missing"), .. }], .. }))) => 1
		(UndeclaredScriptExpected, Err(InvalidDocument({ diagnostics: [{ code: FontCoverageMissing, details: ["contents[0]"], feature: Feature("text.unsupported_script"), .. }], .. }))) => 1
		_ => 0
	}
	if matched != 1 {
		crash "multiface facade rejection was not the stable typed error"
	}
	{ bytes: [], work: [1, 0] }
}

unknown_policy : U64 -> { bytes : List(U8), work : List(U64) }
unknown_policy = |runtime_argument_count| {
	if runtime_argument_count != 2 {
		crash "text-layout multiface facade negative argument count is invalid"
	}
	registered = register_negative_faces(runtime_argument_count)
	theme = Theme.{ font_selection: Policy(Font.PolicyId.from_index(99)) }
	options = Pdf.Options.{ profile: Archive, theme: theme, fonts: Registered(registered.registry) }
	matched = match Pdf.to_bytes_with(mixed_document({}), options) {
		Err(InvalidFontSelection([InvalidPolicy(policy)])) => if (policy.index() == 99) 1 else 0
		_ => 0
	}
	if matched != 1 {
		crash "multiface facade unknown policy was not the stable typed error"
	}
	{ bytes: [], work: [1, 0] }
}

## A policy selection without the caller registry that constructed it is a
## stable error: the packaged built-in face defines no policies.
builtin_policy : U64 -> { bytes : List(U8), work : List(U64) }
builtin_policy = |runtime_argument_count| {
	if runtime_argument_count != 2 {
		crash "text-layout multiface facade negative argument count is invalid"
	}

	## The policy index is derived from the validated runtime argument count,
	## so this is a real runtime request rather than a constant the compiler
	## could fold away.
	theme = Theme.{ font_selection: Policy(Font.PolicyId.from_index(runtime_argument_count - 2)) }
	options = Pdf.Options.{ fonts: Families(RocFont.families), profile: Archive, theme: theme }
	matched = match Pdf.to_bytes_with(mixed_document({}), options) {
		Err(InvalidFontSelection([InvalidPolicy(policy)])) => if (policy.index() == 0) 1 else 0
		_ => 0
	}
	if matched != 1 {
		crash "multiface facade builtin policy was not the stable typed error"
	}
	{ bytes: [], work: [1, 0] }
}

list_at : List(a), U64 -> a
list_at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => crash "text-layout multiface facade argument missing"
}
