import deflate.Deflate

## Wrap raw DEFLATE data from roc-deflate in an RFC 1950 zlib stream.
## Plans seal the compression level and bound the output before emission.
## We write the header and Adler-32 trailer and check the framed length.
KernelDeflate :: [].{

	## A package-versioned libdeflate level. Only the three constructors
	## below exist: `fastest` (1), `balanced` (6), and `smallest` (10, the
	## first near-optimal parsing level).
	## docs/contributor-output.adoc#contributor-output-size records the measurements
	## behind each.
	Level :: Deflate.Level.{
		is_eq : _

		fastest : Level
		fastest = Level.(1)

		balanced : Level
		balanced = Level.(6)

		smallest : Level
		smallest = Level.(10)

		## The libdeflate level number.
		libdeflate : Level -> U64
		libdeflate = |Level.(level)| level.to_u64()

		## The zlib FLG byte (RFC 1950): the FLEVEL libdeflate writes for the
		## level (0 at level 1, 2 at level 6, 3 at level 10) with the FCHECK
		## bits that make the header a multiple of 31.
		zlib_flag : Level -> U8
		zlib_flag = |Level.(level)| match level.to_u64() {
			1 => 1
			6 => 156
			10 => 218
			_ => crash "Unknown compression preset"
		}
	}

	Error : [
		ArithmeticOverflow,
		InputLimitExceeded({ attempted : U64, limit : U64 }),
		OutputBoundExceeded({ bound : U64, attempted : U64 }),
		OutputLimitExceeded({ attempted : U64, limit : U64 }),
	]

	Limits :: {
		max_input_bytes : U64,
		max_output_bytes : U64,
	}.{
		make : { max_input_bytes : U64, max_output_bytes : U64 } -> Limits
		make = |limits| Limits.(limits)
	}

	## Deterministic compression work: streams compressed, bytes read, and
	## bytes emitted, plus the largest single emitted stream.
	Work :: {
		emitted_bytes : U64,
		input_bytes : U64,
		max_chunk_bytes : U64,
		streams : U64,
	}.{
		is_eq : _

		zero : Work
		zero = Work.{
			emitted_bytes: 0,
			input_bytes: 0,
			max_chunk_bytes: 0,
			streams: 0,
		}

		add : Work, Work -> Try(Work, Error)
		add = |left, right| add_work_totals(left, right)

		emitted_bytes : Work -> U64
		emitted_bytes = |work| work.emitted_bytes

		input_bytes : Work -> U64
		input_bytes = |work| work.input_bytes

		max_chunk_bytes : Work -> U64
		max_chunk_bytes = |work| work.max_chunk_bytes

		streams : Work -> U64
		streams = |work| work.streams
	}

	Plan :: {
		input : List(U8),
		level : Level,
		output_bound : U64,
	}.{
		prepare : List(U8), Level, Limits -> Try(Plan, Error)
		prepare = |input, input_level, limits| prepare_plan(input, input_level, limits)

		input_bytes : Plan -> U64
		input_bytes = |plan| plan.input.len()

		level : Plan -> Level
		level = |plan| plan.level

		output_bound : Plan -> U64
		output_bound = |plan| plan.output_bound
	}

	## The checked upper bound of one zlib stream over `input_bytes` bytes at
	## every level: the stored-block bound does not depend on the level.
	bound_for_input : U64 -> Try(U64, Error)
	bound_for_input = |input_bytes| compressed_output_bound(input_bytes)

	## The encoder keeps one bounded workspace for short Balanced streams.
	## roc-deflate allocates the tables on first use and clears each history.
	Compressor :: {
		codec : Deflate.ShortCompressor,
		level : Level,
		work : Work,
	}.{
		start : Level -> Compressor
		start = |level| Compressor.{ codec: Deflate.short_compressor(), level, work: Work.zero }

		compress : Compressor, List(U8) -> Try({ bytes : List(U8), compressor : Compressor }, Error)
		compress = |compressor, input| {
			bound = compressed_output_bound(input.len())?
			compress_stream(compressor, input, bound)
		}

		## Release the tables after the cross-reference stream.
		release : Compressor -> Compressor
		release = |compressor| { ..compressor, codec: Deflate.short_compressor() }

		work : Compressor -> Work
		work = |compressor| compressor.work
	}

	## Compress one prepared plan without carrying scratch space across calls.
	to_bytes : Plan -> Try({ bytes : List(U8), work : Work }, Error)
	to_bytes = |plan| {
		result = compress_stream(Compressor.start(plan.level), plan.input, plan.output_bound)?
		Ok({ bytes: result.bytes, work: result.compressor.work })
	}
}

## Inputs above 2^56 bytes are refused before any arithmetic, so every sum
## below stays far from overflow.
max_supported_input : U64
max_supported_input = 72057594037927936

adler_modulus : U64
adler_modulus = 65521

adler_batch_bytes : U64
adler_batch_bytes = 5552

## The canonical empty zlib stream: header, one empty fixed-Huffman final
## block, and the Adler-32 of no bytes.
empty_stream : List(U8)
empty_stream = [120, 156, 3, 0, 0, 0, 0, 1]

prepare_plan : List(U8), KernelDeflate.Level, KernelDeflate.Limits -> Try(KernelDeflate.Plan, KernelDeflate.Error)
prepare_plan = |input, level, limits| {
	input_bytes = input.len()
	if input_bytes > limits.max_input_bytes {
		Err(InputLimitExceeded({ attempted: input_bytes, limit: limits.max_input_bytes }))
	} else {
		bound = compressed_output_bound(input_bytes)?
		if bound > limits.max_output_bytes {
			Err(OutputLimitExceeded({ attempted: bound, limit: limits.max_output_bytes }))
		} else {
			Ok(KernelDeflate.Plan.{ input, level, output_bound: bound })
		}
	}
}

## The dependency's `compress_bound` (all stored blocks, five header bytes
## each) plus the two-byte zlib header and four-byte Adler-32 trailer.
compressed_output_bound : U64 -> Try(U64, KernelDeflate.Error)
compressed_output_bound = |input_bytes| {
	if input_bytes == 0 {
		Ok(empty_stream.len())
	} else if input_bytes > max_supported_input {
		Err(ArithmeticOverflow)
	} else {
		Ok(Deflate.compress_bound(input_bytes) + 6)
	}
}

compress_into : Deflate.ShortCompressor, List(U8), KernelDeflate.Level, U64 -> { bytes : List(U8), codec : Deflate.ShortCompressor }
compress_into = |codec, input, level, bound| {
	prefix = List.with_capacity(bound).append(120).append(KernelDeflate.Level.zlib_flag(level))
	if level == KernelDeflate.Level.balanced and input.len() <= Deflate.short_input_limit {
		match Deflate.compress_short_into(codec, input, prefix) {
			Ok(done) => { bytes: done.output, codec: done.compressor }
			Err(TooLarge) => crash "checked short stream exceeded its bound"
		}
	} else {
		KernelDeflate.Level.(chosen) = level
		{ bytes: Deflate.compress_into(input, chosen, prefix), codec }
	}
}

compress_stream : KernelDeflate.Compressor, List(U8), U64 -> Try({ bytes : List(U8), compressor : KernelDeflate.Compressor }, KernelDeflate.Error)
compress_stream = |{ codec, level, work }, input, bound| {
	if input.is_empty() {
		total = KernelDeflate.Work.add(work, stream_work(0, empty_stream.len()))?
		return Ok({ bytes: empty_stream, compressor: KernelDeflate.Compressor.{ codec, level, work: total } })
	}

	{ bytes, codec: next } = compress_into(codec, input, level, bound)
	checksum = adler32(input)
	framed_bytes = bytes
		.append(checksum.shr_wrap(24).to_u8_wrap())
		.append(checksum.shr_wrap(16).to_u8_wrap())
		.append(checksum.shr_wrap(8).to_u8_wrap())
		.append(checksum.to_u8_wrap())
	if framed_bytes.len() > bound {
		return Err(OutputBoundExceeded({ bound, attempted: framed_bytes.len() }))
	}
	total = KernelDeflate.Work.add(work, stream_work(input.len(), framed_bytes.len()))?

	## A retained chunk should only own the compressed bytes, even when
	## a large, repetitive input compresses to a handful of bytes.
	Ok({ bytes: framed_bytes.release_excess_capacity(), compressor: KernelDeflate.Compressor.{ codec: next, level, work: total } })
}

stream_work : U64, U64 -> KernelDeflate.Work
stream_work = |input_bytes, emitted_bytes| KernelDeflate.Work.{
	emitted_bytes,
	input_bytes,
	max_chunk_bytes: emitted_bytes,
	streams: 1,
}

adler32 : List(U8) -> U64
adler32 = |bytes| {
	var $a = 1
	var $b = 0
	var $index = 0
	length = bytes.len()
	while $index < length {
		end = $index + U64.min(length - $index, adler_batch_bytes)
		# Both sums start below 65521. After n bytes, the larger sum is
		# at most 65520 * (n + 1) + 255 * n * (n + 1) / 2, which fits
		# even in U32 for n <= 5552. Addition preserves residues, so
		# reducing once per batch gives the same RFC 1950 checksum.
		while $index < end {
			$a = $a + list_at_u8(bytes, $index).to_u64()
			$b = $b + $a
			$index = $index + 1
		}
		$a = U64.mod_by($a, adler_modulus)
		$b = U64.mod_by($b, adler_modulus)
	}
	$b.shl_wrap(16).bitwise_or($a)
}

add_work_totals : KernelDeflate.Work, KernelDeflate.Work -> Try(KernelDeflate.Work, KernelDeflate.Error)
add_work_totals = |left, right| {
	Ok(
		KernelDeflate.Work.{
			emitted_bytes: checked_add(left.emitted_bytes, right.emitted_bytes)?,
			input_bytes: checked_add(left.input_bytes, right.input_bytes)?,
			max_chunk_bytes: U64.max(left.max_chunk_bytes, right.max_chunk_bytes),
			streams: checked_add(left.streams, right.streams)?,
		},
	)
}

checked_add : U64, U64 -> Try(U64, KernelDeflate.Error)
checked_add = |left, right| match U64.plus_try(left, right) {
	Err(Overflow) => Err(ArithmeticOverflow)
	Ok(total) => Ok(total)
}

list_at_u8 : List(U8), U64 -> U8
list_at_u8 = |list, index| match list.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => {
		crash "DEFLATE byte index invariant failed"
	}
}

is_round_trip : List(U8), List(U8) -> Bool
is_round_trip = |zlib, input| {
	raw = zlib.sublist({ start: 2, len: zlib.len() - 6 })
	match Deflate.decompress(raw, { max_output: input.len(), expected_size: Declared(input.len()) }) {
		Ok(bytes) => bytes == input
		Err(_) => False
	}
}

## The canonical empty stream keeps the compact fixed-block representation.
expect {
	plan = KernelDeflate.Plan.prepare([], KernelDeflate.Level.balanced, KernelDeflate.Limits.make({ max_input_bytes: 0, max_output_bytes: 8 }))?
	result = KernelDeflate.to_bytes(plan)?
	result.bytes == [120, 156, 3, 0, 0, 0, 0, 1] and KernelDeflate.Work.streams(result.work) == 1
}

## Limits reject input and output bounds before compression begins.
expect {
	input = [1, 2, 3]
	too_much_input = KernelDeflate.Plan.prepare(input, KernelDeflate.Level.balanced, KernelDeflate.Limits.make({ max_input_bytes: 2, max_output_bytes: 100 }))
	too_much_output = KernelDeflate.Plan.prepare(input, KernelDeflate.Level.balanced, KernelDeflate.Limits.make({ max_input_bytes: 3, max_output_bytes: 1 }))
	match too_much_input {
		Err(InputLimitExceeded({ attempted, limit })) => attempted == 3 and limit == 2
		_ => False
	} and match too_much_output {
		Err(OutputLimitExceeded({ attempted, limit })) => attempted > 1 and limit == 1
		_ => False
	}
}

## A nonempty stream is framed, checksummed, round-trips, and stays under its
## bound at every level, with the level's FLEVEL in a valid zlib header.
expect {
	input = Str.to_utf8("the cat, the cat, the cat, the cat, the cat, the cat, the cat")
	framed(input, KernelDeflate.Level.fastest, 1) and
		framed(input, KernelDeflate.Level.balanced, 156) and
			framed(input, KernelDeflate.Level.smallest, 218)
}

## Higher levels never produce a longer stream on repetitive content.
expect {
	input = Str.to_utf8("BT /F1 12 Tf [<0001> -3 <0002>] TJ ET\nBT /F1 12 Tf [<0003> -3 <0004>] TJ ET\nBT /F1 12 Tf [<0001> -3 <0002>] TJ ET\n0 0 1 rg 10 10 m 20 20 l S\n")
	fastest = compressed_length(input, KernelDeflate.Level.fastest)
	balanced = compressed_length(input, KernelDeflate.Level.balanced)
	smallest = compressed_length(input, KernelDeflate.Level.smallest)
	smallest > 0 and smallest <= balanced and balanced <= fastest
}

## Incompressible input stays inside the stored-block bound.
expect {
	input = List.repeat(0, 12000).map_with_index(|_, index| ((index * 2654435761).shr_wrap(13)).to_u8_wrap())
	bound = KernelDeflate.bound_for_input(input.len())?
	plan = KernelDeflate.Plan.prepare(input, KernelDeflate.Level.balanced, KernelDeflate.Limits.make({ max_input_bytes: input.len(), max_output_bytes: bound }))?
	result = KernelDeflate.to_bytes(plan)?
	result.bytes.len() <= bound and is_round_trip(result.bytes, input)
}

## Compression is deterministic: equal input gives equal bytes.
expect {
	input = Str.to_utf8("BT /F1 12 Tf [<0001> -3 <0002>] TJ ET\nBT /F1 12 Tf [<0001> -3 <0002>] TJ ET\n")
	bound = KernelDeflate.bound_for_input(input.len())?
	limits = KernelDeflate.Limits.make({ max_input_bytes: input.len(), max_output_bytes: bound })
	first = KernelDeflate.to_bytes(KernelDeflate.Plan.prepare(input, KernelDeflate.Level.balanced, limits)?)?
	second = KernelDeflate.to_bytes(KernelDeflate.Plan.prepare(List.concat([], input), KernelDeflate.Level.balanced, limits)?)?
	first.bytes == second.bytes
}

## Reusing the tables across the short-input boundary must never carry
## history from an earlier stream. Each stream must decode on its own.
expect {
	short = Str.to_utf8("BT /F1 12 Tf [<0001> -3 <0002>] TJ ET\n")
	inputs = [short, List.repeat(42, Deflate.short_input_limit), [], short, List.repeat(42, Deflate.short_input_limit + 1), short]
	level = KernelDeflate.Level.balanced
	var $compressor = KernelDeflate.Compressor.start(level)
	var $total = KernelDeflate.Work.zero
	var $same = True
	for input in inputs {
		bound = KernelDeflate.bound_for_input(input.len())?
		limits = KernelDeflate.Limits.make({ max_input_bytes: input.len(), max_output_bytes: bound })
		fresh = KernelDeflate.to_bytes(KernelDeflate.Plan.prepare(input, level, limits)?)?
		$total = KernelDeflate.Work.add($total, fresh.work)?
		actual = KernelDeflate.Compressor.compress($compressor, input)?
		$compressor = actual.compressor
		$same = $same and actual.bytes == fresh.bytes and is_round_trip(actual.bytes, input)
	}
	$same and KernelDeflate.Compressor.work(KernelDeflate.Compressor.release($compressor)) == $total
}

## Adler-32 of "Wikipedia" is the RFC 1950 worked value 0x11E60398.
expect adler32(Str.to_utf8("Wikipedia")) == 0x11E60398

## Independent zlib.adler32 values for maximum bytes around the first batch
## boundary, and two complete batches followed by a one-byte tail.
expect {
	bytes = List.repeat(255, 11105)
	adler32(bytes.take_first(5551)) == 0x56039A8D and
		adler32(bytes.take_first(5552)) == 0xF18F9B8C and
			adler32(bytes.take_first(5553)) == 0x8E299C8B and
				adler32(bytes) == 0x37A33825
}

framed : List(U8), KernelDeflate.Level, U8 -> Bool
framed = |input, level, flag| {
	bound = match KernelDeflate.bound_for_input(input.len()) {
		Ok(value) => value
		Err(_) => 0
	}
	match KernelDeflate.Plan.prepare(input, level, KernelDeflate.Limits.make({ max_input_bytes: input.len(), max_output_bytes: bound })) {
		Err(_) => False
		Ok(plan) => match KernelDeflate.to_bytes(plan) {
			Err(_) => False
			Ok(result) => {
				header = result.bytes.sublist({ start: 0, len: 2 })
				trailer = result.bytes.sublist({ start: result.bytes.len() - 4, len: 4 })
				checksum = adler32(input)
				header == [120, flag] and
					(120 * 256 + flag.to_u64()) % 31 == 0 and
						trailer == [checksum.shr_wrap(24).to_u8_wrap(), checksum.shr_wrap(16).to_u8_wrap(), checksum.shr_wrap(8).to_u8_wrap(), checksum.to_u8_wrap()] and
							is_round_trip(result.bytes, input) and
								result.bytes.len() < input.len() and
									result.bytes.len() <= bound and
										KernelDeflate.Work.input_bytes(result.work) == input.len() and
											KernelDeflate.Work.emitted_bytes(result.work) == result.bytes.len()
			}
		}
	}
}

compressed_length : List(U8), KernelDeflate.Level -> U64
compressed_length = |input, level| {
	limits = KernelDeflate.Limits.make({ max_input_bytes: input.len(), max_output_bytes: input.len() + 64 })
	match KernelDeflate.Plan.prepare(input, level, limits) {
		Err(_) => 0
		Ok(plan) => match KernelDeflate.to_bytes(plan) {
			Err(_) => 0
			Ok(result) => result.bytes.len()
		}
	}
}
