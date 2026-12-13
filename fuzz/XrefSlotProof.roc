import star.Target
import star.Solve
import pdf.KernelFileLayout

XrefSlotProof :: [].{
	compressed_slot_target : Target
	compressed_slot_target = Solve.prove_target(compressed_slot)

	direct_offset_target : Target
	direct_offset_target = Solve.prove_target(direct_offset)
}

## All 47-bit stream ordinals and 16-bit member indices fit the tagged slot.
compressed_slot : Solve.ProofTarget({ stream : Solve.Uint, member : Solve.Uint })
compressed_slot = {
	name: "roc-pdf-solve-compressed-slot",
	variable_names: ["stream", "member"],
	vars: {
		stream: Solve.u64_in(0, 0x7FFFFFFFFFFF),
		member: Solve.u64_in(0, 0xFFFF),
	}.Solve,
	claim: |input| {
		slot = KernelFileLayout.CompressedSlot.pack(input.stream, input.member)
		Solve.all([
			KernelFileLayout.CompressedSlot.marker_bits(slot).eq(0x8000000000000000),
			KernelFileLayout.CompressedSlot.stream(slot).eq(input.stream),
			KernelFileLayout.CompressedSlot.member(slot).eq(input.member),
		])
	},
	budget: 1000,
}

## Compressed slots preserve the marker, stream ordinal and member index.
expect Solve.prove_within(compressed_slot.vars, compressed_slot.claim, compressed_slot.budget) == Ok(Proved)

## Offsets in the untagged range always have the marker clear.
direct_offset : Solve.ProofTarget(Solve.Uint)
direct_offset = {
	name: "roc-pdf-solve-direct-offset",
	variable_names: ["offset"],
	vars: Solve.u64_in(0, 0x7FFFFFFFFFFFFFFF),
	claim: |offset| KernelFileLayout.CompressedSlot.marker_bits(offset).eq(0),
	budget: 1000,
}

## Every direct offset leaves the compression marker clear.
expect Solve.prove_within(direct_offset.vars, direct_offset.claim, direct_offset.budget) == Ok(Proved)

## Concrete and symbolic packing agree at the largest representable slot.
expect {
	stream = 0x7FFFFFFFFFFF
	member = 0xFFFF
	slot = KernelFileLayout.compressed_entry(stream, member)
	symbolic = KernelFileLayout.CompressedSlot.pack(Solve.Uint.from_u64(stream), Solve.Uint.from_u64(member))
	symbolic.eval() == Ok(slot) and
		KernelFileLayout.is_compressed_entry(slot) and
			KernelFileLayout.compressed_stream(slot) == stream and
				KernelFileLayout.compressed_member(slot) == member and
					!KernelFileLayout.is_compressed_entry(0x7FFFFFFFFFFFFFFF)
}
