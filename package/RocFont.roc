import Font
import Theme
import KernelBuiltInFont
import shaping.Font as BuiltInFaces

## The fonts that come with the package: Inter, Merriweather and Fira Code. Each
## face is its own value. An application contains only the faces that it names.
RocFont :: [].{
	inter_regular : Font.Asset
	inter_regular = packaged(BuiltInFaces.sans_bytes)

	inter_bold : Font.Asset
	inter_bold = packaged(BuiltInFaces.sans_bold_bytes)

	inter_italic : Font.Asset
	inter_italic = packaged(BuiltInFaces.sans_italic_bytes)

	inter_bold_italic : Font.Asset
	inter_bold_italic = packaged(BuiltInFaces.sans_bold_italic_bytes)

	merriweather_regular : Font.Asset
	merriweather_regular = packaged(BuiltInFaces.serif_bytes)

	merriweather_bold : Font.Asset
	merriweather_bold = packaged(BuiltInFaces.serif_bold_bytes)

	merriweather_italic : Font.Asset
	merriweather_italic = packaged(BuiltInFaces.serif_italic_bytes)

	merriweather_bold_italic : Font.Asset
	merriweather_bold_italic = packaged(BuiltInFaces.serif_bold_italic_bytes)

	fira_code_regular : Font.Asset
	fira_code_regular = packaged(BuiltInFaces.mono_bytes)

	fira_code_bold : Font.Asset
	fira_code_bold = packaged(BuiltInFaces.mono_bold_bytes)

	inter : Font.FamilyAssets
	inter = { regular: inter_regular, bold: inter_bold, italic: inter_italic, bold_italic: inter_bold_italic }

	merriweather : Font.FamilyAssets
	merriweather = { regular: merriweather_regular, bold: merriweather_bold, italic: merriweather_italic, bold_italic: merriweather_bold_italic }

	## Fira Code has no italic faces.
	fira_code : Font.FamilyAssets
	fira_code = { regular: fira_code_regular, bold: fira_code_bold }

	## All three families. This adds all ten faces to the application.
	families : Font.Families
	families = { sans: inter, serif: merriweather, mono: fira_code }

	## A small sans face for editable form text: `Pdf.Options.form_font`.
	form_sans : Font.Asset
	form_sans = packaged(KernelBuiltInFont.bytes)

	Faces : {
		body : Font.FaceId,
		heading : Font.FaceId,
		strong : Font.FaceId,
		emphasis : Font.FaceId,
		strong_emphasis : Font.FaceId,
		inline_code : Font.FaceId,
		source_code : Font.FaceId,
		sans : Font.FamilyFaces,
		serif : Font.FamilyFaces,
		mono : Font.FamilyFaces,
		registry : Font.Registry,
	}

	## Validate all ten faces and return their handles with the updated registry.
	## A failed registration leaves the input registry unchanged.
	register : Font.Registry, Font.ValidationLimits -> Try(Faces, Font.ResourceError)
	register = |registry, limits| {
		registration = { provision: BuiltIn, scripts: [Font.Script.from_iso15924("Latn")] }
		sans = registry.register({ bytes: RocFont.inter_regular.bytes(), registration, limits })?
		sans_face = sans.face
		sans_bold = sans.registry.register({ bytes: RocFont.inter_bold.bytes(), registration, limits })?
		sans_bold_face = sans_bold.face
		sans_italic = sans_bold.registry.register({ bytes: RocFont.inter_italic.bytes(), registration, limits })?
		sans_italic_face = sans_italic.face
		sans_bold_italic = sans_italic.registry.register({ bytes: RocFont.inter_bold_italic.bytes(), registration, limits })?
		sans_bold_italic_face = sans_bold_italic.face
		serif = sans_bold_italic.registry.register({ bytes: RocFont.merriweather_regular.bytes(), registration, limits })?
		serif_face = serif.face
		serif_bold = serif.registry.register({ bytes: RocFont.merriweather_bold.bytes(), registration, limits })?
		serif_bold_face = serif_bold.face
		serif_italic = serif_bold.registry.register({ bytes: RocFont.merriweather_italic.bytes(), registration, limits })?
		serif_italic_face = serif_italic.face
		serif_bold_italic = serif_italic.registry.register({ bytes: RocFont.merriweather_bold_italic.bytes(), registration, limits })?
		serif_bold_italic_face = serif_bold_italic.face
		mono = serif_bold_italic.registry.register({ bytes: RocFont.fira_code_regular.bytes(), registration, limits })?
		mono_face = mono.face
		mono_bold = mono.registry.register({ bytes: RocFont.fira_code_bold.bytes(), registration, limits })?
		mono_bold_face = mono_bold.face
		Ok({
			body: sans_face,
			heading: sans_bold_face,
			strong: sans_bold_face,
			emphasis: sans_italic_face,
			strong_emphasis: sans_bold_italic_face,
			inline_code: mono_face,
			source_code: mono_face,
			sans: {
				regular: sans_face,
				bold: Available(sans_bold_face),
				italic: Available(sans_italic_face),
				bold_italic: Available(sans_bold_italic_face),
			},
			serif: {
				regular: serif_face,
				bold: Available(serif_bold_face),
				italic: Available(serif_italic_face),
				bold_italic: Available(serif_bold_italic_face),
			},
			mono: {
				regular: mono_face,
				bold: Available(mono_bold_face),
				italic: Unavailable,
				bold_italic: Unavailable,
			},
			registry: mono_bold.registry,
		})
	}

	## Apply packaged family roles without changing sizes, spacing or colours.
	theme : Faces, Theme -> Theme
	theme = |faces, base| {
		{
			..base,
			face: faces.body,
			family: Registered(faces.sans),
			font_selection: StyleFaces,
			source_code: Face(faces.source_code),
			body: { ..base.body, face: ThemeFace },
			title: { ..base.title, face: Face(faces.heading) },
			headings: { ..base.headings, all: { ..base.headings.all, face: Face(faces.heading) } },
			inline: { ..base.inline, code: { ..base.inline.code, font: Family(Registered(faces.mono)) } },
		}
	}

	## Include these OFL notices when redistributing the corresponding fonts.
	licenses : { sans : Str, serif : Str, mono : Str }
	licenses = { sans: BuiltInFaces.sans_licence, serif: BuiltInFaces.serif_licence, mono: BuiltInFaces.mono_licence }
}

packaged : List(U8) -> Font.Asset
packaged = |bytes| match Font.Asset.from_bytes(bytes, Font.ValidationLimits.default) {
	Ok(asset) => asset
	Err(_) => crash "a font of the package failed its validation"
}
