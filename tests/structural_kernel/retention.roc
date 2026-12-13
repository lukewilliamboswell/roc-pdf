app [main!] {
	pdf: "../../package/all.roc",
	pf: platform "../retention_platform/main.roc",
}

import Fixture

main! : List(Str) => {
	backing : List(U8),
	bytes : List(U8),
	owned : List(U8),
	shared : List(U8),
	source : List(U8),
	work : List(U64),
}
main! = |args| {
	fill = match args {
		[_, value] => match U8.from_str(value) {
			Ok(byte) => byte
			Err(_) => crash "retention: expected a single byte value"
		}
		_ => crash "retention: missing or extra fill argument"
	}
	Fixture.retention_probe(fill)
}
