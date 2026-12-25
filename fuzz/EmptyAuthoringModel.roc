import Search
import star.Model
import star.Target
import pdf.Conformance
import pdf.Document
import pdf.Font
import pdf.Pdf
import pdf.RocFont

EmptyAuthoringModel :: [].{
	target : Target
	target = search.target()
}

Action : [InsertBreak, AddScope, AddSpacer, AddTitle, AddBullets, AddBibliography]

machine : Model.Machine(List(Action), Action)
machine = {
	init: [],
	enabled: |history| if (history.len() < 2) [InsertBreak, AddScope, AddSpacer, AddTitle, AddBullets, AddBibliography] else [],
	step: |history, action| history.append(action),
	rules: [
		Model.always("the diagnostic names a real authored fault under either font policy", is_located),
		Model.sometimes("a break has no neighboring block", |history| history == [InsertBreak]),
		Model.sometimes("two layout directives produce no leaf", |history| history == [AddScope, AddSpacer]),
		Model.sometimes("an empty list precedes an empty text block", |history| history == [AddBullets, AddTitle]),
	],
}

search : Search(List(Action), Action)
search = { name: "roc-pdf-model-empty-authoring", machine, depth: 3 }

## Every one- and two-block history reports an authoring error at the matching path.
expect search.coverage() == { states: 43, steps: 42, depth: 2, goals: 3 }

inter_only : Pdf.Options
inter_only = {
	latin = Font.Registry.empty.register({ bytes: RocFont.inter_regular.bytes(), registration: { provision: BuiltIn, scripts: ["Latn"] }, limits: Font.ValidationLimits.default }) ?? crash "Inter fixture registration failed"
	selection = latin.registry.with_policy([latin.face]) ?? crash "Inter fixture policy failed"
	{ fonts: RegisteredWith({ registry: selection.registry, families: RocFont.families }), theme: { international_text: ArabicLatin, font_selection: Policy(selection.policy) } }
}

Case : { block : Document.Block, code : Conformance.DiagnosticCode, feature : Str, path : Str }

authored_case : Action, U64 -> Case
authored_case = |action, index| {
	path = "contents[${index.to_str()}]"
	match action {
		InsertBreak => { block: Pdf.page_break, code: LayoutConstraintViolated, feature: "layout.page_break_position", path }
		AddScope => { block: Pdf.page_scope({}, []), code: InvalidRelationship, feature: "layout.page_scope", path }
		AddSpacer => { block: Pdf.spacer(0), code: LayoutConstraintViolated, feature: "layout.spacer_position", path }
		AddTitle => { block: Pdf.title(""), code: InvalidRelationship, feature: "semantics.block_text_empty", path }
		AddBullets => { block: Pdf.bullets([]), code: InvalidRelationship, feature: "semantics.list_empty", path }
		AddBibliography => { block: Pdf.bibliography([{ target: "", text: "" }]), code: InvalidRelationship, feature: "bibliography.entry", path: "${path}.entries[0]" }
	}
}

# Each input is independently invalid. When both are present, accept either
# fault only if its category, feature and authored path all agree.
is_located : List(Action) -> Bool
is_located = |history| {
	if history.is_empty() {
		return True
	}
	cases = history.map_with_index(authored_case)
	document = Pdf.document({ title: "Test", language: "en-AU", contents: cases.map(|item| item.block) })
	[Pdf.Options.{ fonts: Families(RocFont.families) }, inter_only].all(
		|options| match Pdf.prepare(document, options) {
			Err(InvalidDocument({ diagnostics: [diagnostic], truncation: Complete, .. })) =>
				cases.any(|item| diagnostic.code == item.code and diagnostic.feature == Feature(item.feature) and diagnostic.details == [item.path])
			_ => False
		},
	)
}
