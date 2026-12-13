import star.Model
import star.Target

## Use the same full-state search for the SQLite report and roc test.
## Inspect every transition, including loops back to a known state.
Search(state, event) := {
	name : Str,
	machine : Model.Machine(state, event),
	depth : U64,
}.{
	target : Search(state, event) -> Target
		where [state.is_eq : state, state -> Bool, state.to_hash : state, Hasher -> Hasher, event.is_eq : event, event -> Bool]
	target = |{ name, machine, depth }| Model.explore_target({
		name,
		machine,
		options: options(depth),
		show_event: |event| Str.inspect(event),
		show_state: |state| Str.inspect(state),
	})

	coverage : Search(state, event) -> { depth : U64, goals : U64, states : U64, steps : U64 }
		where [state.is_eq : state, state -> Bool, state.to_hash : state, Hasher -> Hasher, event.is_eq : event, event -> Bool]
	coverage = |{ machine, depth, .. }| {
		report = Model.explore(machine, options(depth))
		if report.verdict != Holds(Exhausted) {
			crash "${Model.explain(report)} ${Str.inspect(report.verdict)}"
		}
		{ states: report.states, steps: report.steps, depth: report.depth, goals: report.reached.len() }
	}
}

options : U64 -> Model.Options(state, event, state)
options = |depth| { depth, key: |state| state, verify: EveryStep }
