import pdf.Pdf

OutputOracle :: [].{

	## A deterministic package defect still fails the property. Compare the
	## full diagnostic batch, including each location and authored path.
	same_rejection : Pdf.Error, Pdf.Error -> Bool
	same_rejection = |first, second| match (first, second) {
		(InvalidDocument(a), InvalidDocument(b)) => {
			for diagnostic in a.diagnostics {
				if diagnostic.code == InternalInvariant {
					return False
				}
			}
			a == b
		}
		(InvalidMetadata(a), InvalidMetadata(b)) => a == b
		(InvalidFontSelection(a), InvalidFontSelection(b)) => a == b
		(InvalidFontResource(a), InvalidFontResource(b)) => a == b
		(InvalidNavigation(a), InvalidNavigation(b)) => a == b
		_ => False
	}

}
