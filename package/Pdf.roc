import KernelSort
import KernelDrawingGroups
import KernelDrawingPath
import KernelAssociatedFiles
import KernelAssociatedObjects
import KernelWidgetFields
import Color
import Conformance
import Document
import Font
import Image
import KernelLex
import KernelColumnLayout
import KernelDeflate
import KernelEmit
import KernelFacadePipeline
import KernelFont
import KernelFontPlan
import KernelMetadata
import KernelNavigation
import KernelPdfA4
import KernelPdfUa2
import KernelSrgbProfile
import KernelXmp
import Metadata
import Semantics
import KernelFacadeFonts
import RocFont
import KernelFacadeFragments
import KernelFacadeFailure
import KernelFacadeFurniture
import KernelFacadeImages
import KernelFacadeLabels
import KernelFacadeLines
import KernelFacadeOutput
import KernelFacadePages
import KernelFacadeReport
import KernelFacadeReferences
import KernelFacadeScenes
import KernelFacadeSemantics
import KernelFacadeShape
import KernelFacadeSources
import KernelFacadeText
import KernelColor
import KernelContent
import KernelObjectPlan
import KernelTaggedTextStructure
import KernelImage
import KernelLineLayout
import KernelPageLayout
import KernelPdfFont
import KernelPdfText
import KernelScene
import KernelUnicode
import KernelObject
import KernelSeal
import KernelStructure
import KernelSemantics
import KernelShape
import KernelTextSemantics
import Layout
import Scene
import Theme

Pdf :: [].{
	Profile := [AccessibleArchive, AccessibleArchiveWithFiles, AccessibleForm, Archive, ArchiveWithFiles, Standard].{
		is_eq : _
	}

	## Opt into the WTPDF 1.0 accessibility declaration with an accessible profile.
	## The package checks the supported output rules on a best-effort basis.
	WtpdfDeclaration := [DeclareAccessibility, NoWtpdfDeclaration].{
		is_eq : _
	}

	## The fonts of a document. The package selects no font by itself.
	##
	## - `Families` gives the fonts behind the family names of the theme.
	##   `RocFont.families` holds Inter, Merriweather and Fira Code. The
	##   application contains only the assets that it names.
	## - `Registered` gives a registry, and the theme selects its faces.
	## - `RegisteredWith` gives both, for a theme that uses the two forms.
	FontSource := [Families(Font.Families), Registered(Font.Registry), RegisteredWith({ families : Font.Families, registry : Font.Registry })]

	## The size of every page. `A4` is 595 × 842 pt and `Letter` 612 × 792 pt;
	## `A4Landscape` and `LetterLandscape` swap their width and height.
	## `Custom` accepts whole-point sides from 3 to 14,400 for portability.
	## Other dimensions produce `layout.page_size`. Margins and page templates apply to
	## every size unchanged, so a size too small for them is rejected by the
	## ordinary layout checks, never shrunk.
	PageSize := [A4, A4Landscape, Custom({ height : Layout.Unit, width : Layout.Unit }), Letter, LetterLandscape].{
		is_eq : _
	}

	ChunkRetention := [OwnChunks, ShareUnchangedResources].{
		is_eq : _
	}

	## How hard to compress the document's streams: a trade between file
	## size and generation time. Every choice writes a complete, valid file
	## with the same content, pages, structure, and conformance; only the
	## size of the compressed data and the time spent producing it differ.
	##
	## - `Balanced` (the default) generates quickly and writes compact files.
	## - `Smallest` writes the smallest files the package can produce, for
	##   documents that are stored, archived, or downloaded many times, and
	##   takes noticeably longer to generate.
	## - `Fastest` generates fastest and writes larger files, for documents
	##   that are short-lived or immediately recompressed.
	##
	## Identical documents and options always produce identical bytes.
	Compression := [Balanced, Fastest, Smallest].{
		is_eq : _
	}

	## Stable roadmap feature identity carried by `FeatureUnavailable` diagnostics.
	Feature : Document.Feature

	## Opaque inline content of a rich paragraph. Each constructor below fixes
	## the semantic role its content becomes; `Theme` decides presentation.
	SourceForeground : Document.SourceForeground
	SourceTabs : Document.SourceTabs
	SourceBlockProps : Document.SourceBlockProps
	SourceBudgets : Document.SourceBudgets
	ArtifactTextBudgets : Document.ArtifactTextBudgets

	ContentsEntryProps : Document.ContentsEntryProps
	PageReferenceProps : Document.PageReferenceProps
	FlowPageReferenceProps : Document.FlowPageReferenceProps
	PageReferenceNumbering : Document.PageReferenceNumbering

	Inline : Document.Inline

	## One list item: its body blocks, with a generated label.
	ListItem : Document.ListItem

	## Generated number styles of a numbered list.
	NumberStyle : Document.NumberStyle

	## The strength of a keep-with-next: `Required` is a mandatory layout
	## constraint; `Preferred` is a ranked preference that may be relaxed.
	Keep : Document.Keep

	## One table column: how it is sized and how its cell text aligns.
	## `Fixed` is an exact width; `Share(n)` takes `n` shares of the width
	## left after fixed and content columns; `Content` takes its widest
	## content, reduced toward its widest unbreakable word only as needed.
	Column : Document.TableColumn

	## How content aligns inside its box: table cell text in its column, or
	## furniture content inside a reserved width.
	Align : Document.ColumnAlign

	## One table row of cells, from `row`.
	Row : Document.Row

	## One table cell, from `cell` or `header_cell`.
	Cell : Document.Cell

	## Geometry and paint shared by data and header cells.
	CellKey : Document.CellKey
	HeaderAssociations : Document.HeaderAssociations
	CellProps : Document.CellProps
	CellAlign : Document.CellAlign
	CellFill : Document.CellFill

	## A required scope and the header cell's optional layout overrides.
	HeaderCellProps : Document.HeaderCellProps

	## The cells a header cell heads: the data cells below it in its columns
	## (`Column`), the data cells of its row (`Row`), or both.
	Scope : Document.HeaderScope

	## Whether a body row may break across pages at a line boundary
	## (`SplitRows`, or `SplitSpans` for row-spanning cells), or moves whole
	## to the next page (`KeepRows`).
	RowSplit : Document.RowSplit

	## The first page's template: header, lead, and footer regions and the
	## gap between each present region and the body flow.
	FirstPageTemplate : Document.FirstPageTemplate

	## The template of every page after the first.
	PageTemplate : Document.PageTemplate

	## A header or footer region: a reserved height and three slots of
	## stacked furniture, or no region.
	Region : Document.Region

	## The first page's lead region of semantic blocks, or none.
	LeadRegion : Document.LeadRegion

	## One page furniture item: a line of furniture text or a decorative
	## drawing.
	Furniture : Document.Furniture

	## How a figure meets the flow region: `Exact` (the default) keeps its
	## authored size and rejects a figure that does not fit;
	## `ScaleToFit({ minimum_percent })` scales the drawing (never its
	## caption) uniformly by the largest factor at most one that fits.
	FigureFit : Document.FigureFit

	## A custom block from a separately authored extension (the custom-block
	## seam). The extension supplies ordinary blocks (paragraphs and rich
	## paragraphs), which keep their semantics inside a `Div`, and the
	## measurement it performed: the block's `size` in the flow and the
	## `inset` of its content on every side. The package lays the content
	## out at `size.width` less twice the inset and proves that it fits
	## `size.height` less twice the inset (`layout.custom_block_measure`
	## otherwise); the block then occupies exactly `size.height`. `panel` is
	## a decorative drawing of solid paths in box-local coordinates (origin
	## at the box's bottom-left corner, y upward), painted behind the
	## content as a `Decoration` artifact owned by the block.
	## `fragmentation` is `Unsplittable`, the only supported value: the
	## block moves whole to the next page, and one taller than a page flow
	## region is `layout.oversize_block`. No PDF operators, private stores,
	## or pagination callbacks are part of this contract.
	CustomBlock := {
		contents : List(Document.Block),
		fragmentation : [Unsplittable] ?? Unsplittable,
		inset : Layout.Unit ?? 0,
		name : Str,
		panel : Scene.Drawing ?? Scene.Drawing.empty,
		size : Layout.Size,
	}

	## A measured flow callout: its paragraphs, lists, source, figures,
	## tables and nested callouts keep their semantics in one Div across
	## pages. Every accepted fragment repeats the rectangular panel and
	## padding. Unsplittable moves the complete callout as a required unit.
	Callout := {
		contents : List(Document.Block),
		name : Str,
		padding : Layout.Unit ?? 8,
		fragmentation : [Lines, Unsplittable] ?? Lines,
		panel : Document.CalloutPanel ?? { fill: NoFill, border: Border({ color: Theme.black, width: 1 }) },
	}
	CalloutPanel : Document.CalloutPanel

	## A paginated document: its semantic `contents`, its `language`, and
	## its metadata `title` (all required), and its navigation and page
	## furniture, each empty unless given: the `outline` over authored
	## destination names in dense preorder, `page_labels` ranges keyed by
	## physical page index, `page_templates` (`Templates({ first,
	## continuation })`, or `NoTemplates` for the theme's body frame on every
	## page), and the `created` and `modified` metadata timestamps
	## (`Explicit("2026-09-14T00:00:00Z")` in the canonical UTC form, or
	## `Omitted`). The package never reads a clock: an omitted timestamp
	## omits its XMP property.
	DocumentProps := {
		contents : List(Document.Block),
		created : Metadata.TimestampInput ?? Omitted,
		language : Str,
		modified : Metadata.TimestampInput ?? Omitted,
		outline : List(Document.OutlineEntry) ?? [],
		page_labels : List(Document.PageLabelRange) ?? [],
		page_templates : PageTemplates ?? NoTemplates,
		title : Str,
	}

	## A document's page templates, or none.
	PageTemplates : [NoTemplates, Templates({ continuation : PageTemplate, first : FirstPageTemplate })]

	## How a numbered list labels its items: from `start` (1 unless
	## given) in `style` (`Decimal` unless given).
	NumberedList := { start : U64 ?? 1, style : NumberStyle ?? Decimal }

	## A table: its caption (`Pdf.caption(...)` or `Pdf.no_caption`), its
	## column declarations, and its header, body, and footer rows in
	## logical order. Header and footer rows default to none (a table
	## still needs a header cell somewhere), and rows are kept whole
	## (`KeepRows`) unless `row_split` chooses a split policy.
	TableProps := {
		body_rows : List(Row),
		caption : Document.Caption,
		columns : List(Column),
		footer_rows : List(Row) ?? [],
		header_rows : List(Row) ?? [],
		row_split : RowSplit ?? KeepRows,
	}

	## A header or footer region of positive `height`: its `start`,
	## `center`, and `end` slot stacks (empty unless given), an optional
	## `backdrop` drawing behind them, and a `slot_inset` that moves the
	## stacks inside the region's outer edge (zero unless given).
	RegionProps := {
		backdrop : Backdrop ?? NoBackdrop,
		center : List(Furniture) ?? [],
		end : List(Furniture) ?? [],
		height : Layout.Unit,
		slot_inset : Layout.Unit ?? 0,
		start : List(Furniture) ?? [],
	}

	## A region's backdrop: none, or a decorative drawing.
	Backdrop : Document.Backdrop

	## The first page's template: header and footer regions (none unless
	## given), the gap between them and the body (zero unless given), and a
	## lead region of semantic blocks below the header (none unless given).
	FirstPageTemplateProps := {
		footer : Region ?? Pdf.no_region,
		gap : Layout.Unit ?? 0,
		header : Region ?? Pdf.no_region,
		lead : LeadRegion ?? Pdf.no_lead,
	}

	## The template of every page after the first.
	PageTemplateProps := {
		footer : Region ?? Pdf.no_region,
		gap : Layout.Unit ?? 0,
		header : Region ?? Pdf.no_region,
	}

	## An in-flow decoration: its drawing, the space kept `above` it and
	## `below` it before the next block (zero unless given; a negative
	## `below` overlaps the next block), and whether it paints in `Front`
	## of the page's text (the default) or `Behind` it.
	DecorationProps := {
		above : Layout.Unit ?? 0,
		below : Layout.Unit ?? 0,
		drawing : Scene.Drawing,
		layer : DecorationLayer ?? Front,
	}

	## Whether a decoration paints after the page's text or before it.
	DecorationLayer : [Behind, Front]

	## A figure: its drawing, its required alternative text, its caption
	## (`Pdf.caption(...)` or `Pdf.no_caption`), and how it meets the flow
	## region (`Exact` unless given). `ScaleToFit({ minimum_percent })`
	## scales the drawing uniformly by the largest factor at most one (in
	## thousandths) that fits the flow width and the smallest page flow
	## height together with its caption; a factor below the floor is
	## `document.figure_oversize`, and a floor above 100 is
	## `document.figure_fit`.
	FigureProps := {
		alt : Str,
		caption : Document.Caption,
		drawing : Scene.Drawing,
		fit : FigureFit ?? Exact,
	}

	## The bounded, read-only preparation report returned beside a prepared
	## document by `prepare_with_report`. `facts` are mechanically proven
	## observations of the preparation; `obligations` are the human-review
	## obligations the document carries, which no preparation can discharge.
	## Every observation names the authored location it comes from as a
	## path such as `contents[2].contents[0]` or
	## `contents[3].inlines[1]`, the same paths diagnostics use. Pages are
	## numbered from 1. The report holds no PDF object identity, compiler
	## stage, or resource payload, and building it never changes the
	## prepared document's bytes.
	Report : { facts : ReportFacts, obligations : List(ReportObligation) }

	## - `title` and `language` are the authored metadata title and document
	##   language (author assertions).
	## - `pages` summarizes each final page: its number and fragment count.
	## - `blocks` lists every leaf block in logical reading order with its
	##   structure role and its final layout: first and last page and
	##   fragment count.
	## - `alternatives` lists authored alternatives and assertions: figure
	##   alternative text, abbreviation expansions, and nested languages.
	## - `outcomes` lists layout-policy outcomes.
	## - `coverage` lists, per leaf block, the text each output font and
	##   script covers (consecutive runs merged), in scalars.
	ReportFacts : {
		alternatives : List(ReportAlternative),
		blocks : List(ReportBlock),
		coverage : List(ReportCoverage),
		language : Str,
		outcomes : List(ReportOutcome),
		pages : List(ReportPage),
		title : Str,
	}
	ReportPage : { fragments : U64, page : U64 }
	ReportBlock : { first_page : U64, fragments : U64, last_page : U64, path : Str, role : Str }
	ReportAlternative : { kind : [Alternative, Expansion, Language], path : Str, text : Str }
	ReportCoverage : { font : U64, path : Str, scalars : U64, script : Str }

	## A layout-policy outcome: a ranked preference the accepted pagination
	## relaxed (at its declaring block), each figure's applied scale in
	## thousandths with its fit policy, each page on which a continued table
	## repaints its header rows, each page on which a split table row
	## continues, and the page and measured height of each custom block.
	ReportOutcome : [
		PageReferenceResolved({ path : Str, destination : Str, page : U64, value : Str }),
		PageScopeApplied({ page : U64, path : Str, part : [Opening, Continuation], running_label : Str }),
		CalloutFragmentPlaced({ page : U64, part : [First, Last, Middle, Whole], path : Str, name : Str, rect : Layout.Rect }),
		CustomBlockPlaced({ height : Layout.Unit, name : Str, page : U64, path : Str }),
		FigureScale({ fit : [Exact, ScaleToFit], path : Str, scale : U64 }),
		PreferenceRelaxed({ page : U64, path : Str, preference : [AuthorKeep, FooterCarry, HeadingKeep, Orphan, Widow] }),
		RepeatedHeader({ page : U64, path : Str, rows : U64 }),
		RowContinued({ page : U64, path : Str }),

		## Accepted source-panel placement, including empty source rows.
		## Pages and visual_lines.first are one-based; rect is page-local.
		SourceFragmentPlaced({ page : U64, part : [First, Last, Middle, Whole], path : Str, rect : Layout.Rect, visual_lines : { count : U64, first : U64 } }),
	]

	## A human-review obligation at an authored location. Combined-profile
	## preparation adds document-level checks for semantics, title, text
	## equivalence, artifact classification, page labels and embedding rights,
	## with outline and annotation order obligations where applicable.
	ReportObligation : {
		obligation : [
			AlternativeTextMeaningful,
			AnnotationOrderMeaningful,
			AttachmentPurposeMeaningful,
			AttachmentSupplemental,
			ArtifactClassificationMeaningful,
			DocumentTitleAccurate,
			ExpansionAccurate,
			FontEmbeddingRightsConfirmed,
			LanguageAccurate,
			LinkPurposeMeaningful,
			OutlineMeaningful,
			PageLabelsAccurate,
			ReadingOrderMeaningful,
			StructureMeaningful,
			TableHeadersMeaningful,
			TextEquivalentAccurate,
		],
		path : Str,
	}

	## The report's explicit budget: its total entry count (65,536 unless
	## given) and the bytes of its materialized paths and texts (4 MiB
	## unless given). A report that would exceed either fails with
	## `report.budget_exceeded` and no prepared document; no entry or
	## obligation is ever silently omitted.
	ReportBudget := { max_entries : U64 ?? 65536, max_text_bytes : U64 ?? 4194304 }

	## The document's ordinary preparation options and independent report budget.
	ReportProps := { options : Options, budget : ReportBudget ?? {} }

	## Every facade failure is typed. `InvalidDocument` is a bounded diagnostic
	## batch and preparation emits no partial bytes on any error.
	Error := [
		InternalGenerationFailure,
		InvalidDocument(Conformance.DiagnosticBatch),
		InvalidFontResource(Font.ResourceError),
		InvalidFontSelection(List(Font.PlanError)),
		InvalidMetadata(Metadata.Error),
		InvalidNavigation(Document.NavigationError),
	].{

		## A readable rendering for `Str.inspect` and `dbg`, so an app whose
		## `main!` returns `Err(PdfFailed(error))` prints each diagnostic as
		## `code at path: message`. The wording is for people and is not a
		## stability contract: branch on the typed payload instead.
		to_inspect : Error -> Str
		to_inspect = |error| match error {
			InternalGenerationFailure => "Pdf.Error.InternalGenerationFailure"
			InvalidDocument(batch) => {
				count = batch.diagnostics.len()
				var $text = "Pdf.Error.InvalidDocument (${count.to_str()} ${if (count == 1) "diagnostic" else "diagnostics"}"
				$text = match batch.truncation {
					Complete => "${$text}):"
					Truncated => "${$text}, truncated):"
				}
				for diagnostic in batch.diagnostics {
					local_code = match diagnostic.feature {
						Feature(name) => name
						NoFeature => Str.inspect(diagnostic.code)
					}
					location = if (diagnostic.details.is_empty()) "" else " at ${Str.join_with(diagnostic.details, ", ")}"
					$text = "${$text}\n  ${local_code}${location}: ${diagnostic.message}"
				}
				$text
			}
			InvalidFontResource(problem) => "Pdf.Error.InvalidFontResource(${Str.inspect(problem)})"
			InvalidFontSelection(problems) => "Pdf.Error.InvalidFontSelection(${Str.inspect(problems)})"
			InvalidMetadata(problem) => "Pdf.Error.InvalidMetadata(${Str.inspect(problem)})"
			InvalidNavigation(problem) => "Pdf.Error.InvalidNavigation(${Str.inspect(problem)})"
		}
	}

	## Capacity limits installed for each preparation. A caller can lower a
	## limit to constrain the workload or raise it for a larger document.
	## Related stage limits use the same budget or a checked derived bound.
	Budgets := {
		max_content_items : U64 ?? 16384,
		max_container_depth : U64 ?? 16,
		max_inline_depth : U64 ?? 8,
		max_list_depth : U64 ?? 4,
		max_semantic_depth : U64 ?? 48,
		max_text_units : U64 ?? 1000000,

		## Maximum Unicode scalars in each eligible Inter Latin paragraph.
		max_inter_latin_scalars : U64 ?? 16384,
		max_source_script_runs : U64 ?? 2048,
		max_table_grid_work : U64 ?? 1000000,
		max_paint_items : U64 ?? 1000000,
		max_drawing_group_depth : U64 ?? 8,
		max_objects : U64 ?? 65536,
		max_content_bytes : U64 ?? 16000000,
		max_payload_bytes : U64 ?? 16000000,
		max_destinations : U64 ?? 2048,
		max_annotations : U64 ?? 4096,
		max_outline_entries : U64 ?? 4096,
		max_page_label_ranges : U64 ?? 1024,
		max_link_quads : U64 ?? 100000,
		max_uri_bytes : U64 ?? 2048,
		max_destination_name_bytes : U64 ?? 128,
		max_bibliography_target_bytes : U64 ?? 64,
		max_table_key_bytes : U64 ?? 64,
		max_outline_title_bytes : U64 ?? 1024,
		max_outline_depth : U64 ?? 32,
		max_page_label_prefix_bytes : U64 ?? 64,
		max_reference_page_label_bytes : U64 ?? 128,
		max_flow_reference_passes : U64 ?? 8,
		max_flow_reference_state_units : U64 ?? 500000,
		max_flow_reference_layout_work : U64 ?? 4000000,
		max_contents_scan_blocks : U64 ?? 32768,
		max_contents_entries : U64 ?? 4096,
		max_contents_requests : U64 ?? 16,
		max_contents_title_overrides : U64 ?? 64,
		max_font_glyphs : U64 ?? 10000,
		max_font_mapping_scalars : U64 ?? 1000000,
		max_font_mappings : U64 ?? 10000,
		max_font_to_unicode_bytes : U64 ?? 1000000,
		max_index_entries : U64 ?? 256,
		max_index_locations : U64 ?? 2048,
		max_index_targets_per_term : U64 ?? 16,
		max_index_term_bytes : U64 ?? 256,
	}.{
		default : Budgets
		default = Budgets.{}
	}

	## Budgets for authored metadata and its canonical XMP serialization.
	MetadataBudgets := { max_language_bytes : U64 ?? 64, max_title_bytes : U64 ?? 2048, max_xmp_bytes : U64 ?? 16384 }.{
		default : MetadataBudgets
		default = MetadataBudgets.{}
	}

	## Limits for the authored document-level associated-file registry.
	## The ordinary output object and payload budgets also apply.
	AttachmentBudgets := {
		max_files : U64 ?? 128,
		max_description_bytes : U64 ?? 1024,
		max_media_type_bytes : U64 ?? 127,
		max_file_bytes : U64 ?? 4194304,
		max_total_bytes : U64 ?? 8388608,
	}.{
		default : AttachmentBudgets
		default = AttachmentBudgets.{}
	}

	## Budgets for fields and their authored identity and visible-label bytes.
	FormBudgets : KernelWidgetFields.Budgets

	## How a document is prepared: its conformance profile, page size,
	## theme, fonts, compression, page budget, and chunk retention. All fields
	## default, so `{}` (or `Pdf.Options.default`) selects the production
	## defaults and a caller names only what it changes:
	## `Pdf.to_bytes_with(document, { page_size: Letter, theme, fonts:
	## Registered(registry) })`.
	##
	## `AccessibleArchive` declares PDF/A-4 and PDF/UA-2 by default. `Archive`
	## declares PDF/A-4. `ArchiveWithFiles` opts into PDF/A-4f and
	## `AccessibleArchiveWithFiles` adds PDF/UA-2 for supplemental files.
	## `Standard` writes PDF 2.0 without additional declarations.
	## Request WTPDF accessibility with `wtpdf: DeclareAccessibility`
	## on either accessible profile.
	## These options select the package's best-effort checks and declarations.
	## The `fonts` option is required. It selects the document typography. A
	## `Registered` registry carries the original immutable font bytes and
	## the once-produced inspection facts, and the theme selects only the
	## registry's opaque faces. `compression` trades file size against
	## generation time (see `Compression`); pass `compression: Smallest` for
	## the smallest files. Changing a default is a reviewed
	## package-version change.
	## `max_pages` defaults to 1024 and sets the page budget for flow,
	## column, and fixed documents. Other resource budgets apply independently.
	## Use `budgets` for document-wide preparation and `image_budgets` for
	## physical image storage and exact image sharing work. `source_budgets`
	## controls source-block normalization and its retained data.
	## `artifact_text_budgets` controls furniture and drawing-label text.
	## `metadata_budgets` controls authored metadata and its XMP packet.
	## `attachment_budgets` controls the associated-file registry.
	## `form_budgets` controls the editable field registry. `form_font` is the
	## face of editable text. The PDF contains the whole face.
	Options := {
		artifact_text_budgets : ArtifactTextBudgets ?? {},
		attachment_budgets : AttachmentBudgets ?? {},
		budgets : Budgets ?? {},
		chunk_retention : ChunkRetention ?? ShareUnchangedResources,
		compression : Compression ?? Balanced,
		fonts : FontSource,
		form_font ?: Font.Asset,
		form_budgets : FormBudgets ?? {},
		image_budgets : Image.Budgets ?? {},
		max_pages : U64 ?? 1024,
		metadata_budgets : MetadataBudgets ?? {},
		page_size : PageSize ?? A4,
		profile : Profile ?? AccessibleArchive,
		source_budgets : SourceBudgets ?? {},
		theme : Theme ?? {},
		wtpdf : WtpdfDeclaration ?? NoWtpdfDeclaration,
	}

	## An opaque, fully validated document plan. Preparation performs all
	## authoring, layout, resource, navigation, conformance, and object-planning
	## work once; emission cannot reinterpret author intent or fail with a
	## document diagnostic after this boundary. The compression choice is
	## fixed here too, so `to_bytes_prepared` and `to_chunks_prepared` write
	## identical bytes.
	Prepared :: KernelStructure.Plan.{}

	Encode :: KernelEmit.Encoder.{}
	ChunkStep : [Done, Emit(List(U8), Encode)]

	claims_for_profile : Profile -> Conformance.ClaimSet
	claims_for_profile = |profile| match profile {
		Standard => Conformance.claims_for_profile(Standard)
		Archive => Conformance.claims_for_profile(Archive)
		AccessibleArchive => Conformance.claims_for_profile(AccessibleArchive)
		ArchiveWithFiles => Conformance.claims_for_profile(ArchiveWithFiles)
		AccessibleArchiveWithFiles => Conformance.claims_for_profile(AccessibleArchiveWithFiles)
		AccessibleForm => Conformance.claims_for_profile(AccessibleForm)
	}

	AssociatedFile : Document.AssociatedFile
	AttachmentRelationship : Document.AttachmentRelationship
	AttachmentNecessity : Document.AttachmentNecessity

	## Supply opaque files associated with the document as a whole. Select
	## ArchiveWithFiles or AccessibleArchiveWithFiles at preparation.
	with_associated_files : Document, List(AssociatedFile) -> Document
	with_associated_files = |doc, files| Document.with_associated_files(doc, files)

	## Build an automatically paginated document from semantic blocks, with
	## the navigation, page templates, and timestamps its props name.
	document : DocumentProps -> Document
	document = |DocumentProps.{ contents, created, language, modified, outline, page_labels, page_templates, title: input_title }| Document.from_props({ contents, created, language, modified, outline, page_labels, templates: page_templates, title: input_title })

	TextFieldProps : KernelWidgetFields.TextFieldProps
	InitialTextFieldValue : KernelWidgetFields.InitialText
	CheckboxProps : KernelWidgetFields.CheckboxProps
	CheckboxState : KernelWidgetFields.CheckState

	## Build a document whose pages supply their own sizes and text frames.
	## Placements declare reading order. The page builder can choose a separate
	## paint order for that page.
	fixed_document : { language : Str, pages : List(Document.FixedPage), title : Str } -> Document
	fixed_document = |input| Document.from_fixed_pages(input)

	## Add the document's visible title block. Supply nonempty text.
	title : Str -> Document.Block
	title = |value| Document.title(value)

	## Add a semantic heading at the requested level.
	heading : U8, Str -> Document.Block
	heading = |level, value| Document.heading(level, value)

	## Blocks whose inline role and link colors a `Theme.Scope` overrides,
	## for example a callout whose `Strong` label is amber. The group adds
	## no structure element, keeps no blocks together, and changes only fill
	## colors; the innermost scope that colors a role wins, then the theme.
	## It holds the blocks a section can hold (not list-item content), and
	## at least one (`semantics.scope_empty`).
	scoped : Theme.Scope, List(Document.Block) -> Document.Block
	scoped = |scope, contents| Document.scoped(scope, contents)

	## Add a plain paragraph.
	paragraph : Str -> Document.Block
	paragraph = |value| Document.paragraph(value)

	## Add an unordered list. Supply at least one item and text for each item.
	bullets : List(Str) -> Document.Block
	bullets = |items| Document.bullets(items)

	## An unordered list (`L` with `ListNumbering /Disc`). Each item is an
	## `LI` holding a generated bullet `Lbl` and an `LBody` of its blocks.
	## Items hold paragraphs, rich paragraphs, source blocks, figures, tables,
	## and nested lists, and begin
	## with a paragraph; lists nest at most four deep. Nested levels are
	## indented by `Theme.bullet_indent` each.
	bullet_list : List(ListItem) -> Document.Block
	bullet_list = |items| Document.bullet_list(items)

	## An ordered list whose generated labels count from `start` in `style`
	## (`Decimal`, `LowerAlpha`, `UpperAlpha`, `LowerRoman`, or
	## `UpperRoman`), each followed by a full stop: `1.`, `b.`, `iv.`. The
	## style becomes the list's `ListNumbering`. A label must fit the list
	## indent, letters and Roman numerals start at 1, and Roman numerals stop
	## at 3999.
	numbered_list : NumberedList, List(ListItem) -> Document.Block
	numbered_list = |numbering, items| Document.numbered_list({ start: numbering.start, style: numbering.style }, items)

	## One list item holding its body blocks in logical order.
	list_item : List(Document.Block) -> ListItem
	list_item = |contents| Document.list_item(contents)

	## A mandatory page break: the next block starts a new page. A break must
	## separate two flow blocks (never first, last, or doubled), and a break
	## inside a `keep_together` or after a required keep is a conflict.
	page_break : Document.Block
	page_break = Document.page_break

	## Keep blocks together on one page (a required constraint). The group
	## produces no structure element; a group taller than a page body is
	## `layout.keep_conflict`. Wrapping a table, such as
	## `Pdf.keep_together([table])`, keeps the whole table (caption, header,
	## body, and footer rows) on one page instead of continuing it.
	keep_together : List(Document.Block) -> Document.Block
	keep_together = |contents| Document.keep_together(contents)

	## Keep a block with the first placement unit of the next block: its
	## first lines up to the orphan minimum, or all of it when unsplittable.
	## `Required` is mandatory; `Preferred` ranks after heading keeps and may
	## be relaxed.
	keep_with_next : Keep, Document.Block -> Document.Block
	keep_with_next = |keep, block| Document.keep_with_next(keep, block)

	## Layout-only vertical space after the previous block, suppressed at the
	## top of a page; it produces no structure.
	spacer : Layout.Unit -> Document.Block
	spacer = |amount| Document.spacer(amount)

	## Group blocks as a PDF 2.0 `Part`: a large division of the document,
	## such as a chapter group. Children keep their order and their own roles;
	## grouping changes no layout.
	part : List(Document.Block) -> Document.Block
	part = |contents| Document.part(contents)

	## Group blocks as a PDF 2.0 `Sect`, typically a heading and the content
	## it introduces. Headings inside keep their explicit `H1`..`H6` levels.
	section : List(Document.Block) -> Document.Block
	section = |contents| Document.section(contents)

	## Group blocks as a generic PDF 2.0 `Div` without a more specific
	## meaning, such as a letterhead or a callout.
	division : List(Document.Block) -> Document.Block
	division = |contents| Document.division(contents)

	## Own a drawing as meaningful figure content (`Figure`) with required,
	## non-empty alternative text (`/Alt`). The drawing may hold any number
	## of images, solid paths, and text labels, grouped with
	## `Scene.Drawing.group`, all at
	## or beyond its bottom-left origin; its extent is the union of its
	## commands. It is placed start-aligned in the flow at its authored size,
	## as one unsplittable unit together with its caption. The Figure owns
	## its drawing labels in drawing order. A caption becomes
	## a visible `Caption` beside the `Figure` in a `Sect`, related to it by
	## `CaptionFor`, so assistive technology reads it independently of the
	## alternative text. A figure wider than the flow region, or taller with
	## its caption than a page's flow region, is `document.figure_oversize`
	## unless its `fit` is `ScaleToFit`; nothing is clipped or
	## silently shrunk.
	figure : FigureProps -> Document.Block
	figure = |props| Document.fitted_figure(props.drawing, { alternative: props.alt, caption: props.caption, fit: props.fit })

	## An in-flow decorative drawing, such as a divider rule: a `Decoration`
	## page artifact outside the logical structure. It occupies its
	## drawing's height immediately above the next flow block and always
	## moves with that block's first line, so it is never clipped or split
	## from it. A decoration needs a following flow block, and may not
	## appear in a list item or a lead region.
	##
	## `above` is space kept above the drawing and `below` space between
	## the drawing and the next block, so a divider needs no empty drawing
	## area around it; the decoration occupies `above`, its drawing's
	## height, and `below`. A negative `below` lowers the drawing over the
	## next block's first lines by at most its own height, such as a
	## highlight band behind a heading, and `layer: Behind` paints it before
	## the page's text instead of after it (it stays a `Decoration` artifact
	## either way). A negative `above` or a deeper overlap is
	## `layout.decoration_drawing`.
	decoration : DecorationProps -> Document.Block
	decoration = |props| {
		behind = match props.layer {
			Behind => True
			Front => False
		}
		Document.decoration({ above: props.above, behind, below: props.below, drawing: props.drawing })
	}

	## A custom block, as a separately authored extension measured it (see
	## `CustomBlock`).
	custom_block : CustomBlock -> Document.Block
	custom_block = |CustomBlock.{ contents, fragmentation, inset, name, panel, size }| {
		match fragmentation {
			Unsplittable => {}
		}
		Document.custom_block({ contents, inset, name, panel, size })
	}

	callout : Callout -> Document.Block
	callout = |Callout.{ contents, name, padding, fragmentation, panel }| Document.callout({ contents, name, padding, fragmentation, panel })

	## Measure the height custom-block content needs at a content width,
	## exactly as preparation lays it out: the same theme, faces, line
	## breaking, leading, and paragraph spacing, so an extension can size a
	## `CustomBlock` whose paragraphs wrap (its `size.height` is this height
	## plus twice its inset). `contents` are the blocks a custom block
	## holds, in the document `language`. Content that preparation would
	## reject returns that rejection, with paths relative to a probe
	## document (`contents[0].contents[k]` is `contents[k]` here). Nothing
	## is laid out on a page and no bytes are produced; preparation still
	## proves the fit, so a stale measurement is `layout.custom_block_measure`,
	## never clipped.
	measure_custom_content : Options, { contents : List(Document.Block), language : Str, width : Layout.Unit } -> Try(Layout.Unit, Error)
	measure_custom_content = |options, { contents, language, width }| measure_content(options, contents, language, width)

	## Keep an introducing paragraph and an exact-size captioned figure in
	## one flow frame. They move together to the next frame when necessary.
	## The paragraph, figure, and caption retain their normal semantic order.
	anchored_figure : List(Inline), { alt : Str, caption : Str, drawing : Scene.Drawing } -> Document.Block
	anchored_figure = |anchor, { alt, caption: value, drawing }| Document.anchored_figure(anchor, { alternative: alt, caption: value, drawing })

	## Add an optional visible caption to a figure.
	caption : Str -> Document.Caption
	caption = |value| Document.caption(value)

	## Explicitly omit a visible figure caption; alternative text is still required.
	no_caption : Document.Caption
	no_caption = NoCaption

	## Start a fixed page with explicit semantic frames and classified artifacts.
	fixed_page : Layout.Size -> Document.FixedPageBuilder
	fixed_page = |size| Document.fixed_page(size)

	## A paragraph (`P`) of inline content in logical order. Its text wraps as
	## one paragraph: lines break at Unicode line-break opportunities across
	## inline boundaries, and every inline keeps its own structure element.
	## A rich paragraph must contain text; empty inlines, links inside links,
	## inline nesting deeper than 8 elements, malformed language tags, and
	## malformed URIs reject with stable `semantics.*` codes and the inline's
	## path, such as `contents[2].inlines[1].inlines[0]`.
	## A preformatted source block with an explicitly registered local face.
	## Canonical source and blank lines retain their logical meaning across
	## wrapping and page fragmentation. It does not change body typography.
	source_block : SourceBlockProps -> Document.Block
	source_block = |props| Document.source_block(props)

	rich_paragraph : List(Inline) -> Document.Block
	rich_paragraph = |inlines| Document.rich_paragraph(inlines)

	## Linked title and exact destination page in a common end column.
	## Leaders are geometric page decorations, never extracted text.
	contents_entry : ContentsEntryProps -> Document.Block
	contents_entry = |props| Document.contents_entry(props)

	## Generate linked TOC entries from anchored headings in the chosen scope.
	GeneratedContentsProps : Document.GeneratedContentsProps

	generated_contents : GeneratedContentsProps -> Document.Block
	generated_contents = |props| Document.generated_contents(props)

	## Sort authored terms and link each location to its named destination.
	BibliographyEntry : Document.BibliographyEntry

	## An ordered section of authored entries. Each target is a document-wide
	## destination name and can be cited before or after this section.
	bibliography : List(BibliographyEntry) -> Document.Block
	bibliography = |entries| Document.bibliography(entries)

	## Inline citation text linked to its authored bibliography entry.
	citation : { target : Str, text : Str } -> Inline
	citation = |entry| Document.citation(entry)

	IndexProps : Document.IndexProps
	index : IndexProps -> Document.Block
	index = |props| Document.index(props)

	## Plain inline text in the surrounding language and role.
	text : Str -> Inline
	text = |value| Document.plain_text(value)

	## Stressed emphasis, an `Em` structure element.
	emphasis : List(Inline) -> Inline
	emphasis = |contents| Document.emphasis(contents)

	## Strong importance, a `Strong` structure element.
	strong : List(Inline) -> Inline
	strong = |contents| Document.strong(contents)

	## A fragment of computer code, a `Code` structure element.
	code : Str -> Inline
	code = |value| Document.code(value)

	## An inline quotation, a `Quote` structure element. Quotation marks are
	## authored text; none are generated.
	quote : List(Inline) -> Inline
	quote = |contents| Document.quote(contents)

	## A URI link around inline content: a `Link` element with one link
	## annotation per page whose quadrilaterals are its painted line boxes.
	inline_link : List(Inline), Str -> Inline
	inline_link = |contents, uri| Document.inline_link(contents, uri)

	## An internal link around inline content to an authored destination name.
	inline_internal_link : List(Inline), Str -> Inline
	inline_internal_link = |contents, destination| Document.inline_internal_link(contents, destination)

	## Inline content in another natural language, represented by a `Span`
	## with `/Lang`. Pass a nonempty, well-formed BCP 47 language tag, as in
	## `Pdf.in_language("fr", [Pdf.text("Atelier Beaulieu")])`.
	in_language : Str, List(Inline) -> Inline
	in_language = |tag, contents| Document.in_language(tag, contents)

	## An abbreviation with its expansion: a `Span` whose `/E` is the
	## expansion, such as `Pdf.expansion({ text: "GST", expanded: "Goods and Services Tax" })`.
	expansion : { text : Str, expanded : Str } -> Inline
	expansion = |{ text: value, expanded }| Document.expansion({ text: value, expanded: expanded })

	## A mandatory line break inside a rich paragraph. It paints nothing and
	## must separate text: a break at either end of the paragraph or directly
	## after another break is `semantics.line_break_position`.
	line_break : Inline
	line_break = Document.line_break

	## An ordinary table: a `Table` element with an optional `Caption`, one
	## `THead`, `TBody`, and `TFoot` for its header, body, and footer rows,
	## `TR` rows, and `TH`/`TD` cells. Every cell has a generated element
	## identifier; a header cell declares its `Scope`, and a data cell's
	## `Headers` name the column header cells above it in its columns and
	## the row header cells of its row, derived from the declared scopes.
	## A cell can instead choose `Explicit` associations by table-local keys
	## declared with `Named` on the target cells.
	##
	## Column widths resolve once per table (fixed, then content, then
	## shares). Cells wrap within their columns; header rows repeat at the
	## top of every continuation page as a pagination artifact, never as new
	## rows; footer rows stay together after the last body row and prefer to
	## carry at least one body row. `KeepRows` moves a row that does not fit
	## to the next page and rejects a row taller than a page body as
	## `layout.oversize_row`; `SplitRows` breaks a row at a line boundary.
	## `Pdf.keep_together([table])` keeps a whole table on one page.
	## A table needs a header cell and a regularly occupied grid. A cell
	## may span rows within its header, body or footer group. KeepRows
	## keeps all body rows connected by a span on the same page. Select
	## SplitSpans to let body cell text continue with the same owner.
	table : TableProps -> Document.Block
	table = |TableProps.{ body_rows, caption: caption_value, columns, footer_rows, header_rows, row_split }| Document.table({ body_rows, caption: caption_value, columns, footer_rows, header_rows, row_split })

	## One table row: its cells in logical order.
	row : List(Cell) -> Row
	row = |cells| Document.row(cells)

	## A data cell (`TD`) whose inline content forms one paragraph.
	##
	## `Pdf.cell([])` is an empty cell: a `TD` with no content, for a value
	## the table deliberately leaves blank. It paints nothing, takes no
	## part in column widths, and its row keeps the height of its other
	## cells (one line when every cell is empty). It keeps its fill, its
	## `Headers`, and its place in the grid. Inline content that holds no
	## text, such as `[Pdf.strong([])]`, is `table.cell_empty`; a table
	## whose every cell is empty is `table.empty`.
	cell : List(Inline) -> Cell
	cell = |contents| Document.cell(contents)

	## Create a data cell with optional span, alignment, fill or header associations.
	cell_with : List(Inline), CellProps -> Cell
	cell_with = |contents, props| Document.cell_with(contents, props)

	## A header cell (`TH`) with its declared scope. With no contents it is
	## an empty header cell, such as the blank corner above a column of row
	## headers.
	header_cell : Scope, List(Inline) -> Cell
	header_cell = |scope, contents| Document.header_cell(scope, contents)

	## Create a header with explicit scope and optional shared cell props.
	header_cell_with : List(Inline), HeaderCellProps -> Cell
	header_cell_with = |contents, props| Document.header_cell_with(contents, props)

	## Preparation rejects this placeholder with `table.complex`.
	## Use `table` with `cell_with` for spans and header associations.
	complex_table : Str -> Document.Block
	complex_table = |summary| Document.unavailable(ComplexTables, summary)

	FootnoteProps : Document.FootnoteProps

	## Declare one short note after the single-column body content.
	footnote_definition : FootnoteProps -> Document.Block
	footnote_definition = Document.footnote_definition

	## Place an authored citation label pointing to a declared note.
	footnote_marker : { id : Str, text : Str } -> Document.Inline
	footnote_marker = Document.footnote_marker

	## This placeholder reports `document.footnote`. Pair a `footnote_marker`
	## with a `footnote_definition` to place a note on the citation page.
	footnote : Str -> Document.Block
	footnote = |value| Document.unavailable(Footnotes, value)

	## Sidebar placement is unsupported and reports `document.side_content`.
	side_content : Str -> Document.Block
	side_content = |value| Document.unavailable(SideContent, value)

	## This placeholder reports `document.generated_reference`.
	## Use `page_reference` to print a destination’s page number.
	generated_reference : Str -> Document.Block
	generated_reference = |name| Document.unavailable(GeneratedReferences, name)

	## Sequential two-column flow with independent widths and a positive gap.
	## Use this as the only top-level block in a document.
	ColumnProps : Document.ColumnFlow

	multi_column : ColumnProps -> Document.Block
	multi_column = |props| Document.columns(props)

	## This placeholder reports `layout.custom`. Use `custom_block` for
	## measured paragraphs that must fit together on one page.
	custom_layout : Str -> Document.Block
	custom_layout = |summary| Document.unavailable(CustomLayout, summary)

	## A URI link block; the whole text is the link.
	link : { text : Str, uri : Str } -> Document.Block
	link = |{ text: value, uri }| Document.link({ text: value, uri: uri })

	## An internal link block referencing an authored destination name.
	internal_link : { text : Str, destination : Str } -> Document.Block
	internal_link = |{ text: value, destination }| Document.internal_link({ text: value, destination: destination })

	## A heading that also declares a named destination.
	destination_heading : { name : Str, level : U8, text : Str } -> Document.Block
	destination_heading = |{ name, level, text: value }| Document.destination_heading({ name: name, level: level, text: value })

	destination_paragraph : { name : Str, text : Str } -> Document.Block
	destination_paragraph = |{ name, text: value }| Document.destination_paragraph({ name: name, text: value })

	## The first page's template. `lead` is a lead region of semantic blocks
	## (such as a letterhead) or `no_lead`.
	first_page_template : FirstPageTemplateProps -> FirstPageTemplate
	first_page_template = |FirstPageTemplateProps.{ footer, gap, header, lead }| Document.first_page_template({ footer, gap, header, lead })

	## The template of every page after the first.
	page_template : PageTemplateProps -> PageTemplate
	page_template = |PageTemplateProps.{ footer, gap, header }| Document.page_template({ footer, gap, header })

	## A header or footer region of positive `height`. Its `start`, `center`,
	## and `end` slots each hold a vertical stack of furniture: a header's
	## stacks sit on its bottom edge and a footer's hang from its top edge,
	## beside the body flow. Start items align to the frame's start edge,
	## end items to its end edge, and center items are centered.
	##
	## A `backdrop` is a decorative drawing (images and solid paths, as for
	## `furniture_image`) whose origin is the region's bottom-left corner at
	## the body frame's start edge, painted behind the region's slots and
	## the page's text as a page artifact of the region's kind. It spans up
	## to the full frame width and the region's height
	## (`layout.template_region_overflow` otherwise) and never takes part in
	## the slots' stacking or overlap checks, so a full-width rule under a
	## header can sit beside start-, center-, and end-slot furniture. A
	## region may hold only a backdrop.
	##
	## A `slot_inset` lifts a header's stacks above its bottom edge (a
	## footer's drop below its top edge), so a backdrop rule along that edge
	## clears the text's descenders; the backdrop does not move. The stacks
	## and the inset together must fit the region
	## (`layout.template_region_overflow`), and a negative inset is
	## `layout.spacer_negative`. A region of zero height is
	## `layout.template_region_empty`.
	region : RegionProps -> Region
	region = |RegionProps.{ backdrop, center, end, height, slot_inset, start }| Document.region({ backdrop, center, end, height, inset: slot_inset, start })

	## A template without this region; it reserves no height and no gap.
	no_region : Region
	no_region = Document.no_region

	## A lead region of `height` holding semantic blocks laid out once, as
	## one unsplittable unit, below the first page's header. Its content
	## becomes a `Div` before the body in reading order.
	lead_region : Layout.Unit, List(Document.Block) -> LeadRegion
	lead_region = |height, contents| Document.lead_region(height, contents)

	## A first page without a lead region.
	no_lead : LeadRegion
	no_lead = Document.no_lead

	## One line of furniture text: plain text, page fields, and reserved
	## widths, in `Theme.furniture` (the body style by default). It is never
	## wrapped, clipped, or shrunk.
	furniture_text : List(Inline) -> Furniture
	furniture_text = |contents| Document.furniture_text(contents)

	## A decorative drawing painted as page furniture: image commands and
	## solid paths in drawing-local coordinates (origin at the item's
	## bottom-left, y upward), whose extent is the item's size.
	furniture_image : Scene.Drawing -> Furniture
	furniture_image = |drawing| Document.furniture_image(drawing)

	## Explicit page-aligned chapter/front-matter scope; labels are artifacts.
	PageScopeProps : Document.PageScopeProps
	page_scope : PageScopeProps, List(Document.Block) -> Document.Block
	page_scope = |props, contents| Document.page_scope(props, contents)

	running_label : Inline
	running_label = Document.running_label

	## The physical page number (1-based) in a number style. Page fields are
	## page furniture only; in body content they report
	## `document.generated_reference`.
	page_number : NumberStyle -> Inline
	page_number = |style| Document.page_number(style)

	## The configured PDF page label (prefix and restarted numbering), or
	## the physical decimal number when no page-label ranges were authored.
	## This is page furniture only.
	page_label : Inline
	page_label = Document.page_label

	## A body reference to an authored destination, in an exact reserved
	## width. Its page number or configured page label resolves after layout.
	page_reference : PageReferenceProps -> Inline
	page_reference = |props| Document.page_reference(props)

	## An unbreakable page value whose measured width can change pagination.
	## Preparation publishes the result only after the layout stabilizes.
	flow_page_reference : FlowPageReferenceProps -> Inline
	flow_page_reference = |props| Document.flow_page_reference(props)

	## The physical page count in a number style (furniture only).
	total_pages : NumberStyle -> Inline
	total_pages = |style| Document.total_pages(style)

	## Furniture content laid out in an exact width and aligned inside it,
	## such as `Page N of M` in 64 pt. Each page's resolved content must fit
	## the width, or preparation reports `layout.field_overflow`.
	reserved_width : { width : Layout.Unit, align : Align, contents : List(Inline) } -> Inline
	reserved_width = |{ width, align, contents }| Document.reserved_width({ width: width, align: align, contents: contents })

	## Generate combined PDF/A-4 and PDF/UA-2 with the default options.
	## Use `to_bytes_with` to select another profile explicitly.
	## A document that cannot meet its requested claim returns an error.
	to_bytes : Document, FontSource -> Try(List(U8), Error)
	to_bytes = |doc, fonts| to_bytes_with(doc, Options.{ fonts })

	to_bytes_with : Document, Options -> Try(List(U8), Error)
	to_bytes_with = |doc, options| {
		prepared = prepare(doc, options)?
		to_bytes_prepared(prepared)
	}

	## Validate and lower an authored document once for repeated or deferred
	## emission. The returned value contains no authoring callbacks or mutable
	## caches and exposes no PDF object internals.
	prepare : Document, Options -> Try(Prepared, Error)
	prepare = |authored, options| {
		validate_budgets(options)?
		doc = Document.with_preparation_budgets(authored, { source_budgets: options.source_budgets, max_drawing_group_depth: options.budgets.max_drawing_group_depth })
		match Document.normalize_fixed(doc, fixed_limits(options)) ? fixed_authoring_error {
			Flow => {}
			Fixed(fixed) => {
				prepared = build_fixed_plan(doc, fixed, options, NoCollect)?
				return Ok(Prepared.(prepared.plan))
			}
		}
		match Document.normalize_columns(doc) ? column_authoring_error {
			Ordinary => {}
			Columns(columns) => {
				prepared = build_column_plan(doc, columns, options, NoCollect)?
				return Ok(Prepared.(prepared.plan))
			}
		}
		resolved = Document.resolve_generated_contents_with(doc, generated_contents_limits(options.budgets)) ? generated_contents_error
		match Document.first_unavailable(resolved) {
			Available => {}
			UnavailableFeature({ feature, summary }) => return Err(InvalidDocument(unavailable_batch(feature, summary)))
		}
		plan = build_plan(resolved, options)?
		Ok(Prepared.(plan))
	}

	## Prepare a document as `prepare` does and return a bounded, read-only
	## report beside it. The report budget applies only to inspection.
	## Successful reporting emits the same bytes as ordinary preparation
	## with the same document options.
	prepare_with_report : Document, ReportProps -> Try({ prepared : Prepared, report : Report }, Error)
	prepare_with_report = |authored, { options, budget }| {
		validate_budgets(options)?
		doc = Document.with_preparation_budgets(authored, { source_budgets: options.source_budgets, max_drawing_group_depth: options.budgets.max_drawing_group_depth })
		match Document.normalize_fixed(doc, fixed_limits(options)) ? fixed_authoring_error {
			Flow => {}
			Fixed(fixed) => {
				{ facts, normalized, plan } = build_fixed_plan(doc, fixed, options, Collect)?
				view = Document.NormalizedFixed.view(fixed)
				report = build_report_at(normalized, facts, budget, options.profile, FixedReportPaths({ pages: view.pages, placement_blocks: view.placement_blocks }), Document.associated_files(doc).len())?
				return Ok({ prepared: Prepared.(plan), report })
			}
		}
		match Document.normalize_columns(doc) ? column_authoring_error {
			Ordinary => {}
			Columns(columns) => {
				{ facts, normalized, plan } = build_column_plan(doc, columns, options, Collect)?
				report = build_report_at(normalized, facts, budget, options.profile, ColumnReportPaths, Document.associated_files(doc).len())?
				return Ok({ prepared: Prepared.(plan), report })
			}
		}
		resolved = Document.resolve_generated_contents_with(doc, generated_contents_limits(options.budgets)) ? generated_contents_error
		match Document.first_unavailable(resolved) {
			Available => {}
			UnavailableFeature({ feature, summary }) => return Err(InvalidDocument(unavailable_batch(feature, summary)))
		}
		{ facts, normalized, plan } = build_reporting_plan(resolved, options)?
		report = build_report_at(normalized, facts, budget, options.profile, FlowReportPaths, Document.associated_files(doc).len())?
		Ok({ prepared: Prepared.(plan), report })
	}

	to_bytes_prepared : Prepared -> Try(List(U8), Error)
	to_bytes_prepared = |Prepared.(plan)| {
		bytes = KernelEmit.to_bytes(plan) ? |_| InternalGenerationFailure
		Ok(bytes)
	}

	to_chunks : Document, FontSource -> Try(Encode, Error)
	to_chunks = |doc, fonts| to_chunks_with(doc, Options.{ fonts })

	## Chunked delivery drives the same emission transition as `to_bytes_with`
	## over the same sealed plan, so the concatenated chunks are byte-identical
	## to the buffered output by construction. Every document error occurs
	## while building that plan, before sealing: a rejected document yields a
	## typed error and no partial chunk sequence.
	to_chunks_with : Document, Options -> Try(Encode, Error)
	to_chunks_with = |doc, options| {
		prepared = prepare(doc, options)?
		to_chunks_prepared(prepared, options.chunk_retention)
	}

	## Start chunked emission from an already prepared document. Retention is
	## selected at emission time and cannot alter the sealed document bytes.
	to_chunks_prepared : Prepared, ChunkRetention -> Try(Encode, Error)
	to_chunks_prepared = |Prepared.(plan), chunk_retention| {
		retention = match chunk_retention {
			OwnChunks => OwnResourceChunks
			ShareUnchangedResources => ShareResourceChunks
		}
		encoder = KernelEmit.start(plan, retention) ? |_| InternalGenerationFailure
		Ok(Encode.(encoder))
	}

	next_chunk : Encode -> ChunkStep
	next_chunk = |Encode.(encoder)| match KernelEmit.Encoder.next_infallible(encoder) {
		Done => Done
		Emit(segment, next) => Emit(segment.bytes, Encode.(next))
	}
}

fixed_error : Conformance.DiagnosticCode, Str, Str, Str -> Pdf.Error
fixed_error = |code, feature, message, path| InvalidDocument(located_batch(code, feature, message, [path]))

fixed_authoring_error : Document.FixedError -> Pdf.Error
fixed_authoring_error = |error| match error {
	NoPages => fixed_error(LayoutConstraintViolated, "layout.fixed.empty", "A fixed document requires at least one page.", "pages")
	InvalidPageSize({ page }) => fixed_error(LayoutConstraintViolated, "layout.fixed.page_size", "A fixed page needs whole-point sides from 3 to 14400 pt.", "${fixed_page_path(page)}.size")
	EmptyPage({ page }) => fixed_error(LayoutConstraintViolated, "layout.fixed.empty_page", "A fixed page requires at least one semantic placement.", "${fixed_page_path(page)}.placements")
	LimitExceeded({ dimension, attempted, limit }) => {
		name = match dimension {
			Pages => "pages"
			Placements => "placements"
			Rectangles => "artwork rectangles"
		}
		fixed_error(BudgetExceeded, "layout.fixed.budget", "The fixed document needs ${attempted.to_str()} ${name}, but its limit is ${limit.to_str()}.", "pages")
	}
	UnsupportedDocumentOption(option) => {
		path = match option {
			Templates => "templates"
			Outline => "outline"
			PageLabels => "page_labels"
		}
		fixed_error(FeatureUnavailable, "layout.fixed.document_option", "This document option is unavailable for fixed pages.", path)
	}
	UnsupportedPlacement({ page, placement }) => fixed_error(FeatureUnavailable, "layout.fixed.block", "A fixed placement accepts a title, numbered heading, paragraph, rich paragraph or exact-size figure.", fixed_placement_path(page, placement))
	UnsupportedFigureFit({ page, placement }) => fixed_error(FeatureUnavailable, "layout.fixed.figure_fit", "A fixed figure uses its declared drawing size.", fixed_placement_path(page, placement))
	UnsupportedFigureLabels({ page, placement }) => fixed_error(FeatureUnavailable, "layout.fixed.figure_labels", "A fixed figure supports vector paths and images. Place its text as a caption or a separate semantic block.", fixed_placement_path(page, placement))
	UnsupportedInline({ page, placement }) => fixed_error(FeatureUnavailable, "layout.fixed.inline", "Links and generated fields are unavailable in fixed placements.", fixed_placement_path(page, placement))
	InvalidWidgetLabel({ kind, location }) => fixed_error(InvalidRelationship, widget_feature(kind, "label"), "Use the authored field label as the visible label.", "${widget_path(location)}.label")
	InvalidCheckboxFrame({ page, placement }) => fixed_error(LayoutConstraintViolated, "form.checkbox.frame", "Leave 266 points across and 24 points high for the checkbox and its visible label on the page.", fixed_placement_path(page, placement))
	InvalidWidgetFrame({ page, placement }) => fixed_error(LayoutConstraintViolated, "form.text.frame", "Use a widget width from 48 to 1,024 points and leave 48 points in the page for the widget and its label.", fixed_placement_path(page, placement))
	InvalidFrame({ page, placement }) => fixed_error(LayoutConstraintViolated, "layout.fixed.frame", "The frame needs positive sides and must fit entirely within its page.", "${fixed_placement_path(page, placement)}.frame")
	PaintOrderLength({ page, actual, expected }) => fixed_error(LayoutConstraintViolated, "layout.fixed.paint_order", "The paint order needs ${expected.to_str()} entries, but it contains ${actual.to_str()}.", "${fixed_page_path(page)}.paint_order")
	PaintOrderIndex({ page, index, placement }) => fixed_error(LayoutConstraintViolated, "layout.fixed.paint_order", "Paint order entry ${index.to_str()} names placement ${placement.to_str()}, which is outside this page.", "${fixed_page_path(page)}.paint_order[${index.to_str()}]")
	DuplicatePaintPlacement({ page, index, placement }) => fixed_error(LayoutConstraintViolated, "layout.fixed.paint_order", "Paint order entry ${index.to_str()} repeats placement ${placement.to_str()}.", "${fixed_page_path(page)}.paint_order[${index.to_str()}]")
	UnsupportedArtifactKind({ page, layer, artifact }) => fixed_error(FeatureUnavailable, "layout.fixed.artifact", "Fixed pages accept Background underlays and Decoration overlays.", "${fixed_artifact_path(page, layer, artifact)}.kind")
	UnsupportedArtifact({ page, layer, artifact, command }) => fixed_error(FeatureUnavailable, "layout.fixed.artifact", "Fixed page artwork accepts solid filled rectangles.", "${fixed_artifact_path(page, layer, artifact)}.drawing.commands[${command.to_str()}]")
	InvalidArtifactRect({ page, layer, artifact, command, segment }) => fixed_error(LayoutConstraintViolated, "layout.fixed.artifact_bounds", "An artwork rectangle needs positive sides and must fit entirely within its page.", "${fixed_artifact_path(page, layer, artifact)}.drawing.commands[${command.to_str()}].segments[${segment.to_str()}]")
}

fixed_pipeline_error : KernelFacadePipeline.FixedError, Document, DiagnosticPaths, { authoring : Document.NormalizedAuthoring, fonts : KernelFacadeShape.FontSelection, theme : Theme } -> Pdf.Error
fixed_pipeline_error = |error, doc, paths, planned| match error {
	Pipeline(Lines(FixedUnbreakable({ block, available }))) => fixed_error(LayoutConstraintViolated, "layout.fixed.text_width", "An unbreakable text segment exceeds the frame's ${signed_points_text(available.raw())} of width.", diagnostic_leaf_path(doc, paths, block))
	Pipeline(problem) => match planned.fonts {
		Single(_) => pipeline_error_at(problem, doc, paths)
		Styled(styled) => font_pipeline_error_at(problem, { doc, styled, theme: planned.theme, sources: planned.authoring.sources }, paths)
		Ordered(ordered) => ordered_pipeline_error_at(problem, ordered.policy, doc, paths)
	}
	Placement(LineTooWide({ page, placement, actual, maximum })) => fixed_error(LayoutConstraintViolated, "layout.fixed.text_width", "A line needs ${signed_points_text(actual.raw())} of width but the frame has ${signed_points_text(maximum.raw())}.", fixed_placement_path(page, placement))
	Placement(LineBoxesTooTall({ page, placement, actual, maximum })) => fixed_error(LayoutConstraintViolated, "layout.fixed.text_height", "The line boxes need ${points_text(actual)} of height but the frame has ${points_text(maximum)}.", fixed_placement_path(page, placement))
	Placement(FigureTooLarge({ page, placement, height, width, frame_height, frame_width })) => fixed_error(LayoutConstraintViolated, "layout.fixed.figure_frame", "The figure with its caption needs ${points_text(width)} by ${points_text(height)} in a ${points_text(frame_width)} by ${points_text(frame_height)} frame.", fixed_placement_path(page, placement))
	Placement(InvalidTextStyle({ page, placement })) => fixed_error(LayoutConstraintViolated, "layout.fixed.text_style", "Use a positive text size and set leading at least as large as the text size for this placement.", fixed_placement_path(page, placement))
	Placement(PieceLimit({ attempted, limit })) => fixed_error(BudgetExceeded, "layout.fixed.budget", "Fixed text needs ${attempted.to_str()} positioned pieces, but the limit is ${limit.to_str()}.", "pages")
	Placement(InvalidPlan) => fixed_error(InternalInvariant, "pipeline.fixed.placement", "The fixed layout stage received inconsistent accepted facts.", "pages")
}

## An accepted fixed document uses the same profile and resource boundary.
## Its page sizes and frames were proved by fixed normalization; flow page
## size and body margins do not participate.
build_fixed_plan : Document, Document.NormalizedFixed, Pdf.Options, KernelFacadeReport.Request -> Try({ facts : [Facts(KernelFacadeReport.Facts), NoFacts], normalized : Document.NormalizedAuthoring, plan : KernelStructure.Plan }, Pdf.Error)
build_fixed_plan = |doc, fixed, options, request| {
	if options.theme.international_text != OrdinaryText {
		return Err(fixed_error(FeatureUnavailable, "text.international_surface", "International text uses the single-column flow facade.", "theme.international_text"))
	}
	view = Document.NormalizedFixed.view(fixed)
	widget_request = match view.widget_fields.get(0) {
		Ok(first) => AuthoredWidgets(first.location)
		Err(_) => NoAuthoredWidgets
	}
	claims = validate_profile_request(doc, options, widget_request)?
	widgets = match widget_request {
		NoAuthoredWidgets => NoPreparedWidgets
		AuthoredWidgets(_) => {
			# Fixed authoring admits widgets as its only annotations.
			budgets = options.form_budgets
			annotation_limited = options.budgets.max_annotations < budgets.max_fields
			limits = { ..budgets, max_fields: U64.min(budgets.max_fields, options.budgets.max_annotations) }
			form_font = match options.?form_font {
				Ok(asset) => FormFont(asset.inspection())
				Err(_) => NoFormFont
			}
			prepared = KernelWidgetFields.prepare(view.widget_fields, form_font, limits) ? |error| widget_error(error, annotation_limited)
			WithPreparedWidgets(prepared)
		}
	}
	validate_theme(options.theme)?
	authoring = view.authoring
	path_scope = FixedPaths({ authoring, pages: view.pages, placement_blocks: view.placement_blocks })
	validated = KernelMetadata.validate(
		{ created: Document.created(doc), language: authoring.language, modified: Document.modified(doc), title: authoring.metadata_title },
		metadata_limits(options.metadata_budgets),
	) ? InvalidMetadata
	xmp = build_xmp(validated.facts, claims.identification, options.metadata_budgets)?
	facts = WithDocumentFacts(
		KernelMetadata.PlanDocumentFacts.{
			associated: claims.associated,
			condition_identifier: KernelMetadata.srgb_condition_identifier,
			profile: Color.ProfileId.from_index(0),
			registry_name: KernelMetadata.icc_registry_name,
			language: validated.facts.language,
			widgets,
			xmp: KernelXmp.Packet.bytes(xmp),
		},
	)
	if is_accessible(options.profile) {
		validate_accessible_authoring_at(authoring, path_scope)?
	}
	planned = resolve_font_plan_at(authoring, { options, doc }, path_scope)?
	pipeline = KernelFacadePipeline.Plan.build_fixed(planned.authoring, fixed, planned.fonts, planned.theme, standard_font_descriptor, facts, request, pipeline_limits(options)) ? |error| fixed_pipeline_error(error, doc, path_scope, planned)
	output = KernelFacadePipeline.Plan.output(pipeline)
	_text_work = KernelPdfA4.validate_text(claims.archive, KernelFacadeOutput.Plan.text_facts(output)) ? |violation| InvalidDocument(profile_batch(violation, ProfileValidation))
	plan = KernelFacadeOutput.Plan.structure(output)
	validate_lowered_plan(claims, xmp, plan)?
	Ok({ facts: KernelFacadePipeline.Plan.facts(pipeline), normalized: planned.authoring, plan: KernelStructure.Plan.with_compression(plan, deflate_level(options.compression)) })
}

index_error : Document.IndexError, U64 -> Pdf.Error
index_error = |error, position| {
	location = "contents[${position.to_str()}]"
	located = |code, message, suffix| fixed_error(code, "document.index", message, location.concat(suffix))
	match error {
		Empty => located(InvalidRelationship, "Supply at least one authored index term.", ".entries")
		CapacityOverflow => located(BudgetExceeded, "The index exceeds representable inline capacity.", ".entries")
		EntryLimit({ attempted, limit }) => located(BudgetExceeded, "The index has ${attempted.to_str()} terms. The limit is ${limit.to_str()} terms per index.", ".entries")
		LocationLimit({ attempted, limit }) => located(BudgetExceeded, "This index brings the document to ${attempted.to_str()} locations. The limit is ${limit.to_str()} locations per document.", ".entries")
		TargetLimit({ attempted, entry, limit }) => located(BudgetExceeded, "The term has ${attempted.to_str()} targets. The limit is ${limit.to_str()} targets per term.", ".entries[${entry.to_str()}].destinations")
		TermByteLimit({ attempted, entry, limit }) => located(BudgetExceeded, "The term has ${attempted.to_str()} UTF-8 bytes. The limit is ${limit.to_str()} bytes per term.", ".entries[${entry.to_str()}].term")
		DuplicateTerm(entry) => located(DuplicateIdentity, "The index already contains this exact term. List its targets in one entry.", ".entries[${entry.to_str()}].term")
		EmptyTerm(entry) => located(InvalidRelationship, "Supply nonempty term text.", ".entries[${entry.to_str()}].term")
		NoTargets(entry) => located(InvalidRelationship, "An index entry needs at least one destination.", ".entries[${entry.to_str()}].destinations")
		InvalidTarget({ entry, target }) => located(InvalidRelationship, "An index location needs a nonempty destination name.", ".entries[${entry.to_str()}].destinations[${target.to_str()}]")
		DuplicateTarget({ entry, target }) => located(DuplicateIdentity, "The term already references this exact destination.", ".entries[${entry.to_str()}].destinations[${target.to_str()}]")
		InvalidWidth => located(LayoutConstraintViolated, "An index page reference needs a positive reserved width.", ".page_width")
	}
}

generated_contents_error : Document.GeneratedContentsError -> Pdf.Error
generated_contents_error = |problem| {
	located = |position, code, message, suffix| fixed_error(code, "document.generated_contents", message, "contents[${position.to_str()}]${suffix}")
	match problem {
		BlockScanLimit({ limit }) => fixed_error(BudgetExceeded, "document.generated_contents", "Collecting headings exceeded the ${limit.to_str()}-block scan limit.", "contents")
		EntryLimit({ limit, position }) => located(position, BudgetExceeded, "Generated contents exceeded the ${limit.to_str()}-entry document limit.", "")
		RequestLimit({ limit, position }) => located(position, BudgetExceeded, "Use at most ${limit.to_str()} generated contents blocks.", "")
		Indent({ position }) => located(position, LayoutConstraintViolated, "Use a nonnegative representable indentation step.", ".indent_step")
		InvalidIndex({ error, position }) => index_error(error, position)
		Selection({ error, position }) => match error {
			EmptySelection => located(position, InvalidRelationship, "The selected scope and depth contain no anchored headings.", ".scope")
			InvalidDepth => located(position, InvalidRelationship, "Select a depth from 1 to 6.", ".depth")
			InvalidHeading(_) => located(position, InvalidRelationship, "A heading in the generated contents scope has a level outside 1–6.", ".scope")
			MissingScope => located(position, InvalidRelationship, "The scope names a missing heading destination.", ".scope")
			RepeatedScope => located(position, InvalidRelationship, "The scope name identifies more than one heading.", ".scope")
			OverrideLimit({ limit }) => located(position, BudgetExceeded, "Use at most ${limit.to_str()} title overrides.", ".overrides")
			EmptyOverride({ index }) => located(position, InvalidRelationship, "A title override needs a target and a title.", ".overrides[${index.to_str()}]")
			RepeatedOverride({ index }) => located(position, InvalidRelationship, "An earlier override already names this target.", ".overrides[${index.to_str()}]")
			UnusedOverride({ index }) => located(position, InvalidRelationship, "The target is outside the selected headings.", ".overrides[${index.to_str()}]")
		}
	}
}

column_block_path : U64 -> Str
column_block_path = |block| "contents[0].contents[${block.to_str()}]"

column_authoring_error : Document.ColumnError -> Pdf.Error
column_authoring_error = |error| match error {
	Empty => fixed_error(InvalidRelationship, "layout.columns.empty", "A column flow needs at least one title or paragraph.", "contents[0].contents")
	UnsupportedBlock(block) => fixed_error(FeatureUnavailable, "layout.columns.block", "Column flow accepts titles, paragraphs, and a required keep around one paragraph.", column_block_path(block))
	UnsupportedOption(option) => {
		path = match option {
			Outline => "outline"
			PageLabels => "page_labels"
			Templates => "page_templates"
		}
		fixed_error(FeatureUnavailable, "layout.columns.document_option", "This document option is unavailable for column flow.", path)
	}
}

column_geometry_error : KernelColumnLayout.Error, Str -> Pdf.Error
column_geometry_error = |error, path| match error {
	InvalidWidth(First) => fixed_error(LayoutConstraintViolated, "layout.columns.width", "The first column needs a positive width.", "contents[0].first")
	InvalidWidth(Second) => fixed_error(LayoutConstraintViolated, "layout.columns.width", "The second column needs a positive width.", "contents[0].second")
	InvalidGutter => fixed_error(LayoutConstraintViolated, "layout.columns.gutter", "The gutter needs a positive width.", "contents[0].gutter")
	ColumnsTooWide({ available, required }) => fixed_error(LayoutConstraintViolated, "layout.columns.width", "The columns and gutter need ${signed_points_text(required)} but the body provides ${signed_points_text(available)}.", path)
	InvalidBody | GeometryOverflow => fixed_error(LayoutConstraintViolated, "layout.columns.geometry", "The two-column body geometry is outside the valid page range.", path)
	InvalidLineMetrics => fixed_error(LayoutConstraintViolated, "layout.columns.text_style", "Use a positive leading and size, with leading at least as large as the size.", path)
	LineTooTall({ available, required }) => fixed_error(LayoutConstraintViolated, "layout.columns.text_height", "The line needs ${signed_points_text(required)} of height but a column provides ${signed_points_text(available)}.", path)
	PageLimit({ limit }) => fixed_error(BudgetExceeded, "layout.columns.budget", "Column flow exceeds the ${limit.to_str()}-page limit.", path)
}

column_pipeline_error : KernelFacadePipeline.ColumnError, Document, DiagnosticPaths, { authoring : Document.NormalizedAuthoring, fonts : KernelFacadeShape.FontSelection, theme : Theme } -> Pdf.Error
column_pipeline_error = |error, doc, paths, planned| match error {
	Pipeline(problem) => match planned.fonts {
		Single(_) => pipeline_error_at(problem, doc, paths)
		Styled(styled) => font_pipeline_error_at(problem, { doc, styled, theme: planned.theme, sources: planned.authoring.sources }, paths)
		Ordered(ordered) => ordered_pipeline_error_at(problem, ordered.policy, doc, paths)
	}
	Placement(Column(problem)) => column_geometry_error(problem, "contents[0]")
	Placement(ColumnAt({ block, error: problem })) => column_geometry_error(problem, column_block_path(block))
	Placement(KeepTooTall({ block })) => fixed_error(LayoutConstraintViolated, "layout.columns.keep_conflict", "The kept paragraph cannot fit in an empty column.", column_block_path(block))
	Placement(LineAt({ block, error: Unbreakable(_) })) => fixed_error(LayoutConstraintViolated, "layout.columns.unbreakable", "An unbreakable part of the source exceeds its column width.", column_block_path(block))
	Placement(LineAt({ block, error: LimitExceeded({ limit, .. }) })) => fixed_error(BudgetExceeded, "layout.columns.budget", "Column line selection exceeded its work limit of ${limit.to_str()}.", column_block_path(block))
	Placement(WorkLimit({ limit })) => fixed_error(BudgetExceeded, "layout.columns.budget", "Column line selection exceeded its work limit of ${limit.to_str()}.", "contents[0]")
	Placement(PieceLimit({ limit })) => fixed_error(BudgetExceeded, "layout.columns.budget", "Column flow exceeded its positioned lines limit of ${limit.to_str()}.", "contents[0]")
	Placement(InvalidBlock({ block })) | Placement(LineAt({ block, .. })) => fixed_error(InternalInvariant, "pipeline.columns.position", "The column stage received inconsistent source or font facts.", column_block_path(block))
}

build_column_plan : Document, Document.NormalizedColumns, Pdf.Options, KernelFacadeReport.Request -> Try({ facts : [Facts(KernelFacadeReport.Facts), NoFacts], normalized : Document.NormalizedAuthoring, plan : KernelStructure.Plan }, Pdf.Error)
build_column_plan = |doc, columns, options, request| {
	if options.theme.international_text != OrdinaryText {
		return Err(fixed_error(FeatureUnavailable, "text.international_surface", "International text uses the single-column flow facade.", "theme.international_text"))
	}
	if options.theme.latin_shaping == InterLatin {
		return Err(fixed_error(FeatureUnavailable, "layout.columns.shaping", "Two-column layout uses nominal glyph metrics.", "theme.latin_shaping"))
	}
	claims = validate_profile_request(doc, options, NoAuthoredWidgets)?
	validate_flow_theme(options.theme)?
	validate_page_size(options.page_size)?
	validate_body_frame(options.page_size, options.theme, Document.block_count(doc))?
	page = layout_page_size(options.page_size)
	margin = options.theme.page_margin
	body = {
		origin: { x: margin.left, y: margin.bottom },
		size: {
			width: Layout.Unit.from_raw(page.width.raw() - margin.left.raw() - margin.right.raw()),
			height: Layout.Unit.from_raw(page.height.raw() - margin.top.raw() - margin.bottom.raw()),
		},
	}
	authoring = columns.authoring
	paths = ColumnPaths(authoring)
	validated = KernelMetadata.validate(
		{ created: Document.created(doc), language: authoring.language, modified: Document.modified(doc), title: authoring.metadata_title },
		metadata_limits(options.metadata_budgets),
	) ? InvalidMetadata
	xmp = build_xmp(validated.facts, claims.identification, options.metadata_budgets)?
	facts = WithDocumentFacts(
		KernelMetadata.PlanDocumentFacts.{
			associated: claims.associated,
			condition_identifier: KernelMetadata.srgb_condition_identifier,
			profile: Color.ProfileId.from_index(0),
			registry_name: KernelMetadata.icc_registry_name,
			language: validated.facts.language,
			xmp: KernelXmp.Packet.bytes(xmp),
		},
	)
	if is_accessible(options.profile) {
		validate_accessible_authoring_at(authoring, paths)?
	}
	planned = resolve_font_plan_at(authoring, { options, doc }, paths)?
	widths = KernelColumnLayout.Widths.{ first: columns.first, second: columns.second, gutter: columns.gutter }
	pipeline = KernelFacadePipeline.Plan.build_columns(planned.authoring, { body, kept: columns.kept, page, widths }, planned.fonts, planned.theme, standard_font_descriptor, facts, request, pipeline_limits(options)) ? |error| column_pipeline_error(error, doc, paths, planned)
	output = KernelFacadePipeline.Plan.output(pipeline)
	_text_work = KernelPdfA4.validate_text(claims.archive, KernelFacadeOutput.Plan.text_facts(output)) ? |violation| InvalidDocument(profile_batch(violation, ProfileValidation))
	plan = KernelFacadeOutput.Plan.structure(output)
	validate_lowered_plan(claims, xmp, plan)?
	Ok({ facts: KernelFacadePipeline.Plan.facts(pipeline), normalized: planned.authoring, plan: KernelStructure.Plan.with_compression(plan, deflate_level(options.compression)) })
}

build_plan : Document, Pdf.Options -> Try(KernelStructure.Plan, Pdf.Error)
build_plan = |doc, options| {
	claims = validate_profile_request(doc, options, NoAuthoredWidgets)?
	validate_flow_theme(options.theme)?
	validate_page_size(options.page_size)?
	validate_body_frame(options.page_size, options.theme, Document.block_count(doc))?

	## The authored metadata facts validate once and the canonical XMP packet
	## serializes once with exactly the requested declarations. Every later
	## stage consumes the same validated values.
	validated = KernelMetadata.validate(
		{
			created: Document.created(doc),
			language: Document.language(doc),
			modified: Document.modified(doc),
			title: Document.metadata_title(doc),
		},
		metadata_limits(options.metadata_budgets),
	) ? InvalidMetadata
	xmp = build_xmp(validated.facts, claims.identification, options.metadata_budgets)?
	if Document.block_count(doc) == 0 and Document.has_templates(doc) {
		return Err(furniture_error(BodyEmpty))
	}
	if Document.block_count(doc) == 0 {
		page_label = prepare_blank_label(doc, options.budgets)?
		plan = KernelStructure.build_blank_with_facts(
			1,
			structure_page_size(options.page_size),
			{
				associated: claims.associated,
				condition_identifier: KernelMetadata.srgb_condition_identifier,
				page_label,
				language: validated.facts.language,
				profile_bytes: KernelSrgbProfile.bytes,
				profile_components: 3,
				registry_name: KernelMetadata.icc_registry_name,
				xmp: KernelXmp.Packet.bytes(xmp),
			},
		) ? |_| InternalGenerationFailure
		check_blank_output_budget(plan, options.budgets)?
		validate_lowered_plan(claims, xmp, plan)?
		return Ok(KernelStructure.Plan.with_compression(plan, deflate_level(options.compression)))
	}
	facts = WithDocumentFacts(
		KernelMetadata.PlanDocumentFacts.{
			associated: claims.associated,
			condition_identifier: KernelMetadata.srgb_condition_identifier,
			profile: Color.ProfileId.from_index(0),
			registry_name: KernelMetadata.icc_registry_name,
			language: validated.facts.language,
			xmp: KernelXmp.Packet.bytes(xmp),
		},
	)
	font_page_size = options.page_size
	font_compression = options.compression
	authoring = normalize_footnote_profile(doc, options.wtpdf)
	if is_accessible(options.profile) {
		validate_accessible_authoring(authoring)?
	}
	planned = resolve_font_plan(authoring, { options: options, doc: doc })?
	font_selection = planned.fonts
	font_theme = planned.theme
	font_sources = planned.authoring.sources
	normalized = planned.authoring
	limits = pipeline_limits(options)
	pipeline = match font_selection {
		Single(font) => KernelFacadePipeline.Plan.build_with_facts(normalized, font, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits) ? |error| pipeline_error(error, doc)
		Styled(styled) => KernelFacadePipeline.Plan.build_styled_with_facts(normalized, styled, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits) ? |error| font_pipeline_error(error, { doc: doc, styled: styled, theme: font_theme, sources: font_sources })
		Ordered(ordered) => KernelFacadePipeline.Plan.build_ordered_with_facts(normalized, ordered, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits) ? |error| ordered_pipeline_error(error, ordered.policy, doc)
	}
	output = KernelFacadePipeline.Plan.output(pipeline)
	_text_work = KernelPdfA4.validate_text(claims.archive, KernelFacadeOutput.Plan.text_facts(output)) ? |violation| InvalidDocument(profile_batch(violation, ProfileValidation))
	plan = KernelFacadeOutput.Plan.structure(output)
	validate_lowered_plan(claims, xmp, plan)?
	Ok(KernelStructure.Plan.with_compression(plan, deflate_level(font_compression)))
}

## A blank sheet can carry a label in its catalog. Outline entries
## require a destination in authored body content.
prepare_blank_label : Document, Pdf.Budgets -> Try(KernelStructure.BlankPageLabel, Pdf.Error)
prepare_blank_label = |doc, budgets| {
	if !Document.outline(doc).is_empty() {
		return Err(fixed_error(FeatureUnavailable, "document.blank_navigation", "Add body content before authoring an outline.", "outline"))
	}
	ranges = Document.page_labels(doc)
	if ranges.is_empty() {
		return Ok(NoBlankPageLabel)
	}
	labels = KernelNavigation.LabelPlan.build(ranges, 1, navigation_limits(budgets)) ? InvalidNavigation
	label = match KernelNavigation.LabelPlan.ranges(labels).get(0) {
		Ok(value) => value
		Err(_) => crash "validated blank label escaped"
	}
	Ok(BlankPageLabel(label))
}

## The blank shortcut derives its own builder limits. Check the actual
## sealed object and payload counts against the facade's budgets as well.
check_blank_output_budget : KernelStructure.Plan, Pdf.Budgets -> Try({}, Pdf.Error)
check_blank_output_budget = |plan, budgets| {
	objects = KernelStructure.Plan.object_count(plan)
	if objects > budgets.max_objects {
		return Err(stage_error(Output(Structure(TaggedObjects(Object(LimitExceeded({ attempted: objects, dimension: Objects, limit: budgets.max_objects })))))))
	}
	payload_bytes = KernelSeal.Plan.source_bytes(KernelStructure.Plan.sealed(plan)).payloads
	if payload_bytes > budgets.max_payload_bytes {
		return Err(stage_error(Output(Structure(TaggedObjects(Object(LimitExceeded({ attempted: payload_bytes, dimension: PayloadBytes, limit: budgets.max_payload_bytes })))))))
	}
	Ok({})
}

## The base FENote role and reciprocal Ref apply across profiles. Attach
## the optional note subtype when the extension that defines it is declared.
normalize_footnote_profile : Document, Pdf.WtpdfDeclaration -> Document.NormalizedAuthoring
normalize_footnote_profile = |doc, wtpdf| {
	authoring = Document.normalize(doc)
	if !authoring.footnotes.is_empty() and wtpdf == DeclareAccessibility {
		{ ..authoring, footnote_type: AnnotateFootnoteType }
	} else {
		authoring
	}
}

## The author's compression choice becomes the sealed plan's DEFLATE level,
## which emission consumes for every stream. The level changes no planning
## fact: the output bound holds at every level, and the file identifier
## digests normalized plan facts, so `Smallest` reproduces the bytes the
## package wrote before the choice existed.
deflate_level : Pdf.Compression -> KernelDeflate.Level
deflate_level = |compression| match compression {
	Fastest => KernelDeflate.Level.fastest
	Balanced => KernelDeflate.Level.balanced
	Smallest => KernelDeflate.Level.smallest
}

## Custom-block content height through the facade pipeline. The probe is a
## custom block of the requested content width whose box leaves one
## millipoint for content, so pagination always rejects it with the exact
## content height it measured (`CustomMeasureShort`), the same fact that
## proves a real custom block's fit. No page is laid out.
measure_content : Pdf.Options, List(Document.Block), Str, Layout.Unit -> Try(Layout.Unit, Pdf.Error)
measure_content = |options, contents, language, width| {
	validate_budgets(options)?
	if width <= 0 {
		return Err(InvalidDocument(located_batch(LayoutConstraintViolated, "layout.custom_block_measure", "Custom-block content is measured at a positive width.", ["width"])))
	}
	inset = Layout.Unit.from_raw(1)
	probe = Pdf.document({
		contents: [Pdf.custom_block({ contents, fragmentation: Unsplittable, inset, name: "measurement", panel: Scene.Drawing.empty.rectangle({ bounds: { origin: { x: Layout.Unit.from_raw(0), y: Layout.Unit.from_raw(0) }, size: { height: Layout.Unit.from_raw(1), width: Layout.Unit.from_raw(1) } }, color: Color.srgb8({ blue: 0, green: 0, red: 0 }) }), size: { height: Layout.Unit.from_raw(3), width: Layout.Unit.from_raw(width.raw() + 2) } })],
		language,
		title: "Custom-block measurement",
	}).with_preparation_budgets({ source_budgets: options.source_budgets, max_drawing_group_depth: options.budgets.max_drawing_group_depth })
	match Document.first_unavailable(probe) {
		Available => {}
		UnavailableFeature({ feature, summary }) => return Err(InvalidDocument(unavailable_batch(feature, summary)))
	}
	validate_flow_theme(options.theme)?
	validate_page_size(options.page_size)?
	validate_body_frame(options.page_size, options.theme, Document.block_count(probe))?
	validated = KernelMetadata.validate({ created: Document.created(probe), language: Document.language(probe), modified: Document.modified(probe), title: Document.metadata_title(probe) }, metadata_limits({ max_language_bytes: options.metadata_budgets.max_language_bytes })) ? InvalidMetadata
	facts = WithDocumentFacts(
		KernelMetadata.PlanDocumentFacts.{
			condition_identifier: KernelMetadata.srgb_condition_identifier,
			profile: Color.ProfileId.from_index(0),
			registry_name: KernelMetadata.icc_registry_name,
			language: validated.facts.language,
			xmp: [],
		},
	)
	measured = |result, on_error| match result {
		Err(Pages(CustomMeasureShort({ content, .. }))) => Ok(Layout.Unit.from_raw(content.to_i64_wrap()))
		Err(error) => Err(on_error(error))
		Ok(_) => Err(InternalGenerationFailure)
	}
	font_page_size = options.page_size
	planned = resolve_font_plan(Document.normalize(probe), { options: options, doc: probe })?
	font_selection = planned.fonts
	font_theme = planned.theme
	font_sources = planned.authoring.sources
	normalized = planned.authoring
	limits = pipeline_limits(options)
	match font_selection {
		Single(single) => measured(KernelFacadePipeline.Plan.build_with_facts(normalized, single, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits), |error| pipeline_error(error, probe))
		Styled(styled) => measured(KernelFacadePipeline.Plan.build_styled_with_facts(normalized, styled, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits), |error| font_pipeline_error(error, { doc: probe, styled: styled, theme: font_theme, sources: font_sources }))
		Ordered(ordered) => measured(KernelFacadePipeline.Plan.build_ordered_with_facts(normalized, ordered, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits), |error| ordered_pipeline_error(error, ordered.policy, probe))
	}
}

## `build_plan` with the preparation report's facts collected by the
## `*_reporting` pipeline builders, which produce the identical prepared
## plan. The document is normalized once and the normalized authoring is
## returned for the report's path materialization.
build_reporting_plan : Document, Pdf.Options -> Try({ facts : [Facts(KernelFacadeReport.Facts), NoFacts], normalized : Document.NormalizedAuthoring, plan : KernelStructure.Plan }, Pdf.Error)
build_reporting_plan = |doc, options| {
	claims = validate_profile_request(doc, options, NoAuthoredWidgets)?
	validate_flow_theme(options.theme)?
	validate_page_size(options.page_size)?
	validate_body_frame(options.page_size, options.theme, Document.block_count(doc))?

	## The authored metadata facts validate once and the canonical XMP packet
	## serializes once with exactly the requested declarations. Every later
	## stage consumes the same validated values.
	validated = KernelMetadata.validate(
		{
			created: Document.created(doc),
			language: Document.language(doc),
			modified: Document.modified(doc),
			title: Document.metadata_title(doc),
		},
		metadata_limits(options.metadata_budgets),
	) ? InvalidMetadata
	xmp = build_xmp(validated.facts, claims.identification, options.metadata_budgets)?
	if Document.block_count(doc) == 0 and Document.has_templates(doc) {
		return Err(furniture_error(BodyEmpty))
	}
	if Document.block_count(doc) == 0 {
		page_label = prepare_blank_label(doc, options.budgets)?
		plan = KernelStructure.build_blank_with_facts(
			1,
			structure_page_size(options.page_size),
			{
				associated: claims.associated,
				condition_identifier: KernelMetadata.srgb_condition_identifier,
				page_label,
				language: validated.facts.language,
				profile_bytes: KernelSrgbProfile.bytes,
				profile_components: 3,
				registry_name: KernelMetadata.icc_registry_name,
				xmp: KernelXmp.Packet.bytes(xmp),
			},
		) ? |_| InternalGenerationFailure
		check_blank_output_budget(plan, options.budgets)?
		validate_lowered_plan(claims, xmp, plan)?
		return Ok({ facts: NoFacts, normalized: Document.normalize(doc), plan: KernelStructure.Plan.with_compression(plan, deflate_level(options.compression)) })
	}
	facts = WithDocumentFacts(
		KernelMetadata.PlanDocumentFacts.{
			associated: claims.associated,
			condition_identifier: KernelMetadata.srgb_condition_identifier,
			profile: Color.ProfileId.from_index(0),
			registry_name: KernelMetadata.icc_registry_name,
			language: validated.facts.language,
			xmp: KernelXmp.Packet.bytes(xmp),
		},
	)
	font_page_size = options.page_size
	font_compression = options.compression
	authoring = normalize_footnote_profile(doc, options.wtpdf)
	if is_accessible(options.profile) {
		validate_accessible_authoring(authoring)?
	}
	planned = resolve_font_plan(authoring, { options: options, doc: doc })?
	font_selection = planned.fonts
	font_theme = planned.theme
	font_sources = planned.authoring.sources
	normalized = planned.authoring
	limits = pipeline_limits(options)
	pipeline = match font_selection {
		Single(font) => KernelFacadePipeline.Plan.build_reporting(normalized, font, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits) ? |error| pipeline_error(error, doc)
		Styled(styled) => KernelFacadePipeline.Plan.build_styled_reporting(normalized, styled, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits) ? |error| font_pipeline_error(error, { doc: doc, styled: styled, theme: font_theme, sources: font_sources })
		Ordered(ordered) => KernelFacadePipeline.Plan.build_ordered_reporting(normalized, ordered, font_theme, layout_page_size(font_page_size), standard_font_descriptor, facts, limits) ? |error| ordered_pipeline_error(error, ordered.policy, doc)
	}
	output = KernelFacadePipeline.Plan.output(pipeline)
	_text_work = KernelPdfA4.validate_text(claims.archive, KernelFacadeOutput.Plan.text_facts(output)) ? |violation| InvalidDocument(profile_batch(violation, ProfileValidation))
	plan = KernelFacadeOutput.Plan.structure(output)
	validate_lowered_plan(claims, xmp, plan)?
	Ok({ facts: KernelFacadePipeline.Plan.facts(pipeline), normalized, plan: KernelStructure.Plan.with_compression(plan, deflate_level(font_compression)) })
}

## Lowered-plan validation runs on every prepared plan before it is wrapped:
## an unclaimed plan checks only that its packet declares no identification,
## and a claimed plan is checked against the full static whitelist.
validate_lowered_plan : ProfileClaims, KernelXmp.Packet, KernelStructure.Plan -> Try({}, Pdf.Error)
validate_lowered_plan = |claims, packet, plan| {
	if KernelXmp.Packet.identification(packet) != claims.identification {
		return Err(InternalGenerationFailure)
	}
	input = { packet, root: KernelStructure.Plan.root(plan), sealed: KernelStructure.Plan.sealed(plan) }
	_work = (
		match claims.archive {
			InteractivePdfA4Claim => KernelPdfA4.validate_widgets_lowered(claims.archive, input, KernelStructure.Plan.widget_evidence(plan))
			_ => KernelPdfA4.validate_associated_lowered(claims.archive, input, KernelStructure.Plan.association_ownership(plan))
		}
	) ? |violation| InvalidDocument(profile_batch(violation, LoweredPlanValidation))
	match claims.identification {
		AccessibleArchiveIdentification | AccessibleArchiveWithWtpdf | AccessibleArchiveWithFilesIdentification | AccessibleArchiveWithFilesAndWtpdf => KernelPdfUa2.validate_lowered(KernelStructure.Plan.sealed(plan), KernelStructure.Plan.root(plan)).map_err(|violation| InvalidDocument(accessibility_plan_batch(violation)))
		_ => Ok({})
	}
}

accessibility_plan_batch : KernelPdfUa2.Violation -> Conformance.DiagnosticBatch
accessibility_plan_batch = |{ position, requirement }| {
	clause = KernelPdfUa2.clause(requirement)
	message = "AccessibleArchive requires that ${KernelPdfUa2.summary(requirement)} (${clause}). No PDF bytes were emitted."
	{
		detail_bytes: message.count_utf8_bytes(),
		diagnostics: [
			{
				clause_references: [clause],
				code: ProfileRequirementViolated,
				details: [],
				feature: Feature("profile.accessible_archive"),
				location: if (requirement == PageTabs) Page(position) else Document,
				message,
				requirement_ids: [KernelPdfUa2.requirement_code(requirement)],
				stage: LoweredPlanValidation,
			},
		],
		truncation: Complete,
	}
}

validate_accessible_authoring : Document.NormalizedAuthoring -> Try({}, Pdf.Error)
validate_accessible_authoring = |authoring| validate_accessible_authoring_at(authoring, FlowPaths)

validate_accessible_authoring_at : Document.NormalizedAuthoring, DiagnosticPaths -> Try({}, Pdf.Error)
validate_accessible_authoring_at = |authoring, paths| {
	if KernelPdfUa2.language_placeholder(authoring.language) {
		return Err(accessibility_language("language"))
	}
	var $index = 0
	for entry in authoring.outline {
		match KernelPdfUa2.private_use_offset(entry.title) {
			PrivateUse(offset) => return Err(accessibility_private_use("outline[${$index.to_str()}].title", offset))
			NoPrivateUse => {}
		}
		$index = $index + 1
	}
	$index = 0
	for label in authoring.page_labels {
		match KernelPdfUa2.private_use_offset(label.prefix) {
			PrivateUse(offset) => return Err(accessibility_private_use("page_labels[${$index.to_str()}].prefix", offset))
			NoPrivateUse => {}
		}
		$index = $index + 1
	}
	$index = 0
	for block in authoring.blocks {
		match block.kind {
			Figure(figure_index) => {
				figure = authoring.figures.get(figure_index) ?? crash "normalized figure identity escaped"
				match KernelPdfUa2.private_use_offset(figure.alternative) {
					PrivateUse(offset) => return Err(accessibility_private_use(leaf_path_normalized(authoring, $index), offset))
					NoPrivateUse => {}
				}
			}
			RichParagraph(paragraph) => {
				rich = authoring.rich_paragraphs.get(paragraph) ?? crash "normalized rich paragraph identity escaped"
				var $inline = rich.inlines
				while $inline < rich.inlines + rich.length {
					kind = (authoring.inlines.get($inline) ?? crash "normalized inline identity escaped").kind
					match kind {
						InLanguage(tag) if KernelPdfUa2.language_placeholder(tag) and KernelSemantics.language_tag_valid(tag) => return Err(accessibility_language(authoring_inline_path(authoring, paths, $index, AtInline($inline))))
						Expansion(text) => match KernelPdfUa2.private_use_offset(text) {
							PrivateUse(offset) => return Err(accessibility_private_use(authoring_inline_path(authoring, paths, $index, AtInline($inline)), offset))
							NoPrivateUse => {}
						}
						_ => {}
					}
					$inline = $inline + 1
				}
			}
			_ => {}
		}
		$index = $index + 1
	}
	Ok({})
}

accessibility_language : Str -> Pdf.Error
accessibility_language = |path| {
	requirement : KernelPdfUa2.Requirement
	requirement = DocumentLanguage
	clause = KernelPdfUa2.clause(requirement)
	message = "AccessibleArchive needs a language tag that identifies a specific natural language (${clause})."
	InvalidDocument({
		detail_bytes: message.count_utf8_bytes() + path.count_utf8_bytes(),
		diagnostics: [
			{
				clause_references: [clause],
				code: ProfileRequirementViolated,
				details: [path],
				feature: Feature("profile.accessible_archive.language"),
				location: Document,
				message,
				requirement_ids: [KernelPdfUa2.requirement_code(requirement)],
				stage: AuthoringValidation,
			},
		],
		truncation: Complete,
	})
}

accessibility_private_use : Str, U64 -> Pdf.Error
accessibility_private_use = |path, offset| {
	clause = "ISO 14289-2:2024 8.6"
	message = "AccessibleArchive requires human-readable PDF strings to exclude Private Use Area characters. Replace the character at UTF-8 byte ${offset.to_str()} (${clause})."
	InvalidDocument({
		detail_bytes: message.count_utf8_bytes() + path.count_utf8_bytes(),
		diagnostics: [
			{
				clause_references: [clause],
				code: ProfileRequirementViolated,
				details: [path],
				feature: Feature("profile.accessible_archive.private_use_text"),
				location: Document,
				message,
				requirement_ids: ["ROC-PDF-PDFUA2-8-6-TEXT-STRINGS"],
				stage: AuthoringValidation,
			},
		],
		truncation: Complete,
	})
}

profile_batch : KernelPdfA4.Violation, Conformance.ValidationStage -> Conformance.DiagnosticBatch
profile_batch = |violation, stage| {
	requirement = violation.requirement
	message = "The Archive profile requires that ${KernelPdfA4.summary(requirement)} (${KernelPdfA4.clause(requirement)}). No PDF bytes were emitted; this is not a downgrade to Standard."
	{
		detail_bytes: message.count_utf8_bytes(),
		diagnostics: [
			{
				clause_references: [KernelPdfA4.clause(requirement)],
				code: ProfileRequirementViolated,
				details: [],
				feature: Feature(feature_code(ArchiveProfile)),
				location: Document,
				message,
				requirement_ids: [KernelPdfA4.requirement_code(requirement)],
				stage,
			},
		],
		truncation: Complete,
	}
}

## One style-availability rule, with separate authored locations for inline
## text and drawing labels. Debug inspection supplies explanatory style text.
font_style_message : KernelFacadeFonts.StyleFailure -> Str
font_style_message = |{ style, family }| {
	name = match family {
		NamedFamily(Sans) => "sans family"
		NamedFamily(Serif) => "serif family"
		NamedFamily(Mono) => "mono family"
		CallerFace(face) => "caller family (regular face ${face.index().to_str()})"
	}
	"The selected ${name} has no genuine ${Str.inspect(style)} face in Pdf.Options.fonts; no face is substituted or synthesised."
}

## Font intent resolves once, before any shaping or page-reference measurement.
resolve_font_plan : Document.NormalizedAuthoring, { options : Pdf.Options, doc : Document } -> Try({ authoring : Document.NormalizedAuthoring, fonts : KernelFacadeShape.FontSelection, theme : Theme }, Pdf.Error)
resolve_font_plan = |authoring, input| resolve_font_plan_at(authoring, input, FlowPaths)

resolve_font_plan_at : Document.NormalizedAuthoring, { options : Pdf.Options, doc : Document }, DiagnosticPaths -> Try({ authoring : Document.NormalizedAuthoring, fonts : KernelFacadeShape.FontSelection, theme : Theme }, Pdf.Error)
resolve_font_plan_at = |authoring, { options, doc }, paths| {
	match options.theme.font_selection {
		Policy(_) => {
			if options.theme.family != FromOptions {
				return Err(InvalidDocument(located_batch(FeatureUnavailable, "text.family_font_policy", "A named family requires exact style-face selection.", ["theme.family"])))
			}
			base = selected_fonts(options)?
			fonts = enrich_source_fonts(base, options, authoring)?
			Ok({ authoring, fonts, theme: options.theme })
		}
		StyleFaces => {
			(origin, registry, families) = match options.fonts {
				Families(value) => (NamedFamilies, Font.Registry.empty, value)
				Registered(value) => (Caller, value, {})
				RegisteredWith(value) => (Caller, value.registry, value.families)
			}
			resolved = KernelFacadeFonts.resolve(authoring, { origin, families, registry, theme: options.theme }) ? |error| match error {
				Resource(resource) => InvalidFontResource(resource)
				UnknownSourceFace({ group, face }) => InvalidDocument(located_batch(FeatureUnavailable, "source.face", "Source face ${face.index().to_str()} is not present in Pdf.Options.fonts; register it and pass that registry. No face is substituted.", [group_path(authoring.groups, group)]))
				StyleUnavailable({ block, inline, style, family }) => {
					message = font_style_message({ style, family })
					match inline {
						AtInline(_) => inline_error_at(doc, paths, block, inline, FeatureUnavailable, "text.style_unavailable", message)
						NoInline => located_error(doc, FeatureUnavailable, "text.style_unavailable", message, [diagnostic_leaf_path(doc, paths, block)])
					}
				}
				DrawingStyleUnavailable({ owner, label, style, family }) => {
					path = match owner {
						FigureOwner(figure) => figure_path(doc, figure)
						PanelOwner(custom) => custom_path(doc, custom)
					}
					message = "Drawing label ${label.to_str()}: ${font_style_message({ style, family })}"
					located_error(doc, FeatureUnavailable, "text.style_unavailable", message, [path])
				}
			}
			Ok({ authoring: resolved.authoring, fonts: Styled(resolved.fonts), theme: resolved.theme })
		}
	}
}

## The Theme decides between exact style faces and an ordered policy. Policy
## selection requires the caller registry that constructed the policy; the
## packaged built-in face defines no policies, so that combination is a
## stable typed error rather than an implicit single-face fallback.
selected_fonts : Pdf.Options -> Try(KernelFacadeShape.FontSelection, Pdf.Error)
selected_fonts = |options| match options.theme.font_selection {
	StyleFaces => if (!has_role_face(options.theme) and !has_block_face(options.theme)) Ok(Single(selected_font(options)?)) else selected_styled_fonts(options)
	Policy(_) if has_block_face(options.theme) => Err(InvalidDocument(located_batch(FeatureUnavailable, "text.block_font_policy", "A furniture, title, or heading face applies to style faces only; under an ordered font policy every cluster takes the first policy face that covers it. Give furniture, titles, and headings the body face or use style faces.", [])))
	Policy(policy) => if (has_role_face(options.theme)) Err(InvalidDocument(located_batch(FeatureUnavailable, "text.inline_font_policy", "An inline role face applies to style faces only; under an ordered font policy every cluster takes the first policy face that covers it. Remove the inline role faces or use style faces.", []))) else match options.fonts {
		Families(_) => Err(InvalidFontSelection([InvalidPolicy(policy)]))
		Registered(registry) | RegisteredWith({ registry, .. }) => {
			_faces = registry.policy_faces(policy) ? |_| InvalidFontSelection([InvalidPolicy(policy)])
			Ok(Ordered({ policy, registry }))
		}
	}
}

## Option-level selection validates and prepares the base candidates before
## authoring normalization. Source facts extend those same candidates once;
## source-free documents retain the original selection and validation path.
enrich_source_fonts : KernelFacadeShape.FontSelection, Pdf.Options, Document.NormalizedAuthoring -> Try(KernelFacadeShape.FontSelection, Pdf.Error)
enrich_source_fonts = |base, options, authoring| {
	if authoring.sources.is_empty() {
		return Ok(base)
	}
	styled = match base {
		Ordered(_) => return Err(InvalidDocument(located_batch(FeatureUnavailable, "source.font_policy", "A source block requires its explicit registered face. Use style faces instead of an ordered font policy.", [group_path(authoring.groups, source_at(authoring.sources, 0).group)])))
		Single(font) => { faces: [Theme.body_font(options.theme)], fonts: [font], inline_faces: [], face_indexes: [], roles: { code: Inherited, emphasis: Inherited, quote: Inherited, strong: Inherited } }
		Styled(value) => value
	}
	registry = match options.fonts {
		Registered(value) | RegisteredWith({ registry: value, .. }) => value
		Families(_) => return Err(InvalidDocument(located_batch(FeatureUnavailable, "source.face", "Register the source block's face and pass that registry in Pdf.Options.fonts.", [group_path(authoring.groups, source_at(authoring.sources, 0).group)])))
	}
	append_source_fonts(styled, registry, authoring)
}

## Consume the candidate record before extending either parallel arena.
## Registry identities are dense, so each additional source face is inspected
## once in O(registry faces + source blocks), preserving encounter order.
append_source_fonts : KernelFacadeShape.StyledFaces, Font.Registry, Document.NormalizedAuthoring -> Try(KernelFacadeShape.FontSelection, Pdf.Error)
append_source_fonts = |{ faces, fonts, inline_faces, face_indexes, roles }, registry, authoring| {
	var $seen = List.repeat(False, registry.store().faces.len())
	for face in faces {
		$seen = set_at($seen, face.index(), True)
	}
	var $faces = faces
	var $fonts = fonts
	for source in authoring.sources {
		face = match source.face {
			Face(value) => value
			ThemeCode | Named(_) => return Err(InvalidDocument(located_batch(FeatureUnavailable, "source.face", "Resolve the source face through style-family selection.", [group_path(authoring.groups, source.group)])))
		}
		index = face.index()
		if index >= $seen.len() {
			return Err(InvalidDocument(located_batch(FeatureUnavailable, "source.face", "The source block's face is not present in Pdf.Options.fonts; no face is substituted.", [group_path(authoring.groups, source.group)])))
		}
		seen = match $seen.get(index) {
			Ok(value) => value
			Err(OutOfBounds) => False
		}
		if !seen {
			font = registry.prepared_face(face) ? InvalidFontResource
			$faces = $faces.append(face)
			$fonts = $fonts.append(font)
			$seen = set_at($seen, index, True)
		}
	}
	Ok(Styled({ faces: $faces, fonts: $fonts, inline_faces, face_indexes, roles }))
}

## Coverage errors retain the exact selected font's validated identity.
## Names are explanatory only; selection never depends on them.
font_pipeline_error : KernelFacadePipeline.Error, { doc : Document, styled : KernelFacadeShape.StyledFaces, theme : Theme, sources : List(Document.NormalizedSource) } -> Pdf.Error
font_pipeline_error = |error, input| font_pipeline_error_at(error, input, FlowPaths)

font_pipeline_error_at : KernelFacadePipeline.Error, { doc : Document, styled : KernelFacadeShape.StyledFaces, theme : Theme, sources : List(Document.NormalizedSource) }, DiagnosticPaths -> Pdf.Error
font_pipeline_error_at = |error, { doc, styled, theme, sources }, paths| match error {
	Shape(UnsupportedText({ block, inline, reason: Coverage(scalar), scalars })) => {
		normalized = diagnostic_authoring(doc, paths)
		face = match inline {
			AtInline(index) => list_at_face(styled.inline_faces, index)
			NoInline => match list_at_block(normalized.blocks, block).kind {
				SourceLine({ source, .. }) | EmptySourceLine({ source, .. }) => match source_at(sources, source).face {
					Face(value) => value
					_ => crash "unresolved source escaped font diagnostics"
				}
				Title => Theme.title_style(theme).font
				Heading(level) | DestinationHeading({ level, .. }) => Theme.heading_level_style(
					theme,
					match level {
						1 => H1
						2 => H2
						3 => H3
						4 => H4
						5 => H5
						_ => H6
					},
				).font
				_ => Theme.body_font(theme)
			}
		}
		candidate = if (styled.face_indexes.is_empty()) index_of(styled.faces, face) else list_at_u64(styled.face_indexes, face.index())
		font = match styled.fonts.get(candidate) {
			Ok(value) => value
			Err(OutOfBounds) => crash "selected font escaped coverage diagnostics"
		}
		name = Str.from_utf8(KernelFont.postscript_name(font)) ?? "selected face ${face.index().to_str()}"
		scalar_range = "scalars ${scalars.start().to_str()} to ${(scalars.start() + scalars.length()).to_str()}"
		message = "Selected font ${name} (face ${face.index().to_str()}) does not cover U+${scalar_hex(scalar)} at ${scalar_range}; no face is substituted."
		match inline {
			AtInline(_) => inline_error_at(doc, paths, block, inline, FontCoverageMissing, "text.coverage_missing", message)
			NoInline => located_error(doc, FontCoverageMissing, "text.coverage_missing", message, [diagnostic_leaf_path(doc, paths, block)])
		}
	}
	_ => pipeline_error_at(error, doc, paths)
}

list_at_block : List(Document.NormalizedBlock), U64 -> Document.NormalizedBlock
list_at_block = |blocks, index| match blocks.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => crash "font diagnostic block escaped normalized input"
}

list_at_u64 : List(U64), U64 -> U64
list_at_u64 = |values, index| match values.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => crash "font diagnostic index escaped selected faces"
}

## Ordered-selection failures surface the exact planner rejections; script
## boundaries of the convenience path map to the planner's typed
## unsupported-shaping fact. Everything else keeps the authored-content error.
ordered_pipeline_error : KernelFacadePipeline.Error, Font.PolicyId, Document -> Pdf.Error
ordered_pipeline_error = |error, policy, doc| ordered_pipeline_error_at(error, policy, doc, FlowPaths)

ordered_pipeline_error_at : KernelFacadePipeline.Error, Font.PolicyId, Document, DiagnosticPaths -> Pdf.Error
ordered_pipeline_error_at = |error, policy, doc, paths| match error {
	Shape(FontSelectionRejected(errors)) => InvalidFontSelection(errors)
	Shape(PolicyInvalid(_)) => InvalidFontSelection([InvalidPolicy(policy)])
	Shape(UndeclaredScript({ script, source })) => InvalidFontSelection([UnsupportedBuiltInShaping({ cluster: source, script: Font.Script.from_iso15924(script) })])
	_ => pipeline_error_at(error, doc, paths)
}

page_limit_error : Document, U64, U64 -> Pdf.Error
page_limit_error = |doc, attempted, limit| located_error(doc, BudgetExceeded, "document.content_limit", "Layout reached page ${attempted.to_str()}. The configured page limit is ${limit.to_str()}.", [])

## Author-facing navigation rejections surface with their exact typed cause;
## every other pipeline failure keeps the authored-content error.
## Container rejections name the container's authored block path. The
## normalized arena is rebuilt only on that rejection path, so the success
## path still hands its single normalized value to the pipeline uniquely.
pipeline_error : KernelFacadePipeline.Error, Document -> Pdf.Error
pipeline_error = |error, doc| pipeline_error_at(error, doc, FlowPaths)

pipeline_error_at : KernelFacadePipeline.Error, Document, DiagnosticPaths -> Pdf.Error
pipeline_error_at = |error, doc, paths| match error {
	References(problem) => reference_error(doc, problem)
	Fragments(Navigation(navigation)) => InvalidNavigation(navigation)
	Output(Structure(Navigation(navigation))) => InvalidNavigation(navigation)
	Semantics(ContainerDepthExceeded({ attempted, group, limit })) => InvalidDocument(container_batch(BudgetExceeded, "semantics.container_depth", "A container is nested ${attempted.to_str()} levels deep; the facade accepts at most ${limit.to_str()} nested part, section, and division levels.", group_path(Document.normalize(doc).groups, group)))
	Semantics(BibliographyEntryLimit({ attempted, block, limit })) => located_error(doc, BudgetExceeded, "bibliography.target_limit", "This entry target uses ${attempted.to_str()} UTF-8 bytes. The bibliography target limit is ${limit.to_str()}.", [bibliography_entry_path(Document.normalize(doc), block)])
	Semantics(BibliographyCitationLimit({ attempted, block, inline, limit })) => inline_error_at(doc, paths, block, AtInline(inline), BudgetExceeded, "bibliography.target_limit", "This citation target uses ${attempted.to_str()} UTF-8 bytes. The bibliography target limit is ${limit.to_str()}.")
	Semantics(BibliographyEmpty({ group })) => InvalidDocument(container_batch(InvalidRelationship, "bibliography.empty", "A bibliography needs at least one entry.", group_path(Document.normalize(doc).groups, group)))
	Semantics(BibliographyEntry({ block, reason })) => located_error(doc, InvalidRelationship, "bibliography.entry", reason, [bibliography_entry_path(Document.normalize(doc), block)])
	Semantics(BibliographyCitation({ block, inline, reason })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidRelationship, "bibliography.citation", reason)
	Semantics(EmptyContainer({ group })) => InvalidDocument(container_batch(InvalidRelationship, "semantics.empty_container", "A part, section, or division contains no semantic block; it would become an empty grouping element.", group_path(Document.normalize(doc).groups, group)))
	Semantics(HeadingSkip({ block, previous })) => located_error(doc, InvalidRelationship, "semantics.heading_skip", "A heading is more than one level deeper than the heading before it; heading levels must not skip a level.", [diagnostic_leaf_path(doc, paths, previous), diagnostic_leaf_path(doc, paths, block)])
	Semantics(FigureAlternativeEmpty({ block })) => located_error(doc, InvalidRelationship, "document.figure_alternative_empty", "A figure's alternative text is empty; every figure needs alternative text that conveys what it communicates.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(FigureCaptionEmpty({ block })) => located_error(doc, InvalidRelationship, "document.figure_caption_empty", "A figure caption is empty; use no_caption for a figure without a visible caption.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(DrawingGroupDepth({ drawing, depth })) =>
		located_error(doc, BudgetExceeded, "document.drawing_group_depth", drawing_depth_message(depth), [drawing_depth_path(authored_drawing_path(doc, paths, drawing), depth)])
	Semantics(DrawingPathInvalid({ drawing, problem })) =>
		located_error(doc, InvalidRelationship, drawing_path_feature(problem.error), KernelDrawingPath.message(problem.error), [KernelDrawingPath.location(authored_drawing_path(doc, paths, drawing), problem)])
	Semantics(DrawingImageStride({ drawing, command, plane })) => image_stride_error(authored_drawing_path(doc, paths, drawing), command, plane)
	Semantics(FigureDrawing({ block, reason })) => located_error(doc, InvalidRelationship, "document.figure_drawing", "A figure's drawing is not a supported flow drawing: ${reason}.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(FigureFitInvalid({ block })) => located_error(doc, InvalidRelationship, "document.figure_fit", "A ScaleToFit floor is above 100 percent; a figure is never enlarged.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(DecorationDrawing({ decoration, reason })) => flow_item_error(doc, DecorationItem(decoration), InvalidRelationship, "layout.decoration_drawing", "A decoration's drawing is not a supported flow drawing: ${reason}.")
	Semantics(DecorationPosition({ decoration })) => flow_item_error(doc, DecorationItem(decoration), LayoutConstraintViolated, "layout.decoration_position", "A decoration is placed above the next flow block and moves with it, so it needs a following flow block and cannot appear in a lead region.")
	Semantics(ListItemDecoration({ decoration })) => flow_item_error(doc, DecorationItem(decoration), InvalidRelationship, "semantics.list_item_content", "A decoration cannot appear inside a list item.")
	Pages(FigureOversize({ block, frame_height, frame_width, height, width })) => located_error(doc, LayoutConstraintViolated, "document.figure_oversize", "A figure's drawing is ${points_text(width)} wide and ${points_text(height)} tall, but the flow region is ${points_text(frame_width)} wide and ${points_text(frame_height)} tall for the figure with its caption and any decoration above it; a figure is never clipped or shrunk unless its fit is ScaleToFit.", [diagnostic_leaf_path(doc, paths, block)])
	Pages(FigureScaleFloor({ block, floor, scale })) => located_error(doc, LayoutConstraintViolated, "document.figure_oversize", "A figure fits the flow region only at ${percent_text(scale)} of its size, below its ScaleToFit floor of ${floor.to_str()}%.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(CustomContent({ child, custom })) => custom_content_error(doc, custom, child)
	Semantics(CustomDrawing({ custom, reason })) => custom_error(doc, custom, InvalidRelationship, "layout.custom_block_drawing", "A custom block's panel is not a supported panel drawing: ${reason}.")
	Semantics(CustomName({ custom })) => custom_error(doc, custom, InvalidRelationship, "semantics.custom_block_name", "A custom block's name is empty; the name identifies the block in diagnostics and the preparation report.")
	Semantics(CustomMeasure({ custom })) => custom_error(doc, custom, LayoutConstraintViolated, "layout.custom_block_measure", "A custom block's measured width and height must be positive and its inset nonnegative and less than half of each, so its content has a box to fill.")
	Lines(CustomWidth({ available, custom, width })) => custom_error(doc, custom, LayoutConstraintViolated, "layout.oversize_block", "A custom block is measured ${points_text(width)} wide, but the flow region gives it ${points_text(available)}; a custom block is never clipped or shrunk.")
	Pages(CustomOversize({ custom, frame_height, height })) => custom_error(doc, custom, LayoutConstraintViolated, "layout.oversize_block", "A custom block is unsplittable and needs ${points_text(height)}, but a page flow region holds at most ${points_text(frame_height)}; it is never split, clipped, or shrunk.")
	Pages(CustomMeasureShort({ available, content, custom })) => custom_error(doc, custom, LayoutConstraintViolated, "layout.custom_block_measure", "A custom block's content needs ${points_text(content)}, but its measured height less twice its inset leaves ${points_text(available)}; the extension must measure the block at least that tall.")
	Pages(DecorationOversize({ decoration, frame_height, frame_width, height, width })) => flow_item_error(doc, DecorationItem(decoration), LayoutConstraintViolated, "layout.oversize_block", "A decoration is ${points_text(width)} wide and ${points_text(height)} tall, but the flow region is ${points_text(frame_width)} wide and at most ${points_text(frame_height)} tall; a decoration is never clipped or shrunk.")
	Semantics(EmptyRichParagraph({ block })) => inline_error_at(doc, paths, block, NoInline, InvalidRelationship, "semantics.inline_empty", "A rich paragraph contains no text.")
	Semantics(TableCellEmpty({ block })) => located_error(doc, InvalidRelationship, "table.cell_empty", "A table cell's content holds no text; write an empty cell as Pdf.cell([]).", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(TableCellKeyLimit({ attempted, block, limit })) => located_error(doc, BudgetExceeded, "table.cell_key_limit", "This cell key uses ${attempted.to_str()} UTF-8 bytes. The table key limit is ${limit.to_str()}.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(TableHeaderTargetLimit({ attempted, block, limit })) => located_error(doc, BudgetExceeded, "table.header_target_limit", "This explicit header key uses ${attempted.to_str()} UTF-8 bytes. The table key limit is ${limit.to_str()}.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(TableCellKey({ block, reason })) => {
		summary = match reason {
			DuplicateKey => "Another cell in this table declares the same key."
			InvalidKey => "A cell key must be nonempty and use only ASCII letters, digits, hyphens, periods or underscores."
		}
		located_error(doc, InvalidRelationship, "table.cell_key", summary, [diagnostic_leaf_path(doc, paths, block)])
	}
	Semantics(TableHeaderTargets({ block, reason })) => {
		summary = match reason {
			DataTarget => "A cell's explicit header key names a data cell."
			DuplicateTarget => "A cell's explicit header list names the same header twice."
			EmptyTargets => "An explicit header list needs at least one header key."
			ForwardTarget => "A header cell's explicit header keys must name earlier header cells."
			InvalidTarget => "A header key must be nonempty and use only ASCII letters, digits, hyphens, periods or underscores."
			UnknownTarget => "A cell's explicit header key names no cell in this table."
		}
		located_error(doc, InvalidRelationship, "table.header_targets", summary, [diagnostic_leaf_path(doc, paths, block)])
	}
	Semantics(TableEmpty({ group })) => group_error(doc, group, InvalidRelationship, "table.empty", "A table needs at least one column, one body row, and one cell with content.")
	Semantics(TableGridMismatch({ columns, group, spanned })) => group_error(doc, group, InvalidRelationship, "table.grid_mismatch", "A table row spans ${spanned.to_str()} columns but the table declares ${columns.to_str()}; every row's column spans must sum to the column count and each span must be at least one.")
	Semantics(TableHeaderMissing({ group })) => group_error(doc, group, InvalidRelationship, "table.header_missing", "A table declares no header cell; at least one cell must be a header_cell with a declared scope.")
	Semantics(TableSpan(CellExtent({ block, reason }))) => {
		summary = match reason {
			ColumnEnd => "The cell extends past the end of its row."
			ColumnOccupied => "The cell's column span overlaps a cell spanning into this row."
			RowGroupEnd => "The cell's row span extends beyond its header, body or footer row group."
			ZeroColumns => "A table cell must cover at least one column."
			ZeroRows => "A table cell must cover at least one row."
		}
		located_error(doc, InvalidRelationship, "table.span_extent", summary, [diagnostic_leaf_path(doc, paths, block)])
	}
	Semantics(TableSpan(RowGap({ column, group }))) => group_error(
		doc,
		group,
		InvalidRelationship,
		"table.grid_gap",
		"A table row leaves column ${(column + 1).to_str()} unoccupied.",
	)
	Semantics(TableSpan(TrackBudget({ group, limit }))) => group_error(doc, group, BudgetExceeded, "table.grid_limit", "The spanning table needs more than ${limit.to_str()} occupied tracks and row tiles.")
	Semantics(TableSpanPolicy({ group })) => group_error(doc, group, InvalidRelationship, "table.span_policy", "SplitRows applies only to tables whose cells each cover one row. Select KeepRows or SplitSpans for a table with row spans.")
	Semantics(BlockLimitExceeded({ attempted, block, dimension, limit })) => located_error(
		doc,
		BudgetExceeded,
		"document.content_limit",
		"The document needs ${attempted.to_str()} ${dimension_name(dimension)} but the facade accepts at most ${limit.to_str()}.",
		match paths {
			FlowPaths => {
				normalized = Document.normalize(doc)
				if (block < normalized.blocks.len()) [member_path(normalized, block)] else []
			}
			FixedPaths(fixed) => if (block < fixed.authoring.blocks.len()) [fixed_block_path(fixed.pages, fixed.placement_blocks, block)] else []
			ColumnPaths(authoring) => if (block < authoring.blocks.len()) [column_block_path(block)] else []
		},
	)
	Lines(Tables(TableFixedWidth({ column, group }))) => {
		path = group_path(Document.normalize(doc).groups, group)
		located_error(doc, LayoutConstraintViolated, "layout.table_fixed_width", "A fixed table column width must be positive.", ["${path}.columns[${column.to_str()}].width"])
	}
	Lines(Tables(TableWidth({ available, group, required }))) => group_error(doc, group, LayoutConstraintViolated, "layout.table_width", "A table's fixed column widths and column minimums need ${wide_points_text(required)} but the table has ${points_text(available)}; content is never shrunk or clipped.")
	Lines(FlowUnbreakable({ block })) => located_error(doc, LayoutConstraintViolated, "layout.unbreakable_token", "An unbreakable part of the text exceeds its available width.", [diagnostic_leaf_path(doc, paths, block)])
	Lines(InternationalUnbreakable({ block, available })) => located_error(doc, LayoutConstraintViolated, "layout.international_unbreakable", "The unbreakable segment does not fit its ${signed_points_text(available.raw())} frame.", [diagnostic_leaf_path(doc, paths, block)])
	Lines(Tables(UnbreakableToken({ available, block, token, width }))) => located_error(doc, LayoutConstraintViolated, "layout.unbreakable_token", "A table cell holds text with no break opportunity (scalars ${token.start().to_str()} to ${(token.start() + token.length()).to_str()}) that is ${points_text(width)} wide, but its column gives it at most ${points_text(available)}; there is no emergency breaking.", [diagnostic_leaf_path(doc, paths, block)])
	Lines(Tables(UnbreakableItems({ available, block, items, width }))) => located_error(doc, LayoutConstraintViolated, "layout.unbreakable_reference_items", "A table cell has an unbreakable measured item span ${items.start().to_str()} to ${(items.start() + items.length()).to_str()} of width ${points_text(width)}, but its columns provide ${points_text(available)}.", [diagnostic_leaf_path(doc, paths, block)])
	Pages(TableLayout({ error: LeadOverflow({ available, required }), groups: _, units: _ })) => lead_overflow_error(available, required)
	Pages(TableLayout({ error: LimitExceeded({ attempted, dimension: Pages, limit }), .. })) => page_limit_error(doc, attempted, limit)
	Pages(TableLayout({ error: layout_error, groups: sources, units })) => table_layout_error(doc, layout_error, sources, units)
	Pages(TableRuleWidth({ gap, rule, width })) => {
		name = match rule {
			HeaderFooterRule => "table rule"
			BodyRule => "table body rule"
			ColumnRule => "table column rule"
			FrameRule => "table frame"
		}
		space = match rule {
			HeaderFooterRule | BodyRule => "the row gap it is drawn in"
			ColumnRule => "the padding of the two cells it is drawn between"
			FrameRule => "the smaller of the cell padding and half the row gap, which it is drawn in,"
		}
		located_error(doc, LayoutConstraintViolated, "layout.table_rule", "The theme's ${name} is ${points_text(width)} wide but ${space} is ${points_text(gap)}.", [])
	}
	Semantics(EmptyInline({ block, inline })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidRelationship, "semantics.inline_empty", "An inline is empty: inline text, code, and expansions need text, and every inline element must contain text.")
	Semantics(EmptyBlockText({ block })) => located_error(doc, InvalidRelationship, "semantics.block_text_empty", "Supply text for this title, heading or paragraph, or omit the block.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(EmptyBulletText({ block, item })) => located_error(doc, InvalidRelationship, "semantics.list_item_empty", "Supply text for this bullet or omit the item.", ["${diagnostic_leaf_path(doc, paths, block)}.items[${item.to_str()}]"])
	Semantics(EmptyBlockLinkText({ block })) => located_error(doc, InvalidRelationship, "semantics.link_text_empty", "A link has no text content to announce as its purpose.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(EmptyLinkText({ block, inline })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidRelationship, "semantics.link_text_empty", "A link has no text content to announce as its purpose.")
	Semantics(NestedLink({ block, inline })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidRelationship, "semantics.nested_link", "A link contains another link.")
	Semantics(InlineDepthExceeded({ attempted, block, inline, limit })) => inline_error_at(doc, paths, block, AtInline(inline), BudgetExceeded, "semantics.inline_depth", "An inline element is nested ${attempted.to_str()} levels deep; rich paragraphs accept at most ${limit.to_str()} nested inline elements.")
	Semantics(InvalidInlineLanguage({ block, inline })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidLanguage, "semantics.language_tag", "An in_language tag has invalid BCP 47 structure.")
	Semantics(InvalidInlineUri({ block, error: UriTooLong({ attempted, limit, .. }), inline })) => inline_error_at(doc, paths, block, AtInline(inline), BudgetExceeded, "semantics.link_uri", "The inline link URI uses ${attempted.to_str()} bytes and the configured limit is ${limit.to_str()}.")
	Semantics(InvalidInlineUri({ block, error: uri_error, inline })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidRelationship, "semantics.link_uri", "An inline link URI is not a valid absolute URI (${uri_problem(uri_error)}).")
	Shape(UnsupportedInlineScript({ block, inline, script })) => inline_error_at(doc, paths, block, AtInline(inline), FontCoverageMissing, "text.unsupported_script", "Inline text uses the script ${script}, which the convenience text path does not shape.")
	Shape(InlineClusterBoundary({ block, inline })) => inline_error_at(doc, paths, block, AtInline(inline), FontCoverageMissing, "text.unsupported_cluster", "An inline boundary falls inside a multi-scalar grapheme cluster, which the convenience shaper does not support.")
	Semantics(LineBreakPosition({ block, line_break })) => line_break_error_at(doc, paths, block, line_break)
	Lines(SourceTokenTooWide({ available, line, scalars, source })) => source_error(doc, source, LayoutConstraintViolated, "layout.unbreakable_token", "Source logical line ${(line + 1).to_str()} has a token at scalars ${scalars.start().to_str()} to ${(scalars.start() + scalars.length()).to_str()} wider than ${points_text(available)}. Select Wrap to permit grapheme boundaries, or supply a wider content box; a glyph wider than the box still rejects.")
	Lines(SourceContentWidth({ available, padding, source })) => source_error(doc, source, LayoutConstraintViolated, "source.content_width", "The source block has ${points_text(padding)} padding on each side, leaving no positive content width inside ${points_text(available)}.")
	Semantics(SourceStyle({ source })) => source_error(doc, source, LayoutConstraintViolated, "source.style", "A source block needs a positive size, leading at least its size, and nonnegative padding.")
	Semantics(SourcePosition({ source })) => source_error(doc, source, LayoutConstraintViolated, "source.position", "A source block belongs in the document flow, outside the first-page lead region.")
	Semantics(SourceWhitespace({ source, error: whitespace_error })) => match whitespace_error {
		BareCarriageReturn({ byte }) => source_error(doc, source, InvalidRelationship, "source.carriage_return", "A bare carriage return at byte ${byte.to_str()} is unsupported; author LF or CRLF line endings.")
		TabRejected({ byte }) => source_error(doc, source, InvalidRelationship, "source.tab", "A tab at byte ${byte.to_str()} is forbidden by RejectTabs; supply explicit spaces or ExpandTo(n).")
		ForegroundRange({ range, byte, reason }) => source_error(doc, source, InvalidRelationship, "source.foreground_range", "Foreground range ${range.to_str()} at original UTF-8 byte ${byte.to_str()} is invalid (${Str.inspect(reason)}). Supply sorted, nonempty, non-overlapping ranges at original grapheme boundaries.")
		InvalidTabWidth => source_error(doc, source, InvalidRelationship, "source.tab_width", "A source tab stop must be greater than zero.")
		LimitExceeded({ attempted, dimension, limit }) => {
			units = match dimension {
				InputBytes => "input UTF-8 bytes in the source block"
				OutputBytes => "normalized UTF-8 bytes across all source blocks"
				Lines => "logical lines across all source blocks"
				Foregrounds => "foreground ranges across all source blocks"
			}
			source_error(doc, source, BudgetExceeded, "source.budget", "Source preparation needs at least ${attempted.to_str()} ${units}. The configured limit is ${limit.to_str()}.")
		}
	}
	Semantics(CalloutStyle({ group })) => group_error(doc, group, LayoutConstraintViolated, "layout.callout_style", "A callout needs a name, nonnegative padding, a fill or border, and any border must be positive and no wider than its padding; callouts cannot appear in the lead region.")
	Semantics(CalloutContent({ group })) => group_error(doc, group, InvalidRelationship, "semantics.callout_content", "A callout holds paragraphs, lists, source blocks, figures, tables, and nested callouts.")
	Semantics(CalloutBlock({ block })) => located_error(doc, InvalidRelationship, "semantics.callout_content", "This block kind cannot appear in a callout.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(CalloutFlow({ group, position })) => {
		normalized = Document.normalize(doc)
		located_error(doc, InvalidRelationship, "semantics.callout_content", "Explicit breaks, spacers and free decorations cannot appear in a callout.", ["${group_path(normalized.groups, group)}.contents[${position.to_str()}]"])
	}
	Lines(CalloutWidth({ group })) => group_error(doc, group, LayoutConstraintViolated, "layout.callout_width", "The callout padding leaves no content width inside its enclosing flow frame.")
	Semantics(EmptyKeep({ group })) => group_error(doc, group, LayoutConstraintViolated, "layout.keep_empty", "A keep contains no laid-out block.")
	Semantics(EmptyScope({ group })) => group_error(doc, group, InvalidRelationship, "semantics.scope_empty", "A scoped group contains no block; its colors would apply to nothing.")
	Semantics(EmptyList({ group })) => group_error(doc, group, InvalidRelationship, "semantics.list_empty", "A list has no items.")
	Semantics(EmptyListItem({ group })) => group_error(doc, group, InvalidRelationship, "semantics.list_item_empty", "A list item has no blocks.")
	Semantics(ListDepthExceeded({ attempted, group, limit })) => group_error(doc, group, BudgetExceeded, "semantics.list_depth", "A list is nested ${attempted.to_str()} levels deep; the facade accepts at most ${limit.to_str()} nested lists.")
	Semantics(ListItemStart({ group })) => group_error(doc, group, InvalidRelationship, "semantics.list_item_content", "A list item must begin with a paragraph or rich paragraph, which its label paints beside.")
	Semantics(ListItemGroup({ group })) => group_error(doc, group, InvalidRelationship, "semantics.list_item_content", "A list item holds paragraphs, rich paragraphs, nested lists, source blocks, figures, tables, and callouts.")
	Semantics(ListItemBlock({ block })) => located_error(doc, InvalidRelationship, "semantics.list_item_content", "A list item holds paragraphs, rich paragraphs, nested lists, source blocks, figures, tables, and callouts.", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(ListItemBreak({ page_break })) => flow_item_error(doc, PageBreakItem(page_break), InvalidRelationship, "semantics.list_item_content", "A page break cannot appear inside a list item.")
	Semantics(ListItemSpacer({ spacer })) => flow_item_error(doc, SpacerItem(spacer), InvalidRelationship, "semantics.list_item_content", "A spacer cannot appear inside a list item.")
	Semantics(NegativeSpacer({ spacer })) => flow_item_error(doc, SpacerItem(spacer), LayoutConstraintViolated, "layout.spacer_negative", "A spacer has a negative height; spacing never overlaps content.")
	Semantics(ListNumbering({ group })) => group_error(doc, group, InvalidRelationship, "semantics.list_numbering", "A generated list number cannot be written in its style: letters and Roman numerals start at 1, and Roman numerals stop at 3999.")
	Shape(UnsupportedText({ block, inline, reason, scalars })) => unsupported_text_error(doc, paths, block, inline, reason, scalars)
	Lines(LabelTooWide({ available, block, width })) => label_width_error(doc, block, width, available)
	Semantics(FlowWithoutBlocks(PageScope(group))) => group_error(doc, group, InvalidRelationship, "layout.page_scope", "A page scope needs body content.")
	Semantics(FlowWithoutBlocks(Spacer(spacer))) => flow_item_error(doc, SpacerItem(spacer), LayoutConstraintViolated, "layout.spacer_position", "A spacer needs body content. Add a block such as a paragraph.")
	Semantics(FlowWithoutBlocks(PageBreak(page_break))) | Pages(PageBreakPosition({ page_break })) => flow_item_error(doc, PageBreakItem(page_break), LayoutConstraintViolated, "layout.page_break_position", "A page break must separate two flow blocks; a break first, last, or directly after another would produce an empty page.")
	Pages(PageLayout(KeepConflict(conflict))) => keep_conflict_error(doc, conflict)
	Pages(PageLayout(NoteTooTall({ available, block, required }))) => located_error(doc, LayoutConstraintViolated, "document.footnote.fit", "The first citation and its whole note need ${points_text(required)} but the page body has ${points_text(available)}.", [diagnostic_leaf_path(doc, paths, block)])
	Pages(PageLayout(Oversize({ available, block, required }))) => oversize_error(doc, block, required, available)
	Pages(PageLayout(LimitExceeded({ attempted, dimension: Pages, limit }))) => page_limit_error(doc, attempted, limit)
	Pages(PageLayout(LeadOverflow({ available, required }))) => lead_overflow_error(available, required)

	Semantics(Footnote({ block, inline, feature, message })) => inline_error_at(doc, paths, block, inline, InvalidRelationship, "document.footnote.${feature}", message)
	Semantics(PageReference({ block, inline, reason })) => inline_error_at(doc, paths, block, AtInline(inline), InvalidRelationship, "document.page_reference", reason)
	Semantics(ContentsEntry({ block, reason })) => located_error(doc, InvalidRelationship, "document.contents_entry", reason, [diagnostic_leaf_path(doc, paths, block)])
	Semantics(FurnitureInline({ block, inline })) => inline_error_at(doc, paths, block, AtInline(inline), FeatureUnavailable, "document.generated_reference", "Page-number, page-label, total-page and running-label fields belong in page furniture. Use page_reference for a fixed-width destination reference in body content.")
	Furniture(ScopeInvalid({ group, reason })) => group_error(doc, group, InvalidRelationship, "layout.page_scope", reason)
	Furniture(furniture) => furniture_error(furniture)
	ReferenceCycle({ first_seen_pass, repeated_at_pass }) => located_error(doc, LayoutCycle, "layout.reference_cycle", "Reference stabilization repeated the state of pass ${first_seen_pass.to_str()} at pass ${repeated_at_pass.to_str()}; no attempted state is accepted.", [])
	ReferenceBudget({ passes }) => located_error(doc, BudgetExceeded, "layout.budget_exhausted", "Reference stabilization did not repeat a state within its budget of ${passes.to_str()} passes; no attempted state is accepted.", [])
	Semantics(UnsupportedHeadingLevel({ block, level })) => located_error(doc, InvalidRelationship, "semantics.heading_level", "A heading has level ${level.to_str()}; headings have levels 1 to 6 (H1 to H6).", [diagnostic_leaf_path(doc, paths, block)])
	Semantics(EmptyLanguage) => located_error(doc, InvalidLanguage, "document.language_empty", "The document language is empty; it must be a BCP 47 language tag.", [])
	Semantics(EmptyMetadataTitle) => located_error(doc, InvalidRelationship, "document.title_empty", "The document's metadata title is empty.", [])
	Shape(UnsupportedThemeFace({ block, face })) => located_error(doc, FeatureUnavailable, "text.theme_face", "A block's style selects face ${face.to_str()}, which is not one of the faces this document's font selection prepared.", [diagnostic_leaf_path(doc, paths, block)])
	Shape(InternationalPolicy(problem)) => fixed_error(FeatureUnavailable, "text.international_policy", "The international text policy could not use the selected faces (${Str.inspect(problem)}).", "theme.font_selection")
	Shape(InternationalThaiDictionary(cause)) => fixed_error(FeatureUnavailable, "text.thai_dictionary", "The Thai line-break dictionary was rejected (${Str.inspect(cause)}).", "theme.international_text")
	Shape(InternationalThaiSource({ block, cause })) => located_error(doc, FeatureUnavailable, "text.thai_tailoring", "Thai line break preparation failed (${Str.inspect(cause)}).", [diagnostic_leaf_path(doc, paths, block)])
	Shape(InternationalSurface) => fixed_error(FeatureUnavailable, "text.international_surface", "International text cannot share this document with source blocks or layout-dependent references.", "theme.international_text")
	Shape(InternationalShape({ block, cause })) => {
		path = [diagnostic_leaf_path(doc, paths, block)]
		match cause {
			Coverage({ cause: NoCoverage({ scalar, scalar_index }), .. }) => located_error(doc, FontCoverageMissing, "text.international_coverage", "No selected face covers the grapheme beginning with U+${scalar_hex(scalar)} at scalar ${scalar_index.to_str()}.", path)
			LimitExceeded(_) | Shape({ cause: GlyphLimit(_), .. }) | Shape({ cause: ShapeBudget(_), .. }) => located_error(doc, BudgetExceeded, "text.international_budget", "International text exceeded its shaping or layout budget.", path)
			Paragraph({ cause: UnsupportedControl({ scalar, scalar_index }), .. }) => located_error(doc, FeatureUnavailable, "text.international_control", "The selected repertoire excludes bidi control U+${scalar_hex(scalar)} at scalar ${scalar_index.to_str()}.", path)
			Paragraph({ cause: UnsupportedLanguage({ scalar_index, script }), .. }) => located_error(doc, FeatureUnavailable, "text.international_language", "The effective language for script ${script} at scalar ${scalar_index.to_str()} is outside the selected repertoire.", path)
			Paragraph({ cause: UnsupportedJoiningBoundary({ scalar_index }), .. }) => located_error(doc, FeatureUnavailable, "text.international_joining_boundary", "An inline boundary splits an Arabic joining word at scalar ${scalar_index.to_str()}.", path)
			Paragraph({ cause: UnsupportedCluster({ scalar_index }), .. }) => located_error(doc, FeatureUnavailable, "text.international_cluster", "The selected repertoire excludes the grapheme at scalar ${scalar_index.to_str()}.", path)
			Paragraph({ cause: UnsupportedScript({ script, scalar_index }), .. }) => located_error(doc, FeatureUnavailable, "text.international_script", "The selected repertoire excludes script ${script} at scalar ${scalar_index.to_str()}.", path)
			Paragraph({ cause: UnsupportedScalar({ scalar, scalar_index }), .. }) => located_error(doc, FeatureUnavailable, "text.international_scalar", "The selected repertoire excludes U+${scalar_hex(scalar)} at scalar ${scalar_index.to_str()}.", path)
			_ => located_error(doc, FeatureUnavailable, "text.international_shape", "The paragraph could not be prepared by the international text policy (${Str.inspect(cause)}).", path)
		}
	}
	Shape(LatinShaping({ block, reason })) => {
		path = [diagnostic_leaf_path(doc, paths, block)]
		match reason {
			ShapeBudget(_) => located_error(doc, BudgetExceeded, "text.latin_shaping_budget", "Inter Latin shaping exceeded its checked work budget.", path)
			SourceBudget({ scalars, limit }) => located_error(doc, BudgetExceeded, "text.latin_shaping_budget", "The Inter Latin paragraph has ${scalars.to_str()} scalars and exceeds the ${limit.to_str()}-scalar limit.", path)
			MissingGlyph({ byte }) => located_error(doc, FontCoverageMissing, "text.latin_shaping_glyph", "Inter Latin shaping reported a missing glyph at UTF-8 byte ${byte.to_str()}.", path)
			_ => located_error(doc, FeatureUnavailable, "text.latin_shaping", "The selected Inter Latin run could not be shaped (${Str.inspect(reason)}).", path)
		}
	}
	Shape(ShapeFailure) => located_error(doc, FontCoverageMissing, "text.shaping_failed", "The selected faces could not shape the document's text, and no single text run was identified as the cause; no face is substituted.", [])
	Output(Images(image)) => image_error(image)
	Labels(label) => label_error(doc, label)
	other => stage_error(other)
}

## A drawing label's rejection, located at its figure or custom block and
## naming the label's position among the drawing's labels.
label_error : Document, KernelFacadeLabels.Error -> Pdf.Error
label_error = |doc, error| {
	path = |owner| match owner {
		FigureOwner(figure) => figure_path(doc, figure)
		PanelOwner(custom) => custom_path(doc, custom)
	}
	match error {
		LabelPolicy => located_error(doc, FeatureUnavailable, "text.drawing_label_policy", "Drawing labels shape in the body face or an inline role's face, and a theme with an ordered font policy has neither; use style faces for a document with drawing labels.", [])
		LabelBounds({ height, label, left, owner, right, top, width }) => located_error(doc, LayoutConstraintViolated, "layout.drawing_label_bounds", "Drawing label ${label.to_str()} spans ${signed_points(left)} to ${signed_points(right)} across and reaches ${signed_points(top)} up, but its drawing is ${signed_points(width)} wide and ${signed_points(height)} tall; a label is never clipped, moved, or shrunk.", [path(owner)])
		LabelText({ label, owner, reason }) => {
			(feature, message) = match reason {
				Coverage(scalar) => ("text.coverage_missing", "The face of drawing label ${label.to_str()} does not cover U+${scalar_hex(scalar)}; no face is substituted.")
				Script(script) => ("text.unsupported_script", "Drawing label ${label.to_str()} uses the script ${script}, which the convenience text path does not shape.")
				Cluster => ("text.unsupported_cluster", "Drawing label ${label.to_str()} holds a multi-scalar grapheme cluster, which the convenience shaper does not support.")
			}
			located_error(doc, FontCoverageMissing, feature, message, [path(owner)])
		}
		other => stage_error(Labels(other))
	}
}

## A signed length in points, such as `-1.5 pt`.
signed_points : I64 -> Str
signed_points = |raw| if (raw < 0) "-${points_text((0 - raw).to_u64_wrap())}" else points_text(raw.to_u64_wrap())

## The authored path of figure `figure` (in authored order).
figure_path : Document, U64 -> Str
figure_path = |doc, figure| {
	normalized = Document.normalize(doc)
	var $index = 0
	while $index < normalized.blocks.len() {
		match normalized.blocks.get($index) {
			Ok({ kind: Figure(value), .. }) => if value == figure {
				return leaf_path(doc, $index)
			}
			_ => {}
		}
		$index = $index + 1
	}
	"contents"
}

## The authored path of custom block `custom`.
custom_path : Document, U64 -> Str
custom_path = |doc, custom| {
	normalized = Document.normalize(doc)
	match normalized.customs.get(custom) {
		Ok(record) => group_path(normalized.groups, record.group)
		Err(OutOfBounds) => "contents"
	}
}

## An image resource whose data does not match its declaration (a packed
## plane of the wrong length or row stride, dimensions out of range, a JPEG
## the package does not accept) is an authoring error: the author supplied
## the bytes. Its exact failure and original image source ordinal are kept.
## A crossed image limit is a budget error.
image_error : KernelImage.Error -> Pdf.Error
image_error = |image| match image {
	LimitExceeded(_) | MarkerLimitExceeded(_) => stage_error(Output(Images(image)))
	ArithmeticOverflow | NonDenseIdentity(_) => stage_error(Output(Images(image)))
	_ => {
		described = KernelFacadeFailure.image(image)
		InvalidDocument(located_batch(InvalidRelationship, "image.invalid", "An image's data does not match what it declares (${described.path}: ${described.detail}); no image is repaired, padded, or dropped.", [described.path]))
	}
}

## Every pipeline failure without an authoring cause of its own keeps its
## exact stage and failure: its tag path, such as
## `Output.Structure.TaggedObjects.Object.LimitExceeded`, becomes the stable
## feature `pipeline.output.structure.tagged_objects.object.limit_exceeded`.
## A crossed limit is a `BudgetExceeded` with the attempted value and the
## limit in the message. Unsupported plain text is an authoring error.
## Other failures report an `InternalInvariant` with its exact stage.
stage_error : KernelFacadePipeline.Error -> Pdf.Error
stage_error = |error| {
	described = KernelFacadeFailure.pipeline(error)
	feature = "pipeline.${described.feature}"
	match described.category {
		Budget => InvalidDocument(located_batch(BudgetExceeded, feature, "A preparation limit was crossed (${described.path}: ${described.detail}); no partial document is accepted.", [described.path]))
		Invariant => InvalidDocument(located_batch(InternalInvariant, feature, "A compiler stage rejected an internal precondition (${described.path}: ${described.detail}). This is a package defect, not an authoring error; please report it with the document.", [described.path]))
		UnsupportedText => InvalidDocument(located_batch(FeatureUnavailable, feature, "Plain PDF text reserves U+001B for language changes (${described.path}: ${described.detail}). Remove the escape character from the text.", [described.path]))
	}
}

## Text a shaping path cannot shape, located at its paragraph or rich
## inline with the failing cluster's scalars. A script outside the path's
## set is reported before a multi-scalar cluster, and both before coverage,
## so the author sees the fundamental cause; no face is substituted.
unsupported_text_error : Document, DiagnosticPaths, U64, [AtInline(U64), NoInline], [Cluster, Coverage(U32), Script(Str)], Semantics.IndexRange -> Pdf.Error
unsupported_text_error = |doc, paths, block, inline, reason, scalars| {
	scalar_range = "scalars ${scalars.start().to_str()} to ${(scalars.start() + scalars.length()).to_str()}"
	(feature, message) = match reason {
		Script(script) => ("text.unsupported_script", "Text at ${scalar_range} uses the script ${if (script.is_empty()) "Unknown" else script}, which the selected text path does not shape.")
		Cluster => ("text.unsupported_cluster", "Text at ${scalar_range} is a multi-scalar grapheme cluster, which the convenience shaper does not support.")
		Coverage(scalar) => ("text.coverage_missing", "No selected face covers U+${scalar_hex(scalar)} at ${scalar_range}; no face is substituted.")
	}
	normalized = diagnostic_authoring(doc, paths)
	rich = match normalized.blocks.get(block) {
		Ok({ kind: RichParagraph(_), .. }) => True
		_ => False
	}
	if rich {
		inline_error_at(doc, paths, block, inline, FontCoverageMissing, feature, message)
	} else {
		located_error(doc, FontCoverageMissing, feature, message, [diagnostic_leaf_path(doc, paths, block)])
	}
}

## A scalar in at least four upper-case hexadecimal digits.
scalar_hex : U32 -> Str
scalar_hex = |scalar| {
	digits = "0123456789ABCDEF".to_utf8()
	value = scalar.to_u64()
	var $bytes = []
	var $place = 1048576
	while $place > 0 {
		digit = (value // $place) % 16
		if digit != 0 or !$bytes.is_empty() or $place <= 4096 {
			$bytes = $bytes.append(digits.get(digit) ?? crash "scalar_hex: remainder modulo 16 exceeded the digit table")
		}
		$place = $place // 16
	}
	Str.from_utf8($bytes) ?? crash "scalar_hex: hexadecimal digits must be ASCII"
}

## Reference failures retain the authored inline identity. Generic layout,
## shape and navigation failures already unwrap to their established mapper.
bibliography_entry_path : Document.NormalizedAuthoring, U64 -> Str
bibliography_entry_path = |authoring, block| {
	leaf = authoring.blocks.get(block) ?? crash "validated bibliography entry block escaped"
	entry = group_record(authoring.groups, leaf.parent)
	"${group_path(authoring.groups, entry.parent - 1)}.entries[${entry.position.to_str()}]"
}

reference_error : Document, KernelFacadeReferences.Error -> Pdf.Error
reference_error = |doc, error| match error {
	UnknownDestination({ reference }) => reference_diagnostic(doc, reference, InvalidRelationship, "navigation.reference_destination", "The page reference names no declared destination.")
	MissingAnchor({ reference }) => reference_diagnostic(doc, reference, LayoutConstraintViolated, "layout.reference_anchor", "The page reference's destination has no committed physical placement.")
	FlowCycle({ reference, first, repeated }) => reference_diagnostic(doc, reference, LayoutConstraintViolated, "layout.reference_cycle", "Page-reference layout repeated pass ${first.to_str()} at pass ${repeated.to_str()}. Use a fixed-width reference to remove the pagination dependency.")
	FlowBudget({ dimension, limit, reference }) => {
		name = match dimension {
			LayoutWork => "accumulated layout work"
			Passes => "stabilization passes"
			StateUnits => "state words per pass"
		}
		reference_diagnostic(doc, reference, BudgetExceeded, "layout.reference_stabilization_budget", "Page-reference layout exceeded the allowed ${name}. The effective limit is ${limit.to_str()}.")
	}
	Format({ error: problem, reference }) => {
		code = match problem {
			LimitExceeded(_) | ArithmeticOverflow => BudgetExceeded
			_ => LayoutConstraintViolated
		}
		reference_diagnostic(doc, reference, code, "layout.reference_label", "The destination page label cannot become visible reference text: ${Str.inspect(problem)}.")
	}
	FieldOverflow({ reference, required, width }) => reference_diagnostic(doc, reference, LayoutConstraintViolated, "layout.reference_field_overflow", "The exact destination page text needs ${points_text(required.raw().to_u64_wrap())} but its fixed field reserves ${points_text(width.raw().to_u64_wrap())}; values are never shortened or shrunk.")
	Lines(Items({ block, error: problem })) => located_error(doc, LayoutConstraintViolated, "layout.reference_items", "The paragraph's measured literal/reference items cannot fit its parent frame: ${Str.inspect(problem)}.", [leaf_path(doc, block)])
	Lines(ContentsGeometry({ block })) => located_error(doc, LayoutConstraintViolated, "layout.contents_entry", "The contents entry's indentation, gap and page column leave no title width inside its parent frame.", [leaf_path(doc, block)])
	Lines(SourceOverflow({ source, line, width, available })) => source_error(doc, source, LayoutConstraintViolated, "source.line_width", "Source line ${(line + 1).to_str()} needs ${points_text(width.raw().to_u64_wrap())} but its parent frame gives it ${points_text(available.raw().to_u64_wrap())}.")
	ArithmeticOverflow | Lines(LimitExceeded) | Shape(LimitExceeded(_)) => located_error(doc, BudgetExceeded, "layout.reference_budget", "Reference preparation exceeded its explicit measurement or arithmetic budget.", [])
	other => located_error(doc, LayoutConstraintViolated, "layout.reference_mapping", "Reference preparation could not produce a complete validated plan: ${Str.inspect(other)}.", [])
}

reference_diagnostic : Document, U64, Conformance.DiagnosticCode, Str, Str -> Pdf.Error
reference_diagnostic = |doc, reference, code, feature, message| {
	authoring = Document.normalize(doc)
	match authoring.page_references.get(reference) {
		Ok(record) => match Document.index_location(authoring, reference) {
			IndexLocation(target) => fixed_error(code, feature, message, "${leaf_path(doc, record.block)}.destinations[${target.to_str()}]")
			NoIndexLocation => inline_error(doc, record.block, AtInline(record.inline), code, feature, message)
		}
		Err(_) => located_error(doc, code, feature, message, [])
	}
}

lead_overflow_error : U64, U64 -> Pdf.Error
lead_overflow_error = |available, required| InvalidDocument(located_batch(LayoutConstraintViolated, "layout.template_region_overflow", "The first page's lead region holds content ${points_text(required)} tall but reserves ${points_text(available)}; its blocks are laid out once, as one unit, and never split, shrunk, or clipped.", ["templates.first.lead"]))

## Page-template and furniture rejections name their authored template
## path, such as `templates.continuation.footer.end[0].inlines[0]`.
furniture_error : KernelFacadeFurniture.Error -> Pdf.Error
furniture_error = |error| {
	located = |diagnostic, feature, message, paths| InvalidDocument(located_batch(diagnostic, feature, message, paths))
	match error {
		BodySpace({ footer, gap, header, lead, line, remaining, template }) => {
			remaining_text = if (remaining < 0) "-${wide_points_text((0 - remaining).to_u128_wrap())}" else wide_points_text(remaining.to_u128_wrap())
			lead_text = if (lead == 0) "" else ", lead region ${points_text(lead)}"
			located(LayoutConstraintViolated, "layout.template_body_space", "The template's regions (header ${points_text(header)}${lead_text}, footer ${points_text(footer)}, gap ${points_text(gap)}) leave ${remaining_text} of body flow, less than one body line of ${points_text(line)}.", [template])
		}
		ScopeInvalid({ group, reason }) => located(InvalidRelationship, "layout.page_scope", reason, ["page_scopes[${group.to_str()}]"])
		BodyEmpty => located(LayoutConstraintViolated, "layout.template_body_empty", "A document with page templates needs at least one body block; a lead region alone does not start the body.", [])
		PageLabels(problem) => InvalidNavigation(problem)
		PageLabelText({ error: LimitExceeded({ attempted, limit }), page, path }) => located(BudgetExceeded, "layout.page_label_text", "The visible page label on page ${page.to_str()} needs ${attempted.to_str()} UTF-8 bytes. The configured limit is ${limit.to_str()}.", [path, "page_labels"])
		PageLabelText({ error: problem, page, path }) => located(LayoutConstraintViolated, "layout.page_label_text", "The configured label on page ${page.to_str()} cannot become a visible page field: ${Str.inspect(problem)}.", [path, "page_labels"])
		RegionEmpty({ path }) => located(LayoutConstraintViolated, "layout.template_region_empty", "A template region must reserve a positive height and hold at least one furniture item; use no_region (or no_lead) for a page without that region.", [path])
		RegionOverflow({ available, path, required }) => located(LayoutConstraintViolated, "layout.template_region_overflow", "Furniture needs ${points_text(required)} but its region or reserved width holds ${points_text(available)}; furniture is never wrapped, shrunk, or clipped.", [path])
		SlotOverlap({ page, path, slots }) => located(LayoutConstraintViolated, "layout.template_region_overflow", "The ${slots} slots of a template region overlap on page ${page.to_str()}.", [path])
		FieldOverflow({ page, path, reserved, value, width }) => located(LayoutConstraintViolated, "layout.field_overflow", "A page field first fails to fit on page ${page.to_str()}: its resolved value ${value} makes its content ${points_text(width)} wide but it has ${points_text(reserved)}. Field values are never approximated, abbreviated, or shrunk.", [path])
		FurnitureInline({ path }) => located(LayoutConstraintViolated, "layout.furniture_inline", "Furniture text holds only text, page fields, and reserved widths of text and page fields.", [path])
		InlineEmpty({ path }) => located(InvalidRelationship, "semantics.inline_empty", "Furniture text and every reserved width in it must contain text or a page field, and no text inline may be empty.", [path])
		DrawingGroupDepth({ path, depth }) => located(BudgetExceeded, "document.drawing_group_depth", drawing_depth_message(depth), [drawing_depth_path(path, depth)])
		DrawingPathInvalid({ path, problem }) => located(InvalidRelationship, drawing_path_feature(problem.error), KernelDrawingPath.message(problem.error), [KernelDrawingPath.location(path, problem)])
		DrawingImageStride({ path, command, plane }) => image_stride_error(path, command, plane)
		DrawingInvalid({ path, reason }) => located(InvalidRelationship, "layout.furniture_drawing", "A furniture drawing is not a supported decorative drawing: ${reason}.", [path])
		GapNegative({ path }) => located(LayoutConstraintViolated, "layout.spacer_negative", "A template gap is negative; spacing never overlaps content.", [path])
		GapTooLarge({ available, gap, path }) => located(LayoutConstraintViolated, "layout.template_body_space", "The template gap is ${points_text(gap)} but the page frame is only ${points_text(available)} high.", [path])
		InsetNegative({ path }) => located(LayoutConstraintViolated, "layout.spacer_negative", "A template region's slot inset is negative; slot furniture never leaves its region.", [path])
		FurnitureCluster({ path }) => located(FontCoverageMissing, "text.unsupported_cluster", "Furniture text contains a cluster the selected shaping subset cannot represent.", [path])
		FurnitureText({ path, reason: Coverage }) => located(FontCoverageMissing, "text.coverage_missing", "No face of the ordered font policy covers every cluster of this furniture text; no face is substituted.", [path])
		FurnitureText({ path, reason: Script(script) }) => located(FontCoverageMissing, "text.unsupported_script", "Furniture text uses the script ${if (script.is_empty()) "Unknown" else script}, which the convenience text path does not shape.", [path])
		other => stage_error(Furniture(other))
	}
}

dimension_name : KernelFacadeSemantics.Dimension -> Str
dimension_name = |dimension| match dimension {
	Attributes => "typed attributes and relationships"
	ContentSpine => "content-spine items"
	Nodes => "structure elements"
	Occurrences => "content occurrences"
	Properties => "text properties"
	SourceInputs => "text sources"
}

## The authored member a leaf stands for: the table around a caption or a
## cell, else the leaf itself.
member_path : Document.NormalizedAuthoring, U64 -> Str
member_path = |normalized, block| {
	var $code = match normalized.blocks.get(block) {
		Ok(record) => record.parent
		Err(OutOfBounds) => 0
	}
	var $table = 0
	while $code != 0 {
		record = group_record(normalized.groups, $code)
		match record.kind {
			Table(_) => {
				$table = $code
			}
			_ => {}
		}
		$code = record.parent
	}
	if ($table == 0) leaf_path_normalized(normalized, block) else group_path(normalized.groups, $table - 1)
}

## A page-layout rejection of a document with tables, whose block indexes
## name page-layout units: a leaf block's path, or a table row's
## `contents[k].table.body_rows[r]`.
table_layout_error : Document, KernelPageLayout.Error, List(KernelFacadePages.KeepSource), List(KernelFacadePages.Unit) -> Pdf.Error
table_layout_error = |doc, error, sources, units| {
	normalized = Document.normalize(doc)
	unit_at = |index| match units.get(index) {
		Ok(value) => value
		Err(OutOfBounds) => crash "page-layout unit escaped"
	}
	unit_path = |index| match unit_at(index) {
		LeafUnit(block) => leaf_path(doc, block)
		SourceUnit(source) => group_path(normalized.groups, source_at(normalized.sources, source).group)
		RowUnit(group) => group_path(normalized.groups, group)
	}
	leaf_of = |index| match unit_at(index) {
		LeafUnit(block) => block
		SourceUnit(source) => group_record(normalized.groups, source_at(normalized.sources, source).group + 1).block_end - 1
		RowUnit(group) => group_record(normalized.groups, group + 1).block_end - 1
	}
	feature = "layout.keep_conflict"
	match error {
		Oversize({ available, block, required }) => match unit_at(block) {
			LeafUnit(leaf) => oversize_error(doc, leaf, required, available)
			SourceUnit(source) => source_error(doc, source, LayoutConstraintViolated, "source.oversize", "The source block needs at least ${points_text(required)}, but a page body holds ${points_text(available)}. Source text is never shrunk or clipped.")
			RowUnit(group) => located_error(doc, LayoutConstraintViolated, "layout.oversize_row", "A table row needs ${points_text(required)}, with the repeated header rows, but a page body holds ${points_text(available)}; under KeepRows a row is never split, shrunk, or clipped. Select SplitRows for single-row cells or SplitSpans for spanning cells.", [group_path(normalized.groups, group)])
		}
		KeepConflict(conflict) => match conflict {
			GroupTooTall({ available, group, required }) => match sources.get(group) {
				Ok(SpanRows({ first, last })) => located_error(doc, LayoutConstraintViolated, "layout.oversize_span_group", "A connected table row-span group needs ${points_text(required)}, with the repeated header rows, but a page body holds ${points_text(available)}.", [group_path(normalized.groups, first), group_path(normalized.groups, last)])
				Ok(FooterRows({ first, last })) => located_error(doc, LayoutConstraintViolated, feature, "A table's footer rows stay together and need ${points_text(required)}, with the repeated header rows, but a page body holds ${points_text(available)}.", [group_path(normalized.groups, first), group_path(normalized.groups, last)])
				Ok(AuthoredKeep(k)) => {
					index = together_group(normalized, k)
					record = group_record(normalized.groups, index + 1)
					if is_figure_anchor(record.kind) {
						return anchored_fit_error(doc, normalized.groups, index, required, available)
					}
					located_error(doc, LayoutConstraintViolated, feature, "A keep-together group needs ${points_text(required)} but a page body holds ${points_text(available)}.", [group_path(normalized.groups, index), member_path(normalized, record.first_block), member_path(normalized, record.block_end - 1)])
				}
				Err(OutOfBounds) => crash "page-layout group escaped"
			}
			BreakInsideGroup({ block, group }) => {
				group_paths = match sources.get(group) {
					Ok(AuthoredKeep(k)) => [group_path(normalized.groups, together_group(normalized, k))]
					Ok(FooterRows({ first, last: _ })) | Ok(SpanRows({ first, last: _ })) => [group_path(normalized.groups, first)]
					Err(OutOfBounds) => []
				}
				located_error(doc, LayoutConstraintViolated, feature, "A page break falls inside a keep-together group.", [break_path(normalized, leaf_of(block))].concat(group_paths))
			}
			BreakAfterRequiredKeep({ block, next }) => located_error(doc, LayoutConstraintViolated, feature, "A required keep-with-next is followed by a page break.", [required_keep_path(doc, normalized, leaf_of(block)), break_path(normalized, leaf_of(next))])
			ChainTooTall({ available, block, next, required }) => located_error(doc, LayoutConstraintViolated, feature, "A required keep-with-next chain (such as a table's caption, header rows, and first body row) needs ${points_text(required)} but a page body holds ${points_text(available)}.", [unit_path(block), unit_path(next)])
			RequiredKeepAtEnd({ block }) => located_error(doc, LayoutConstraintViolated, feature, "A required keep-with-next has no following block.", [required_keep_path(doc, normalized, leaf_of(block))])
		}
		other => stage_error(Pages(PageLayout(other)))
	}
}

## A custom-block rejection located at the block's authored path.
custom_error : Document, U64, Conformance.DiagnosticCode, Str, Str -> Pdf.Error
custom_error = |doc, custom, diagnostic, feature, message| {
	normalized = Document.normalize(doc)
	group = match normalized.customs.get(custom) {
		Ok(record) => record.group
		Err(OutOfBounds) => crash "normalized custom block path escaped"
	}
	located_error(doc, diagnostic, feature, message, [group_path(normalized.groups, group)])
}

## Content a custom block cannot hold, located at the block and at the
## offending child; a custom block in the lead region names the block.
custom_content_error : Document, U64, [Child(U64), NoChild] -> Pdf.Error
custom_content_error = |doc, custom, child| {
	normalized = Document.normalize(doc)
	group = match normalized.customs.get(custom) {
		Ok(record) => record.group
		Err(OutOfBounds) => crash "normalized custom block path escaped"
	}
	path = group_path(normalized.groups, group)
	feature = "semantics.custom_block_content"
	match child {
		Child(position) => located_error(doc, InvalidRelationship, feature, "A custom block holds only paragraphs and rich paragraphs, laid out inside its measured box.", [path, child_path(normalized.groups, group + 1, position)])
		NoChild => located_error(doc, InvalidRelationship, feature, "A custom block is body flow; it cannot appear in the first page's lead region.", [path])
	}
}

## A layout-policy or list rejection located at authored group `group`.
group_error : Document, U64, Conformance.DiagnosticCode, Str, Str -> Pdf.Error
group_error = |doc, group, diagnostic, feature, message| {
	normalized = Document.normalize(doc)
	located_error(doc, diagnostic, feature, message, [group_path(normalized.groups, group)])
}

located_error : Document, Conformance.DiagnosticCode, Str, Str, List(Str) -> Pdf.Error
located_error = |_doc, diagnostic, feature, message, paths| InvalidDocument(located_batch(diagnostic, feature, message, paths))

## A scale in thousandths as a percentage, such as `80.5%`.
percent_text : U64 -> Str
percent_text = |scale| if (scale % 10 == 0) "${(scale // 10).to_str()}%" else "${(scale // 10).to_str()}.${(scale % 10).to_str()}%"

image_stride_error : Str, U64, KernelImage.Plane -> Pdf.Error
image_stride_error = |path, command, plane| {
	field = match plane {
		ColorPlane => "row_stride"
		AlphaPlane => "alpha.row_stride"
	}
	fixed_error(InvalidRelationship, "image.row_stride", "The declared row stride times the image height exceeds the representable byte length of a packed plane.", "${path}.commands[${command.to_str()}].image.${field}")
}

drawing_depth_message : KernelDrawingGroups.DepthLimit -> Str
drawing_depth_message = |{ attempted, limit, .. }|
	"A drawing group is nested ${attempted.to_str()} levels deep. The limit is ${limit.to_str()} (budgets.max_drawing_group_depth)."

drawing_path_feature : KernelDrawingPath.Error -> Str
drawing_path_feature = |error| match error {
	Order(_) => "drawing.path_order"
	Empty | NoPaint | RectangleSize(_) | CoordinateRange(_) => "drawing.path_geometry"
}

authored_drawing_path : Document, DiagnosticPaths, [FigureAt(U64), DecorationAt(U64), PanelAt(U64)] -> Str
authored_drawing_path = |doc, paths, drawing| match drawing {
	FigureAt(block) => "${diagnostic_leaf_path(doc, paths, block)}.drawing"
	DecorationAt(index) => "${flow_item_path(doc, DecorationItem(index))}.drawing"
	PanelAt(index) => "${custom_path(doc, index)}.panel"
}

drawing_depth_path : Str, KernelDrawingGroups.DepthLimit -> Str
drawing_depth_path = |path, { command, .. }| "${path}.commands[${command.to_str()}]"

flow_item_error : Document, [DecorationItem(U64), PageBreakItem(U64), SpacerItem(U64)], Conformance.DiagnosticCode, Str, Str -> Pdf.Error
flow_item_error = |doc, item, diagnostic, feature, message|
	located_error(doc, diagnostic, feature, message, [flow_item_path(doc, item)])

## A page break, spacer, or decoration located by its authored parent and position.
flow_item_path : Document, [DecorationItem(U64), PageBreakItem(U64), SpacerItem(U64)] -> Str
flow_item_path = |doc, item| {
	normalized = Document.normalize(doc)
	match item {
		PageBreakItem(index) => match normalized.page_breaks.get(index) {
			Ok(record) => child_path(normalized.groups, record.parent, record.position)
			Err(OutOfBounds) => crash "normalized page break path escaped"
		}
		SpacerItem(index) => match normalized.spacers.get(index) {
			Ok(record) => child_path(normalized.groups, record.parent, record.position)
			Err(OutOfBounds) => crash "normalized spacer path escaped"
		}
		DecorationItem(index) => match normalized.decorations.get(index) {
			Ok(record) => child_path(normalized.groups, record.parent, record.position)
			Err(OutOfBounds) => crash "normalized decoration path escaped"
		}
	}
}

## A line break with no text on one side, located by its paragraph path and
## its authored inline position.
line_break_error_at : Document, DiagnosticPaths, U64, U64 -> Pdf.Error
line_break_error_at = |doc, paths, block, line_break| {
	normalized = diagnostic_authoring(doc, paths)
	record = match normalized.line_breaks.get(line_break) {
		Ok(value) => value
		Err(OutOfBounds) => crash "normalized line break path escaped"
	}
	owner = if (record.parent == 0) NoInline else AtInline(record.parent - 1)
	path = "${authoring_inline_path(normalized, paths, block, owner)}.inlines[${record.position.to_str()}]"
	located_error(doc, InvalidRelationship, "semantics.line_break_position", "A line break must separate text inside its paragraph; it cannot begin or end the paragraph or follow another line break.", [path])
}

## A generated list label wider than the list indent, located at its item.
label_width_error : Document, U64, U64, U64 -> Pdf.Error
label_width_error = |doc, block, width, available| {
	normalized = Document.normalize(doc)
	var $item = normalized.groups.len()
	var $index = 0
	for group in normalized.groups {
		match group.kind {
			ListItem(_) => if group.first_block == block {
				$item = $index
			}
			_ => {}
		}
		$index = $index + 1
	}
	path = if ($item < normalized.groups.len()) group_path(normalized.groups, $item) else leaf_path(doc, block)
	located_error(doc, LayoutConstraintViolated, "layout.list_label_width", "A list's label column, widened to ${points_text(width)} for its widest generated label, leaves its body no width: the column may use at most ${points_text(available)}. Labels are never shrunk or allowed to overlap their body.", [path])
}

## A mandatory keep conflict naming every participating source.
keep_conflict_error : Document, KernelPageLayout.Conflict -> Pdf.Error
keep_conflict_error = |doc, conflict| {
	normalized = Document.normalize(doc)
	feature = "layout.keep_conflict"
	match conflict {
		GroupTooTall({ available, group, required }) => {
			index = together_group(normalized, group)
			record = match normalized.groups.get(index) {
				Ok(value) => value
				Err(OutOfBounds) => crash "normalized keep path escaped"
			}
			if is_figure_anchor(record.kind) {
				return anchored_fit_error(doc, normalized.groups, index, required, available)
			}
			located_error(doc, LayoutConstraintViolated, feature, "A keep-together group needs ${points_text(required)} but a page body holds ${points_text(available)}.", [group_path(normalized.groups, index), leaf_path(doc, record.first_block), leaf_path(doc, record.block_end - 1)])
		}
		BreakInsideGroup({ block, group }) => located_error(doc, LayoutConstraintViolated, feature, "A page break falls inside a keep-together group.", [break_path(normalized, block), group_path(normalized.groups, together_group(normalized, group))])
		BreakAfterRequiredKeep({ block, next }) => located_error(doc, LayoutConstraintViolated, feature, "A required keep-with-next is followed by a page break.", [required_keep_path(doc, normalized, block), break_path(normalized, next)])
		ChainTooTall({ available, block, next, required }) => located_error(doc, LayoutConstraintViolated, feature, "A required keep-with-next and the block it keeps with need ${points_text(required)} but a page body holds ${points_text(available)}.", [required_keep_path(doc, normalized, block), leaf_path(doc, next)])
		RequiredKeepAtEnd({ block }) => located_error(doc, LayoutConstraintViolated, feature, "A required keep-with-next has no following block.", [required_keep_path(doc, normalized, block)])
	}
}

is_figure_anchor : Document.NormalizedGroupKind -> Bool
is_figure_anchor = |kind| match kind {
	FigureAnchor => True
	_ => False
}

anchored_fit_error : Document, List(Document.NormalizedGroup), U64, U64, U64 -> Pdf.Error
anchored_fit_error = |doc, groups, group, required, available| {
	path = group_path(groups, group)
	located_error(
		doc,
		LayoutConstraintViolated,
		"layout.anchored_figure_fit",
		"The paragraph and its captioned figure need ${points_text(required)} together, but the frame holds ${points_text(available)}.",
		["${path}.anchor", "${path}.figure"],
	)
}

source_error : Document, U64, Conformance.DiagnosticCode, Str, Str -> Pdf.Error
source_error = |doc, source, code, feature, message| {
	normalized = Document.normalize(doc)
	group = source_at(normalized.sources, source).group
	located_error(doc, code, feature, message, [group_path(normalized.groups, group)])
}

## An unsplittable block taller than a page body: a figure is
## `document.figure_oversize`, any other block `layout.oversize_block`.
oversize_error : Document, U64, U64, U64 -> Pdf.Error
oversize_error = |doc, block, required, available| {
	normalized = Document.normalize(doc)
	position = normalized.blocks.get(block)
	match position {
		Ok(record) if record.parent > 0 and is_figure_anchor(group_record(normalized.groups, record.parent).kind) =>
			return anchored_fit_error(doc, normalized.groups, record.parent - 1, required, available)
		_ => {}
	}
	figure = match position {
		Ok(record) => match record.kind {
			Figure(_) => True
			_ => False
		}
		Err(OutOfBounds) => False
	}
	feature = if (figure) "document.figure_oversize" else "layout.oversize_block"
	located_error(doc, LayoutConstraintViolated, feature, "An unsplittable block needs ${points_text(required)} but a page body holds ${points_text(available)}; content is never shrunk, clipped, or split to fit.", [leaf_path(doc, block)])
}

## The `k`-th keep-together group in preorder, as a normalized group index.
together_group : Document.NormalizedAuthoring, U64 -> U64
together_group = |authoring, k| {
	groups = authoring.groups
	var $seen = 0
	var $found = groups.len()
	var $index = 0
	for group in groups {
		match group.kind {
			KeepTogether | FigureAnchor | Custom(_) | Callout(_) => {
				splittable = match group.kind {
					Callout(index) => match authoring.callouts.get(index.to_u64()) {
						Ok(value) => value.fragmentation == Lines
						Err(_) => False
					}
					_ => False
				}
				if !splittable {
					if $seen == k and $found == groups.len() {
						$found = $index
					}
					$seen = $seen + 1
				}
			}
			_ => {}
		}
		$index = $index + 1
	}
	$found
}

## The authored page break before leaf `block`.
break_path : Document.NormalizedAuthoring, U64 -> Str
break_path = |normalized, block| {
	var $path = ""
	for record in normalized.page_breaks {
		if record.block == block and $path.is_empty() {
			$path = child_path(normalized.groups, record.parent, record.position)
		}
	}
	if $path.is_empty() {
		for scope in normalized.page_scopes {
			group = normalized.groups.get(scope.group) ?? crash "scope boundary identity escaped"
			if group.first_block == block or group.block_end == block {
				return group_path(normalized.groups, scope.group)
			}
		}
	}
	$path
}

## The innermost required `keep_with_next` whose last leaf is `block`.
required_keep_path : Document, Document.NormalizedAuthoring, U64 -> Str
required_keep_path = |doc, normalized, block| {
	var $found = normalized.groups.len()
	var $index = 0
	for group in normalized.groups {
		match group.kind {
			KeepWithNext(Required) => if group.block_end == block + 1 {
				$found = $index
			}
			_ => {}
		}
		$index = $index + 1
	}
	if ($found < normalized.groups.len()) group_path(normalized.groups, $found) else leaf_path(doc, block)
}

## A fixed-point length as points, such as `746 pt` or `12.5 pt`.
points_text : U64 -> Str
points_text = |raw| wide_points_text(raw.to_u128())

wide_points_text : U128 -> Str
wide_points_text = |raw| {
	whole = raw // 1000
	fraction = raw % 1000
	if fraction == 0 {
		"${whole.to_str()} pt"
	} else {
		digits = (1000 + fraction).to_str()
		trimmed = trim_zeros(Str.to_utf8(digits).drop_first(1))
		text = match Str.from_utf8(trimmed) {
			Ok(value) => value
			Err(_) => "0"
		}
		"${whole.to_str()}.${text} pt"
	}
}

trim_zeros : List(U8) -> List(U8)
trim_zeros = |bytes| {
	var $bytes = bytes
	while !$bytes.is_empty() and (
		match $bytes.get($bytes.len() - 1) {
			Ok(last) => last == 48
			Err(OutOfBounds) => False
		}
	) {
		$bytes = $bytes.drop_last(1)
	}
	$bytes
}

located_batch : Conformance.DiagnosticCode, Str, Str, List(Str) -> Conformance.DiagnosticBatch
located_batch = |diagnostic, feature, message, paths| {
	full = "${message} No PDF bytes were emitted."
	var $bytes = full.count_utf8_bytes()
	for path in paths {
		$bytes = $bytes + path.count_utf8_bytes()
	}
	{
		detail_bytes: $bytes,
		diagnostics: [
			{
				clause_references: [],
				code: diagnostic,
				details: paths,
				feature: Feature(feature),
				location: Document,
				message: full,
				requirement_ids: [],
				stage: AuthoringValidation,
			},
		],
		truncation: Complete,
	}
}

## Fixed normalization preserves page-local addresses separately from
## the logical, page-major semantic block arena.
DiagnosticPaths : [ColumnPaths(Document.NormalizedAuthoring), FlowPaths, FixedPaths({ authoring : Document.NormalizedAuthoring, pages : List(Document.FixedPagePlan), placement_blocks : List(Semantics.IndexRange) })]

diagnostic_authoring : Document, DiagnosticPaths -> Document.NormalizedAuthoring
diagnostic_authoring = |doc, paths| match paths {
	FlowPaths => Document.normalize(doc)
	FixedPaths(fixed) => fixed.authoring
	ColumnPaths(authoring) => authoring
}

diagnostic_leaf_path : Document, DiagnosticPaths, U64 -> Str
diagnostic_leaf_path = |doc, paths, block| match paths {
	FlowPaths => leaf_path(doc, block)
	FixedPaths(fixed) => fixed_block_path(fixed.pages, fixed.placement_blocks, block)
	ColumnPaths(_) => column_block_path(block)
}

column_report_paths : U64 -> List(Str)
column_report_paths = |count| {
	var $paths = List.with_capacity(count)
	var $block = 0
	while $block < count {
		$paths = $paths.append(column_block_path($block))
		$block = $block + 1
	}
	$paths
}

fixed_page_path : U64 -> Str
fixed_page_path = |page| "pages[${page.to_str()}]"

fixed_placement_path : U64, U64 -> Str
fixed_placement_path = |page, placement| "${fixed_page_path(page)}.placements[${placement.to_str()}]"

fixed_block_path : List(Document.FixedPagePlan), List(Semantics.IndexRange), U64 -> Str
fixed_block_path = |pages, placement_blocks, block| {
	var $page = 0
	for record in pages {
		range = record.placements
		if placement_blocks.is_empty() {
			if block >= range.start() and block - range.start() < range.length() {
				return fixed_placement_path($page, block - range.start())
			}
		} else {
			var $position = 0
			while $position < range.length() {
				leaves = Document.NormalizedFixed.blocks_for(placement_blocks, range.start() + $position)
				if block >= leaves.start() and block - leaves.start() < leaves.length() {
					return fixed_leaf_path($page, $position, block > leaves.start())
				}
				$position = $position + 1
			}
		}
		$page = $page + 1
	}
	crash "fixed semantic block escaped its validated page spans"
}

fixed_leaf_path : U64, U64, Bool -> Str
fixed_leaf_path = |page, placement, caption| {
	path = fixed_placement_path(page, placement)
	if (caption) "${path}.caption" else path
}

fixed_artifact_path : U64, Document.FixedArtifactLayer, U64 -> Str
fixed_artifact_path = |page, layer, artifact| {
	field = match layer {
		Underlay => "artifacts_before"
		Overlay => "artifacts_after"
	}
	"${fixed_page_path(page)}.${field}[${artifact.to_str()}]"
}

## The authored path of normalized leaf `block`, recovered by walking the
## authored tree in normalization order on the rejection path only. Groups
## name their children `contents[k]`, a list its `items[k]`, and a keep
## with next its single `block`.
leaf_path : Document, U64 -> Str
leaf_path = |doc, block| leaf_path_normalized(Document.normalize(doc), block)

leaf_path_normalized : Document.NormalizedAuthoring, U64 -> Str
leaf_path_normalized = |normalized, block| {
	record = match normalized.blocks.get(block) {
		Ok(value) => value
		Err(OutOfBounds) => crash "normalized leaf path escaped"
	}

	## A figure's leaves are named by the figure's own path, its caption
	## as `.caption`.
	figure_leaf = if record.parent == 0 {
		NotFigure
	} else {
		match group_record(normalized.groups, record.parent).kind {
			Source(_) => FigureLeaf
			IndexList => IndexLeaf
			FigureGroup(_) => match record.kind {
				FigureCaption(_) => CaptionLeaf
				_ => FigureLeaf
			}
			_ => NotFigure
		}
	}
	match figure_leaf {
		NotFigure => {
			position = leaf_position(normalized, block, record.parent)
			child_path(normalized.groups, record.parent, position)
		}
		IndexLeaf => {
			paragraph = match record.kind {
				RichParagraph(value) => value
				_ => crash "index term is not a rich paragraph"
			}
			rich = normalized.rich_paragraphs.get(paragraph) ?? crash "index term escaped"
			child_path(normalized.groups, record.parent, rich.position)
		}
		FigureLeaf => chain_path(normalized.groups, record.parent)
		CaptionLeaf => "${chain_path(normalized.groups, record.parent)}.caption"
	}
}

## A leaf's authored index in its parent: the next leaves, groups, page
## breaks, and spacers of the parent occupy the positions around it, so the
## leaf's position is found by counting those siblings that precede it.
leaf_position : Document.NormalizedAuthoring, U64, U64 -> U64
leaf_position = |normalized, block, parent| {
	match normalized.blocks.get(block) {
		Ok(record) => match record.kind {
			RichParagraph(paragraph) => match normalized.rich_paragraphs.get(paragraph) {
				Ok(rich) => return rich.position
				Err(OutOfBounds) => crash "normalized rich block path escaped"
			}
			_ => {}
		}
		Err(OutOfBounds) => crash "normalized leaf path escaped"
	}

	# Siblings in the same parent before this leaf: earlier leaves (a legacy
	# bullet list counts once), child groups, page breaks, and spacers.
	var $position = 0
	var $index = 0
	var $previous_list = U64.highest
	while $index < block {
		match normalized.blocks.get($index) {
			Ok(sibling) => if sibling.parent == parent {
				match sibling.kind {
					Bullet({ item: _, list }) => if list != $previous_list {
						$position = $position + 1
						$previous_list = list
					}
					_ => {
						$position = $position + 1
					}
				}
			}
			Err(OutOfBounds) => {}
		}
		$index = $index + 1
	}
	for group in normalized.groups {
		## The lead region is a template region, not an authored sibling.
		lead = match group.kind {
			LeadRegion => True
			_ => False
		}
		if group.parent == parent and group.block_end <= block and !lead {
			$position = $position + authored_group_width(group)
		}
	}
	for record in normalized.page_breaks {
		if record.parent == parent and record.block <= block {
			$position = $position + 1
		}
	}
	for record in normalized.spacers {
		if record.parent == parent and record.block <= block {
			$position = $position + 1
		}
	}
	for record in normalized.decorations {
		if record.parent == parent and record.block <= block {
			$position = $position + 1
		}
	}
	match normalized.blocks.get(block) {
		Ok(record) => match record.kind {
			Bullet({ item, list: _ }) => if (item > 0) $position - 1 else $position
			_ => $position
		}
		Err(OutOfBounds) => $position
	}
}

uri_problem : Document.NavigationError -> Str
uri_problem = |error| match error {
	UriEmpty(_) => "it is empty"
	UriTooLong(_) => "it is too long"
	UriMissingScheme(_) => "it has no scheme"
	UriInvalidPercentEncoding(_) => "it has an invalid percent-encoding"
	UriInvalidByte(_) => "it contains a byte outside the URI grammar"
	_ => "it is malformed"
}

## The semantic TOC wrapper covers multiple independently authored blocks.
authored_group_width : Document.NormalizedGroup -> U64
authored_group_width = |group| match group.kind {
	ContentsList => group.block_end - group.first_block
	_ => 1
}

## A rich-inline rejection located by the authored block path of its
## paragraph and, below it, the authored inline positions, such as
## `contents[2].inlines[1].inlines[0]`. Like the container paths, the
## normalized arenas are rebuilt only on this rejection path.
inline_error : Document, U64, [AtInline(U64), NoInline], Conformance.DiagnosticCode, Str, Str -> Pdf.Error
inline_error = |doc, block, inline, diagnostic, feature, message| {
	normalized = Document.normalize(doc)
	InvalidDocument(container_batch(diagnostic, feature, message, inline_path(normalized, block, inline)))
}

inline_path : Document.NormalizedAuthoring, U64, [AtInline(U64), NoInline] -> Str
inline_path = |normalized, block, inline| inline_path_from(normalized, block, inline, FlowInlineRoot)

inline_error_at : Document, DiagnosticPaths, U64, [AtInline(U64), NoInline], Conformance.DiagnosticCode, Str, Str -> Pdf.Error
inline_error_at = |doc, paths, block, inline, diagnostic, feature, message| match paths {
	FlowPaths => inline_error(doc, block, inline, diagnostic, feature, message)
	_ => InvalidDocument(container_batch(diagnostic, feature, message, authoring_inline_path(diagnostic_authoring(doc, paths), paths, block, inline)))
}

authoring_inline_path : Document.NormalizedAuthoring, DiagnosticPaths, U64, [AtInline(U64), NoInline] -> Str
authoring_inline_path = |normalized, paths, block, inline| match paths {
	FlowPaths => inline_path(normalized, block, inline)
	FixedPaths(fixed) => inline_path_from(normalized, block, inline, FixedInlineRoot(fixed_block_path(fixed.pages, fixed.placement_blocks, block)))
	ColumnPaths(_) => column_block_path(block)
}

## Keep the short path's existing allocation pattern. Longer paths join
## all segments once so growing prefixes are never copied per level.
deep_path_threshold : U64
deep_path_threshold = 32

inline_path_from : Document.NormalizedAuthoring, U64, [AtInline(U64), NoInline], [FlowInlineRoot, FixedInlineRoot(Str)] -> Str
inline_path_from = |normalized, block_index, inline, root| {
	block = match normalized.blocks.get(block_index) {
		Ok(value) => value
		Err(OutOfBounds) => crash "normalized rich block path escaped"
	}
	(paragraph, rich) = match block.kind {
		RichParagraph(index) => match normalized.rich_paragraphs.get(index) {
			Ok(value) => (index, value)
			Err(OutOfBounds) => crash "normalized rich block path escaped"
		}
		_ => crash "normalized rich block path named a non-rich block"
	}
	base = match root {
		FlowInlineRoot => child_path(normalized.groups, block.parent, rich.position)
		FixedInlineRoot(path) => path
	}
	var $cursor = match inline {
		AtInline(index) => {
			record = normalized.inlines.get(index) ?? crash "normalized inline path escaped"
			if record.depth > deep_path_threshold {
				return deep_inline_path(normalized.inlines, normalized.line_breaks, paragraph, rich.elements, index + 1, record.depth, base)
			}
			index + 1
		}
		NoInline => 0
	}
	var $positions = []
	while $cursor != 0 {
		record = match normalized.inlines.get($cursor - 1) {
			Ok(value) => value
			Err(OutOfBounds) => crash "normalized inline path escaped"
		}
		$positions = $positions.append(authored_inline_position(normalized.line_breaks, paragraph, record.parent, record.position))
		$cursor = record.parent
	}
	var $path = base
	var $index = $positions.len()
	while $index > 0 {
		segment = match $positions.get($index - 1) {
			Ok(value) => value
			Err(OutOfBounds) => crash "normalized inline path escaped"
		}
		$path = "${$path}.inlines[${segment.to_str()}]"
		$index = $index - 1
	}
	$path
}

## A deep path joins its segments once. If its paragraph has explicit
## breaks, use the dense inline element identities to correct authored
## positions in a single scan of just that paragraph's breaks.
deep_inline_path : List(Document.NormalizedInline), List(Document.NormalizedLineBreak), U64, U64, U64, U64, Str -> Str
deep_inline_path = |inlines, breaks, paragraph, elements, code, depth, base| {
	first_break = first_inline_path_break(breaks, paragraph)
	has_breaks = match breaks.get(first_break) {
		Ok(record) => record.paragraph == paragraph
		Err(OutOfBounds) => False
	}
	var $codes = List.with_capacity(depth)
	var $positions = if (has_breaks) List.repeat(U64.highest, elements + 1) else []
	var $cursor = code
	while $cursor != 0 {
		record = inlines.get($cursor - 1) ?? crash "normalized inline path escaped"
		$codes = $codes.append($cursor)
		if has_breaks {
			slot = inline_path_parent_slot(inlines, record.parent)
			$positions = $positions.set(slot, record.position) ?? crash "normalized inline parent escaped"
		}
		$cursor = record.parent
	}
	if has_breaks {
		var $index = first_break
		while $index < breaks.len() {
			line_break = breaks.get($index) ?? crash "normalized line break escaped"
			if line_break.paragraph != paragraph {
				break
			}
			slot = inline_path_parent_slot(inlines, line_break.parent)
			position = $positions.get(slot) ?? crash "normalized inline parent escaped"
			if position != U64.highest and line_break.position <= position {
				$positions = $positions.set(slot, position + 1) ?? crash "normalized inline parent escaped"
			}
			$index = $index + 1
		}
	}
	var $segments = List.with_capacity(depth + 1).append(base)
	var $index = $codes.len()
	while $index > 0 {
		member = $codes.get($index - 1) ?? crash "normalized inline path escaped"
		record = inlines.get(member - 1) ?? crash "normalized inline path escaped"
		position = if has_breaks {
			slot = inline_path_parent_slot(inlines, record.parent)
			$positions.get(slot) ?? crash "normalized inline parent escaped"
		} else {
			record.position
		}
		$segments = $segments.append("inlines[${position.to_str()}]")
		$index = $index - 1
	}
	Str.join_with($segments, ".")
}

inline_path_parent_slot : List(Document.NormalizedInline), U64 -> U64
inline_path_parent_slot = |inlines, parent| if parent == 0 {
	0
} else {
	record = inlines.get(parent - 1) ?? crash "normalized inline parent escaped"
	record.element + 1
}

first_inline_path_break : List(Document.NormalizedLineBreak), U64 -> U64
first_inline_path_break = |breaks, paragraph| {
	var $low = 0
	var $high = breaks.len()
	while $low < $high {
		middle = $low + ($high - $low) // 2
		record = breaks.get(middle) ?? crash "normalized line break escaped"
		if record.paragraph < paragraph {
			$low = middle + 1
		} else {
			$high = middle
		}
	}
	$low
}

## An inline record's `position` is its content-spine slot among its
## siblings; line breaks hold no slot, so the authored index adds back each
## sibling line break (in authored order) at or before it.
authored_inline_position : List(Document.NormalizedLineBreak), U64, U64, U64 -> U64
authored_inline_position = |line_breaks, paragraph, parent, slot| {
	var $position = slot
	for record in line_breaks {
		if record.paragraph == paragraph and record.parent == parent and record.position <= $position {
			$position = $position + 1
		}
	}
	$position
}

## The compact authored location of group `group`, such as
## `contents[3].contents[0]` or `contents[2].items[1].contents[0]`: each
## segment is the group's index in its parent's authored contents, named
## `items[k]` inside a list and `block` inside a keep-with-next.
group_path : List(Document.NormalizedGroup), U64 -> Str
group_path = |groups, group| chain_path(groups, group + 1)

## The path of the child at authored `position` of group code `parent`.
child_path : List(Document.NormalizedGroup), U64, U64 -> Str
child_path = |groups, parent, position| {
	authored = if parent == 0 {
		0
	} else {
		record = group_record(groups, parent)
		match record.kind {
			Container(BibliographyItem) => return "${chain_path(groups, record.parent)}.entries[${record.position.to_str()}]"
			ContentsItem => {
				list = group_record(groups, record.parent)
				match list.kind {
					GeneratedContentsList | IndexList => return "${chain_path(groups, record.parent)}.entries[${record.position.to_str()}]"
					_ => list.parent
				}
			}
			_ => parent
		}
	}
	if authored == 0 {
		"contents[${position.to_str()}]"
	} else {
		"${chain_path(groups, authored)}.${child_segment(groups, authored, position)}"
	}
}

## The path of group code `code`, from the outermost group inwards.
chain_path : List(Document.NormalizedGroup), U64 -> Str
chain_path = |groups, code| {
	var $codes = []
	var $cursor = code
	while $cursor != 0 {
		$codes = $codes.append($cursor)
		$cursor = group_record(groups, $cursor).parent
	}
	if $codes.len() > deep_path_threshold {
		var $segments = List.with_capacity($codes.len())
		var $index = $codes.len()
		while $index > 0 {
			member = $codes.get($index - 1) ?? crash "normalized group path escaped"
			$segments = $segments.append(group_path_segment(groups, group_record(groups, member)))
			$index = $index - 1
		}
		return Str.join_with($segments, ".")
	}
	var $path = ""
	var $index = $codes.len()
	while $index > 0 {
		record = match $codes.get($index - 1) {
			Ok(value) => group_record(groups, value)
			Err(OutOfBounds) => crash "normalized group path escaped"
		}
		segment = group_path_segment(groups, record)
		$path = if ($path.is_empty()) segment else "${$path}.${segment}"
		$index = $index - 1
	}
	$path
}

group_path_segment : List(Document.NormalizedGroup), Document.NormalizedGroup -> Str
group_path_segment = |groups, record| match record.kind {
	LeadRegion => "templates.first.lead"
	TableRow(Header) => "table.header_rows[${record.position.to_str()}]"
	TableRow(Body) => "table.body_rows[${record.position.to_str()}]"
	TableRow(Footer) => "table.footer_rows[${record.position.to_str()}]"
	_ => child_segment(groups, record.parent, record.position)
}

## Deep group paths preserve authored ordinals beyond the shallow lane.
## The expectations of this module use every family of `RocFont`.
test_fonts : Pdf.FontSource
test_fonts = Families(RocFont.families)

expect {
	var $block = Pdf.paragraph("Deep scope")
	var $count = 0
	while $count < 40 {
		$block = Pdf.scoped({}, [$block])
		$count = $count + 1
	}
	doc = Pdf.document({ contents: [$block], language: "en", title: "Nested paths" })
	normalized = Document.normalize(doc)
	group_path(normalized.groups, 39) == "contents[0]${Str.repeat(".contents[0]", 39)}"
}

## Breaks before and after the selected child share its paragraph but only
## the preceding siblings change each ordinal. The earlier paragraph has its
## own breaks and the fixed path retains its supplied root.
expect {
	var $child = Pdf.text("Target")
	var $depth = 0
	while $depth < 40 {
		$child = Pdf.strong([Pdf.text("Before"), Pdf.line_break, $child, Pdf.line_break, Pdf.text("After")])
		$depth = $depth + 1
	}
	earlier = Pdf.rich_paragraph([Pdf.text("Lead"), Pdf.line_break, Pdf.text("Text")])
	doc = Pdf.document({ contents: [earlier, Pdf.rich_paragraph([$child])], language: "en", title: "Deep inline paths" })
	normalized = Document.normalize(doc)
	suffix = ".inlines[0]${Str.repeat(".inlines[2]", 40)}"
	inline = AtInline(82)
	inline_path(normalized, 1, inline) == "contents[1]${suffix}" and inline_path_from(normalized, 1, inline, FixedInlineRoot("pages[0].placements[0]")) == "pages[0].placements[0]${suffix}"
}

## One path segment: a list names its children `items[k]`, a keep with
## next its single `block`, and every other parent `contents[k]`.
child_segment : List(Document.NormalizedGroup), U64, U64 -> Str
child_segment = |groups, parent, position| if parent == 0 {
	"contents[${position.to_str()}]"
} else {
	match group_record(groups, parent).kind {
		IndexList => "entries[${position.to_str()}]"
		ItemList(_) => "items[${position.to_str()}]"
		KeepWithNext(_) => "block"
		FigureAnchor => if (position == 0) "anchor" else "figure"
		Table(_) => "caption"
		TableRow(_) => "cells[${position.to_str()}]"
		_ => "contents[${position.to_str()}]"
	}
}

group_record : List(Document.NormalizedGroup), U64 -> Document.NormalizedGroup
group_record = |groups, code| match groups.get(code - 1) {
	Ok(value) => value
	Err(OutOfBounds) => crash "normalized group path escaped"
}

container_batch : Conformance.DiagnosticCode, Str, Str, Str -> Conformance.DiagnosticBatch
container_batch = |diagnostic, feature, message, path| {
	full = "${message} No PDF bytes were emitted."
	{
		detail_bytes: full.count_utf8_bytes() + path.count_utf8_bytes(),
		diagnostics: [
			{
				clause_references: [],
				code: diagnostic,
				details: [path],
				feature: Feature(feature),
				location: Document,
				message: full,
				requirement_ids: [],
				stage: AuthoringValidation,
			},
		],
		truncation: Complete,
	}
}

## Whether a theme selects an inline role face other than its body face,
## without building a list on the common path.
has_role_face : Theme -> Bool
has_role_face = |theme| {
	body = Theme.body_font(theme).index()
	differs = |font| match font {
		Face(face) => face.index() != body
		Inherited => False
		Family(_) => True
	}
	differs(Theme.inline_font(theme, Code)) or differs(Theme.inline_font(theme, Emphasis)) or differs(Theme.inline_font(theme, Quote)) or differs(Theme.inline_font(theme, Strong)) or match theme.inline.strong_emphasis.font {
		Face(_) | Family(_) => True
		Inherited => False
	}
}

## Furniture, title, and heading style faces, in that order.
block_faces : Theme -> List(Font.FaceId)
block_faces = |theme| [
	Theme.furniture_style(theme).font,
	Theme.title_style(theme).font,
	Theme.heading_level_style(theme, H1).font,
	Theme.heading_level_style(theme, H2).font,
	Theme.heading_level_style(theme, H3).font,
	Theme.heading_level_style(theme, H4).font,
	Theme.heading_level_style(theme, H5).font,
	Theme.heading_level_style(theme, H6).font,
]

## Whether furniture, title, or heading styles select a face other than the body
## face, without building a list on the common path.
has_block_face : Theme -> Bool
has_block_face = |theme| {
	body = Theme.body_font(theme).index()
	differs = |style| style.font.index() != body
	differs(Theme.furniture_style(theme)) or differs(Theme.title_style(theme)) or differs(Theme.heading_level_style(theme, H1)) or differs(Theme.heading_level_style(theme, H2)) or differs(Theme.heading_level_style(theme, H3)) or differs(Theme.heading_level_style(theme, H4)) or differs(Theme.heading_level_style(theme, H5)) or differs(Theme.heading_level_style(theme, H6))
}

## The inline role faces a theme selects that differ from its body face.
role_faces : Theme -> List(Font.FaceId)
role_faces = |theme| {
	body = Theme.body_font(theme)
	[Theme.inline_font(theme, Code), Theme.inline_font(theme, Emphasis), Theme.inline_font(theme, Quote), Theme.inline_font(theme, Strong)]
		.keep_if(
			|font| match font {
				Face(face) => face != body
				Inherited => False
				Family(_) => True
			},
		)
		.map(
			|font| match font {
				Face(face) => face
				Inherited => body
				Family(_) => crash "family choice escaped font resolution"
			},
		)
}

## The style-face candidates with title, heading, or inline role faces:
## the body face first, then each distinct title and heading face, then
## each distinct role face, all prepared from the caller registry. The
## packaged face alone has no second face, so another face there is an
## unknown face.
selected_styled_fonts : Pdf.Options -> Try(KernelFacadeShape.FontSelection, Pdf.Error)
selected_styled_fonts = |options| {
	body_face = Theme.body_font(options.theme)
	body = selected_font(options)?
	other_faces = if has_block_face(options.theme) {
		block_faces(options.theme).keep_if(|face| face != body_face).concat(role_faces(options.theme))
	} else {
		role_faces(options.theme)
	}
	registry = match options.fonts {
		Registered(value) | RegisteredWith({ registry: value, .. }) => value
		Families(_) => return Err(InvalidFontResource(UnknownFace(list_first_or(other_faces, body_face))))
	}
	var $faces = [body_face]
	var $fonts = [body]
	for face in other_faces {
		if !$faces.any(|known| known == face) {
			font = registry.prepared_face(face) ? InvalidFontResource
			$faces = $faces.append(face)
			$fonts = $fonts.append(font)
		}
	}
	candidate = |role| match Theme.inline_font(options.theme, role) {
		Face(face) => if (face == body_face) Inherited else Candidate(index_of($faces, face))
		Inherited => Inherited
		Family(_) => crash "family choice escaped font resolution"
	}
	Ok(Styled({ faces: $faces, fonts: $fonts, inline_faces: [], face_indexes: [], roles: { code: candidate(Code), emphasis: candidate(Emphasis), quote: candidate(Quote), strong: candidate(Strong) } }))
}

list_first_or : List(a), a -> a
list_first_or = |items, fallback| match items.first() {
	Ok(value) => value
	Err(_) => fallback
}

index_of : List(Font.FaceId), Font.FaceId -> U64
index_of = |faces, face| {
	var $index = 0
	while $index < faces.len() {
		if list_at_face(faces, $index) == face {
			return $index
		}
		$index = $index + 1
	}
	0
}

list_at_face : List(Font.FaceId), U64 -> Font.FaceId
list_at_face = |faces, index| match faces.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => {
		crash "styled face index escaped"
	}
}

selected_font : Pdf.Options -> Try(KernelFont.Inspection, Pdf.Error)
selected_font = |options| match options.fonts {
	Families(families) => {
		# The sans face has the same dense facade identity as the initial
		# caller registry face. The shaping stage consumes only the validated
		# inspection and typed Theme face, never a provenance flag.
		if Theme.body_font(options.theme).index() != 0 {
			Err(InvalidFontResource(UnknownFace(Theme.body_font(options.theme))))
		} else {
			match Font.family_asset(families, { family: Sans, style: Regular }) {
				Available(asset) => Ok(asset.inspection())
				Unavailable => Err(InvalidFontResource(UnknownFace(Theme.body_font(options.theme))))
			}
		}
	}
	Registered(registry) | RegisteredWith({ registry, .. }) => selected_registered_font(registry, Theme.body_font(options.theme))
}

selected_registered_font : Font.Registry, Font.FaceId -> Try(KernelFont.Inspection, Pdf.Error)
selected_registered_font = |registry, face| {
	font = registry.prepared_face(face) ? InvalidFontResource
	Ok(font)
}

## Check flow geometry before shaping or pagination. Fixed-frame text
## checks its selected style against the frame at its authored placement.
validate_flow_theme : Theme -> Try({}, Pdf.Error)
validate_flow_theme = |theme| {
	check_text_metrics(theme.body.size, theme.body.leading, "theme.body")?
	check_text_metrics(theme.title.size, theme.title.leading, "theme.title")?
	headings = theme.headings
	check_text_metrics(headings.all.size, headings.all.leading, "theme.headings.all")?
	check_heading_metrics(headings.h1, "theme.headings.h1")?
	check_heading_metrics(headings.h2, "theme.headings.h2")?
	check_heading_metrics(headings.h3, "theme.headings.h3")?
	check_heading_metrics(headings.h4, "theme.headings.h4")?
	check_heading_metrics(headings.h5, "theme.headings.h5")?
	check_heading_metrics(headings.h6, "theme.headings.h6")?
	if theme.bullet_indent <= 0 {
		return Err(fixed_error(LayoutConstraintViolated, "layout.theme_bullet_indent", "The bullet indent must be positive.", "theme.bullet_indent"))
	}
	if theme.paragraph_spacing < 0 {
		return Err(fixed_error(LayoutConstraintViolated, "layout.theme_paragraph_spacing", "Paragraph spacing must be nonnegative.", "theme.paragraph_spacing"))
	}
	margin = theme.page_margin
	if margin.top < 0 {
		return Err(negative_margin_errors.top)
	}
	if margin.right < 0 {
		return Err(negative_margin_errors.right)
	}
	if margin.bottom < 0 {
		return Err(negative_margin_errors.bottom)
	}
	if margin.left < 0 {
		return Err(negative_margin_errors.left)
	}
	table = theme.table
	if table.cell_padding < 0 {
		return Err(fixed_error(LayoutConstraintViolated, "layout.table_cell_padding", "Cell padding must be nonnegative.", "theme.table.cell_padding"))
	}
	if table.row_gap < 0 {
		return Err(fixed_error(LayoutConstraintViolated, "layout.table_row_gap", "The row gap must be nonnegative.", "theme.table.row_gap"))
	}
	check_table_rule_width(table.rule, "theme.table.rule.width")?
	check_table_rule_width(table.body_rule, "theme.table.body_rule.width")?
	check_table_rule_width(table.column_rule, "theme.table.column_rule.width")?
	check_table_rule_width(table.frame, "theme.table.frame.width")?
	validate_theme(theme)
}

check_table_rule_width : Theme.TableRule, Str -> Try({}, Pdf.Error)
check_table_rule_width = |rule, path| match rule {
	Rule({ width, .. }) if width < 0 => Err(fixed_error(LayoutConstraintViolated, "layout.table_rule", "Table rule widths must be nonnegative.", path))
	_ => Ok({})
}

## These diagnostics depend only on which margin is negative. Precompute
## the complete batches so this rejection needs no document-sized work or
## runtime allocation, even for lengths at the representation boundary.
negative_margin_errors : { bottom : Pdf.Error, left : Pdf.Error, right : Pdf.Error, top : Pdf.Error }
negative_margin_errors = {
	bottom: fixed_error(LayoutConstraintViolated, "layout.page_margin", "Page margins must be nonnegative.", "theme.page_margin.bottom"),
	left: fixed_error(LayoutConstraintViolated, "layout.page_margin", "Page margins must be nonnegative.", "theme.page_margin.left"),
	right: fixed_error(LayoutConstraintViolated, "layout.page_margin", "Page margins must be nonnegative.", "theme.page_margin.right"),
	top: fixed_error(LayoutConstraintViolated, "layout.page_margin", "Page margins must be nonnegative.", "theme.page_margin.top"),
}

## An inline role scale stays between 50 and 100 percent because a scaled
## run keeps its line's baseline and leading.
validate_theme : Theme -> Try({}, Pdf.Error)
validate_theme = |theme| {
	if theme.international_text != OrdinaryText {
		match theme.font_selection {
			Policy(_) => {}
			_ => return Err(fixed_error(FeatureUnavailable, "text.international_policy", "International text needs an explicit ordered font policy.", "theme.font_selection"))
		}
		if theme.latin_shaping == InterLatin {
			return Err(fixed_error(FeatureUnavailable, "text.international_policy", "The international text policy selects its own run shaping.", "theme.latin_shaping"))
		}
	}
	match theme.furniture {
		BodyStyle => {}
		Own(furniture) => {
			if furniture.size <= 0 or furniture.leading < furniture.size {
				return Err(InvalidDocument(located_batch(LayoutConstraintViolated, "text.furniture_style", "Furniture needs a positive size and leading at least its size; text never shrinks or clips to fit.", ["theme.furniture"])))
			}
		}
	}
	check_scale(theme, Code, "code")?
	check_scale(theme, Emphasis, "emphasis")?
	check_scale(theme, Quote, "quote")?
	check_scale(theme, Strong, "strong")?
	check_underline(theme)
}

check_text_metrics : Layout.Unit, Layout.Unit, Str -> Try({}, Pdf.Error)
check_text_metrics = |size, leading, path| {
	if size <= 0 {
		Err(fixed_error(LayoutConstraintViolated, "layout.theme_text_size", "The text size must be positive.", "${path}.size"))
	} else if leading < size {
		Err(fixed_error(LayoutConstraintViolated, "layout.theme_text_leading", "Use leading at least as large as the text size.", "${path}.leading"))
	} else {
		Ok({})
	}
}

check_heading_metrics : Theme.LevelStyle, Str -> Try({}, Pdf.Error)
check_heading_metrics = |style, path| match style {
	SameAsAll => Ok({})
	Own(own) => check_text_metrics(own.size, own.leading, path)
}

## A link underline sits below the body baseline inside the leading: its
## offset and thickness fit in the leading less the size.
check_underline : Theme -> Try({}, Pdf.Error)
check_underline = |theme| match theme.link.underline {
	NoUnderline => Ok({})
	Underline({ offset, thickness }) => {
		room = I64.max(0, theme.body.leading.raw().minus_saturated(theme.body.size.raw()))
		if thickness <= 0 or thickness.raw() > room {
			Err(fixed_error(LayoutConstraintViolated, "text.link_underline", "The link underline thickness must be positive and fit below the body text inside its leading.", "theme.link.underline.thickness"))
		} else if offset < 0 or offset.raw() > room - thickness.raw() {
			Err(fixed_error(LayoutConstraintViolated, "text.link_underline", "The link underline offset must be nonnegative and leave room for its thickness below the body text inside its leading.", "theme.link.underline.offset"))
		} else {
			Ok({})
		}
	}
}

check_scale : Theme, Theme.InlineRole, Str -> Try({}, Pdf.Error)
check_scale = |theme, role, name| match Theme.inline_scale(theme, role) {
	Percent(percent) if percent < 50 or percent > 100 => Err(InvalidDocument(located_batch(LayoutConstraintViolated, "text.inline_scale", "An inline role is scaled to ${percent.to_str()}% of its paragraph size; a scale is 50 to 100 percent, because a scaled run keeps its line's baseline and leading.", ["theme.inline.${name}.scale"])))
	_ => Ok({})
}

ProfileClaims : {
	archive : KernelPdfA4.Claim,
	associated : KernelAssociatedObjects.Input,
	identification : KernelXmp.Identification,
}

is_accessible : Pdf.Profile -> Bool
is_accessible = |profile| profile == AccessibleArchive or profile == AccessibleArchiveWithFiles or profile == AccessibleForm

attachment_path : U64 -> Str
attachment_path = |index| "associated_files[${index.to_str()}]"

attachment_error : KernelAssociatedFiles.Error -> Pdf.Error
attachment_error = |error| {
	finding = match error {
		AccessibleDependency(index) => { code: ProfileRequirementViolated, feature: "required", message: "The accessible document must contain the information its reader needs. Provide that information in the document before marking this file Supplemental.", path: "${attachment_path(index)}.necessity" }
		CountLimit({ actual, maximum }) => { code: BudgetExceeded, feature: "count_limit", message: "The document supplies ${actual.to_str()} associated files but the limit is ${maximum.to_str()}.", path: "associated_files" }
		Description(index) => { code: ProfileRequirementViolated, feature: "description", message: "Describe why this file is attached using nonblank text without ASCII control characters.", path: "${attachment_path(index)}.description" }
		DescriptionLimit({ actual, index, maximum }) => { code: BudgetExceeded, feature: "description_limit", message: "The attachment description has ${actual.to_str()} UTF-8 bytes. The configured limit is ${maximum.to_str()}.", path: "${attachment_path(index)}.description" }
		Duplicate(index) => { code: DuplicateIdentity, feature: "duplicate", message: "An earlier associated file already has this exact filename.", path: "${attachment_path(index)}.filename" }
		Filename(index) => { code: ProfileRequirementViolated, feature: "filename", message: "Use a single non-empty filename of at most 255 UTF-8 bytes, without path delimiters, ASCII control characters, or a trailing dot or space.", path: "${attachment_path(index)}.filename" }
		FileLimit({ actual, index, maximum }) => { code: BudgetExceeded, feature: "file_limit", message: "The associated file has ${actual.to_str()} bytes but the per-file limit is ${maximum.to_str()}.", path: "${attachment_path(index)}.bytes" }
		FileRepresentationLimit({ actual, index, maximum }) => { code: BudgetExceeded, feature: "file_representation", message: "The associated file has ${actual.to_str()} bytes. Its SHA-256 document identity can represent at most ${maximum.to_str()} bytes in one payload.", path: "${attachment_path(index)}.bytes" }
		MediaType(index) => { code: ProfileRequirementViolated, feature: "media_type", message: "Use a parameter-free MIME type such as application/xml or application/octet-stream, with at most 127 bytes per component.", path: "${attachment_path(index)}.media_type" }
		MediaTypeLimit({ actual, index, maximum }) => { code: BudgetExceeded, feature: "media_type_limit", message: "The attachment media type has ${actual.to_str()} bytes. The configured limit is ${maximum.to_str()}.", path: "${attachment_path(index)}.media_type" }
		MediaNameRepresentationLimit(index) => { code: BudgetExceeded, feature: "media_type_representation", message: "The associated-file MIME names exceed the representable byte capacity.", path: "${attachment_path(index)}.media_type" }
		Modified(index) => { code: ProfileRequirementViolated, feature: "modified", message: "Supply the last modification time of the associated file in canonical UTC form YYYY-MM-DDThh:mm:ssZ.", path: "${attachment_path(index)}.modified" }
		TextRepresentationLimit(index) => { code: BudgetExceeded, feature: "description_representation", message: "The associated-file text exceeds the representable byte capacity.", path: "${attachment_path(index)}.description" }
		TotalLimit({ index, maximum }) => { code: BudgetExceeded, feature: "total_limit", message: "This associated file would exceed the aggregate limit of ${maximum.to_str()} payload bytes.", path: "${attachment_path(index)}.bytes" }
	}
	InvalidDocument(located_batch(finding.code, "attachment.${finding.feature}", finding.message, [finding.path]))
}

WidgetRequest : [AuthoredWidgets(KernelWidgetFields.Location), NoAuthoredWidgets]

widget_path : KernelWidgetFields.Location -> Str
widget_path = |{ page, placement }| "${fixed_placement_path(page, placement)}.field"

widget_feature : KernelWidgetFields.Kind, Str -> Str
widget_feature = |kind, suffix| {
	prefix = match kind {
		TextKind => "text"
		CheckboxKind => "checkbox"
	}
	"form.${prefix}.${suffix}"
}

widget_error : KernelWidgetFields.Error, Bool -> Pdf.Error
widget_error = |error, annotation_limited| match error {
	FontMissing(location) => fixed_error(FeatureUnavailable, "form.text.font", "An editable text field needs a font. Set Pdf.Options.form_font, for example to RocFont.form_sans.", widget_path(location))
	FontUnsuitable => fixed_error(FeatureUnavailable, "form.text.font", "The font in Pdf.Options.form_font must be upright, permit editing and cover printable ASCII.", "options.form_font")
	CountLimit({ actual, maximum, has_checkbox }) => {
		setting = if (annotation_limited) "budgets.max_annotations" else "form_budgets.max_fields"
		fixed_error(BudgetExceeded, if (has_checkbox) "form.count" else "form.text.count", "The document uses ${actual.to_str()} fields and the limit is ${maximum.to_str()} (${setting}).", "pages")
	}
	DuplicateId({ kind, location }) => fixed_error(DuplicateIdentity, widget_feature(kind, "duplicate_id"), "Each field needs its own distinct identifier.", "${widget_path(location)}.id")
	InvalidId({ kind, location }) => fixed_error(InvalidRelationship, widget_feature(kind, "id"), "A field identifier needs one or more ASCII letters, digits, hyphens or underscores.", "${widget_path(location)}.id")
	InvalidLabel({ kind, location }) => fixed_error(InvalidRelationship, widget_feature(kind, "label"), "Supply a nonblank visible label without ASCII control characters.", "${widget_path(location)}.label")
	TextLimit({ attempted, dimension, kind, limit, location }) => {
		field = match dimension {
			Identifier => "id"
			Label => "label"
		}
		fixed_error(BudgetExceeded, widget_feature(kind, field), "The field ${field} uses ${attempted.to_str()} UTF-8 bytes and the limit is ${limit.to_str()}.", "${widget_path(location)}.${field}")
	}
	InvalidValue(location) => fixed_error(LayoutConstraintViolated, "form.text.value", "Use at most 64 printable ASCII characters in the initial value.", "${widget_path(location)}.value")
	ValueDoesNotFit({ width, required, location }) => fixed_error(LayoutConstraintViolated, "form.text.fit", "The value needs ${signed_points_text(required)} but the field has ${signed_points_text(width)} inside its padding.", "${widget_path(location)}.value")
}

validate_profile_request : Document, Pdf.Options, WidgetRequest -> Try(ProfileClaims, Pdf.Error)
validate_profile_request = |doc, options, widgets| {
	match widgets {
		AuthoredWidgets(location) if options.profile != AccessibleForm =>
			return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "form.profile", "Select AccessibleForm to prepare editable fields.", [widget_path(location)])))
		NoAuthoredWidgets if options.profile == AccessibleForm =>
			return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "form.fields_required", "AccessibleForm requires one or more fields in a fixed-page document.", ["options.profile"])))
		_ => {}
	}
	accessible = is_accessible(options.profile)
	attachment_profile = options.profile == ArchiveWithFiles or options.profile == AccessibleArchiveWithFiles
	files = Document.associated_files(doc)
	if options.wtpdf == DeclareAccessibility and !accessible {
		return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "profile.wtpdf_accessibility", "Select AccessibleArchive to request the WTPDF accessibility declaration.", ["options.wtpdf"])))
	}
	if attachment_profile {
		if files.is_empty() {
			return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "attachment.missing", "The PDF/A-4f profile requires at least one associated file.", ["associated_files"])))
		}
	} else if !files.is_empty() {
		return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "attachment.profile", "Select ArchiveWithFiles or AccessibleArchiveWithFiles to embed associated files.", ["options.profile"])))
	}
	if options.profile == AccessibleArchiveWithFiles and Document.block_count(doc) == 0 {
		return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "profile.accessible_archive.empty_structure", "AccessibleArchiveWithFiles requires a tagged document. Add semantic content or select ArchiveWithFiles for a blank page.", ["contents"])))
	}
	if attachment_profile {
		{ max_description_bytes, max_file_bytes, max_files, max_media_type_bytes, max_total_bytes } = options.attachment_budgets
		planned = KernelAssociatedFiles.Plan.build(files, accessible, { count: max_files, description_bytes: max_description_bytes, file_bytes: max_file_bytes, media_type_bytes: max_media_type_bytes, total_bytes: max_total_bytes }) ? attachment_error
		if accessible {
			var $index = 0
			for file in files {
				match KernelPdfUa2.private_use_offset(file.filename) {
					PrivateUse(offset) => return Err(accessibility_private_use("${attachment_path($index)}.filename", offset))
					NoPrivateUse => {}
				}
				match KernelPdfUa2.private_use_offset(file.description) {
					PrivateUse(offset) => return Err(accessibility_private_use("${attachment_path($index)}.description", offset))
					NoPrivateUse => {}
				}
				$index = $index + 1
			}
		}
		identification = if accessible {
			if (options.wtpdf == DeclareAccessibility) AccessibleArchiveWithFilesAndWtpdf else AccessibleArchiveWithFilesIdentification
		} else {
			PdfA4fIdentification
		}
		return Ok({ archive: PdfA4fClaim, associated: WithAssociatedFiles(planned), identification })
	}
	match options.profile {
		AccessibleArchive => {
			if Document.block_count(doc) == 0 {
				return Err(InvalidDocument(located_batch(ProfileRequirementViolated, "profile.accessible_archive.empty_structure", "AccessibleArchive requires a tagged document. Add semantic content or explicitly select Archive for a blank page.", ["contents"])))
			}
			identification = if (options.wtpdf == DeclareAccessibility) AccessibleArchiveWithWtpdf else AccessibleArchiveIdentification
			Ok({ archive: StaticPdfA4Claim, associated: NoAssociatedFiles, identification })
		}
		AccessibleForm => {
			identification = if (options.wtpdf == DeclareAccessibility) AccessibleArchiveWithWtpdf else AccessibleArchiveIdentification
			Ok({ archive: InteractivePdfA4Claim, associated: NoAssociatedFiles, identification })
		}
		Archive => Ok({ archive: StaticPdfA4Claim, associated: NoAssociatedFiles, identification: PdfA4Identification })
		Standard => Ok({ archive: NoArchiveClaim, associated: NoAssociatedFiles, identification: NoIdentification })
		_ => Err(InternalGenerationFailure)
	}
}

feature_code : Document.Feature -> Str
feature_code = |feature| match feature {
	ArchiveProfile => "profile.archive"
	AccessibleArchiveProfile => "profile.accessible_archive"
	Figures => "document.figure"
	FigureFit => "document.figure_fit"
	ContextualArtifacts => "semantics.contextual_artifact"
	SemanticTextProperties => "semantics.text_properties"
	ComplexTables => "table.complex"
	CustomLayout => "layout.custom"
	Floats => "layout.float"
	Footnotes => "document.footnote"
	GeneratedReferences => "document.generated_reference"
	MultiColumnLayout => "layout.multi_column"
	PageTemplates => "layout.page_template"
	SideContent => "document.side_content"
	VerticalWriting => "text.vertical_writing"
}

unavailable_batch : Document.Feature, Str -> Conformance.DiagnosticBatch
unavailable_batch = |feature, summary| {
	message = match feature {
		Footnotes => "Use Pdf.footnote_marker and Pdf.footnote_definition to place a note on the citation page. No PDF bytes were emitted."
		ComplexTables => "Use Pdf.table with Pdf.cell_with for spans and header associations. No PDF bytes were emitted."
		CustomLayout => "Use Pdf.custom_block for a measured block that fits on one page. No PDF bytes were emitted."
		_ => "${summary} No PDF bytes were emitted."
	}
	{
		detail_bytes: message.count_utf8_bytes(),
		diagnostics: [
			{
				clause_references: [],
				code: match feature {
					FigureFit => InvalidRelationship
					_ => FeatureUnavailable
				},
				details: [],
				feature: Feature(feature_code(feature)),
				location: Document,
				message,
				requirement_ids: [],
				stage: AuthoringValidation,
			},
		],
		truncation: Complete,
	}
}

structure_page_size : Pdf.PageSize -> KernelStructure.PageSize
structure_page_size = |page_size| match page_size {
	A4 => KernelStructure.PageSize.A4
	Letter => KernelStructure.PageSize.Letter
	_ => {
		size = layout_page_size(page_size)
		KernelStructure.PageSize.Points({ height: size.height.raw() // 1000, width: size.width.raw() // 1000 })
	}
}

layout_page_size : Pdf.PageSize -> Layout.Size
layout_page_size = |page_size| match page_size {
	A4 => { height: Layout.Unit.from_raw(842000), width: Layout.Unit.from_raw(595000) }
	A4Landscape => { height: Layout.Unit.from_raw(595000), width: Layout.Unit.from_raw(842000) }
	Letter => { height: Layout.Unit.from_raw(792000), width: Layout.Unit.from_raw(612000) }
	LetterLandscape => { height: Layout.Unit.from_raw(612000), width: Layout.Unit.from_raw(792000) }
	Custom(size) => size
}

## A custom page is whole points, 3 to 14,400 pt on each side. Whole points
## keep the page box and the document identifier exact integers.
validate_page_size : Pdf.PageSize -> Try({}, Pdf.Error)
validate_page_size = |page_size| match page_size {
	Custom({ height, width }) => {
		if page_side_valid(width) and page_side_valid(height) {
			Ok({})
		} else {
			Err(InvalidDocument(located_batch(LayoutConstraintViolated, "layout.page_size", "A custom page is ${signed_points_text(width.raw())} wide and ${signed_points_text(height.raw())} high; each side must be a whole number of points from 3 to 14400 pt.", ["options.page_size"])))
		}
	}
	_ => Ok({})
}

## The theme's margins must leave a body frame of positive width and
## height on the selected page; margins are never reduced to fit.
validate_body_frame : Pdf.PageSize, Theme, U64 -> Try({}, Pdf.Error)
validate_body_frame = |page_size, theme, block_count| {
	size = layout_page_size(page_size)
	margin = theme.page_margin
	width_before_right = I64.minus_try(size.width.raw(), margin.left.raw()) ? |_| body_frame_overflow({})
	width = I64.minus_try(width_before_right, margin.right.raw()) ? |_| body_frame_overflow({})
	height_before_bottom = I64.minus_try(size.height.raw(), margin.top.raw()) ? |_| body_frame_overflow({})
	height = I64.minus_try(height_before_bottom, margin.bottom.raw()) ? |_| body_frame_overflow({})
	if width > 0 and height > 0 {
		## A blank page has no flow frame to subdivide into rows or indents.
		if block_count == 0 {
			return Ok({})
		}
		if theme.table.row_gap.raw() >= height {
			return Err(fixed_error(LayoutConstraintViolated, "layout.table_row_gap", "Use a row gap smaller than the body height of ${signed_points_text(height)}.", "theme.table.row_gap"))
		}
		if theme.bullet_indent.raw() >= width {
			return Err(fixed_error(LayoutConstraintViolated, "layout.theme_bullet_indent", "Use a bullet indent smaller than the body width of ${signed_points_text(width)}.", "theme.bullet_indent"))
		}
		Ok({})
	} else {
		Err(InvalidDocument(located_batch(LayoutConstraintViolated, "layout.page_margin", "The theme's page margins leave a body frame ${signed_points_text(width)} wide and ${signed_points_text(height)} high on a ${signed_points_text(size.width.raw())} × ${signed_points_text(size.height.raw())} page; the body frame needs a positive width and height.", ["theme.page_margin", "options.page_size"])))
	}
}

body_frame_overflow : {} -> Pdf.Error
body_frame_overflow = |_| InvalidDocument(located_batch(LayoutConstraintViolated, "layout.page_margin", "The theme's page margins make the body frame exceed the representable layout range.", ["theme.page_margin", "options.page_size"]))

page_side_valid : Layout.Unit -> Bool
page_side_valid = |unit| {
	raw = unit.raw()
	raw >= 3000 and raw <= 14400000 and raw % 1000 == 0
}

signed_points_text : I64 -> Str
signed_points_text = |raw| if (raw < 0) "-${points_text(U64.minus_wrap(0, raw.to_u64_wrap()))}" else points_text(raw.to_u64_wrap())

## Format the minimum signed point value without overflow.
expect signed_points_text(I64.lowest) == "-9223372036854775.808 pt"

metadata_limits : Pdf.MetadataBudgets -> KernelMetadata.Limits
metadata_limits = |budgets| KernelMetadata.Limits.make({ max_language_bytes: budgets.max_language_bytes, max_title_bytes: budgets.max_title_bytes })

## Count the encoded packet independently of the authored metadata limits.
## XML escaping can expand the title before the packet is stored.
build_xmp : KernelMetadata.Facts, KernelXmp.Identification, Pdf.MetadataBudgets -> Try(KernelXmp.Packet, Pdf.Error)
build_xmp = |facts, identification, budgets| KernelXmp.Packet.build_identified(facts, identification, budgets.max_xmp_bytes).map_err(
	|error| match error {
		PacketTooLarge({ attempted, limit }) => fixed_error(BudgetExceeded, "metadata.xmp_budget", "The XMP packet needs ${attempted.to_str()} UTF-8 bytes. The configured limit is ${limit.to_str()}.", "options.metadata_budgets.max_xmp_bytes")
		SizeOverflow => fixed_error(BudgetExceeded, "metadata.xmp_budget", "The XMP packet exceeds representable byte capacity.", "options.metadata_budgets.max_xmp_bytes")
	},
)

standard_font_limits : KernelFont.Limits
standard_font_limits = KernelFont.Limits.make({ max_bytes: 2000000, max_cmap_mappings: 10000, max_glyphs: 10000, max_tables: 32 })

standard_font_descriptor : KernelPdfFont.Descriptor
standard_font_descriptor = { flags: 32, italic_angle: 0, stem_v: 80 }

validate_budgets : Pdf.Options -> Try({}, Pdf.Error)
validate_budgets = |options| {
	if options.max_pages == 0 {
		return Err(fixed_error(BudgetExceeded, "options.page_budget", "The page budget must be positive.", "options.max_pages"))
	}
	budgets = options.budgets
	# The line cache packs source and run indexes into U32 fields.
	# Allow for the source plus all per-run variants of that source.
	content_ceiling = U32.highest.to_u64() // 5
	if budgets.max_content_items == 0 or budgets.max_content_items > content_ceiling {
		return Err(budget_option_error("max_content_items", content_ceiling))
	}
	work_ceiling = (U64.highest - 1) // 4
	if budgets.max_text_units == 0 or budgets.max_text_units > work_ceiling {
		return Err(budget_option_error("max_text_units", work_ceiling))
	}
	paint_ceiling = U64.highest // 2
	if budgets.max_paint_items == 0 or budgets.max_paint_items > paint_ceiling {
		return Err(budget_option_error("max_paint_items", paint_ceiling))
	}
	# The largest derived lexical budget uses 8 MiB per block of 65,536 objects.
	object_ceiling = (U64.highest // 8388608) * Pdf.Budgets.default.max_objects
	if budgets.max_objects == 0 or budgets.max_objects > object_ceiling {
		return Err(budget_option_error("max_objects", object_ceiling))
	}
	images = options.image_budgets
	ceiling = KernelFacadeImages.identity_work_ceiling
	if images.max_identity_hash_bytes > ceiling {
		return Err(image_budget_option_error("max_identity_hash_bytes", ceiling))
	}
	if images.max_identity_comparison_bytes > ceiling {
		return Err(image_budget_option_error("max_identity_comparison_bytes", ceiling))
	}
	Ok({})
}

budget_option_error : Str, U64 -> Pdf.Error
budget_option_error = |name, ceiling| fixed_error(BudgetExceeded, "options.document_budget", "This budget must be between 1 and ${ceiling.to_str()}.", "options.budgets.${name}")

image_budget_option_error : Str, U64 -> Pdf.Error
image_budget_option_error = |name, ceiling| fixed_error(BudgetExceeded, "options.image_budget", "This budget must be at most ${ceiling.to_str()}.", "options.image_budgets.${name}")

generated_contents_limits : Pdf.Budgets -> Document.GeneratedContentsLimits
generated_contents_limits = |budgets| {
	max_scan_blocks: budgets.max_contents_scan_blocks,
	max_entries: budgets.max_contents_entries,
	max_requests: budgets.max_contents_requests,
	max_title_overrides: budgets.max_contents_title_overrides,
	max_index_entries: budgets.max_index_entries,
	max_index_locations: budgets.max_index_locations,
	max_index_targets_per_term: budgets.max_index_targets_per_term,
	max_index_term_bytes: budgets.max_index_term_bytes,
}

fixed_limits : Pdf.Options -> Document.FixedLimits
fixed_limits = |options| { max_pages: options.max_pages, max_placements: options.budgets.max_content_items, max_rectangles: options.budgets.max_paint_items }

navigation_limits : Pdf.Budgets -> KernelNavigation.Limits
navigation_limits = |budgets| {
	KernelNavigation.Limits.make({
		..KernelNavigation.standard_limit_values,
		max_annotations: budgets.max_annotations,
		max_destinations: budgets.max_destinations,
		max_label_ranges: budgets.max_page_label_ranges,
		max_outline_entries: budgets.max_outline_entries,
		max_quads: budgets.max_link_quads,
		max_uri_bytes: budgets.max_uri_bytes,
		max_name_bytes: budgets.max_destination_name_bytes,
		max_outline_title_bytes: budgets.max_outline_title_bytes,
		max_outline_depth: budgets.max_outline_depth,
		max_label_prefix_bytes: budgets.max_page_label_prefix_bytes,
	})
}

pipeline_limits : Pdf.Options -> KernelFacadePipeline.Limits
pipeline_limits = |options| {
	budgets = options.budgets
	max_pages = options.max_pages
	content_items = budgets.max_content_items
	text_units = budgets.max_text_units
	paint_items = budgets.max_paint_items
	runs = content_items * 4
	content_spine = content_items * 4
	attributes = content_items * 4
	KernelFacadePipeline.Limits.make({
		fragment_semantics: KernelSemantics.Limits.make({ max_attributes: attributes, max_content_spine: content_spine + runs, max_fragments: paint_items, max_namespaces: 2, max_nodes: content_items, max_occurrences: content_items, max_semantic_depth: budgets.max_semantic_depth }),
		fragments: KernelFacadeFragments.Limits.make({ max_fragments: paint_items, max_occurrences: content_items, max_pages }),
		navigation: navigation_limits(budgets),
		lines: KernelFacadeLines.Limits.make({
			line: KernelLineLayout.BatchLimits.make({
				line: KernelLineLayout.Limits.make({ max_boundaries: text_units + 1, max_candidates: text_units * 2, max_clusters: text_units, max_glyph_indices: text_units, max_glyphs: text_units, max_lines: paint_items }),
				max_key_probes: text_units * 4,
				max_lines: paint_items,
				max_runs: runs,
				max_table_slots: runs * 4,
				max_templates: runs,
			}),
			max_blocks: content_items,
			max_runs: runs,
		}),
		output: KernelFacadeOutput.Limits.make({
			content: KernelContent.Limits.make({ max_content_bytes: budgets.max_content_bytes, max_content_streams: max_pages }),
			font_plan: KernelFontPlan.Limits.make({ max_retained_glyphs: budgets.max_font_glyphs }),
			images: KernelImage.Limits.from_budgets(options.image_budgets),
			max_objects: budgets.max_objects,
			objects: KernelObjectPlan.Limits.make({ max_objects: budgets.max_objects.minus_saturated(9), max_pages }),
			structure: KernelTaggedTextStructure.Limits.make({
				font_limits: KernelPdfFont.Limits.make({ max_to_unicode_bytes: budgets.max_font_to_unicode_bytes, max_unicode_mappings: budgets.max_font_mappings, max_unicode_scalars: budgets.max_font_mapping_scalars }),
				object_limits: object_limits(budgets),
			}),
			text: KernelPdfText.Limits.make({ max_actual_text_scalars: text_units, max_content_bytes: budgets.max_content_bytes, max_mappings: budgets.max_font_mappings, max_placements: 0, max_source_scalars: text_units }),
		}),
		pages: KernelFacadePages.Limits.make({
			max_blocks: content_items,
			max_rows: paint_items,
			page: KernelPageLayout.Limits.make({ max_blocks: content_items, max_fragments: paint_items, max_lines: paint_items, max_pages, max_placements: paint_items }),
		}),
		scenes: KernelFacadeScenes.Limits.make({
			color: KernelColor.Limits.make({ max_icc_bytes: KernelSrgbProfile.byte_count, max_profiles: 1, max_spaces: 2, max_tags: KernelSrgbProfile.tag_count }),
			max_commands: paint_items * 2,
			max_groups: paint_items,
			max_page_group_edges: paint_items,
			max_pages,
			scene: KernelScene.Limits.make({ max_commands: paint_items * 2, max_dash_lengths: 0, max_graphics_depth: 2, max_groups: paint_items, max_pages, max_path_segments: paint_items, max_paths: paint_items }),
		}).with_image_budgets(options.image_budgets),
		semantics: KernelFacadeSemantics.Limits.make({
			max_container_depth: budgets.max_container_depth,
			max_content_spine: content_spine,
			max_inline_depth: budgets.max_inline_depth,
			max_nodes: content_items,
			max_occurrences: content_items,
			max_properties: content_items,
			max_source_inputs: content_items,
			semantics: KernelSemantics.Limits.make({ max_attributes: attributes, max_content_spine: content_spine, max_fragments: 0, max_namespaces: 2, max_nodes: content_items, max_occurrences: content_items, max_semantic_depth: budgets.max_semantic_depth }),
			sources: KernelFacadeSources.Limits.make({
				max_hash_probes: text_units * 4,
				max_inputs: content_items,
				max_source_bytes: text_units,
				max_source_scalars: text_units,
				max_table_slots: content_items * 4,
				max_unique_sources: content_items,
				unicode: { max_graphemes: text_units, max_line_boundaries: text_units + 1, max_scalars: text_units, max_script_runs: budgets.max_source_script_runs },
			}),
			text_semantics: KernelTextSemantics.Limits.make({ max_text_properties: content_items, max_text_property_bytes: text_units, max_text_source_bytes: text_units, max_text_source_scalars: text_units, max_text_sources: content_items }),
		}).with_uri_bytes(budgets.max_uri_bytes).with_table_grid_work(budgets.max_table_grid_work).with_list_depth(budgets.max_list_depth).with_identifier_budgets({ max_bibliography_target_bytes: budgets.max_bibliography_target_bytes, max_table_key_bytes: budgets.max_table_key_bytes }),
		shape: KernelFacadeShape.Limits.make({
			max_requests: runs,
			max_inter_latin_scalars: budgets.max_inter_latin_scalars,
			shape: KernelShape.Limits.make({
				max_clusters: text_units,
				max_glyphs: text_units,
				max_scalars: text_units,
				max_source_bytes: text_units,
			}),
		}),
		text: KernelFacadeText.Limits.make({ max_clusters: text_units, max_glyph_indices: text_units, max_glyphs: text_units, max_pages, max_placements: paint_items, max_runs: paint_items }),
	}).with_artifact_text(options.artifact_text_budgets).with_drawing_group_depth(budgets.max_drawing_group_depth).with_reference_page_label_bytes(budgets.max_reference_page_label_bytes).with_flow_reference({
		max_layout_work: budgets.max_flow_reference_layout_work,
		max_passes: budgets.max_flow_reference_passes,
		max_state_units: budgets.max_flow_reference_state_units,
	})
}

object_limits : Pdf.Budgets -> KernelObject.Limits
object_limits = |budgets| {
	# Keep the existing lexical overhead at the default and increase it in
	# proportion to the total object budget when the caller needs more objects.
	object_scale = U64.max(1, 1 + (budgets.max_objects - 1) // Pdf.Budgets.default.max_objects)
	{
		max_array_items: 4000000 * object_scale,
		max_byte_string_bytes: 8388608 * object_scale,
		max_byte_strings: 1000000 * object_scale,
		max_dictionary_entries: 4000000 * object_scale,
		max_direct_depth: 8,

		## Every structure element interns its role name and every attribute
		## dictionary its keys, so names grow with structure: the facade's
		## 16,384 nodes with the longest roles and their `/A` entries, and a
		## table cell's element identifier and `/Headers` byte strings, stay
		## well inside these bounds.
		max_name_bytes: 8388608 * object_scale,
		max_names: 1000000 * object_scale,
		max_objects: budgets.max_objects,
		max_payload_bytes: budgets.max_payload_bytes,
		max_payloads: 100000 * object_scale,
		max_streams: 100000 * object_scale,
		max_text_string_bytes: 1000000 * object_scale,
		max_text_strings: 16384 * object_scale,
		max_values: 4000000 * object_scale,
	}
}

## Check content, object and navigation limits before producing chunks.
expect {
	doc = Pdf.document({
		contents: [
			Pdf.destination_heading({ level: 1, name: "start", text: "Introduction" }),
			Pdf.rich_paragraph([Pdf.inline_internal_link([Pdf.text("Go back")], "start")]),
		],
		language: "en-AU",
		title: "Document capacity",
	})
	content_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_content_items: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("document.content_limit"), .. }], .. })) => True
		_ => False
	}
	objects_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_objects: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, .. }], .. })) => True
		_ => False
	}
	navigation_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_destinations: 0 } }) {
		Err(InvalidNavigation(DestinationLimitExceeded({ attempted: 1, limit: 0 }))) => True
		_ => False
	}
	expanded = Pdf.to_bytes_with(doc, { fonts: test_fonts, budgets: { max_content_items: 250000, max_text_units: 16000000, max_objects: 300000 } })?
	content_rejected and objects_rejected and navigation_rejected and expanded == Pdf.to_bytes(doc, test_fonts)?
}

## Separate image identity work from the number of distinct resources.
expect {
	image = Image.Source.rgb8({ pixels: [0, 0, 0], row_stride: 3, alpha: NoAlpha, dimensions: { width: 1, height: 1 } })
	figure = Pdf.figure({
		drawing: Scene.Drawing.empty.image({ image, placement: Layout.rect({ x: 0, y: 0, width: 8, height: 8 }) }),
		alt: "A black square.",
		caption: Pdf.no_caption,
	})
	doc = Pdf.document({ contents: [figure, figure], language: "en-AU", title: "Image capacity" })
	identity_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, image_budgets: { max_identity_comparison_bytes: 2 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, .. }], .. })) => True
		_ => False
	}
	physical_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, image_budgets: { max_resources: 0 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, .. }], .. })) => True
		_ => False
	}
	expanded = Pdf.to_bytes_with(doc, { fonts: test_fonts, image_budgets: { max_identity_comparison_bytes: 3, max_resources: 1 } })?
	identity_rejected and physical_rejected and expanded == Pdf.to_bytes(doc, test_fonts)?
}

## Generated contents consume one budget entry per selected heading.
expect {
	doc = Pdf.document({
		contents: [
			Pdf.generated_contents({ depth: 1, page_width: 36 }),
			Pdf.page_break,
			Pdf.destination_heading({ level: 1, name: "one", text: "First part" }),
			Pdf.destination_heading({ level: 1, name: "two", text: "Second part" }),
		],
		language: "en-AU",
		title: "Generated contents capacity",
	})
	rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_contents_entries: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("document.generated_contents"), .. }], .. })) => True
		_ => False
	}
	rejected and Pdf.to_bytes_with(doc, { fonts: test_fonts, budgets: { max_contents_entries: 2 } })? == Pdf.to_bytes(doc, test_fonts)?
}

## An index term with seventeen destinations needs an explicit override.
expect {
	var $headings = []
	var $targets = []
	var $index = 0
	while $index < 17 {
		name = "heading-${$index.to_str()}"
		$headings = $headings.append(Pdf.destination_heading({ level: 1, name, text: name }))
		$targets = $targets.append(name)
		$index = $index + 1
	}
	index = Pdf.index({ entries: [{ term: "Index term", destinations: $targets }], numbering: Physical })
	doc = Pdf.document({ contents: $headings.append(index), language: "en-AU", title: "Index capacity" })
	rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("document.index"), message, .. }], .. })) => message.contains("The limit is 16 targets per term.")
		_ => False
	}
	chunks = Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_index_targets_per_term: 17 } })?
	match Pdf.next_chunk(chunks) {
		Emit(bytes, _) => rejected and !bytes.is_empty()
		Done => False
	}
}

## Enforce font subset and Unicode mapping budgets independently.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("abc")], language: "en-AU", title: "Font capacity" })
	defaults = Pdf.Budgets.default
	bounded = [
		{ budgets: { ..defaults, max_font_glyphs: 3 }, reason: "RetainedGlyphLimitExceeded" },
		{ budgets: { ..defaults, max_font_mappings: 2 }, reason: "Mappings" },
		{ budgets: { ..defaults, max_font_mapping_scalars: 2 }, reason: "UnicodeMappingLimitExceeded" },
		{ budgets: { ..defaults, max_font_to_unicode_bytes: 0 }, reason: "UnicodeMappingLimitExceeded" },
	]
	rejected = bounded.all(
		|{ budgets: selected, reason }| match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: selected }) {
			Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, message, .. }], .. })) => message.contains(reason)
			_ => False
		},
	)
	rejected and Pdf.to_bytes_with(doc, { fonts: test_fonts, budgets: { max_font_glyphs: 4, max_font_mappings: 3, max_font_mapping_scalars: 3 } })? == Pdf.to_bytes(doc, test_fonts)?
}

## Apply language and title byte overrides before metadata validation.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("Body")], language: "en-AU", title: Str.repeat("x", 2049) })
	language_rejected = match Pdf.prepare(doc, { fonts: test_fonts, metadata_budgets: { max_language_bytes: 4 } }) {
		Err(InvalidMetadata(LanguageTooLong({ attempted: 5, limit: 4 }))) => True
		_ => False
	}
	title_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts }) {
		Err(InvalidMetadata(TitleTooLong({ attempted: 2049, limit: 2048 }))) => True
		_ => False
	}
	language_rejected and title_rejected and Pdf.prepare(doc, { fonts: test_fonts, metadata_budgets: { max_language_bytes: 5, max_title_bytes: 2049 } }).is_ok()
}

## Account for XML escaping when limiting the encoded metadata packet.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("Body")], language: "en-AU", title: Str.repeat("&", 4096) })
	options = Pdf.Options.{ fonts: test_fonts, metadata_budgets: { max_title_bytes: 4096 } }
	rejected = match Pdf.to_chunks_with(doc, options) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("metadata.xmp_budget"), message, .. }], .. })) => message.contains("The configured limit is 16384.")
		_ => False
	}
	rejected and Pdf.prepare(doc, { fonts: test_fonts, metadata_budgets: { max_title_bytes: 4096, max_xmp_bytes: 22000 } }).is_ok()
}

## A successful preparation override preserves the default output.
expect {
	doc = Pdf.document({ contents: [], language: "en-AU", title: "Blank output budget" })
	default = Pdf.prepare(doc, { fonts: test_fonts, profile: Archive })?
	Pdf.Prepared.(plan) = default
	max_objects = KernelStructure.Plan.object_count(plan)
	max_payload_bytes = KernelSeal.Plan.source_bytes(KernelStructure.Plan.sealed(plan)).payloads
	objects_rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, profile: Archive, budgets: { max_objects: max_objects - 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, message, .. }], .. })) => message.contains("dimension: Objects")
		_ => False
	}
	payload_rejected = match Pdf.prepare_with_report(doc, { options: { fonts: test_fonts, profile: Archive, budgets: { max_payload_bytes: max_payload_bytes - 1 } } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, message, .. }], .. })) => message.contains("dimension: PayloadBytes")
		_ => False
	}
	accepted = Pdf.prepare(doc, { fonts: test_fonts, profile: Archive, budgets: { max_objects, max_payload_bytes } })?
	objects_rejected and payload_rejected and Pdf.to_bytes_prepared(accepted)? == Pdf.to_bytes_prepared(default)?
}

## Public profiles map to exact claim sets without enabling orthogonal WTPDF claims.
expect {
	claims = Pdf.claims_for_profile(Pdf.Profile.AccessibleArchive)

	claims.pdf20 and claims.static_pdf_a4 and claims.pdf_ua2 and !claims.wtpdf_accessibility
}

## The lexical implementation remains a private package module.
expect KernelLex.boolean(True) == Str.to_utf8("true")

## text-layout Unicode analysis is pinned to the reviewed Unicode 18 package release.
expect KernelUnicode.version == "18.0.0"

## Object/value/edge storage is likewise package-private.
expect KernelObject.counts(
	KernelObject.init({
		max_array_items: 0,
		max_byte_string_bytes: 0,
		max_byte_strings: 0,
		max_dictionary_entries: 0,
		max_direct_depth: 0,
		max_name_bytes: 0,
		max_names: 0,
		max_objects: 0,
		max_payload_bytes: 0,
		max_payloads: 0,
		max_streams: 0,
		max_text_string_bytes: 0,
		max_text_strings: 0,
		max_values: 0,
	}),
).objects == 0

## Sealing remains private and accepts the empty construction store.
expect match KernelSeal.seal(
	KernelObject.init({
		max_array_items: 0,
		max_byte_string_bytes: 0,
		max_byte_strings: 0,
		max_dictionary_entries: 0,
		max_direct_depth: 0,
		max_name_bytes: 0,
		max_names: 0,
		max_objects: 0,
		max_payload_bytes: 0,
		max_payloads: 0,
		max_streams: 0,
		max_text_string_bytes: 0,
		max_text_strings: 0,
		max_values: 0,
	}),
) {
	Ok(_) => True
	Err(_) => False
}

## The blank-page structural lowerer is private to the package.
expect match KernelStructure.build_blank(1, KernelStructure.PageSize.A4) {
	Ok(plan) => KernelStructure.Plan.object_count(plan) == 5
	Err(_) => False
}

## The private buffered and chunk transitions share one emitter.
expect {
	plan = KernelStructure.build_blank(1, KernelStructure.PageSize.A4)?
	bytes = KernelEmit.to_bytes(plan)?

	bytes.len() > 0
}

## Default authored content crosses the public facade without exposing PDF internals.
expect {
	document = Pdf.document({
		contents: [Pdf.title("Report"), Pdf.paragraph("Body")],
		language: "en-AU",
		title: "Report",
	})

	bytes = Pdf.to_bytes(document, test_fonts)?
	bytes.sublist({ start: 0, len: 9 }) == Str.to_utf8("%PDF-2.0\n") and bytes.len() > 667
}

## Preparation is a one-way public boundary and both emission paths consume
## the same sealed plan.
expect {
	document = Pdf.document({ contents: [Pdf.paragraph("Prepared once")], language: "en-AU", title: "Prepared" })
	prepared = Pdf.prepare(document, Pdf.Options.{ fonts: test_fonts })?
	buffered = Pdf.to_bytes_prepared(prepared)?
	chunked = collect_chunks(Pdf.to_chunks_prepared(prepared, ShareUnchangedResources)?)

	buffered == chunked.bytes
}

## Fastest produces identical bytes through all four delivery paths.
expect compression_agrees(fastest_prepared?, Fastest)?

## Balanced produces identical bytes through all four delivery paths.
expect compression_agrees(balanced_prepared?, Balanced)?

## Smallest produces identical bytes through all four delivery paths.
expect compression_agrees(smallest_prepared?, Smallest)?

## `Balanced` is the default, the choices write distinct files ordered by size
## as their names promise, and the plan identity (and so the file identifier)
## does not depend on the choice.
expect {
	Pdf.Prepared.(fastest_plan) = fastest_prepared?
	Pdf.Prepared.(smallest_plan) = smallest_prepared?
	Pdf.Prepared.(default_plan) = default_prepared?
	fastest = Pdf.to_bytes_prepared(fastest_prepared?)?
	balanced = Pdf.to_bytes_prepared(balanced_prepared?)?
	smallest = Pdf.to_bytes_prepared(smallest_prepared?)?
	default = Pdf.to_bytes(compression_document, test_fonts)?
	smallest != [] and
		balanced == default and
			fastest != balanced and
				balanced != smallest and
					smallest.len() <= balanced.len() and
						balanced.len() <= fastest.len() and
							KernelStructure.Plan.compression(fastest_plan) == KernelDeflate.Level.fastest and
								KernelStructure.Plan.compression(smallest_plan) == KernelDeflate.Level.smallest and
									KernelStructure.Plan.compression(default_plan) == KernelDeflate.Level.balanced and
										KernelStructure.Plan.identity(fastest_plan) == KernelStructure.Plan.identity(smallest_plan)
}

## Every sRGB theme color is resolved through the packaged profile rather
## than being silently reduced to black.
expect {
	blue : Color.SourceValue
	blue = Srgb(Rgb({ blue: 65535, green: 16000, red: 4000 }))
	theme = Theme.{ body: { color: blue } }
	options = Pdf.Options.{ fonts: test_fonts, theme: theme }
	document = Pdf.document({ contents: [Pdf.paragraph("Blue body text")], language: "en-AU", title: "Color" })
	bytes = Pdf.to_bytes_with(document, options)?

	bytes.len() > 667
}

## ISO 32000-2:2020 §§8.6.5.5 and 8.6.8: neutral sRGB paint emits the
## same ICCBased resource references and operands as explicitly equal RGB.
expect {
	document = |color| {
		drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 10, height: 10 }), color })
		Pdf.document({ contents: [Pdf.figure({ drawing, alt: "A square", caption: Pdf.no_caption })], language: "en", title: "Neutral drawing paint" })
	}
	prepared = Pdf.prepare(document(Color.gray8(128)), { fonts: test_fonts })?
	gray = Pdf.to_bytes_prepared(prepared)?
	rgb = Pdf.to_bytes(document(Color.srgb8({ red: 128, green: 128, blue: 128 })), test_fonts)?
	black = Pdf.to_bytes(document(Color.gray8(0)), test_fonts)?
	gray == rgb and gray != black and black == Pdf.to_bytes(document("#000000"), test_fonts)?
}

## Equivalent text greys produce identical output.
expect {
	document = Pdf.document({ contents: [Pdf.paragraph("Neutral text paint")], language: "en", title: "Neutral text paint" })
	gray = Pdf.to_bytes_with(document, { fonts: test_fonts, profile: Standard, theme: { body: { color: Color.gray16(12345) } } })?
	rgb = Pdf.to_bytes_with(document, { fonts: test_fonts, profile: Standard, theme: { body: { color: Color.srgb16({ red: 12345, green: 12345, blue: 12345 }) } } })?
	black = Pdf.to_bytes_with(document, { fonts: test_fonts, profile: Standard })?
	gray == rgb and gray != black
}

## Equivalent drawing greys produce identical output.
expect {
	document = |color| {
		path = Scene.PathBuilder.start.move_to(Layout.point({ x: 1, y: 1 })).line_to(Layout.point({ x: 20, y: 1 })).finish()
		drawing = Scene.Drawing.empty.path({ path, style: { stroke: AuthorSolidStroke({ color, width: 1 }) } })
		header = Pdf.region({ height: 10, backdrop: Backdrop(drawing) })
		first = Pdf.first_page_template({ header: header })
		templates = Templates({ first, continuation: Pdf.page_template({}) })
		Pdf.document({ contents: [Pdf.paragraph("Page body")], language: "en", title: "Neutral backdrop paint", page_templates: templates })
	}
	gray = Pdf.to_bytes(document(Color.gray16(30219)), test_fonts)?
	rgb = Pdf.to_bytes(document(Color.srgb16({ red: 30219, green: 30219, blue: 30219 })), test_fonts)?
	gray == rgb and gray != Pdf.to_bytes(document("#000000"), test_fonts)?
}

## The unsupported footnote shortcut points to the working pair of constructors.
expect {
	document = Pdf.document({
		contents: [Pdf.footnote("Not implemented")],
		language: "en-AU",
		title: "Unavailable rejection",
	})

	match Pdf.to_bytes(document, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, feature: Feature("document.footnote"), message, .. }], .. })) => message == "Use Pdf.footnote_marker and Pdf.footnote_definition to place a note on the citation page. No PDF bytes were emitted."
		_ => False
	}
}

## Report the script-run limit before requesting a font for a second script.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("A仓")], language: "en-AU", title: "Script run limit" })
	match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_source_script_runs: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("pipeline.semantics.source.unicode.script_run_limit_exceeded"), details: ["Semantics.Source.Unicode.ScriptRunLimitExceeded"], .. }], .. })) => True
		_ => False
	}
}

template_header : Document.Region
template_header = {
	page_of = Pdf.reserved_width({ width: Layout.Unit.points(72), align: End, contents: [Pdf.text("Page "), Pdf.page_number(Decimal), Pdf.text(" of "), Pdf.total_pages(Decimal)] })
	Pdf.region({ center: [], end: [Pdf.furniture_text([page_of])], height: Layout.Unit.points(16), start: [Pdf.furniture_text([Pdf.text("Running head")])] })
}

## Locate source output exhaustion in both byte and chunk delivery.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("Intro"), Pdf.source_block({ text: "a\nb" })], language: "en-AU", title: "Source output budget" })
	options = Pdf.Options.{ fonts: test_fonts, profile: Standard, source_budgets: { max_output_bytes: 2 } }
	rejected = match Pdf.to_chunks_with(doc, options) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("source.budget"), details: ["contents[1]"], .. }], .. })) => True
		_ => False
	}
	report_rejected = match Pdf.prepare_with_report(doc, Pdf.ReportProps.{ options }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("source.budget"), details: ["contents[1]"], .. }], .. })) => True
		_ => False
	}
	at_limit = Pdf.to_bytes_with(doc, { fonts: test_fonts, profile: Standard, source_budgets: { max_input_bytes: 3, max_output_bytes: 3, max_lines: 2 } })?
	rejected and report_rejected and at_limit == Pdf.to_bytes_with(doc, { fonts: test_fonts, profile: Standard })?
}

## Source line counts can change the normalized heading indices used in an
## earlier semantics error. Diagnostic replay uses the preparation budgets.
expect {
	doc = Pdf.document({ contents: [Pdf.source_block({ text: "a\nb" }), Pdf.heading(1, "Start"), Pdf.heading(3, "Skipped")], language: "en-AU", title: "Source path replay" })
	match Pdf.prepare(doc, { fonts: test_fonts, profile: Standard, source_budgets: { max_input_bytes: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ feature: Feature("semantics.heading_skip"), details: ["contents[1]", "contents[2]"], .. }], .. })) => True
		_ => False
	}
}

template_document : List(Document.Block), Layout.Unit -> Document
template_document = |contents, lead_height| Pdf.document({
	contents,
	language: "en-AU",
	title: "Templates",
	page_templates: Templates({
		continuation: Pdf.page_template({ footer: Pdf.no_region, gap: Layout.Unit.points(12), header: template_header }),
		first: Pdf.first_page_template({ footer: Pdf.no_region, gap: Layout.Unit.points(12), header: template_header, lead: Pdf.lead_region(lead_height, [Pdf.paragraph("Letterhead")]) }),
	}),
})

## Page templates: furniture, a lead region, and page fields prepare
## through the public facade.
expect match Pdf.to_bytes(template_document([Pdf.paragraph("First"), Pdf.page_break, Pdf.paragraph("Second")], Layout.Unit.points(40)), test_fonts) {
	Ok(bytes) => bytes.len() > 1000
	Err(_) => False
}

## A template that leaves no body line rejects with its stable code and path.
expect match Pdf.to_bytes(template_document([Pdf.paragraph("Body")], Layout.Unit.points(690)), test_fonts) {
	Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, details: ["templates.first"], feature: Feature(feature), .. }], .. })) => feature == "layout.template_body_space"
	_ => False
}

## A page field in body text rejects with its stable code and path.
expect match Pdf.to_bytes(Pdf.document({ contents: [Pdf.paragraph("Lead"), Pdf.rich_paragraph([Pdf.text("Page "), Pdf.page_number(Decimal)])], language: "en-AU", title: "Field" }), test_fonts) {
	Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, details: ["contents[1].inlines[1]"], feature: Feature(feature), .. }], .. })) => feature == "document.generated_reference"
	_ => False
}

## The explicit Standard option takes the same authored-content path.
expect {
	document = Pdf.document({
		contents: [Pdf.paragraph("Explicit Standard")],
		language: "en-AU",
		title: "Explicit Standard",
	})
	options = Pdf.Options.{ fonts: test_fonts, profile: Pdf.Profile.Standard }
	bytes = Pdf.to_bytes_with(document, options)?

	bytes.sublist({ start: 0, len: 9 }) == Str.to_utf8("%PDF-2.0\n") and bytes.len() > 667
}

## The default and a partial options record select the exact combined profile.
expect {
	document = Pdf.document({ contents: [Pdf.paragraph("Default")], language: "en-AU", title: "Default" })
	implicit = Pdf.to_bytes(document, test_fonts)?
	default = Pdf.to_bytes_with(document, Pdf.Options.{ fonts: test_fonts })?
	empty_options = Pdf.to_bytes_with(document, { fonts: test_fonts })?
	combined = Pdf.to_bytes_with(document, { fonts: test_fonts, profile: AccessibleArchive })?

	implicit == default and implicit == empty_options and implicit == combined and
		contains_bytes(implicit, Str.to_utf8("<pdfaid:part>4</pdfaid:part>")) and
			contains_bytes(implicit, Str.to_utf8("<pdfuaid:part>2</pdfuaid:part>")) and
				!contains_bytes(implicit, Str.to_utf8("http://pdfa.org/declarations/wtpdf#accessibility1.0"))
}

profile_document : Document
profile_document = Pdf.document({ contents: [Pdf.paragraph("Archive")], language: "en-AU", title: "Archive" })

profile_marker : List(U8)
profile_marker = Str.to_utf8("<pdfaid:part>4</pdfaid:part>")

chunk_report_document : Document
chunk_report_document = Pdf.document({
	contents: [Pdf.title("Report"), Pdf.paragraph("Body")],
	language: "en-AU",
	title: "Report",
})

chunk_report_bytes : Try(List(U8), Pdf.Error)
chunk_report_bytes = Pdf.to_bytes(chunk_report_document, test_fonts)

## Archive emits the same document with exactly the PDF/A identification
## added to its canonical metadata.
expect {
	archive = Pdf.to_bytes_with(profile_document, Pdf.Options.{ fonts: test_fonts, profile: Pdf.Profile.Archive })?

	archive.sublist({ start: 0, len: 9 }) == Str.to_utf8("%PDF-2.0\n") and contains_bytes(archive, profile_marker)
}

## Standard never declares the PDF/A identification.
expect {
	standard = Pdf.to_bytes_with(profile_document, Pdf.Options.{ fonts: test_fonts, profile: Pdf.Profile.Standard })?

	!contains_bytes(standard, profile_marker)
}

## A blank Archive document is validated on the same lowered-plan path.
expect {
	document = Pdf.document({ contents: [], language: "en-AU", title: "Archive" })
	bytes = Pdf.to_bytes_with(document, Pdf.Options.{ fonts: test_fonts, profile: Pdf.Profile.Archive })?
	default_rejected = match Pdf.to_bytes(document, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ feature: Feature("profile.accessible_archive.empty_structure"), .. }], .. })) => True
		_ => False
	}

	default_rejected and bytes.sublist({ start: 0, len: 9 }) == Str.to_utf8("%PDF-2.0\n") and contains_bytes(bytes, Str.to_utf8("<pdfaid:rev>2020</pdfaid:rev>"))
}

## The combined profile supports a metadata title without a visible title
## and declares WTPDF accessibility only on explicit request.
expect {
	combined = Pdf.to_bytes(profile_document, test_fonts)?
	declared = Pdf.to_bytes_with(profile_document, { fonts: test_fonts, wtpdf: DeclareAccessibility })?
	ua = Str.to_utf8("<pdfuaid:part>2</pdfuaid:part>")
	wtpdf = Str.to_utf8("<pdfd:conformsTo>http://pdfa.org/declarations/wtpdf#accessibility1.0</pdfd:conformsTo>")

	contains_bytes(combined, profile_marker) and contains_bytes(combined, ua) and !contains_bytes(combined, wtpdf)
		and contains_bytes(declared, profile_marker) and contains_bytes(declared, ua) and contains_bytes(declared, wtpdf)
}

## An incompatible WTPDF request fails both buffered and chunked entry points.
expect [Pdf.Profile.Archive, Pdf.Profile.Standard].all(
	|profile| {
		options = Pdf.Options.{ fonts: test_fonts, profile, wtpdf: DeclareAccessibility }
		match (Pdf.to_bytes_with(profile_document, options), Pdf.to_chunks_with(profile_document, options)) {
			(Err(InvalidDocument({ diagnostics: [{ code: ProfileRequirementViolated, feature: Feature("profile.wtpdf_accessibility"), .. }], .. })), Err(InvalidDocument({ diagnostics: [{ code: ProfileRequirementViolated, feature: Feature("profile.wtpdf_accessibility"), .. }], .. }))) => True
			_ => False
		}
	},
)

## An authored private-use scalar in a text string can reach ordinary Archive
## output. The accessibility profile rejects it at the precise authoring path.
expect {
	drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 20, height: 20 }), color: Color.srgb8({ red: 0, green: 0, blue: 0 }) })
	doc = Pdf.document({ contents: [Pdf.figure({ drawing, alt: "Mark \u(E000)", caption: Pdf.no_caption })], language: "en", title: "Private use witness" })
	archive = Pdf.to_bytes_with(doc, { fonts: test_fonts, profile: Archive })?
	combined = Pdf.to_chunks_with(doc, { fonts: test_fonts, profile: AccessibleArchive })
	!archive.is_empty() and match combined {
		Err(InvalidDocument({ diagnostics: [{ code: ProfileRequirementViolated, stage: AuthoringValidation, details: ["contents[0]"], requirement_ids: ["ROC-PDF-PDFUA2-8-6-TEXT-STRINGS"], .. }], .. })) => True
		_ => False
	}
}

## Blank Archive chunked output is byte-identical with buffered output.
expect {
	document = Pdf.document({ contents: [], language: "en-AU", title: "Blank" })
	expected = Pdf.to_bytes_with(document, { fonts: test_fonts, profile: Archive })?
	encoder = Pdf.to_chunks_with(document, { fonts: test_fonts, profile: Archive })?
	collect_chunks(encoder).bytes == expected
}

## Authored chunked output is byte-identical to buffered output and arrives
## in more than one plan-derived chunk.
expect {
	expected = chunk_report_bytes?
	collected = collect_chunks(Pdf.to_chunks(chunk_report_document, test_fonts)?)

	collected.chunks >= 2 and collected.bytes == expected
}

## Unavailable authored content rejects atomically before any chunk exists.
expect {
	document = Pdf.document({
		contents: [Pdf.footnote("Not implemented")],
		language: "en-AU",
		title: "Chunk rejection",
	})

	match Pdf.to_chunks(document, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, .. }], .. })) => True
		_ => False
	}
}

## The owned-chunk retention mode concatenates to the identical authored bytes.
expect {
	expected = chunk_report_bytes?
	options = Pdf.Options.{ fonts: test_fonts, chunk_retention: Pdf.ChunkRetention.OwnChunks }
	collected = collect_chunks(Pdf.to_chunks_with(chunk_report_document, options)?)

	collected.bytes == expected
}

## Associated-file bytes use the unchanged-resource path and are released at
## their last stream. Buffered equivalence is covered by the facade fixtures.
expect {
	base = Pdf.document({ contents: [], language: "en", title: "Attachment retention" })
	payload = List.repeat(213, 189)
	document = base.with_associated_files([
		{
			bytes: payload,
			description: "Storage ownership probe",
			filename: "sample.bin",
			media_type: "application/octet-stream",
			modified: "2024-02-29T12:00:00Z",
			necessity: Supplemental,
			relationship: Data,
		},
	])
	Pdf.Prepared.(baseline) = Pdf.prepare(base, { fonts: test_fonts, profile: Archive })?
	Pdf.Prepared.(attached) = Pdf.prepare(document, { fonts: test_fonts, profile: ArchiveWithFiles })?
	shared = observe_attachment(KernelEmit.start(attached, ShareResourceChunks)?, payload)
	owned = observe_attachment(KernelEmit.start(attached, OwnResourceChunks)?, payload)
	ordinary = observe_attachment(KernelEmit.start(baseline, OwnResourceChunks)?, payload)
	shared.shared == 1 and shared.owned == 0 and shared.copied == 0
		and owned.shared == 0 and owned.owned == 1 and owned.copied == ordinary.copied + payload.len()
		and ordinary.shared == 0 and ordinary.owned == 0
}

attachment_budget_file : Str, List(U8), Str -> Pdf.AssociatedFile
attachment_budget_file = |filename, bytes, description| Pdf.AssociatedFile.{
	bytes,
	description,
	filename,
	media_type: "application/octet-stream",
	modified: "2024-02-29T12:00:00Z",
	necessity: Supplemental,
	relationship: Data,
}

attachment_budget_rejected : Try(a, Pdf.Error), Str, Str -> Bool
attachment_budget_rejected = |result, feature, path| match result {
	Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature(actual), details: [location], .. }], .. })) => actual == feature and location == path
	_ => False
}

## Exact per-file and total limits accept. Exhaustion is reported in authored
## order before filename validation or duplicate detection.
expect {
	file = attachment_budget_file("sample.bin", [1, 2, 3], "Storage ownership probe")
	second = attachment_budget_file("second.bin", [4, 5, 6], "Second attachment")
	base = Pdf.document({ contents: [], language: "en", title: "Attachment budgets" })
	document = base.with_associated_files([file, second])
	duplicates = base.with_associated_files([file, file])
	count_rejected = attachment_budget_rejected(Pdf.prepare(duplicates, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: { max_files: 1, max_file_bytes: 0 } }), "attachment.count_limit", "associated_files")
	file_rejected = attachment_budget_rejected(Pdf.prepare(duplicates, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: { max_files: 2, max_file_bytes: 2, max_total_bytes: 1 } }), "attachment.file_limit", "associated_files[0].bytes")
	total_rejected = attachment_budget_rejected(Pdf.prepare(duplicates, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: { max_files: 2, max_file_bytes: 3, max_total_bytes: 5 } }), "attachment.total_limit", "associated_files[1].bytes")
	Pdf.Prepared.(plan) = Pdf.prepare(document, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: { max_files: 2, max_file_bytes: 3, max_total_bytes: 6 } })?
	owns_files = match KernelStructure.Plan.association_ownership(plan) {
		AssociationOwnership(_) => True
		NoAssociationOwnership => False
	}
	count_rejected and file_rejected and total_rejected and owns_files
}

## Allow a longer file description under both attachment profiles.
expect {
	description = Str.repeat("é", 1032)
	file = attachment_budget_file("sample.bin", [1], description)
	blank = Pdf.document({ contents: [], title: "Attachment description", language: "en" }).with_associated_files([file])
	tagged = Pdf.document({ contents: [Pdf.paragraph("The report stands on its own.")], title: "Attachment description", language: "en" }).with_associated_files([file])
	rejected = match Pdf.to_chunks_with(blank, { fonts: test_fonts, profile: ArchiveWithFiles }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("attachment.description_limit"), details: ["associated_files[0].description"], message, .. }], .. })) => message.contains("2064 UTF-8 bytes") and message.contains("limit is 1024")
		_ => False
	}
	tight = Pdf.prepare(tagged, { fonts: test_fonts, profile: AccessibleArchiveWithFiles, attachment_budgets: { max_description_bytes: 2063 } })
	blank_bytes = Pdf.to_bytes_with(blank, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: { max_description_bytes: 2064 } })?
	tagged_bytes = Pdf.to_bytes_with(tagged, { fonts: test_fonts, profile: AccessibleArchiveWithFiles, attachment_budgets: { max_description_bytes: 2064 } })?
	rejected and attachment_budget_rejected(tight, "attachment.description_limit", "associated_files[0].description") and !blank_bytes.is_empty() and !tagged_bytes.is_empty()
}

## Accept the longest valid media subtype under both attachment profiles.
expect {
	media_type = "application/${Str.repeat("a", 127)}"
	file = Pdf.AssociatedFile.{ bytes: [1], description: "Attachment purpose", filename: "sample.bin", media_type, modified: "2024-02-29T12:00:00Z", necessity: Supplemental, relationship: Data }
	blank = Pdf.document({ contents: [], title: "Attachment media type", language: "en" }).with_associated_files([file])
	tagged = Pdf.document({ contents: [Pdf.paragraph("The report stands on its own.")], title: "Attachment media type", language: "en" }).with_associated_files([file])
	rejected = match Pdf.to_chunks_with(blank, { fonts: test_fonts, profile: ArchiveWithFiles }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("attachment.media_type_limit"), details: ["associated_files[0].media_type"], message, .. }], .. })) => message.contains("139 bytes") and message.contains("limit is 127")
		_ => False
	}
	tight = Pdf.prepare(tagged, { fonts: test_fonts, profile: AccessibleArchiveWithFiles, attachment_budgets: { max_media_type_bytes: 138 } })
	blank_bytes = Pdf.to_bytes_with(blank, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: { max_media_type_bytes: 139 } })?
	tagged_bytes = Pdf.to_bytes_with(tagged, { fonts: test_fonts, profile: AccessibleArchiveWithFiles, attachment_budgets: { max_media_type_bytes: 139 } })?
	rejected and attachment_budget_rejected(tight, "attachment.media_type_limit", "associated_files[0].media_type") and !blank_bytes.is_empty() and !tagged_bytes.is_empty()
}

## A blank archive exercises the ordinary untagged catalog. A tagged document
## crosses a second 32-way name-tree boundary and exceeds the ordinary text
## store's byte limit with legal attachment metadata.
expect {
	count = 1025
	prefix = Str.from_utf8(List.repeat(37, 248)) ?? crash "ASCII attachment filename prefix"
	description = Str.from_utf8(List.repeat(120, 1100)) ?? crash "ASCII attachment description"
	var $files = List.with_capacity(count)
	var $index = count
	while $index > 0 {
		$index = $index - 1
		$files = $files.append(attachment_budget_file("${prefix}${$index.to_str()}", [1], description))
	}
	blank = Pdf.document({ contents: [], language: "en", title: "Attachment budgets" }).with_associated_files($files.sublist({ start: 0, len: 129 }))
	tagged = Pdf.document({ contents: [Pdf.title("Attachment budgets")], language: "en", title: "Attachment budgets" }).with_associated_files($files)
	blank_default_rejected = attachment_budget_rejected(Pdf.prepare(blank, { fonts: test_fonts, profile: ArchiveWithFiles }), "attachment.count_limit", "associated_files")
	blank_limits = Pdf.AttachmentBudgets.{ max_files: 129, max_description_bytes: 1100 }
	Pdf.Prepared.(blank_plan) = Pdf.prepare(blank, { fonts: test_fonts, profile: ArchiveWithFiles, attachment_budgets: blank_limits })?
	{ prepared, report } = Pdf.prepare_with_report(tagged, { options: { fonts: test_fonts, profile: AccessibleArchiveWithFiles, attachment_budgets: { max_files: count, max_description_bytes: 1100 } } })?
	Pdf.Prepared.(tagged_plan) = prepared
	reviews = report.obligations.count_if(
		|entry| match entry.obligation {
			AttachmentSupplemental => True
			_ => False
		},
	)
	blank_default_rejected and KernelStructure.Plan.page_count(blank_plan) == 1
		and KernelStructure.Plan.object_count(tagged_plan) > 3 * count
		and reviews == count
}

depth_test_drawing : U64, I64 -> Scene.Drawing
depth_test_drawing = |depth, origin| {
	var $drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: origin, y: origin, width: 10, height: 10 }), color: "#000000" })
	var $level = 0
	while $level < depth {
		$drawing = Scene.Drawing.empty.group({ offset: Layout.point({ x: 1, y: 1 }), drawing: $drawing })
		$level = $level + 1
	}
	$drawing
}

drawing_depth_rejection : Try(a, Pdf.Error), Str -> Bool
drawing_depth_rejection = |result, expected| match result {
	Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("document.drawing_group_depth"), details: [actual], message, .. }], .. })) =>
		actual == expected and contains_bytes(Str.to_utf8(message), Str.to_utf8("9 levels deep")) and contains_bytes(Str.to_utf8(message), Str.to_utf8("limit is 8"))
	_ => False
}

depth_test_flow : Scene.Drawing -> Document
depth_test_flow = |drawing| Pdf.document({ contents: [Pdf.figure({ drawing, alt: "A black square", caption: Pdf.no_caption })], language: "en", title: "Drawing depth" })

depth_test_fixed : Scene.Drawing -> Document
depth_test_fixed = |drawing| {
	page = Pdf.fixed_page({ width: 595, height: 842 })
		.place({ block: Pdf.figure({ drawing, alt: "A black square", caption: Pdf.no_caption }), frame: Layout.rect({ x: 50, y: 600, width: 100, height: 100 }) })
		.finish()
	Pdf.fixed_document({ pages: [page], language: "en", title: "Drawing depth" })
}

depth_test_decoration : Scene.Drawing -> Document
depth_test_decoration = |drawing| Pdf.document({
	contents: [
		Pdf.decoration({ drawing: drawing }),
		Pdf.paragraph("Text below the mark."),
	],
	language: "en",
	title: "Drawing depth",
})

depth_test_panel : Scene.Drawing -> Document
depth_test_panel = |panel| Pdf.document({
	contents: [Pdf.custom_block({ contents: [Pdf.paragraph("Text in the panel.")], name: "Depth", inset: 3, panel, size: { width: 100, height: 60 } })],
	language: "en",
	title: "Drawing depth",
})

depth_test_furniture : Scene.Drawing -> Document
depth_test_furniture = |drawing| {
	header = Pdf.region({ height: 25, start: [Pdf.furniture_image(drawing)] })
	Pdf.document({
		contents: [Pdf.paragraph("Text below the header.")],
		language: "en",
		page_templates: Templates({
			first: Pdf.first_page_template({ header: header }),
			continuation: Pdf.page_template({ header: header }),
		}),
		title: "Drawing depth",
	})
}

## All translated drawing routes enforce the same budget before lowering.
## A successful nested translation emits the same coordinates as the flat path.
expect {
	nested = depth_test_drawing(9, 0)
	flat = depth_test_drawing(0, 9)
	options = Pdf.Options.{ fonts: test_fonts, profile: Archive, budgets: { max_drawing_group_depth: 9 } }
	surfaces = [
		(depth_test_flow, "contents[0].drawing.commands[8]"),
		(depth_test_fixed, "pages[0].placements[0].drawing.commands[8]"),
		(depth_test_decoration, "contents[0].drawing.commands[8]"),
		(depth_test_panel, "contents[0].panel.commands[8]"),
		(depth_test_furniture, "templates.first.header.start[0].commands[8]"),
	]
	var $passed = True
	for (build, path) in surfaces {
		doc = build(nested)
		rejected = drawing_depth_rejection(Pdf.prepare(doc, { fonts: test_fonts, profile: Archive }), path)
		rejected_report = drawing_depth_rejection(Pdf.prepare_with_report(doc, { options: { fonts: test_fonts, profile: Archive } }), path)
		report = Pdf.prepare_with_report(doc, { options: options })?
		nested_bytes = Pdf.to_bytes_prepared(report.prepared)?
		flat_bytes = Pdf.to_bytes_with(build(flat), { fonts: test_fonts, profile: Archive, budgets: { max_drawing_group_depth: 0 } })?
		$passed = $passed and rejected and rejected_report and nested_bytes == flat_bytes
	}
	$passed
}

form_budget_document : U64, Bool -> Document
form_budget_document = |count, duplicate| {
	var $pages = []
	var $index = 0
	while $index < count {
		var $page = Pdf.fixed_page({ width: 595, height: 842 })
		var $slot = 0
		while $index < count and $slot < 8 {
			id = if (duplicate and $index + 1 == count) "field_0" else "field_${$index.to_str()}"
			origin = { x: 56, y: Layout.Unit.points(684 - $slot.to_i64_wrap() * 64) }
			if $index % 2 == 0 and !(duplicate and $index + 1 == count) {
				$page = $page.place_text_field({ field: { id, label: "Text field", width: 200 }, origin })
			} else {
				$page = $page.place_checkbox({ field: { id, label: "Check field" }, origin })
			}
			$slot = $slot + 1
			$index = $index + 1
		}
		$pages = $pages.append($page.finish())
	}
	Pdf.fixed_document({ pages: $pages, language: "en", title: "Form budgets" })
}

form_budget_rejected : Try(a, Pdf.Error), Str, Str, Str -> Bool
form_budget_rejected = |result, feature, path, message_part| match result {
	Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature(actual), details: [location], message, .. }], .. })) =>
		actual == feature and location == path and contains_bytes(Str.to_utf8(message), Str.to_utf8(message_part))
	_ => False
}

## Both widget types consume the form and annotation limits. IDs remain unique
## across widget types and across pages at a count above the old fixed ceiling.
expect {
	count = 129
	doc = form_budget_document(count, False)
	options = Pdf.Options.{ fonts: test_fonts, form_font: RocFont.form_sans, profile: AccessibleForm, form_budgets: { max_fields: count } }
	default_rejected = form_budget_rejected(Pdf.prepare(doc, { fonts: test_fonts, form_font: RocFont.form_sans, profile: AccessibleForm }), "form.count", "pages", "128 (form_budgets.max_fields)")
	annotations_rejected = form_budget_rejected(Pdf.prepare(doc, { ..options, budgets: { max_annotations: 128 } }), "form.count", "pages", "128 (budgets.max_annotations)")
	duplicate_rejected = match Pdf.prepare(form_budget_document(count, True), options) {
		Err(InvalidDocument({ diagnostics: [{ code: DuplicateIdentity, feature: Feature("form.checkbox.duplicate_id"), details: ["pages[16].placements[0].field.id"], .. }], .. })) => True
		_ => False
	}
	Pdf.Prepared.(plan) = Pdf.prepare(doc, { ..options, budgets: { max_annotations: count } })?
	owned = match KernelStructure.Plan.widget_evidence(plan) {
		WidgetEvidence({ widget_values, .. }) => widget_values.len()
		NoWidgetEvidence => 0
	}
	default_rejected and annotations_rejected and duplicate_rejected and owned == count
}

## IDs and labels can exceed the default byte limits when explicitly allowed.
## The limit for an editable initial value remains part of the field contract.
expect {
	id = Str.repeat("n", 65)
	label = Str.repeat("i", 257)
	page = Pdf.fixed_page({ width: 1200, height: 842 })
		.place_text_field({ origin: { x: 56, y: 650 }, field: { id, label, width: 1024 } })
		.finish()
	doc = Pdf.fixed_document({ pages: [page], language: "en", title: "Field text budgets" })
	id_rejected = form_budget_rejected(Pdf.prepare(doc, { fonts: test_fonts, form_font: RocFont.form_sans, profile: AccessibleForm }), "form.text.id", "pages[0].placements[0].field.id", "the limit is 64")
	label_rejected = form_budget_rejected(Pdf.prepare(doc, { fonts: test_fonts, form_font: RocFont.form_sans, profile: AccessibleForm, form_budgets: { max_field_id_bytes: 65 } }), "form.text.label", "pages[0].placements[0].field.label", "the limit is 256")
	id_rejected and label_rejected and Pdf.prepare(doc, { fonts: test_fonts, form_font: RocFont.form_sans, profile: AccessibleForm, form_budgets: { max_field_id_bytes: 65, max_field_label_bytes: 257 } }).is_ok()
}

font_rejection : Try(a, Pdf.Error) -> { feature : Str, path : Str }
font_rejection = |result| match result {
	Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, feature: Feature(feature), details: [path], .. }], .. })) => { feature, path }
	_ => { feature: "", path: "" }
}

## An editable field needs a form font, and the font must be upright. A
## checkbox needs no form font.
expect {
	page = Pdf.fixed_page({ width: 595, height: 842 })
		.place_text_field({ origin: { x: 56, y: 650 }, field: { id: "name", label: "Name", width: 200 } })
		.finish()
	doc = Pdf.fixed_document({ pages: [page], language: "en", title: "Form font" })
	missing = font_rejection(Pdf.prepare(doc, { fonts: test_fonts, profile: AccessibleForm }))
	slanted = font_rejection(Pdf.prepare(doc, { fonts: test_fonts, form_font: RocFont.inter_italic, profile: AccessibleForm }))
	checkbox_page = Pdf.fixed_page({ width: 595, height: 842 })
		.place_checkbox({ origin: { x: 56, y: 650 }, field: { id: "agree", label: "Agree" } })
		.finish()
	checkbox = Pdf.prepare(Pdf.fixed_document({ pages: [checkbox_page], language: "en", title: "Form font" }), { fonts: test_fonts, profile: AccessibleForm })
	missing.feature == "form.text.font" and missing.path != "options.form_font" and slanted == { feature: "form.text.font", path: "options.form_font" } and checkbox.is_ok()
}

## A document can use only the faces that its options name.
expect {
	regular_only : Pdf.FontSource
	regular_only = Families({ sans: { regular: RocFont.inter_regular } })
	document_of = |block| Pdf.document({ contents: [block], language: "en", title: "Named faces" })
	plain = document_of(Pdf.paragraph("Plain"))
	heading = font_rejection(Pdf.to_bytes(document_of(Pdf.title("Bold")), regular_only))
	source = font_rejection(Pdf.to_bytes(document_of(Pdf.source_block({ text: "x = 1" })), regular_only))
	Pdf.to_bytes(plain, regular_only)? == Pdf.to_bytes(plain, test_fonts)? and heading.feature == "text.style_unavailable" and source.feature == "text.style_unavailable"
}

observe_attachment : KernelEmit.Encoder, List(U8) -> { copied : U64, owned : U64, shared : U64 }
observe_attachment = |encoder, expected| {
	var $encoder = encoder
	var $owned = 0
	var $shared = 0
	while True {
		copied = KernelEmit.Encoder.copied_resource_bytes($encoder)
		match KernelEmit.Encoder.next_infallible($encoder) {
			Done => return { copied, owned: $owned, shared: $shared }
			Emit(segment, next) => {
				if segment.bytes == expected {
					match segment.ownership {
						Generated => crash "associated bytes must retain resource ownership"
						OwnedResource => {
							$owned = $owned + 1
						}
						SharedResource => {
							$shared = $shared + 1
						}
					}
				}
				$encoder = next
			}
		}
	}
}

compression_document : Document
compression_document = Pdf.document({ contents: [Pdf.title("Compression"), Pdf.paragraph("Smaller files or faster generation, with identical content.")], language: "en-AU", title: "Compression" })

fastest_prepared : Try(Pdf.Prepared, Pdf.Error)
fastest_prepared = Pdf.prepare(compression_document, Pdf.Options.{ fonts: test_fonts, compression: Fastest })

balanced_prepared : Try(Pdf.Prepared, Pdf.Error)
balanced_prepared = Pdf.prepare(compression_document, Pdf.Options.{ fonts: test_fonts, compression: Balanced })

smallest_prepared : Try(Pdf.Prepared, Pdf.Error)
smallest_prepared = Pdf.prepare(compression_document, Pdf.Options.{ fonts: test_fonts, compression: Smallest })

default_prepared : Try(Pdf.Prepared, Pdf.Error)
default_prepared = Pdf.prepare(compression_document, Pdf.Options.{ fonts: test_fonts })

compression_agrees : Pdf.Prepared, Pdf.Compression -> Try(Bool, Pdf.Error)
compression_agrees = |prepared, compression| {
	options = Pdf.Options.{ fonts: test_fonts, compression }
	buffered = Pdf.to_bytes_prepared(prepared)?
	shared = collect_chunks(Pdf.to_chunks_prepared(prepared, ShareUnchangedResources)?)
	owned = collect_chunks(Pdf.to_chunks_with(compression_document, { ..options, chunk_retention: OwnChunks })?)
	one_shot = Pdf.to_bytes_with(compression_document, options)?
	Ok(!buffered.is_empty() and buffered == shared.bytes and buffered == owned.bytes and buffered == one_shot)
}

collect_chunks : Pdf.Encode -> { bytes : List(U8), chunks : U64 }
collect_chunks = |encoder| {
	var $encoder = encoder
	var $bytes = []
	var $chunks = 0
	while True {
		match Pdf.next_chunk($encoder) {
			Done => return { bytes: $bytes, chunks: $chunks }
			Emit(chunk, next) => {
				$bytes = append_pdf_bytes($bytes, chunk)
				$chunks = $chunks + 1
				$encoder = next
			}
		}
	}
}

contains_bytes : List(U8), List(U8) -> Bool
contains_bytes = |haystack, needle| {
	var $start = 0
	var $found = False
	while !$found and $start + needle.len() <= haystack.len() {
		$found = haystack.sublist({ start: $start, len: needle.len() }) == needle
		$start = $start + 1
	}
	$found
}

## Appends every element of `source`. It deliberately does not
## `List.reserve` first: an explicit reserve sizes the allocation exactly, so
## a target that keeps growing was reallocated on every call, while `append`
## grows geometrically and keeps accumulation amortized linear.
append_pdf_bytes : List(U8), List(U8) -> List(U8)
append_pdf_bytes = |target, source| {
	length = source.len()
	var $out = target
	var $index = 0
	while $index < length {
		match source.get($index) {
			Ok(byte) => {
				$out = $out.append(byte)
			}
			Err(OutOfBounds) => {
				crash "PDF chunk test index invariant failed"
			}
		}
		$index = $index + 1
	}
	$out
}

## Facade navigation: URI and internal links, an authored named destination,
## an outline, and page labels lower end to end through the standard
## pipeline, and the navigation rejections surface as typed errors.
expect {
	document = Pdf.document({
		contents: [
			Pdf.title("Navigation"),
			Pdf.destination_heading({ name: "intro", level: 1, text: "Introduction" }),
			Pdf.paragraph("Opening body text."),
			Pdf.link({ text: "Visit the project site", uri: "https://example.org/project" }),
			Pdf.internal_link({ text: "Back to the introduction", destination: "intro" }),
		],
		language: "en-AU",
		title: "Navigation",
	})
	navigated = document
		.with_outline([{ depth: 0, destination: "intro", open: True, title: "Introduction" }])
		.with_page_labels([{ prefix: "", start_number: 1, start_page: 0, style: DecimalArabic }])
	bytes = Pdf.to_bytes(navigated, test_fonts)?

	bytes.len() > 4717
}

## Both block link constructors reject an empty visible label before the
## source bank sees it, even if the link target also needs validation.
expect {
	links = [Pdf.link({ text: "", uri: "" }), Pdf.internal_link({ text: "", destination: "missing" })]
	links.all(
		|link| {
			doc = Pdf.document({ contents: [Pdf.section([Pdf.paragraph("Lead"), link])], language: "en", title: "Empty link" })
			match Pdf.to_bytes(doc, test_fonts) {
				Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: [path], feature: Feature(feature), .. }], .. })) => feature == "semantics.link_text_empty" and path == "contents[0].contents[1]"
				_ => False
			}
		},
	)
}

## A flow caption and an ordinary paragraph report the authoring location
## when a token cannot fit the available line width.
expect {
	token = Str.repeat("x", 360)
	drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 1, height: 10 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	caption = Pdf.figure({ alt: "Mark", caption: Pdf.caption(token), drawing })
	rejects = |block, expected| {
		doc = Pdf.document({ contents: [Pdf.section([Pdf.paragraph("Lead"), block])], language: "en", title: "Unbreakable text" })
		match Pdf.to_bytes(doc, test_fonts) {
			Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, details: [path], feature: Feature(feature), .. }], .. })) => feature == "layout.unbreakable_token" and path == expected
			_ => False
		}
	}
	rejects(caption, "contents[0].contents[1].caption") and rejects(Pdf.paragraph(token), "contents[0].contents[1]")
}

## A decomposed grapheme in furniture reports the simple shaper's coverage
## limit. A supported precomposed letter reaches reserved-width measurement.
expect {
	body = [Pdf.paragraph("Body text uses eleven points with fifteen-point leading.")]
	document = |text| Pdf.document({
		contents: body,
		language: "en",
		title: "Furniture text",
		page_templates: Templates({
			first: Pdf.first_page_template({ footer: Pdf.region({ height: 10, end: [Pdf.furniture_text([Pdf.reserved_width({ width: 0, align: Center, contents: [Pdf.text(text)] })])] }) }),
			continuation: Pdf.page_template({}),
		}),
	})
	options = Pdf.Options.{ fonts: test_fonts, theme: Theme.{ furniture: Own({ size: 8, leading: 10 }) } }
	combining = match Pdf.to_bytes_with(document("e\u(0301)"), options) {
		Err(InvalidDocument({ diagnostics: [{ code: FontCoverageMissing, details: [path], feature: Feature(feature), .. }], .. })) => feature == "text.unsupported_cluster" and path == "templates.first.footer.end[0]"
		_ => False
	}
	precomposed = match Pdf.to_bytes_with(document("é"), options) {
		Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, details: [path], feature: Feature(feature), .. }], .. })) => feature == "layout.template_region_overflow" and path == "templates.first.footer.end[0].inlines[0]"
		_ => False
	}
	combining and precomposed
}

## PDF literal escaping preserves the authored URI spelling and percent bytes.
expect {
	uri = "https://example.org/report(v2)?file=%2freports&caption=caf%C3%A9&sign=%25#summary"
	doc = Pdf.document({
		contents: [Pdf.link({ text: "Read the report", uri })],
		language: "en-AU",
		title: "URI byte preservation",
	})
	Pdf.Prepared.(plan) = Pdf.prepare(doc, { fonts: test_fonts, profile: Standard })?
	objects = Str.from_utf8(KernelEmit.object_text(plan)?)?
	objects.contains("/A << /S /URI /Type /Action /URI (https://example.org/report\\(v2\\)?file=%2freports&caption=caf%C3%A9&sign=%25#summary) >>")
}

## A navigation document's chunked output is byte-identical to its buffered
## output under both retention policies.
expect {
	document = Pdf.document({
		contents: [
			Pdf.destination_heading({ name: "start", level: 1, text: "Start" }),
			Pdf.internal_link({ text: "Back to the start", destination: "start" }),
			Pdf.link({ text: "Reference", uri: "https://example.org/ref" }),
		],
		language: "en-AU",
		title: "Chunked navigation",
		outline: [{ depth: 0, destination: "start", open: True, title: "Start" }],
	})
	expected = Pdf.to_bytes(document, test_fonts)?
	shared = collect_chunks(Pdf.to_chunks(document, test_fonts)?)
	owned_options = Pdf.Options.{ fonts: test_fonts, chunk_retention: OwnChunks }
	owned = collect_chunks(Pdf.to_chunks_with(document, owned_options)?)

	shared.bytes == expected and owned.bytes == expected
}

## An unknown destination name on an internal link is a typed navigation
## rejection through the facade, and no bytes escape.
expect {
	document = Pdf.document({
		contents: [Pdf.internal_link({ text: "Broken", destination: "missing" })],
		language: "en-AU",
		title: "Broken",
	})

	match Pdf.to_bytes(document, test_fonts) {
		Err(InvalidNavigation(UnknownDestinationName({ annotation: 0 }))) => True
		_ => False
	}
}

## White-box twins over a realistic claimed plan: text, an alpha raster
## figure, URI and internal links, an outline, and page labels. Each twin
## differs from the prepared plan in exactly one lowered fact or one prepared
## text fact and must be rejected with its own requirement code.
archive_twin_document : Document
archive_twin_document = {
	image = Image.Source.rgb8({
		alpha: PackedAlpha({ bytes: [0, 64, 128, 255], row_stride: 2 }),
		dimensions: { height: 2, width: 2 },
		pixels: [20, 90, 140, 240, 180, 40, 40, 160, 90, 245, 245, 240],
		row_stride: 6,
	})
	Pdf.document({
		contents: [
			Pdf.destination_heading({ name: "start", level: 1, text: "Archive twins" }),
			Pdf.figure({ drawing: Scene.Drawing.empty.image({ image: image, placement: Layout.rect({ x: 0, y: 0, width: 120, height: 120 }) }), alt: "A two by two translucent raster", caption: Pdf.no_caption }),
			Pdf.link({ text: "Specification", uri: "https://example.com/pdfa" }),
			Pdf.internal_link({ text: "Back to start", destination: "start" }),
		],
		language: "en-AU",
		title: "Archive twins",
		outline: [{ depth: 0, destination: "start", open: True, title: "Start" }],
		page_labels: [{ prefix: "T-", start_number: 1, start_page: 0, style: DecimalArabic }],
	})
}

archive_twin_options : Pdf.Options
archive_twin_options = Pdf.Options.{ fonts: test_fonts, profile: Pdf.Profile.Archive }

archive_twin_packet : Str -> KernelXmp.Packet
archive_twin_packet = |title| match KernelMetadata.validate({ created: Omitted, language: "en-AU", modified: Omitted, title }, metadata_limits(Pdf.MetadataBudgets.default)) {
	Ok(validated) => match KernelXmp.Packet.build_identified(validated.facts, PdfA4Identification, Pdf.MetadataBudgets.default.max_xmp_bytes) {
		Ok(packet) => packet
		Err(_) => {
			crash "archive twin packet failed"
		}
	}
	Err(_) => {
		crash "archive twin metadata failed"
	}
}

archive_twin_pipeline : KernelFacadeOutput.Plan
archive_twin_pipeline = {
	font = match selected_font(archive_twin_options) {
		Ok(value) => value
		Err(_) => {
			crash "archive twin font failed"
		}
	}
	facts = WithDocumentFacts(
		KernelMetadata.PlanDocumentFacts.{
			condition_identifier: KernelMetadata.srgb_condition_identifier,
			profile: Color.ProfileId.from_index(0),
			registry_name: KernelMetadata.icc_registry_name,
			language: "en-AU",
			xmp: KernelXmp.Packet.bytes(archive_twin_packet("Archive twins")),
		},
	)
	match KernelFacadePipeline.Plan.build_with_facts(Document.normalize(archive_twin_document), font, archive_twin_options.theme, layout_page_size(A4), standard_font_descriptor, facts, pipeline_limits(Pdf.Options.{ fonts: test_fonts })) {
		Ok(pipeline) => KernelFacadePipeline.Plan.output(pipeline)
		Err(_) => {
			crash "archive twin pipeline failed"
		}
	}
}

ArchiveTwinOutcome : [Accepted, Rejected(KernelPdfA4.Requirement)]

## Validate one white-box store mutation of the claimed twin plan.
archive_twin_lowered : (KernelObject.Store -> KernelObject.Store) -> ArchiveTwinOutcome
archive_twin_lowered = |mutate| {
	plan = KernelFacadeOutput.Plan.structure(archive_twin_pipeline)
	store = mutate(KernelSeal.Plan.store(KernelStructure.Plan.sealed(plan)))
	builder = KernelObject.init(archive_twin_store_limits)
	sealed = match KernelSeal.seal({ ..builder, store }) {
		Ok(value) => value
		Err(_) => {
			crash "archive twin mutation broke the sealed store shape"
		}
	}
	match KernelPdfA4.validate_lowered(StaticPdfA4Claim, { packet: archive_twin_packet("Archive twins"), root: KernelStructure.Plan.root(plan), sealed }) {
		Ok(_) => Accepted
		Err(found) => Rejected(found.requirement)
	}
}

archive_twin_store_limits : KernelObject.Limits
archive_twin_store_limits = {
	max_array_items: 10000000,
	max_byte_string_bytes: 100000000,
	max_byte_strings: 10000000,
	max_dictionary_entries: 10000000,
	max_direct_depth: 64,
	max_name_bytes: 10000000,
	max_names: 10000000,
	max_objects: 10000000,
	max_payload_bytes: 1000000000,
	max_payloads: 10000000,
	max_streams: 10000000,
	max_text_string_bytes: 100000000,
	max_text_strings: 10000000,
	max_values: 10000000,
}

## Replace the spelling of the first interned name equal to `from`.
archive_twin_rename : Str, Str -> (KernelObject.Store -> KernelObject.Store)
archive_twin_rename = |from, to| |store| {
	var $names = store.names
	var $index = 0
	var $done = False
	while !$done and $index < $names.len() {
		if KernelLex.Name.bytes(twin_at($names, $index)) == Str.to_utf8(from) {
			replacement = match KernelLex.Name.from_bytes(Str.to_utf8(to)) {
				Ok(name) => name
				Err(_) => {
					crash "archive twin replacement name is invalid"
				}
			}
			$names = match $names.set($index, replacement) {
				Ok(updated) => updated
				Err(_) => $names
			}
			$done = True
		}
		$index = $index + 1
	}
	{ ..store, names: $names }
}

## Rewrite the value of every dictionary entry keyed `key`.
archive_twin_rewrite : Str, KernelObject.Value -> (KernelObject.Store -> KernelObject.Store)
archive_twin_rewrite = |key, value| |store| {
	var $values = store.values
	var $entry = 0
	while $entry < store.dictionary_entries.len() {
		entry = twin_at(store.dictionary_entries, $entry)
		if KernelLex.Name.bytes(twin_at(store.names, KernelObject.NameId.index(entry.key))) == Str.to_utf8(key) {
			$values = match $values.set(KernelObject.ValueId.index(entry.value), value) {
				Ok(updated) => updated
				Err(_) => $values
			}
		}
		$entry = $entry + 1
	}
	{ ..store, values: $values }
}

# The unmutated claimed plan is eligible.
accessible_twin_lowered : KernelStructure.Plan, (KernelObject.Store -> KernelObject.Store) -> Try({}, KernelPdfUa2.Violation)
accessible_twin_lowered = |plan, mutate| {
	store = mutate(KernelSeal.Plan.store(KernelStructure.Plan.sealed(plan)))
	builder = KernelObject.init(archive_twin_store_limits)
	sealed = KernelSeal.seal({ ..builder, store }) ?? crash "accessibility twin broke the sealed store shape"
	KernelPdfUa2.validate_lowered(sealed, KernelStructure.Plan.root(plan))
}

## The lowered checks discriminate atomic mutations from the same accepted
## public accessibility plan, independently of archive validation.
expect {
	Pdf.Prepared.(plan) = Pdf.prepare(archive_twin_document, { fonts: test_fonts, profile: AccessibleArchive })?
	violates = |change, wanted| match accessible_twin_lowered(plan, change) {
		Err({ requirement, .. }) => requirement == wanted
		Ok(_) => False
	}
	accessible_twin_lowered(plan, |store| store) == Ok({})
		and violates(archive_twin_rewrite("Marked", Boolean(False)), Marked)
		and violates(archive_twin_rename("StructTreeRoot", "DisabledStructTreeRoot"), StructureRoot)
		and violates(archive_twin_rename("Lang", "DisabledLang"), DocumentLanguage)
		and violates(archive_twin_rewrite("DisplayDocTitle", Boolean(False)), DisplayTitle)
		and violates(archive_twin_rename("Tabs", "DisabledTabs"), PageTabs)
}

## The unmodified archive passes every lowered-plan check.
expect archive_twin_lowered(|store| store) == Accepted

## Annotation flags: a hidden or unprintable link is rejected.
expect archive_twin_lowered(archive_twin_rewrite("F", Integer(0))) == Rejected(AnnotationFlags)

## Reject a hidden link even when its Print flag is set.
expect archive_twin_lowered(archive_twin_rewrite("F", Integer(6))) == Rejected(AnnotationFlags)

## Reject a link that cannot be viewed on screen.
expect archive_twin_lowered(archive_twin_rewrite("F", Integer(4 + 32))) == Rejected(AnnotationFlags)

## Actions: a non-whitelisted action type, and a URI action retyped as a
## non-link annotation.
expect archive_twin_lowered(archive_twin_rename("URI", "Launch")) == Rejected(Actions)

## Reject a widget substituted for a link annotation.
expect archive_twin_lowered(archive_twin_rename("Link", "Widget")) == Rejected(AnnotationTypes)

## Images: interpolation, an unsupported bit depth, and OPI data.
expect archive_twin_lowered(archive_twin_rewrite("BitsPerComponent", Integer(3))) == Rejected(ImageDictionary)

## Require the image bit depth in the lowered dictionary.
expect archive_twin_lowered(archive_twin_rename("BitsPerComponent", "Interpolate")) == Rejected(ImageDictionary)

## Reject an OPI entry in the image dictionary.
expect archive_twin_lowered(archive_twin_rename("Width", "OPI")) == Rejected(ImageDictionary)

## Fonts: a simple font subtype, a non-FontFile2 program, and a CIDFont
## without CIDToGIDMap.
expect archive_twin_lowered(archive_twin_rename("Type0", "TrueType")) == Rejected(FontDictionary)

## Require the correct embedded font stream type.
expect archive_twin_lowered(archive_twin_rename("FontFile2", "FontFile3")) == Rejected(FontEmbedding)

## Require the CID-to-glyph mapping for a composite font.
expect archive_twin_lowered(archive_twin_rename("CIDToGIDMap", "CIDToGIDMapz")) == Rejected(CompositeFont)

## Package exclusions reachable as keys anywhere in the plan.
expect archive_twin_lowered(archive_twin_rename("Lang", "JS")) == Rejected(Actions)

## Reject undeclared optional content in the archive.
expect archive_twin_lowered(archive_twin_rename("Lang", "OC")) == Rejected(OptionalContent)

## Reject associated files in a profile without attachments.
expect archive_twin_lowered(archive_twin_rename("Lang", "AF")) == Rejected(EmbeddedFiles)

## Reject page presentation steps in the archive.
expect archive_twin_lowered(archive_twin_rename("Lang", "PresSteps")) == Rejected(Presentations)

## Reject a prohibited transfer function.
expect archive_twin_lowered(archive_twin_rename("Lang", "TR")) == Rejected(GraphicsState)

## Reject a document that requires viewer rendering.
expect archive_twin_lowered(archive_twin_rename("Lang", "NeedsRendering")) == Rejected(InteractiveForms)

## A stream /Ref is excluded. Structure relationship /Ref belongs to an
## ordinary StructElem dictionary and is covered by the TOCI fixtures.
expect archive_twin_lowered(archive_twin_rename("Width", "Ref")) == Rejected(ReferenceXObject)

## Stream dictionaries must not reference external file data.
expect archive_twin_lowered(archive_twin_rename("Length1", "FFilter")) == Rejected(StreamExternal)

## Profile-stage twins over the prepared text facts of the same plan.
expect {
	facts = KernelFacadeOutput.Plan.text_facts(archive_twin_pipeline)
	clean = KernelPdfA4.validate_text(StaticPdfA4Claim, facts)
	bom = KernelPdfA4.validate_text(StaticPdfA4Claim, { ..facts, mappings: facts.mappings.append([{ cid: 1, scalars: [0xFEFF] }]) })
	private = KernelPdfA4.validate_text(StaticPdfA4Claim, { ..facts, actual_text: PrivateUseInRun(0) })
	clean.is_ok()
		and bom == Err({ position: facts.mappings.map(|font| font.len()).sum(), requirement: ToUnicodeValues })
		and private == Err({ position: 0, requirement: ActualTextPrivateUse })
}

twin_at : List(a), U64 -> a
twin_at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => {
		crash "archive twin index escaped"
	}
}

## Public containers lower to nested PDF 2.0 grouping elements in authored
## order, and every tagged facade document asks readers to display its
## metadata title.
expect {
	document = Pdf.document({
		contents: [
			Pdf.title("Grouped"),
			Pdf.part([Pdf.section([Pdf.heading(1, "One"), Pdf.division([Pdf.paragraph("Inside")])])]),
		],
		language: "en-AU",
		title: "Grouped",
	})

	## Inspect the object bodies the object streams carry.
	bytes = KernelEmit.object_text(build_plan(document, Pdf.Options.{ fonts: test_fonts })?)?
	text = Str.from_utf8_lossy(bytes)

	text.contains("/S /Part ") and text.contains("/S /Sect ") and text.contains("/S /Div ") and text.contains("/S /H1 ") and text.contains("/ViewerPreferences << /DisplayDocTitle true >>")
}

## Container depth and emptiness reject with stable feature codes and the
## compact authored path of the offending container; no bytes are emitted.
expect {
	var $block = Pdf.paragraph("Leaf")
	var $depth = 0
	while $depth < 17 {
		$block = Pdf.section([$block])
		$depth = $depth + 1
	}
	deep = Pdf.document({ contents: [Pdf.title("Deep"), $block], language: "en-AU", title: "Deep" })
	empty = Pdf.document({ contents: [Pdf.paragraph("Lead"), Pdf.section([Pdf.paragraph("Kept"), Pdf.division([])])], language: "en-AU", title: "Empty" })
	deep_rejected = match Pdf.to_bytes(deep, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, details: [path], feature: Feature(code), stage: AuthoringValidation, .. }], .. })) => code == "semantics.container_depth" and path == "contents[1]${Str.repeat(".contents[0]", 16)}"
		_ => False
	}
	empty_rejected = match Pdf.to_bytes(empty, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: [path], feature: Feature(code), .. }], .. })) => code == "semantics.empty_container" and path == "contents[1].contents[1]"
		_ => False
	}
	deep_rejected and empty_rejected and Pdf.prepare(deep, { fonts: test_fonts, profile: Standard, budgets: { max_container_depth: 17 } }).is_ok()
}

## Each authored limit accepts its exact boundary and rejects one below it.
expect {
	doc = |block| Pdf.document({ contents: [block], language: "en-AU", title: "Shallow authored depth" })
	container = doc(Pdf.division([Pdf.paragraph("Body")]))
	inline = doc(Pdf.rich_paragraph([Pdf.strong([Pdf.text("Body")])]))
	list = doc(Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("Item")])]))
	rejects = |styled, budgets, feature| match Pdf.to_chunks_with(styled, { fonts: test_fonts, profile: Standard, budgets }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature(actual), message, .. }], .. })) => actual == feature and message.contains("at most 0")
		_ => False
	}
	rejects(container, Pdf.Budgets.{ max_container_depth: 0 }, "semantics.container_depth")
		and rejects(inline, Pdf.Budgets.{ max_inline_depth: 0 }, "semantics.inline_depth")
		and rejects(list, Pdf.Budgets.{ max_list_depth: 0 }, "semantics.list_depth")
		and Pdf.prepare(container, { fonts: test_fonts, profile: Standard, budgets: { max_container_depth: 1 } }).is_ok()
		and Pdf.prepare(inline, { fonts: test_fonts, profile: Standard, budgets: { max_inline_depth: 1 } }).is_ok()
		and Pdf.prepare(list, { fonts: test_fonts, profile: Standard, budgets: { max_list_depth: 1 } }).is_ok()
}

## Override inline and list depth limits independently.
expect {
	var $inline = Pdf.text("Deep style")
	var $list = Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("Item")])])
	var $depth = 0
	while $depth < 9 {
		$inline = Pdf.strong([$inline])
		if $depth < 4 {
			$list = Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("Item"), $list])])
		}
		$depth = $depth + 1
	}
	inline = Pdf.document({ contents: [Pdf.rich_paragraph([$inline])], language: "en-AU", title: "Deep inline" })
	list = Pdf.document({ contents: [$list], language: "en-AU", title: "Deep list" })
	rejects = |authored, feature| match Pdf.to_chunks_with(authored, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature(actual), .. }], .. })) => actual == feature
		_ => False
	}
	rejects(inline, "semantics.inline_depth")
		and rejects(list, "semantics.list_depth")
		and Pdf.prepare(inline, { fonts: test_fonts, profile: Standard, budgets: { max_inline_depth: 9 } }).is_ok()
		and Pdf.prepare(list, { fonts: test_fonts, profile: Standard, budgets: { max_list_depth: 5 } }).is_ok()
}

## Count the document root, 48 Div nodes, and the paragraph. Report
## preparation must also reach the final graph with the selected limit.
expect {
	var $block = Pdf.paragraph("Body")
	var $depth = 0
	while $depth < 48 {
		$block = Pdf.division([$block])
		$depth = $depth + 1
	}
	deep = Pdf.document({ contents: [$block], language: "en-AU", title: "Semantic tree depth" })
	shallow = Pdf.document({ contents: [Pdf.paragraph("Body")], language: "en-AU", title: "Shallow semantic depth" })
	rejects : Document, Pdf.Budgets, U64 -> Bool
	rejects = |authored, budgets, attempted| match Pdf.to_chunks_with(authored, { fonts: test_fonts, profile: Standard, budgets }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("pipeline.semantics.text_semantics.semantic.limit_exceeded"), message, .. }], .. })) =>
			message.contains("SemanticDepth") and message.contains("attempted: ${attempted.to_str()}") and message.contains("limit: ${budgets.max_semantic_depth.to_str()}")
		_ => False
	}
	at_bound = Pdf.Options.{ fonts: test_fonts, profile: Standard, budgets: { max_container_depth: 48, max_semantic_depth: 50 } }
	rejects(shallow, Pdf.Budgets.{ max_semantic_depth: 1 }, 2)
		and Pdf.prepare(shallow, { fonts: test_fonts, profile: Standard, budgets: { max_semantic_depth: 2 } }).is_ok()
		and rejects(deep, Pdf.Budgets.{ max_container_depth: 48 }, 49)
		and rejects(deep, Pdf.Budgets.{ max_container_depth: 48, max_semantic_depth: 49 }, 50)
		and Pdf.prepare_with_report(deep, Pdf.ReportProps.{ options: at_bound }).is_ok()
}

## Rich paragraphs lower each inline to its PDF 2.0 role inside one `P`,
## with `/Lang` on language spans and `/E` on expansions, and an inline link
## gains a link annotation owned by its `Link` element.
expect {
	document = Pdf.document({
		contents: [
			Pdf.section([
				Pdf.rich_paragraph([
					Pdf.text("Revenue rose "),
					Pdf.strong([Pdf.text("5.0%")]),
					Pdf.text(" under "),
					Pdf.expansion({ text: "GST", expanded: "Goods and Services Tax" }),
					Pdf.text(" at "),
					Pdf.in_language("fr", [Pdf.text("Atelier Beaulieu")]),
					Pdf.text("; see "),
					Pdf.inline_link([Pdf.emphasis([Pdf.text("the report")])], "https://example.org/report"),
					Pdf.text(" and "),
					Pdf.code("WMS-7"),
					Pdf.text(" in "),
					Pdf.quote([Pdf.text("“quotes”")]),
					Pdf.text("."),
				]),
			]),
		],
		language: "en-AU",
		title: "Rich",
	})

	## Inspect the object bodies the object streams carry.
	bytes = KernelEmit.object_text(build_plan(document, Pdf.Options.{ fonts: test_fonts })?)?
	text = Str.from_utf8_lossy(bytes)

	text.contains("/S /Sect ") and text.contains("/S /Strong ") and text.contains("/S /Em ") and text.contains("/S /Code ") and text.contains("/S /Quote ") and text.contains("/S /Link ") and text.contains("/Lang (fr)") and text.contains("/E (") and text.contains("/Subtype /Link")
}

## Inline rejections carry a stable dotted code and the inline's authored
## path below its paragraph; no bytes are emitted.
expect {
	nested = Pdf.document({
		contents: [Pdf.paragraph("Lead"), Pdf.section([Pdf.rich_paragraph([Pdf.inline_link([Pdf.text("a "), Pdf.inline_link([Pdf.text("b")], "https://example.org")], "https://example.org")])])],
		language: "en-AU",
		title: "Nested link",
	})
	empty = Pdf.document({ contents: [Pdf.rich_paragraph([Pdf.text("Lead "), Pdf.strong([])])], language: "en-AU", title: "Empty inline" })
	nested_rejected = match Pdf.to_bytes(nested, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: [path], feature: Feature(feature), .. }], .. })) => feature == "semantics.nested_link" and path == "contents[1].contents[0].inlines[0].inlines[1]"
		_ => False
	}
	empty_rejected = match Pdf.to_bytes(empty, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: [path], feature: Feature(feature), .. }], .. })) => feature == "semantics.inline_empty" and path == "contents[0].inlines[1]"
		_ => False
	}
	nested_rejected and empty_rejected
}

## Lists lower to `L > LI > (Lbl, LBody)` with a typed `ListNumbering` on
## every `L`, including the legacy plain-text bullets; items hold paragraphs,
## rich paragraphs, and nested lists; an explicit line break splits a rich
## paragraph's lines without a painted glyph.
expect {
	item = |text| Pdf.list_item([Pdf.paragraph(text)])
	document = Pdf.document({
		contents: [
			Pdf.bullets(["Legacy"]),
			Pdf.numbered_list(
				{ start: 1, style: LowerRoman },
				[
					Pdf.list_item([Pdf.rich_paragraph([Pdf.text("First"), Pdf.line_break, Pdf.strong([Pdf.text("second line")])]), Pdf.bullet_list([item("Nested")])]),
					item("Two"),
				],
			),
			Pdf.keep_with_next(Required, Pdf.paragraph("Kept")),
			Pdf.keep_together([Pdf.paragraph("A"), Pdf.spacer(Layout.Unit.points(12)), Pdf.paragraph("B")]),
			Pdf.page_break,
			Pdf.paragraph("Next page"),
		],
		language: "en-AU",
		title: "Lists",
	})

	## Inspect the object bodies the object streams carry.
	bytes = KernelEmit.object_text(build_plan(document, Pdf.Options.{ fonts: test_fonts })?)?
	text = Str.from_utf8_lossy(bytes)

	text.contains("/A << /ListNumbering /Disc /O /List >>") and text.contains("/A << /ListNumbering /LowerRoman /O /List >>") and text.contains("/S /LBody ") and text.contains("/Count 2")
}

## List, break, and keep rejections carry stable codes and authored paths.
expect {
	check = |contents, expected_feature, expected_path| match Pdf.to_bytes(Pdf.document({ contents, language: "en-AU", title: "Rejected" }), test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ details: [path, ..], feature: Feature(feature), .. }], .. })) => feature == expected_feature and path == expected_path
		_ => False
	}
	check([Pdf.paragraph("Lead"), Pdf.bullet_list([Pdf.list_item([])])], "semantics.list_item_empty", "contents[1].items[0]")
		and check([Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("One"), Pdf.heading(2, "Nope")])])], "semantics.list_item_content", "contents[0].items[0].contents[1]")
		and check([Pdf.paragraph("A"), Pdf.page_break, Pdf.page_break, Pdf.paragraph("B")], "layout.page_break_position", "contents[2]")
		and check([Pdf.paragraph("A"), Pdf.keep_together([Pdf.paragraph("B"), Pdf.page_break, Pdf.paragraph("C")])], "layout.keep_conflict", "contents[1].contents[1]")
		and check([Pdf.rich_paragraph([Pdf.text("A"), Pdf.line_break])], "semantics.line_break_position", "contents[0].inlines[1]")
		and check([Pdf.keep_with_next(Required, Pdf.paragraph("A")), Pdf.page_break, Pdf.paragraph("B")], "layout.keep_conflict", "contents[0]")
		and check([Pdf.numbered_list({ start: 0, style: UpperAlpha }, [Pdf.list_item([Pdf.paragraph("A")])])], "semantics.list_numbering", "contents[0]")
}

## A public table lowers `Table > THead/TBody > TR > TH/TD` with typed
## `Scope`, `ColSpan`, identifiers, and `Headers`, and a table continued on
## a second page repaints its header row as a pagination artifact.
expect {
	row = |code| Pdf.row([Pdf.header_cell(Row, [Pdf.text(code)]), Pdf.cell([Pdf.text("Standing desk frame, twin motor")]), Pdf.cell([Pdf.text("2,756.00")])])
	document = Pdf.document({
		contents: [
			Pdf.table({
				body_rows: List.repeat(row("HF-DSK-140"), 60),
				caption: Pdf.caption("Items"),
				columns: [{ align: Start, width: Content }, { align: Start, width: Share(1) }, { align: End, width: Fixed(Layout.Unit.points(80)) }],
				footer_rows: [Pdf.row([Pdf.header_cell(Row, [Pdf.text("Total")]).spanning(2), Pdf.cell([Pdf.text("165,360.00")])])],
				header_rows: [Pdf.row([Pdf.header_cell(Column, [Pdf.text("Code")]), Pdf.header_cell(Column, [Pdf.text("Description")]), Pdf.header_cell(Column, [Pdf.text("Amount")])])],
				row_split: KeepRows,
			}),
		],
		language: "en-AU",
		title: "Table",
	})
	bytes = KernelEmit.object_text(build_plan(document, Pdf.Options.{ fonts: test_fonts })?)?
	contains = |needle| {
		pattern = Str.to_utf8(needle)
		var $index = 0
		var $found = False
		while !$found and $index + pattern.len() <= bytes.len() {
			$found = bytes.sublist({ start: $index, len: pattern.len() }) == pattern
			$index = $index + 1
		}
		$found
	}

	contains("/S /THead") and contains("/S /TFoot") and contains("/ColSpan 2") and contains("/Scope /Column") and contains("/Headers [(c000002) (c000004)]") and contains("/IDTree")
}

## Report an oversized table width even beyond the signed point range.
expect {
	column = { align: Start, width: Fixed(Layout.Unit.from_raw(I64.highest)) }
	header = Pdf.header_cell(Column, [Pdf.text("Group")]).spanning(3)
	data = Pdf.cell([Pdf.text("Detail")]).spanning(3)
	table = Pdf.table({ body_rows: [Pdf.row([data])], caption: Pdf.no_caption, columns: [column, column, column], header_rows: [Pdf.row([header])] })
	doc = Pdf.document({ contents: [table], language: "en-AU", title: "Wide fixed columns" })
	match Pdf.to_chunks(doc, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, details: ["contents[0]"], feature: Feature("layout.table_width"), message, .. }], .. })) => message.contains("need 27670116110564327.421 pt")
		_ => False
	}
}

## Charge row spans against the table grid work limit.
expect {
	column = { align: Start, width: Share(1) }
	header = Pdf.row([Pdf.header_cell(Column, [Pdf.text("Group")]), Pdf.header_cell(Column, [Pdf.text("Detail")])])
	detail = Pdf.cell([Pdf.text("Value")])
	table = Pdf.table({
		body_rows: [Pdf.row([Pdf.header_cell(Row, [Pdf.text("Farm")]).row_spanning(2), detail]), Pdf.row([detail])],
		caption: Pdf.no_caption,
		columns: [column, column],
		header_rows: [header],
	})
	doc = Pdf.document({ contents: [table], language: "en-AU", title: "Spanning grid budget" })
	rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, budgets: { max_table_grid_work: 11 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, details: ["contents[0]"], feature: Feature("table.grid_limit"), message, .. }], .. })) => message.contains("more than 11 occupied tracks and row tiles")
		_ => False
	}
	rejected and Pdf.to_bytes_with(doc, { fonts: test_fonts, budgets: { max_table_grid_work: 12 } })? == Pdf.to_bytes(doc, test_fonts)?
}

## Layered headers use table-local names, resolve to byte IDs in the
## authored order, and leave other cells on the scope-derived path.
expect {
	header = |name, props| Pdf.header_cell_with([Pdf.text(name)], { scope: Column, layout: props })
	columns = [{ align: End, width: Share(1) }, { align: End, width: Share(1) }]
	header_rows = [
		Pdf.row([header("Revenue (AUD thousands)", { column_span: 2, key: Named("revenue") })]),
		Pdf.row([header("Prior", { key: Named("prior"), headers: Explicit(["revenue"]) }), header("Current", { key: Named("current") })]),
	]
	body_rows = [
		Pdf.row([Pdf.cell_with([Pdf.text("100")], { headers: Explicit(["prior", "revenue"]) }), Pdf.cell([Pdf.text("104")])]),
	]
	document = Pdf.document({
		contents: [Pdf.table({ caption: Pdf.no_caption, columns, header_rows, body_rows })],
		language: "en-AU",
		title: "Revenue",
	})
	body = Str.from_utf8_lossy(KernelEmit.object_text(build_plan(document, Pdf.Options.{ fonts: test_fonts })?)?)
	body.contains("/Headers [(c000001)] /O /Table /Scope /Column >> /ID (c000002)")
		and body.contains("/Headers [(c000002) (c000001)]")
		and body.contains("/Headers [(c000001) (c000003)]")
		and body.contains("/IDTree")
		and !body.contains("(revenue)")
}

## Rejection is transactional and identifies the cell with a bad key or
## association. A preceding table's declarations cannot satisfy a lookup.
expect {
	text = [Pdf.text("Value")]
	named_header = |key| Pdf.header_cell_with(text, { scope: Column, layout: { key: Named(key) } })
	named_data = |key| Pdf.cell_with(text, { key: Named(key) })
	explicit = |keys| Pdf.cell_with(text, { headers: Explicit(keys) })
	explicit_header = |keys| Pdf.header_cell_with(text, { scope: Column, layout: { headers: Explicit(keys) } })
	column = { align: End, width: Share(1) }
	table = |header_cells, body_cells| Pdf.table({ caption: Pdf.no_caption, columns: [column, column], header_rows: [Pdf.row(header_cells)], body_rows: [Pdf.row(body_cells)] })
	path = "contents[1].table.body_rows[0].cells[0]"
	head_path = "contents[1].table.header_rows[0].cells[0]"
	row_header = named_header("a")
	prior = table([named_header("other-table"), Pdf.header_cell(Column, text)], [Pdf.cell(text), Pdf.cell(text)])
	check = |header_cells, body_cells, feature, expected_path, reason| {
		document = Pdf.document({ contents: [prior, table(header_cells, body_cells)], language: "en-AU", title: "Header keys" })
		match Pdf.to_bytes(document, test_fonts) {
			Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: [actual_path], feature: Feature(actual_feature), message, .. }], .. })) =>
				actual_path == expected_path and actual_feature == feature and message.contains(reason)
			_ => False
		}
	}
	check([row_header, named_header("b")], [explicit(["other-table"]), Pdf.cell(text)], "table.header_targets", path, "no cell")
		and check([row_header, named_header("b")], [explicit(["value"]), named_data("value")], "table.header_targets", path, "data cell")
		and check([row_header, named_header("b")], [explicit(["a", "a"]), Pdf.cell(text)], "table.header_targets", path, "twice")
		and check([row_header, named_header("b")], [explicit([]), Pdf.cell(text)], "table.header_targets", path, "at least one")
		and check([row_header, named_header("b")], [explicit(["bad target"]), Pdf.cell(text)], "table.header_targets", path, "ASCII")
		and check([explicit_header(["later"]), named_header("later")], [Pdf.cell(text), Pdf.cell(text)], "table.header_targets", head_path, "earlier")
		and check([row_header, named_header("b")], [named_data("a"), Pdf.cell(text)], "table.cell_key", path, "same key")
		and check([named_header(""), named_header("b")], [Pdf.cell(text), Pdf.cell(text)], "table.cell_key", head_path, "ASCII")
}

## Authored keys and explicit targets share the table key budget. The
## generated byte identifiers make renaming a valid key byte-identical.
expect {
	build = |key, target| {
		header = Pdf.header_cell_with([Pdf.text("Amount")], { scope: Column, layout: { key: Named(key) } })
		cell = Pdf.cell_with([Pdf.text("128")], { headers: Explicit([target]) })
		table = Pdf.table({
			caption: Pdf.no_caption,
			columns: [{ align: End, width: Share(1) }],
			header_rows: [Pdf.row([header])],
			body_rows: [Pdf.row([cell])],
		})
		Pdf.document({ contents: [table], language: "en", title: "Table key budgets" })
	}
	key = Str.repeat("a", 65)
	at_default = Str.repeat("a", 64)
	declared = build(key, key)
	key_rejected = match Pdf.prepare(declared, { fonts: test_fonts }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("table.cell_key_limit"), details: ["contents[0].table.header_rows[0].cells[0]"], message, .. }], .. })) =>
			message.contains("65 UTF-8 bytes") and message.contains("limit is 64")
		_ => False
	}
	target_rejected = match Pdf.prepare(build("amount", key), { fonts: test_fonts }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("table.header_target_limit"), details: ["contents[0].table.body_rows[0].cells[0]"], .. }], .. })) => True
		_ => False
	}
	bad_grammar = match Pdf.prepare(build("amount", key.concat(" ")), { fonts: test_fonts, budgets: { max_table_key_bytes: 66 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, feature: Feature("table.header_targets"), .. }], .. })) => True
		_ => False
	}
	default_bytes = Pdf.to_bytes(build(at_default, at_default), test_fonts)?
	wider_bytes = Pdf.to_bytes_with(declared, { fonts: test_fonts, budgets: { max_table_key_bytes: 65 } })?
	key_rejected and target_rejected and bad_grammar and wider_bytes == default_bytes
}

## Table rejections are located: the row whose spans do not sum to the
## column count, and a cell that spans rows.
expect {
	columns = [{ align: Start, width: Content }, { align: Start, width: Share(1) }]
	header = Pdf.row([Pdf.header_cell(Column, [Pdf.text("A")]), Pdf.header_cell(Column, [Pdf.text("B")])])
	table = |rows| Pdf.document({ contents: [Pdf.table({ body_rows: rows, caption: Pdf.no_caption, columns, footer_rows: [], header_rows: [header], row_split: KeepRows })], language: "en-AU", title: "Table" })
	grid = match Pdf.to_bytes(table([Pdf.row([Pdf.cell([Pdf.text("x")])])]), test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: ["contents[0].table.body_rows[0]"], feature: Feature("table.grid_mismatch"), .. }], .. })) => True
		_ => False
	}
	spanned = match Pdf.to_bytes(table([Pdf.row([Pdf.cell([Pdf.text("x")]).row_spanning(2), Pdf.cell([Pdf.text("y")])])]), test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: ["contents[0].table.body_rows[0].cells[0]"], feature: Feature("table.span_extent"), .. }], .. })) => True
		_ => False
	}
	grid and spanned
}

## Competing rectangles reject overlaps and holes at their authored paths.
expect {
	header = |text| Pdf.header_cell(Column, [Pdf.text(text)])
	row_header = Pdf.header_cell(Row, [Pdf.text("Shared")]).row_spanning(2)
	data = Pdf.cell([Pdf.text("Value")])
	columns = List.repeat({ align: Start, width: Share(1) }, 3)
	heads = Pdf.row([header("Group"), header("Prior"), header("Current")])
	table = |header_rows, body_rows, row_split| Pdf.table({ body_rows, caption: Pdf.no_caption, columns, header_rows, row_split })
	check = |block, expected_feature, expected_path| {
		doc = Pdf.document({ contents: [block], language: "en-AU", title: "Grid negatives" })
		match Pdf.to_bytes(doc, test_fonts) {
			Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: [path], feature: Feature(feature), .. }], .. })) =>
				path == expected_path and feature == expected_feature
			_ => False
		}
	}
	check(table([heads], [Pdf.row([data, row_header, data]), Pdf.row([data.spanning(2)])], KeepRows), "table.span_extent", "contents[0].table.body_rows[1].cells[0]")
		and check(table([heads], [Pdf.row([row_header, data, data]), Pdf.row([data])], KeepRows), "table.grid_gap", "contents[0].table.body_rows[1]")
		and check(table([Pdf.row([header("Group").row_spanning(2), header("Prior"), header("Current")])], [Pdf.row([data, data, data])], KeepRows), "table.span_extent", "contents[0].table.header_rows[0].cells[0]")
		and check(table([heads], [Pdf.row([row_header, data, data]), Pdf.row([data, data])], SplitRows), "table.span_policy", "contents[0]")
}

## Each row fits on its own. The two body rows linked by a row span need a
## page large enough for the connected group and its repeated header.
expect {
	column = { align: Start, width: Share(1) }
	header = Pdf.row([Pdf.header_cell(Column, [Pdf.text("Group")]), Pdf.header_cell(Column, [Pdf.text("Detail")])])
	detail = Pdf.cell([Pdf.text("One"), Pdf.line_break, Pdf.text("Two"), Pdf.line_break, Pdf.text("Three")])
	table = Pdf.table({
		body_rows: [Pdf.row([Pdf.header_cell(Row, [Pdf.text("Farm")]).row_spanning(2), detail]), Pdf.row([detail])],
		caption: Pdf.no_caption,
		columns: [column, column],
		header_rows: [header],
	})
	doc = Pdf.document({ contents: [table], language: "en-AU", title: "Oversize span group" })
	options : Pdf.Options
	options = { fonts: test_fonts, page_size: Custom({ height: 110, width: 350 }), theme: { page_margin: { top: 20, bottom: 20, left: 20, right: 20 } } }
	match Pdf.to_bytes_with(doc, options) {
		Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, details: ["contents[0].table.body_rows[0]", "contents[0].table.body_rows[1]"], feature: Feature("layout.oversize_span_group"), .. }], .. })) => True
		_ => False
	}
}

## Report inspection consumes complete accepted figure facts. Dense figure
## identity is produced by normalization; pagination supplies one actual scale
## per figure. A mismatch is a package invariant failure, never an inferred
## unscaled figure or an omitted alternative-text obligation. This scalar-only
## pass allocates no storage and retains no earlier compiler plan.
validate_report_figures : Document.NormalizedAuthoring, [Facts(KernelFacadeReport.Facts), NoFacts] -> Try({}, Pdf.Error)
validate_report_figures = |normalized, collected| {
	scales = match collected {
		NoFacts => {
			if !normalized.blocks.is_empty() or !normalized.figures.is_empty() {
				return Err(report_figure_invariant("A nonempty document has no accepted preparation facts."))
			}
			return Ok({})
		}
		Facts(facts) => facts.layout.scales
	}
	if scales.len() != normalized.figures.len() {
		return Err(report_figure_invariant("Accepted figure scale count ${scales.len().to_str()} differs from authored figure count ${normalized.figures.len().to_str()}."))
	}
	var $figure = 0
	for block in normalized.blocks {
		match block.kind {
			Figure(index) => {
				if index != $figure or index >= normalized.figures.len() {
					return Err(report_figure_invariant("Figure block index ${index.to_str()} does not name the next authored figure ${$figure.to_str()}."))
				}
				$figure = $figure + 1
			}
			_ => {}
		}
	}
	if $figure != normalized.figures.len() {
		return Err(report_figure_invariant("Accepted figure block count ${$figure.to_str()} differs from authored figure count ${normalized.figures.len().to_str()}."))
	}
	Ok({})
}

report_figure_invariant : Str -> Pdf.Error
report_figure_invariant = |detail| InvalidDocument(located_batch(InternalInvariant, "pipeline.report.figure_facts", "${detail} This is a package defect; no preparation report is accepted.", ["Report.FigureFacts"]))

## Materialize the preparation report from its compact facts. The entry
## count is computed from scalar facts and checked against the budget
## before any path or text is materialized, so materialization work is
## bounded by the budget; the text bytes are checked once materialized.
## Exceeding either is `report.budget_exceeded`: an explicit error, never
## a report with fewer entries or obligations. Leaf paths are computed in
## one linear pass; each is shared by that leaf's entries.
build_report : Document.NormalizedAuthoring, [Facts(KernelFacadeReport.Facts), NoFacts], Pdf.ReportBudget, Pdf.Profile -> Try(Pdf.Report, Pdf.Error)
build_report = |normalized, collected, budget, profile| build_report_at(normalized, collected, budget, profile, FlowReportPaths, 0)

ReportPaths : [ColumnReportPaths, FlowReportPaths, FixedReportPaths({ pages : List(Document.FixedPagePlan), placement_blocks : List(Semantics.IndexRange) })]

build_report_at : Document.NormalizedAuthoring, [Facts(KernelFacadeReport.Facts), NoFacts], Pdf.ReportBudget, Pdf.Profile, ReportPaths, U64 -> Try(Pdf.Report, Pdf.Error)
build_report_at = |normalized, collected, budget, profile, path_source, attachment_count| {
	validate_report_figures(normalized, collected)?
	facts = match collected {
		Facts(value) => value
		NoFacts => { blocks: [], coverage: [], layout: { references: [], scope_pages: [], callouts: [], panels: [], relaxations: [], repeats: [], scales: [], source_fragments: [], splits: [] }, pages: [1] }
	}
	inline_counts = count_inline_entries(normalized)
	link_blocks = count_link_blocks(normalized)
	combined = is_accessible(profile)
	outline_review = combined and !normalized.outline.is_empty()
	annotation_review = combined and (link_blocks > 0 or inline_counts.links > 0 or !normalized.contents_entries.is_empty())
	profile_obligations = if (combined) accessible_document_obligations.len() else 0
	attachment_obligations = if (combined) attachment_count * 2 else attachment_count
	obligation_count = 2 + attachment_obligations + profile_obligations + (if (outline_review) 1 else 0) + (if (annotation_review) 1 else 0) + normalized.figures.len() + normalized.tables.len() + normalized.customs.len() + normalized.callouts.len() + link_blocks + inline_counts.links + inline_counts.languages + inline_counts.expansions
	alternative_count = normalized.figures.len() + inline_counts.languages + inline_counts.expansions
	outcome_count = facts.layout.references.len() + facts.layout.scope_pages.len() + facts.layout.callouts.len() + facts.layout.relaxations.len() + normalized.figures.len() + facts.layout.repeats.len() + facts.layout.splits.len() + facts.layout.panels.len() + facts.layout.source_fragments.len()
	entries = facts.pages.len() + normalized.blocks.len() + alternative_count + outcome_count + facts.coverage.len() + obligation_count
	if entries > budget.max_entries {
		return Err(report_budget_error("entries", entries, budget.max_entries))
	}
	paths = match path_source {
		FlowReportPaths => leaf_paths(normalized)
		FixedReportPaths(fixed) => fixed_report_paths(fixed.pages, fixed.placement_blocks, normalized.blocks.len())
		ColumnReportPaths => column_report_paths(normalized.blocks.len())
	}
	path_at = |block| match paths.get(block) {
		Ok(value) => value
		Err(OutOfBounds) => crash "report leaf path escaped"
	}
	var $pages = List.with_capacity(facts.pages.len())
	var $page = 0
	for fragments in facts.pages {
		$pages = $pages.append({ fragments, page: $page + 1 })
		$page = $page + 1
	}
	first_footnote = match normalized.footnotes.get(0) {
		Ok(note) => note.block
		Err(_) => U64.highest
	}
	var $blocks = List.with_capacity(normalized.blocks.len())
	var $cell = 0
	var $index = 0
	for record in normalized.blocks {
		span = match facts.blocks.get($index) {
			Ok(value) => value
			Err(OutOfBounds) => { first_page: U64.highest, fragments: 0, last_page: 0 }
		}
		is_cell = $cell < normalized.cells.len() and (
			match normalized.cells.get($cell) {
				Ok(cell) => cell.block == $index
				Err(OutOfBounds) => False
			}
		)
		role = if is_cell {
			kind = match normalized.cells.get($cell) {
				Ok(cell) => cell.kind
				Err(OutOfBounds) => DataCell
			}
			$cell = $cell + 1
			match kind {
				DataCell => "TD"
				HeaderCell(_) => "TH"
			}
		} else if $index >= first_footnote {
			"FENote"
		} else {
			leaf_role(normalized, record)
		}
		first = if (span.fragments == 0) 0 else span.first_page + 1
		last = if (span.fragments == 0) 0 else span.last_page + 1
		$blocks = $blocks.append({ first_page: first, fragments: span.fragments, last_page: last, path: path_at($index), role })
		$index = $index + 1
	}
	var $alternatives = List.with_capacity(alternative_count)
	var $outcomes = List.with_capacity(outcome_count)
	var $obligations = List.with_capacity(obligation_count)
	$obligations = $obligations.append({ obligation: ReadingOrderMeaningful, path: "document" })
	$obligations = $obligations.append({ obligation: LanguageAccurate, path: "document" })
	if combined {
		for obligation in accessible_document_obligations {
			$obligations = $obligations.append(obligation)
		}
	}
	if outline_review {
		$obligations = $obligations.append({ obligation: OutlineMeaningful, path: "outline" })
	}
	if annotation_review {
		$obligations = $obligations.append({ obligation: AnnotationOrderMeaningful, path: "document" })
	}

	var $attachment = 0
	while $attachment < attachment_count {
		path = attachment_path($attachment)
		$obligations = $obligations.append({ obligation: AttachmentPurposeMeaningful, path })
		if combined {
			$obligations = $obligations.append({ obligation: AttachmentSupplemental, path })
		}
		$attachment = $attachment + 1
	}

	## Figures, in figure order, with their alternative text, their fit
	## outcome, and their alternative-text obligation.
	$index = 0
	for record in normalized.blocks {
		match record.kind {
			Figure(figure_index) => match normalized.figures.get(figure_index) {
				Ok(figure) => {
					path = path_at($index)
					scale = match facts.layout.scales.get(figure_index) {
						Ok(value) => value
						Err(OutOfBounds) => return Err(report_figure_invariant("A validated figure scale is missing."))
					}
					fit = match figure.fit {
						ExactFit => Exact
						ScaleFit(_) => ScaleToFit
					}
					$alternatives = $alternatives.append({ kind: Alternative, path, text: figure.alternative })
					$outcomes = $outcomes.append(FigureScale({ fit, path, scale }))
					$obligations = $obligations.append({ obligation: AlternativeTextMeaningful, path })
				}
				Err(OutOfBounds) => return Err(report_figure_invariant("A validated authored figure is missing."))
			}
			Link(_) | InternalLink(_) => {
				$obligations = $obligations.append({ obligation: LinkPurposeMeaningful, path: path_at($index) })
			}
			RichParagraph(paragraph) => match normalized.rich_paragraphs.get(paragraph) {
				Ok(rich) => {
					inline_root = match path_source {
						FlowReportPaths => FlowInlineRoot
						FixedReportPaths(_) | ColumnReportPaths => FixedInlineRoot(path_at($index))
					}
					var $inline = rich.inlines
					while $inline < rich.inlines + rich.length {
						match normalized.inlines.get($inline) {
							Ok(inline) => match inline.kind {
								Link(_) | InternalLink(_) | Citation(_) => {
									$obligations = $obligations.append({ obligation: LinkPurposeMeaningful, path: inline_path_from(normalized, $index, AtInline($inline), inline_root) })
								}
								InLanguage(tag) => {
									path = inline_path_from(normalized, $index, AtInline($inline), inline_root)
									$alternatives = $alternatives.append({ kind: Language, path, text: tag })
									$obligations = $obligations.append({ obligation: LanguageAccurate, path })
								}
								Expansion(expanded) => {
									path = inline_path_from(normalized, $index, AtInline($inline), inline_root)
									$alternatives = $alternatives.append({ kind: Expansion, path, text: expanded })
									$obligations = $obligations.append({ obligation: ExpansionAccurate, path })
								}
								_ => {}
							}
							Err(OutOfBounds) => {}
						}
						$inline = $inline + 1
					}
				}
				Err(OutOfBounds) => {}
			}
			_ => {}
		}
		$index = $index + 1
	}

	# Tables and custom blocks, by their group paths.
	var $group = 0
	for group in normalized.groups {
		match group.kind {
			Table(_) => {
				$obligations = $obligations.append({ obligation: TableHeadersMeaningful, path: group_path(normalized.groups, $group) })
			}
			Custom(_) | Callout(_) => {
				$obligations = $obligations.append({ obligation: ReadingOrderMeaningful, path: group_path(normalized.groups, $group) })
			}
			_ => {}
		}
		$group = $group + 1
	}
	for resolved in facts.layout.references {
		reference = normalized.page_references.get(resolved.reference) ?? crash "reference report identity escaped"
		path = match Document.index_location(normalized, resolved.reference) {
			IndexLocation(target) => "${path_at(reference.block)}.destinations[${target.to_str()}]"
			NoIndexLocation => inline_path(normalized, reference.block, AtInline(reference.inline))
		}
		$outcomes = $outcomes.append(PageReferenceResolved({ path, destination: reference.spec.destination, page: resolved.physical_page, value: resolved.value }))
	}
	for context in facts.layout.scope_pages {
		scope = normalized.page_scopes.get(context.scope) ?? crash "scope report identity escaped"
		$outcomes = $outcomes.append(PageScopeApplied({ page: context.page + 1, path: group_path(normalized.groups, scope.group), part: if (context.opening) Opening else Continuation, running_label: scope.running_label }))
	}
	for fragment in facts.layout.callouts {
		callout_value = match normalized.callouts.get(fragment.container) {
			Ok(value) => value
			Err(_) => crash "validated callout report index"
		}
		$outcomes = $outcomes.append(CalloutFragmentPlaced({ page: fragment.page + 1, part: fragment.part, path: group_path(normalized.groups, callout_value.group), name: callout_value.name, rect: fragment.rect }))
	}
	for fragment in facts.layout.source_fragments {
		$outcomes = $outcomes.append(SourceFragmentPlaced({ page: fragment.page + 1, part: fragment.part, path: group_path(normalized.groups, source_at(normalized.sources, fragment.source).group), rect: fragment.rect, visual_lines: { count: fragment.lines.length(), first: fragment.lines.start() + 1 } }))
	}
	for relaxation in facts.layout.relaxations {
		path = match relaxation.unit {
			LeafUnit(block) => path_at(block)
			SourceUnit(source) => group_path(normalized.groups, source_at(normalized.sources, source).group)
			RowUnit(group) => group_path(normalized.groups, group)
		}
		$outcomes = $outcomes.append(PreferenceRelaxed({ page: relaxation.page + 1, path, preference: relaxation.rank }))
	}
	for repeat in facts.layout.repeats {
		$outcomes = $outcomes.append(RepeatedHeader({ page: repeat.page + 1, path: group_path(normalized.groups, repeat.group), rows: repeat.rows }))
	}
	for split in facts.layout.splits {
		$outcomes = $outcomes.append(RowContinued({ page: split.page + 1, path: group_path(normalized.groups, split.group) }))
	}
	for panel in facts.layout.panels {
		match normalized.customs.get(panel.custom) {
			Ok(custom) => {
				$outcomes = $outcomes.append(CustomBlockPlaced({ height: custom.height, name: custom.name, page: panel.page + 1, path: group_path(normalized.groups, custom.group) }))
			}
			Err(OutOfBounds) => {}
		}
	}
	var $coverage = List.with_capacity(facts.coverage.len())
	for covered in facts.coverage {
		$coverage = $coverage.append({ font: covered.font, path: path_at(covered.block), scalars: covered.scalars, script: covered.script })
	}
	report = {
		facts: {
			alternatives: $alternatives,
			blocks: $blocks,
			coverage: $coverage,
			language: normalized.language,
			outcomes: $outcomes,
			pages: $pages,
			title: normalized.metadata_title,
		},
		obligations: $obligations,
	}
	text_bytes = report_text_bytes(report)
	if text_bytes > budget.max_text_bytes {
		return Err(report_budget_error("text bytes", text_bytes, budget.max_text_bytes))
	}
	Ok(report)
}

accessible_document_obligations : List(Pdf.ReportObligation)
accessible_document_obligations = [
	{ obligation: DocumentTitleAccurate, path: "title" },
	{ obligation: StructureMeaningful, path: "document" },
	{ obligation: ArtifactClassificationMeaningful, path: "document" },
	{ obligation: PageLabelsAccurate, path: "document" },
	{ obligation: TextEquivalentAccurate, path: "document" },
	{ obligation: FontEmbeddingRightsConfirmed, path: "document" },
]

report_budget_error : Str, U64, U64 -> Pdf.Error
report_budget_error = |dimension, required, limit| InvalidDocument(located_batch(BudgetExceeded, "report.budget_exceeded", "The preparation report needs ${required.to_str()} ${dimension} but its budget allows ${limit.to_str()}; no report entry or obligation is omitted to fit, so no report and no prepared document are returned.", []))

## The bytes of every materialized path and text in a report.
report_text_bytes : Pdf.Report -> U64
report_text_bytes = |report| {
	facts = report.facts
	var $bytes = facts.title.count_utf8_bytes() + facts.language.count_utf8_bytes()
	for block in facts.blocks {
		$bytes = $bytes + block.path.count_utf8_bytes() + block.role.count_utf8_bytes()
	}
	for alternative in facts.alternatives {
		$bytes = $bytes + alternative.path.count_utf8_bytes() + alternative.text.count_utf8_bytes()
	}
	for outcome in facts.outcomes {
		$bytes = $bytes + match outcome {
			PageReferenceResolved({ path, destination, page: _, value }) => path.count_utf8_bytes() + destination.count_utf8_bytes() + value.count_utf8_bytes()
			PageScopeApplied({ page: _, path, part: _, running_label }) => path.count_utf8_bytes() + running_label.count_utf8_bytes()
			CalloutFragmentPlaced({ page: _, part: _, path, name, rect: _ }) => path.count_utf8_bytes() + name.count_utf8_bytes()
			CustomBlockPlaced({ height: _, name, page: _, path }) => path.count_utf8_bytes() + name.count_utf8_bytes()
			FigureScale({ fit: _, path, scale: _ }) => path.count_utf8_bytes()
			PreferenceRelaxed({ page: _, path, preference: _ }) => path.count_utf8_bytes()
			RepeatedHeader({ page: _, path, rows: _ }) => path.count_utf8_bytes()
			RowContinued({ page: _, path }) => path.count_utf8_bytes()
			SourceFragmentPlaced({ page: _, part: _, path, rect: _, visual_lines: _ }) => path.count_utf8_bytes()
		}
	}
	for covered in facts.coverage {
		$bytes = $bytes + covered.path.count_utf8_bytes() + covered.script.count_utf8_bytes()
	}
	for obligation in report.obligations {
		$bytes = $bytes + obligation.path.count_utf8_bytes()
	}
	$bytes
}

## Inline links, nested languages, and expansions across rich paragraphs.
count_inline_entries : Document.NormalizedAuthoring -> { expansions : U64, languages : U64, links : U64 }
count_inline_entries = |normalized| {
	var $links = 0
	var $languages = 0
	var $expansions = 0
	for inline in normalized.inlines {
		match inline.kind {
			Link(_) | InternalLink(_) | Citation(_) => {
				$links = $links + 1
			}
			InLanguage(_) => {
				$languages = $languages + 1
			}
			Expansion(_) => {
				$expansions = $expansions + 1
			}
			_ => {}
		}
	}
	{ expansions: $expansions, languages: $languages, links: $links }
}

count_link_blocks : Document.NormalizedAuthoring -> U64
count_link_blocks = |normalized| {
	var $count = 0
	for record in normalized.blocks {
		match record.kind {
			Link(_) | InternalLink(_) => {
				$count = $count + 1
			}
			_ => {}
		}
	}
	$count
}

## The structure role of a leaf's own element (table cells are resolved
## from the cell arena by the caller).
leaf_role : Document.NormalizedAuthoring, Document.NormalizedBlock -> Str
leaf_role = |normalized, record| {
	paragraph_role = if record.parent == 0 {
		"P"
	} else {
		match normalized.groups.get(record.parent - 1) {
			Ok({ kind: Table(_), .. }) => "Caption"
			Ok({ kind: Container(FormContainer), .. }) => "Lbl"
			_ => "P"
		}
	}
	match record.kind {
		Bullet(_) => "LI"
		DestinationHeading({ level, name: _ }) => "H${level.to_str()}"
		DestinationParagraph(_) if record.parent > 0 => match normalized.groups.get(record.parent - 1) {
			Ok({ kind: Container(BibliographyItem), .. }) => "BibEntry"
			_ => "P"
		}
		DestinationParagraph(_) => "P"
		EmptyCell => "TD"
		Figure(_) => "Figure"
		SourceLine(_) | EmptySourceLine(_) => "Code"
		FigureCaption(_) => "Caption"
		Heading(level) => "H${level.to_str()}"
		InternalLink(_) | Link(_) => "Link"
		Paragraph => paragraph_role
		RichParagraph(_) => "P"
		Title => "Title"
	}
}

fixed_report_paths : List(Document.FixedPagePlan), List(Semantics.IndexRange), U64 -> List(Str)
fixed_report_paths = |pages, placement_blocks, blocks| {
	var $paths = List.with_capacity(blocks)
	var $page = 0
	for record in pages {
		var $placement = 0
		while $placement < record.placements.length() {
			$paths = $paths.append(fixed_placement_path($page, $placement))
			leaves = Document.NormalizedFixed.blocks_for(placement_blocks, record.placements.start() + $placement)
			if leaves.length() == 2 {
				$paths = $paths.append(fixed_leaf_path($page, $placement, True))
			}
			$placement = $placement + 1
		}
		$page = $page + 1
	}
	if $paths.len() != blocks {
		crash "fixed report paths do not cover the logical blocks"
	}
	$paths
}

## Every leaf's authored path in one pass, O(blocks + groups log groups +
## flow items + path lengths): the linear form of `leaf_path`. A plain
## leaf's position counts the earlier leaves (a legacy bullet list once)
## and the earlier sibling groups, page breaks, spacers, and decorations of
## its parent, taken from forward cursors over those items in block order.
leaf_paths : Document.NormalizedAuthoring -> List(Str)
leaf_paths = |normalized| {
	groups = normalized.groups
	slots = groups.len() + 1
	var $closed = []
	var $group_index = 0
	for group in groups {
		lead = match group.kind {
			LeadRegion => True
			_ => False
		}
		if !lead {
			$closed = $closed.append({ end: group.block_end, group: $group_index })
		}
		$group_index = $group_index + 1
	}
	ends = KernelSort.sort_with($closed, |left, right| if (left.end < right.end) Before else if (left.end > right.end) After else Same)
	var $siblings = List.repeat(0, slots)
	var $leaves = List.repeat(0, slots)
	var $lists = List.repeat(U64.highest, slots)
	var $group_cursor = 0
	var $break_cursor = 0
	var $spacer_cursor = 0
	var $decoration_cursor = 0
	var $paths = List.with_capacity(normalized.blocks.len())
	var $block = 0
	for record in normalized.blocks {
		while $group_cursor < ends.len() and at(ends, $group_cursor).end <= $block {
			group = at(groups, at(ends, $group_cursor).group)
			$siblings = set_at($siblings, group.parent, at($siblings, group.parent) + authored_group_width(group))
			$group_cursor = $group_cursor + 1
		}
		while $break_cursor < normalized.page_breaks.len() and at(normalized.page_breaks, $break_cursor).block <= $block {
			parent = at(normalized.page_breaks, $break_cursor).parent
			$siblings = set_at($siblings, parent, at($siblings, parent) + 1)
			$break_cursor = $break_cursor + 1
		}
		while $spacer_cursor < normalized.spacers.len() and at(normalized.spacers, $spacer_cursor).block <= $block {
			parent = at(normalized.spacers, $spacer_cursor).parent
			$siblings = set_at($siblings, parent, at($siblings, parent) + 1)
			$spacer_cursor = $spacer_cursor + 1
		}
		while $decoration_cursor < normalized.decorations.len() and at(normalized.decorations, $decoration_cursor).block <= $block {
			parent = at(normalized.decorations, $decoration_cursor).parent
			$siblings = set_at($siblings, parent, at($siblings, parent) + 1)
			$decoration_cursor = $decoration_cursor + 1
		}
		parent = record.parent
		figure_leaf = if parent == 0 {
			NotFigure
		} else {
			match group_record(groups, parent).kind {
				Source(_) => FigureLeaf
				FigureGroup(_) => match record.kind {
					FigureCaption(_) => CaptionLeaf
					_ => FigureLeaf
				}
				_ => NotFigure
			}
		}

		## Plain leaves count toward their parent's authored positions; a
		## legacy bullet list counts once.
		counted = match record.kind {
			Bullet({ item: _, list }) => if at($lists, parent) == list {
				False
			} else {
				$lists = set_at($lists, parent, list)
				True
			}
			_ => True
		}
		own = at($leaves, parent) + at($siblings, parent)
		position = match record.kind {
			RichParagraph(paragraph) => match normalized.rich_paragraphs.get(paragraph) {
				Ok(rich) => rich.position
				Err(OutOfBounds) => own
			}
			Bullet(_) => if (counted) own else own - 1
			_ => own
		}
		if counted {
			$leaves = set_at($leaves, parent, at($leaves, parent) + 1)
		}
		path = match figure_leaf {
			NotFigure => child_path(groups, parent, position)
			FigureLeaf => chain_path(groups, parent)
			CaptionLeaf => "${chain_path(groups, parent)}.caption"
		}
		$paths = $paths.append(path)
		$block = $block + 1
	}
	$paths
}

at : List(a), U64 -> a
at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => crash "report index escaped"
}

set_at : List(a), U64, a -> List(a)
set_at = |items, index, value| match items.set(index, value) {
	Ok(updated) => updated
	Err(OutOfBounds) => crash "report index escaped"
}

## The report's linear leaf paths equal the diagnostic `leaf_path` of every
## leaf across groups, lists, a legacy bullet list, a table, a captioned
## figure, flow items, and a custom block.
expect {
	mark = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 20, height: 20 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	panel = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 200, height: 60 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	doc = Pdf.document({
		contents: [
			Pdf.title("Paths"),
			Pdf.bullets(["One", "Two"]),
			Pdf.spacer(Layout.Unit.points(4)),
			Pdf.section([
				Pdf.paragraph("Lead"),
				Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("Item"), Pdf.bullet_list([Pdf.list_item([Pdf.paragraph("Nested")])])])]),
				Pdf.decoration({ drawing: mark }),
				Pdf.figure({ drawing: mark, alt: "A mark", caption: Pdf.caption("Figure 1.") }),
				Pdf.page_break,
				Pdf.rich_paragraph([Pdf.text("Rich")]),
				Pdf.custom_block({ contents: [Pdf.paragraph("Inside"), Pdf.paragraph("Also")], fragmentation: Unsplittable, inset: Layout.Unit.points(4), name: "Box", panel, size: { height: Layout.Unit.points(60), width: Layout.Unit.points(200) } }),
			]),
			Pdf.table({ body_rows: [Pdf.row([Pdf.header_cell(Row, [Pdf.text("A")]), Pdf.cell([Pdf.text("B")])])], caption: Pdf.caption("Table 1."), columns: [{ align: Start, width: Share(1) }, { align: Start, width: Share(1) }], footer_rows: [], header_rows: [], row_split: KeepRows }),
			Pdf.paragraph("Tail"),
		],
		language: "en-AU",
		title: "Paths",
	})
	normalized = Document.normalize(doc)
	var $index = 0
	var $expected = []
	while $index < normalized.blocks.len() {
		$expected = $expected.append(leaf_path(doc, $index))
		$index = $index + 1
	}
	leaf_paths(normalized) == $expected
}

## Facade diagnostics consume typed category and identity, with useful context.
expect {
	budget = stage_error(Output(Structure(TaggedObjects(Object(LimitExceeded({ attempted: 8196, dimension: NameBytes, limit: 8192 }))))))
	invariant = stage_error(Text(InvalidRun({ run: 4 })))
	valid_budget = match budget {
		InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("pipeline.output.structure.tagged_objects.object.limit_exceeded"), details: ["Output.Structure.TaggedObjects.Object.LimitExceeded"], .. }], .. }) => True
		_ => False
	}
	valid_invariant = match invariant {
		InvalidDocument({ diagnostics: [{ code: InternalInvariant, feature: Feature("pipeline.text.invalid_run"), details: ["Text.InvalidRun"], .. }], .. }) => True
		_ => False
	}
	valid_budget and valid_invariant
}

## Author-supplied bad image data retains its public authoring diagnostic.
expect {
	match image_error(InvalidDimensions({ height: 0, width: 1, resource: 0 })) {
		InvalidDocument({ diagnostics: [{ code: InvalidRelationship, feature: Feature("image.invalid"), details: ["InvalidDimensions"], .. }], .. }) => True
		_ => False
	}
}

## A heading level the document model does not have is located at the
## heading instead of an unlocated catch-all.
expect {
	document = Pdf.document({ contents: [Pdf.paragraph("Lead"), Pdf.heading(7, "Too deep")], language: "en-AU", title: "Levels" })
	match Pdf.to_bytes(document, test_fonts) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, details: ["contents[1]"], feature: Feature("semantics.heading_level"), .. }], .. })) => True
		_ => False
	}
}

## Furniture text shapes in the body face even when the body face is not
## the registry's first face.
expect {
	first = Font.Registry.empty.register_asset(RocFont.inter_regular, { provision: BuiltIn, scripts: ["Latn"] })?
	second = first.registry.register_asset(RocFont.inter_regular, { provision: BuiltIn, scripts: ["Latn"] })?
	options = Pdf.Options.{ theme: Theme.{ face: second.face }, fonts: Registered(second.registry) }
	footer = Pdf.region({ center: [], end: [Pdf.furniture_text([Pdf.text("Page "), Pdf.page_number(Decimal)])], height: Layout.Unit.points(16), start: [] })
	document = Pdf.document({
		contents: [Pdf.paragraph("Body")],
		language: "en-AU",
		title: "Second face",
		page_templates: Templates({ continuation: Pdf.page_template({ footer, gap: 12 }), first: Pdf.first_page_template({ footer, gap: 12 }) }),
	})
	match Pdf.to_bytes_with(document, options) {
		Ok(_) => True
		Err(_) => False
	}
}

## Profiles, page sizes, and chunk retention compare with `==`.
expect {
	letter : Pdf.PageSize
	letter = Letter
	custom : Pdf.PageSize
	custom = Custom({ height: Layout.Unit.points(300), width: Layout.Unit.points(200) })
	archive : Pdf.Profile
	archive = Archive
	owned : Pdf.ChunkRetention
	owned = OwnChunks
	letter != custom and custom == Custom({ height: Layout.Unit.points(300), width: Layout.Unit.points(200) }) and archive == Archive and owned != ShareUnchangedResources
}

## A failed document renders its diagnostics readably through Str.inspect.
expect {
	result = Pdf.to_bytes(Pdf.document({ contents: [Pdf.section([])], language: "en-AU", title: "Empty" }), test_fonts)
	match result {
		Err(error) => Str.inspect(error).starts_with("Pdf.Error.InvalidDocument (1 diagnostic):\n  semantics.empty_container at contents[0]: ")
		Ok(_) => False
	}
}

## Furniture resolution and final semantic attachment use the same public policy
## in both ordinary preparation and preparation with a report.
expect {
	doc = page_label_test_document(DecimalArabic, "P", 1, 60)
	items = match Pdf.prepare(doc, { fonts: test_fonts, artifact_text_budgets: { max_furniture_items: 1 } }) {
		Err(error) => Str.inspect(error) == Str.inspect(stage_error(Furniture(LimitExceeded({ attempted: 2, dimension: Items, limit: 1 }))))
		_ => False
	}
	resolved = match Pdf.prepare(doc, { fonts: test_fonts, artifact_text_budgets: { max_source_inputs: 0 } }) {
		Err(error) => Str.inspect(error) == Str.inspect(stage_error(Furniture(LimitExceeded({ attempted: 1, dimension: Inputs, limit: 0 }))))
		_ => False
	}
	pieces = match Pdf.prepare(doc, { fonts: test_fonts, artifact_text_budgets: { max_furniture_pieces: 0 } }) {
		Err(error) => Str.inspect(error) == Str.inspect(stage_error(Furniture(LimitExceeded({ attempted: 1, dimension: Pieces, limit: 0 }))))
		_ => False
	}
	options = Pdf.Options.{ fonts: test_fonts, artifact_text_budgets: { max_attached_sources: 1 } }
	attached = match Pdf.prepare_with_report(doc, Pdf.ReportProps.{ options }) {
		Err(error) => Str.inspect(error) == Str.inspect(stage_error(Fragments(TextSemantics(LimitExceeded({ attempted: 2, dimension: TextSources, limit: 1 })))))
		_ => False
	}
	exact = Pdf.to_bytes_with(doc, { fonts: test_fonts, artifact_text_budgets: { max_attached_sources: 2, max_attached_source_units: 6, max_page_label_bytes: 2, max_source_inputs: 1, max_furniture_pieces: 1 } })?
	items and resolved and pieces and attached and exact == Pdf.to_bytes(doc, test_fonts)?
}

## Report the configured page label limit before emitting bytes.
expect {
	doc = page_label_test_document(DecimalArabic, "P", 1, 60)
	match Pdf.to_chunks_with(doc, { fonts: test_fonts, artifact_text_budgets: { max_page_label_bytes: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("layout.page_label_text"), message, .. }], .. })) => message == "The visible page label on page 1 needs 2 UTF-8 bytes. The configured limit is 1. No PDF bytes were emitted."
		_ => False
	}
}

## A drawing label fits exactly at the configured count.
expect {
	black = Color.srgb8({ blue: 0, green: 0, red: 0 })
	drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 60, height: 30 }), color: black }).text({ align: Start, color: black, origin: Layout.point({ x: 4, y: 8 }), size: 8, text: "Mark" })
	doc = Pdf.document({ contents: [Pdf.figure({ drawing, alt: "A labelled mark", caption: Pdf.no_caption })], language: "en-AU", title: "Drawing label budget" })
	rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, artifact_text_budgets: { max_drawing_labels: 0 } }) {
		Err(error) => Str.inspect(error) == Str.inspect(stage_error(Labels(LimitExceeded({ attempted: 1, limit: 0 }))))
		_ => False
	}
	rejected and Pdf.to_bytes_with(doc, { fonts: test_fonts, artifact_text_budgets: { max_drawing_labels: 1 } })? == Pdf.to_bytes(doc, test_fonts)?
}

source_at : List(Document.NormalizedSource), U64 -> Document.NormalizedSource
source_at = |items, index| match items.get(index) {
	Ok(value) => value
	Err(OutOfBounds) => crash "validated source identity escaped"
}

page_label_test_document : Document.PageLabelStyle, Str, U64, Layout.Unit -> Document
page_label_test_document = |style, prefix, start_number, width| {
	footer = Pdf.region({ height: 16, end: [Pdf.furniture_text([Pdf.reserved_width({ width: width, align: End, contents: [Pdf.page_label] })])] })
	Pdf.document({
		contents: [Pdf.paragraph("Body")],
		language: "en-AU",
		title: "Visible page label rejection",
		page_labels: [{ prefix, start_number, start_page: 0, style }],
		page_templates: Templates({
			first: Pdf.first_page_template({ footer: footer }),
			continuation: Pdf.page_template({ footer: footer }),
		}),
	})
}

## Public emission rejects an unrepresentable start even without visible
## label fields. The maximum accepted start reaches the sealed /St integer.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("Body")], language: "en-AU", title: "Page label start boundary" })
	label = { prefix: "", start_page: 0, style: DecimalArabic, start_number: U64.highest }
	limit = I64.highest.to_u64_wrap()
	invalid = doc.with_page_labels([label])
	rejected = match Pdf.to_bytes_with(invalid, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidNavigation(LabelStartNumberOutOfRange({ attempted, limit: reported, range: 0 }))) => attempted == U64.highest and reported == limit
		_ => False
	}
	Pdf.Prepared.(plan) = Pdf.prepare(doc.with_page_labels([{ ..label, start_number: limit }]), { fonts: test_fonts, profile: Standard })?
	store = KernelSeal.Plan.store(KernelStructure.Plan.sealed(plan))
	starts = store.dictionary_entries.keep_if(
		|entry| {
			key = store.names.get(entry.key.index()) ?? crash "missing sealed object name"
			KernelLex.Name.bytes(key) == Str.to_utf8("St")
		},
	).map(|entry| store.values.get(entry.value.index()))
	rejected and match starts {
		[Ok(Integer(value))] => value == I64.highest
		_ => False
	}
}

## A plain authored label cannot introduce an inline PDF language change.
expect {
	prefix = Str.from_utf8([65, 27, 101, 110, 27, 66]) ?? crash "invalid test text"
	doc = Pdf.document({
		contents: [Pdf.paragraph("Body")],
		language: "en-AU",
		page_labels: [{ prefix, start_page: 0, style: DecimalArabic, start_number: 1 }],
		title: "Plain page label",
	})
	match Pdf.to_bytes_with(doc, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, feature: Feature(feature), message, .. }], .. })) =>
			feature.ends_with(".lexical.text_string_language_escape") and message.contains("U+001B") and message.contains("byte: 1")
		_ => False
	}
}

## An intentionally unnumbered empty PDF label produces no artifact text
## source or glyph; its reserved furniture width is still checked.
expect match Pdf.to_bytes(page_label_test_document(NoNumber, "", 1, 40), test_fonts) {
	Ok(bytes) => !bytes.is_empty()
	Err(_) => False
}

## Report a page label that exceeds its reserved width.
expect match Pdf.to_bytes(page_label_test_document(LettersUpper, "A-", 27, 1), test_fonts) {
	Err(InvalidDocument({ diagnostics: [{ feature: Feature("layout.field_overflow"), .. }], .. })) => True
	_ => False
}

## /St can be large even though its visible alphabetic expansion is huge.
## The formatter rejects its byte budget before allocating that expansion.
expect match Pdf.to_bytes(page_label_test_document(LettersUpper, "", I64.highest.to_u64_wrap(), 40), test_fonts) {
	Err(InvalidDocument({ diagnostics: [{ feature: Feature("layout.page_label_text"), .. }], .. })) => True
	_ => False
}

## Reject a generated reference in an unsupported position.
expect match Pdf.to_bytes(Pdf.document({ contents: [Pdf.rich_paragraph([Pdf.page_label])], language: "en-AU", title: "Furniture-only page label" }), test_fonts) {
	Err(InvalidDocument({ diagnostics: [{ feature: Feature("document.generated_reference"), .. }], .. })) => True
	_ => False
}

## Inherited colors on literals, pending atoms and an inner role override
## remain identical across fixed-field and iterative reference preparation.
expect {
	make = |reference, depth| {
		text_color = Color.srgb8({ red: 0, green: 40, blue: 90 })
		role_color = Color.srgb8({ red: 150, green: 30, blue: 20 })
		referring = Pdf.rich_paragraph([Pdf.text("See page "), Pdf.strong([reference]), Pdf.text(" for the target.")])
		var $contents = [Pdf.scoped({ strong: Themed(role_color) }, [referring]), Pdf.page_break, Pdf.destination_heading({ name: "target", level: 1, text: "Target" })]
		var $level = 0
		while $level < depth {
			$contents = [Pdf.scoped({}, $contents)]
			$level = $level + 1
		}
		Pdf.document({ title: "Scoped page references", language: "en", contents: [Pdf.scoped({ text: Themed(text_color) }, $contents)] })
	}
	fixed = Pdf.page_reference({ destination: "target", width: 32 })
	flow = Pdf.flow_page_reference({ destination: "target" })
	Pdf.to_bytes(make(fixed, 0), test_fonts)? == Pdf.to_bytes(make(fixed, 32), test_fonts)?
		and Pdf.to_bytes(make(flow, 0), test_fonts)? == Pdf.to_bytes(make(flow, 32), test_fonts)?
}

## Fixed-width body references resolve from the same committed destination
## pages used by navigation, and expose located preparation facts.
expect {
	doc = Pdf.document({ title: "Public destination references", language: "en", page_labels: [{ prefix: "P-", start_number: 1, start_page: 0, style: DecimalArabic }], contents: [Pdf.rich_paragraph([Pdf.text("Target page "), Pdf.page_reference({ destination: "target", width: 36, numbering: PageLabel })]), Pdf.page_break, Pdf.destination_heading({ name: "target", level: 1, text: "Target" })] })
	match Pdf.prepare_with_report(doc, { options: { fonts: test_fonts } }) {
		Ok(value) => value.report.facts.outcomes.any(
			|outcome| match outcome {
				PageReferenceResolved({ page: 2, value: "P-2", destination: "target", path: "contents[0].inlines[1]" }) => True
				_ => False
			},
		)
		Err(_) => False
	}
}

## Unknown targets and final glyphs wider than the declared field reject
## atomically at the authored reference inline.
expect {
	make = |name, width| Pdf.document({ title: "Rejected references", language: "en", contents: [Pdf.rich_paragraph([Pdf.text("See "), Pdf.page_reference({ destination: name, width })]), Pdf.destination_heading({ name: "target", level: 1, text: "Target" })] })
	check = |doc, code| match Pdf.to_bytes(doc, test_fonts) {
		Err(InvalidDocument(batch)) => batch.diagnostics.any(|diagnostic| diagnostic.feature == Feature(code) and diagnostic.details == ["contents[0].inlines[1]"])
		_ => False
	}
	check(make("missing", 36), "navigation.reference_destination") and check(make("target", 1), "layout.reference_field_overflow")
}

## Inline language uses RFC 5646 syntax while the root metadata keeps its
## own profile. A bad tag is reported at its authored inline location.
expect {
	document_with_language = |tag| Pdf.document({ title: "Inline language", language: "en", contents: [Pdf.rich_paragraph([Pdf.in_language(tag, [Pdf.text("Language")])])] })
	rejected = ["en-12", "en-a", ""].all(
		|tag| match Pdf.to_bytes(document_with_language(tag), test_fonts) {
			Err(InvalidDocument({ diagnostics: [{ code: InvalidLanguage, feature: Feature("semantics.language_tag"), details: ["contents[0].inlines[0]"], .. }], .. })) => True
			_ => False
		},
	)
	accepted = ["I-klingon", "en-0-12", "de-DE-x-phonebk"].all(
		|tag| match Pdf.to_bytes(document_with_language(tag), test_fonts) {
			Ok(bytes) => !bytes.is_empty()
			Err(_) => False
		},
	)
	rejected and accepted
}

## Missing, extra, misaligned and orphaned figure facts cannot invent an
## unscaled outcome or silently omit an authored figure's obligation.
expect {
	drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 20, height: 20 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	normalized = Document.normalize(Pdf.document({ contents: [Pdf.figure({ drawing, alt: "First", caption: Pdf.no_caption }), Pdf.figure({ drawing, alt: "Second", caption: Pdf.no_caption, fit: ScaleToFit({ minimum_percent: 50 }) })], language: "en", title: "Report facts" }))
	facts = { blocks: [], coverage: [], layout: { references: [], scope_pages: [], callouts: [], panels: [], relaxations: [], repeats: [], scales: [1000, 500], source_fragments: [], splits: [] }, pages: [2] }
	invalid = |authoring, collected| match validate_report_figures(authoring, collected) {
		Err(InvalidDocument({ diagnostics: [{ code: InternalInvariant, feature: Feature("pipeline.report.figure_facts"), details: ["Report.FigureFacts"], .. }], .. })) => True
		_ => False
	}
	invalid(normalized, NoFacts) and
		invalid(normalized, Facts({ ..facts, layout: { ..facts.layout, scales: [1000] } })) and
			invalid(normalized, Facts({ ..facts, layout: { ..facts.layout, scales: [1000, 500, 1000] } })) and
				invalid(
					{
						..normalized,
						blocks: match normalized.blocks {
							[first, second] => [second, first]
							_ => crash "figure report test expected two blocks"
						},
					},
					Facts(facts),
				) and
					invalid({ ..normalized, blocks: [] }, Facts(facts)) and
						invalid({ ..normalized, figures: [] }, Facts({ ..facts, layout: { ..facts.layout, scales: [] } }))
}

## A successful report uses both accepted scales and retains both obligations.
expect {
	drawing = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 20, height: 20 }), color: Color.srgb8({ blue: 0, green: 0, red: 0 }) })
	normalized = Document.normalize(Pdf.document({ contents: [Pdf.figure({ drawing, alt: "First", caption: Pdf.no_caption }), Pdf.figure({ drawing, alt: "Second", caption: Pdf.no_caption, fit: ScaleToFit({ minimum_percent: 50 }) })], language: "en", title: "Report facts" }))
	facts = { blocks: [], coverage: [], layout: { references: [], scope_pages: [], callouts: [], panels: [], relaxations: [], repeats: [], scales: [1000, 500], source_fragments: [], splits: [] }, pages: [2] }
	match build_report(normalized, Facts(facts), {}, Archive) {
		Ok(report) => report.facts.outcomes == [FigureScale({ fit: Exact, path: "contents[0]", scale: 1000 }), FigureScale({ fit: ScaleToFit, path: "contents[1]", scale: 500 })] and report.obligations.count_if(|entry| entry.obligation == AlternativeTextMeaningful) == 2
		Err(_) => False
	}
}

## The legitimate empty-document NoFacts path keeps its one-page report.
expect {
	normalized = Document.normalize(Pdf.document({ contents: [], language: "en", title: "Empty report" }))
	match build_report(normalized, NoFacts, {}, Archive) {
		Ok(report) => report.facts.pages == [{ page: 1, fragments: 1 }] and report.facts.blocks.is_empty() and report.facts.outcomes.is_empty() and report.obligations.len() == 2
		Err(_) => False
	}
}

## Combined-profile review obligations are included in the preparation budget.
## A report with enough room for the Archive entries alone fails atomically.
expect {
	archive = Pdf.prepare_with_report(archive_twin_document, { options: { fonts: test_fonts, profile: Archive } })?
	combined = Pdf.prepare_with_report(archive_twin_document, { options: { fonts: test_fonts, profile: AccessibleArchive } })?
	report = combined.report
	facts = archive.report.facts
	archive_entries = facts.alternatives.len() + facts.blocks.len() + facts.coverage.len() + facts.outcomes.len() + facts.pages.len() + archive.report.obligations.len()
	over_budget = match Pdf.prepare_with_report(archive_twin_document, { options: { fonts: test_fonts, profile: AccessibleArchive }, budget: { max_entries: archive_entries } }) {
		Err(InvalidDocument({ diagnostics: [{ feature: Feature("report.budget_exceeded"), .. }], .. })) => True
		_ => False
	}
	report.obligations.len() == archive.report.obligations.len() + 8
		and accessible_document_obligations.all(|obligation| report.obligations.contains(obligation))
		and report.obligations.contains({ obligation: OutlineMeaningful, path: "outline" })
		and report.obligations.contains({ obligation: AnnotationOrderMeaningful, path: "document" })
		and over_budget
}

fixed_report_document : Str -> Document
fixed_report_document = |tag| {
	first = Pdf.fixed_page({ width: 200, height: 170 })
		.place({ block: Pdf.title("Fixed report"), frame: Layout.rect({ x: 10, y: 115, width: 180, height: 40 }) })
		.place({ block: Pdf.paragraph("First page body"), frame: Layout.rect({ x: 10, y: 60, width: 180, height: 40 }) })
		.with_paint_order([1, 0])
	second = Pdf.fixed_page({ width: 220, height: 160 })
		.place({ block: Pdf.rich_paragraph([Pdf.in_language(tag, [Pdf.text("Bonjour")])]), frame: Layout.rect({ x: 12, y: 95, width: 196, height: 36 }) })
	Pdf.fixed_document({ language: "en-AU", title: "Fixed preparation report", pages: [first.finish(), second.finish()] })
}

## Preserve prepared output when increasing the page budget.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("First page"), Pdf.page_break, Pdf.paragraph("Second page")], language: "en-AU", title: "Page budget" })
	rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, max_pages: 1 }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("document.content_limit"), message, .. }], .. })) => message == "Layout reached page 2. The configured page limit is 1. No PDF bytes were emitted."
		_ => False
	}
	accepted = Pdf.prepare_with_report(doc, { options: { fonts: test_fonts, max_pages: 2 } })?
	expanded = Pdf.to_bytes_with(doc, { fonts: test_fonts, max_pages: U64.highest })?
	default = Pdf.to_bytes(doc, test_fonts)?
	rejected and Pdf.Options.{ fonts: test_fonts }.max_pages == 1024 and Pdf.to_bytes_prepared(accepted.prepared)? == default and expanded == default
}

## Apply the page limit to explicitly placed pages.
expect {
	doc = fixed_report_document("fr")
	rejected = match Pdf.prepare_with_report(doc, { options: { fonts: test_fonts, max_pages: 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("layout.fixed.budget"), .. }], .. })) => True
		_ => False
	}
	rejected and Pdf.to_bytes_with(doc, { fonts: test_fonts, max_pages: 2 })? == Pdf.to_bytes(doc, test_fonts)?
}

## Reject an invalid page budget before returning a chunk encoder.
expect {
	doc = fixed_report_document("fr")
	match Pdf.to_chunks_with(doc, { fonts: test_fonts, max_pages: 0 }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("options.page_budget"), details: ["options.max_pages"], .. }], .. })) => True
		_ => False
	}
}

## Enforce the page limit across column transitions.
expect {
	doc = Pdf.document({
		contents: [
			Pdf.multi_column({ first: 206, gutter: 16, second: 186, contents: [Pdf.paragraph(Str.repeat("Inspection complete. ", 400))] }),
		],
		language: "en-AU",
		title: "Column page budget",
	})
	rejected = match Pdf.to_chunks_with(doc, { fonts: test_fonts, max_pages: 1 }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("layout.columns.budget"), .. }], .. })) => True
		_ => False
	}
	rejected and Pdf.to_bytes_with(doc, { fonts: test_fonts, max_pages: 16 })? == Pdf.to_bytes(doc, test_fonts)?
}

## The same fixed plan emits through buffered, chunked and reporting calls.
## Addresses follow authored placements even when the first page paints in
## reverse order and the second page has different dimensions.
expect {
	doc = fixed_report_document("fr")
	options = Pdf.Options.{ fonts: test_fonts }
	buffered = Pdf.to_bytes(doc, test_fonts)?
	chunked = collect_chunks(Pdf.to_chunks(doc, test_fonts)?)
	reported = Pdf.prepare_with_report(doc, { options: options })?
	reported_bytes = Pdf.to_bytes_prepared(reported.prepared)?
	facts = reported.report.facts
	paths = facts.blocks.map(|block| block.path)
	pages = facts.blocks.map(|block| (block.first_page, block.last_page))
	over_budget = match Pdf.prepare_with_report(doc, { options, budget: { max_entries: 0 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("report.budget_exceeded"), .. }], .. })) => True
		_ => False
	}
	buffered == chunked.bytes and buffered == reported_bytes
		and paths == ["pages[0].placements[0]", "pages[0].placements[1]", "pages[1].placements[0]"]
		and pages == [(1, 1), (1, 1), (2, 2)]
		and facts.pages.len() == 2
		and facts.alternatives.contains({ kind: Language, path: "pages[1].placements[0].inlines[0]", text: "fr" })
		and reported.report.obligations.contains({ obligation: LanguageAccurate, path: "pages[1].placements[0].inlines[0]" })
		and over_budget
}

## Locate an unspecified fixed-page language across all delivery paths.
expect {
	doc = fixed_report_document("und")
	options = Pdf.Options.{ fonts: test_fonts }
	has_fixed_language_error = |result| match result {
		Err(InvalidDocument({ diagnostics: [{ code: ProfileRequirementViolated, feature: Feature("profile.accessible_archive.language"), details: ["pages[1].placements[0].inlines[0]"], .. }], .. })) => True
		_ => False
	}
	has_fixed_language_error(Pdf.to_bytes(doc, test_fonts))
		and has_fixed_language_error(Pdf.to_chunks_with(doc, options))
		and has_fixed_language_error(Pdf.prepare_with_report(doc, { options: options }))
}

## Locate invalid fixed text styles consistently during preparation and delivery.
expect {
	doc = fixed_report_document("fr")
	has_fixed_style_error = |result| match result {
		Err(InvalidDocument({ diagnostics: [{ code: LayoutConstraintViolated, feature: Feature("layout.fixed.text_style"), details: ["pages[0].placements[1]"], stage: AuthoringValidation, .. }], .. })) => True
		_ => False
	}
	[9, 0].all(
		|leading| {
			options : Pdf.Options
			options = { fonts: test_fonts, theme: { body: { size: 11, leading } } }
			has_fixed_style_error(Pdf.to_bytes_with(doc, options))
				and has_fixed_style_error(Pdf.to_chunks_with(doc, options))
				and has_fixed_style_error(Pdf.prepare_with_report(doc, { options: options }))
		},
	)
}

## Generated entries use their block and entry path and preserve the authored
## addresses that follow them. Duplicate visible text has separate targets.
expect {
	doc = Pdf.document({
		title: "Generated contents",
		language: "en-AU",
		contents: [
			Pdf.generated_contents({ depth: 1, scope: Under("root"), overrides: [{ target: "second", title: "Follow-up checks" }] }),
			Pdf.page_break,
			Pdf.destination_heading({ name: "root", level: 1, text: "Procedure" }),
			Pdf.destination_heading({ name: "first", level: 2, text: "Recovery checks" }),
			Pdf.page_break,
			Pdf.destination_heading({ name: "second", level: 2, text: "Recovery checks" }),
			Pdf.heading(1, "Appendix"),
			Pdf.destination_heading({ name: "excluded", level: 2, text: "Other checks" }),
		],
	})
	{ prepared, report } = Pdf.prepare_with_report(doc, { options: { fonts: test_fonts } })?
	Pdf.to_bytes_prepared(prepared)? == Pdf.to_bytes(doc, test_fonts)? and
		report.facts.blocks.map(|block| block.path) == [
			"contents[0].entries[0]",
			"contents[0].entries[1]",
			"contents[2]",
			"contents[3]",
			"contents[5]",
			"contents[6]",
			"contents[7]",
		]
}

## Reject a missing scope in both byte and chunk delivery.
expect {
	doc = Pdf.document({
		title: "Missing scope",
		language: "en-AU",
		contents: [
			Pdf.generated_contents({ scope: Under("missing") }),
			Pdf.destination_heading({ name: "root", level: 1, text: "Recovery" }),
		],
	})
	rejects = |result| match result {
		Err(InvalidDocument({ diagnostics: [{ feature: Feature("document.generated_contents"), details: ["contents[0].scope"], .. }], .. })) => True
		_ => False
	}
	rejects(Pdf.to_bytes(doc, test_fonts)) and rejects(Pdf.to_chunks(doc, test_fonts))
}

## The effective URI byte budget reaches block links, rich prose, table cells
## and the symbolic path used for printed destination references.
expect {
	prefix = "https://example.org/"
	at_limit = "${prefix}${Str.repeat("x", 2048 - prefix.count_utf8_bytes())}"
	over_limit = "${at_limit}y"
	block_doc = |uri| Pdf.document({ contents: [Pdf.link({ text: "Site", uri })], language: "en", title: "URI boundary" })
	block_rejected = match Pdf.prepare(block_doc(over_limit), { fonts: test_fonts, profile: Standard }) {
		Err(InvalidNavigation(UriTooLong({ annotation: 0, attempted: 2049, limit: 2048 }))) => True
		_ => False
	}
	link = Pdf.inline_link([Pdf.text("Site")], over_limit)
	rich = Pdf.rich_paragraph([link])
	table = Pdf.table({
		body_rows: [Pdf.row([Pdf.cell([link])])],
		caption: Pdf.no_caption,
		columns: [{ align: Start, width: Share(1) }],
		header_rows: [Pdf.row([Pdf.header_cell(Column, [Pdf.text("Resource")])])],
	})
	referring = Pdf.rich_paragraph([link, Pdf.text(" on page "), Pdf.page_reference({ destination: "end", width: 48 })])
	ref_doc = [referring, Pdf.destination_paragraph({ name: "end", text: "Anchor" })]
	adjusted = Pdf.Options.{ fonts: test_fonts, profile: Standard, budgets: { max_uri_bytes: 2049 } }
	emits_uri = |doc| {
		Pdf.Prepared.(plan) = Pdf.prepare(doc, adjusted)?
		objects = Str.from_utf8(KernelEmit.object_text(plan).map_err(|_| InternalGenerationFailure)?).map_err(|_| InternalGenerationFailure)?
		Ok(objects.contains("/URI (${over_limit})"))
	}
	rich_boundary = |contents| {
		doc = Pdf.document({ contents, language: "en", title: "URI budget" })
		rejected = match Pdf.prepare(doc, { fonts: test_fonts, profile: Standard }) {
			Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("semantics.link_uri"), details: [path], .. }], .. })) => path.ends_with(".inlines[0]")
			_ => False
		}
		Ok(rejected and emits_uri(doc)?)
	}
	short = Pdf.document({ contents: [Pdf.rich_paragraph([Pdf.inline_link([Pdf.text("Site")], prefix)])], language: "en", title: "Lower URI budget" })
	inline_lowered = match Pdf.prepare(short, { fonts: test_fonts, profile: Standard, budgets: { max_uri_bytes: prefix.count_utf8_bytes() - 1 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("semantics.link_uri"), details: ["contents[0].inlines[0]"], .. }], .. })) => True
		_ => False
	}
	block_rejected
		and inline_lowered
		and Pdf.prepare(block_doc(at_limit), { fonts: test_fonts, profile: Standard }).is_ok()
		and emits_uri(block_doc(over_limit))?
		and rich_boundary([rich])?
		and rich_boundary([table])?
		and rich_boundary(ref_doc)?
}

## These lengths bound authored UTF-8 before lexical encoding, independently
## of the corresponding outline, destination and page-label entry counts.
expect {
	key = Str.repeat("k", 129)
	title = Str.repeat("t", 1025)
	prefix = Str.repeat("p", 65)
	named = Pdf.document({ contents: [Pdf.destination_paragraph({ name: key, text: "Anchor" }), Pdf.internal_link({ destination: key, text: "Top" })], language: "en", title: "Name budget" })
	base = Pdf.document({ contents: [Pdf.destination_paragraph({ name: "anchor", text: "Anchor" })], language: "en", title: "Navigation budgets" })
	outlined = base.with_outline([{ depth: 0, destination: "anchor", open: True, title }])
	labelled = base.with_page_labels([{ prefix, start_number: 1, start_page: 0, style: NoNumber }])
	var $entries = []
	var $depth = 0
	while $depth < 33 {
		$entries = $entries.append({ depth: $depth, destination: "anchor", open: True, title: "Node" })
		$depth = $depth + 1
	}
	deep = base.with_outline($entries)
	name_rejected = match Pdf.prepare(named, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidNavigation(DestinationNameTooLong({ attempted: 129, destination: 0, limit: 128 }))) => True
		_ => False
	}
	title_rejected = match Pdf.prepare(outlined, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidNavigation(OutlineTitleTooLong({ attempted: 1025, entry: 0, limit: 1024 }))) => True
		_ => False
	}
	label_rejected = match Pdf.prepare(labelled, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidNavigation(LabelPrefixTooLong({ attempted: 65, range: 0, limit: 64 }))) => True
		_ => False
	}
	depth_rejected = match Pdf.prepare(deep, { fonts: test_fonts, profile: Standard }) {
		Err(InvalidNavigation(OutlineDepthLimitExceeded({ attempted: 32, entry: 32, limit: 32 }))) => True
		_ => False
	}
	Pdf.Prepared.(name_plan) = Pdf.prepare(named, { fonts: test_fonts, profile: Standard, budgets: { max_destination_name_bytes: 129 } })?
	Pdf.Prepared.(outline_plan) = Pdf.prepare(outlined, { fonts: test_fonts, profile: Standard, budgets: { max_outline_title_bytes: 1025 } })?
	Pdf.Prepared.(label_plan) = Pdf.prepare(labelled, { fonts: test_fonts, profile: Standard, budgets: { max_page_label_prefix_bytes: 65 } })?
	name_objects = Str.from_utf8(KernelEmit.object_text(name_plan)?)?
	outline_objects = Str.from_utf8(KernelEmit.object_text(outline_plan)?)?
	label_objects = Str.from_utf8(KernelEmit.object_text(label_plan)?)?
	name_rejected and title_rejected and label_rejected and depth_rejected
		and Pdf.prepare(deep, { fonts: test_fonts, profile: Standard, budgets: { max_outline_depth: 33 } }).is_ok()
		and name_objects.contains(key)
		and outline_objects.contains("/Title (${title}")
		and label_objects.contains("/P (${prefix}")
}

## A bibliography target and its citation obey the authored byte budget.
## A successful bibliography destination also obeys the navigation budget.
expect {
	build = |entry, cited, extra| Pdf.document({
		contents: [Pdf.rich_paragraph([Pdf.citation({ target: cited, text: "More information" })]), Pdf.bibliography([{ target: entry, text: "Operations checklist." }])].concat(extra),
		language: "en",
		title: "Bibliography target budgets",
	})
	key = Str.repeat("r", 129)
	doc = build(key, key, [])
	entry_rejected = match Pdf.prepare(doc, { fonts: test_fonts }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("bibliography.target_limit"), details: ["contents[1].entries[0]"], message, .. }], .. })) =>
			message.contains("129 UTF-8 bytes") and message.contains("limit is 64")
		_ => False
	}
	citation_rejected = match Pdf.prepare(build("short", key, []), { fonts: test_fonts }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("bibliography.target_limit"), details: ["contents[0].inlines[0]"], .. }], .. })) => True
		_ => False
	}
	navigation_rejected = match Pdf.prepare(doc, { fonts: test_fonts, budgets: { max_bibliography_target_bytes: 129 } }) {
		Err(InvalidNavigation(DestinationNameTooLong({ attempted: 129, limit: 128, .. }))) => True
		_ => False
	}
	options = Pdf.Options.{ fonts: test_fonts, budgets: { max_bibliography_target_bytes: 129, max_destination_name_bytes: 129 } }
	collision = build(key, key, [Pdf.destination_paragraph({ name: key, text: "Existing target" })])
	collision_rejected = match Pdf.prepare(collision, options) {
		Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, feature: Feature("bibliography.entry"), details: ["contents[1].entries[0]"], .. }], .. })) => True
		_ => False
	}
	Pdf.Prepared.(plan) = Pdf.prepare(doc, options)?
	objects = Str.from_utf8_lossy(KernelEmit.object_text(plan)?)
	entry_rejected and citation_rejected and navigation_rejected and collision_rejected
		and objects.contains(key) and objects.contains("/Ref [")
}

## Blank sheets insert their validated page label into the catalog and use
## the same limits on both preparation paths. An outline needs a destination.
expect {
	base = Pdf.document({ contents: [], language: "en", title: "Blank navigation" })
	labelled = base.with_page_labels([{ prefix: "A-", start_number: 7, start_page: 0, style: DecimalArabic }])
	outlined = base.with_outline([{ depth: 0, destination: "missing", title: "Outline", open: True }])
	ranges_rejected = match Pdf.prepare(labelled, { fonts: test_fonts, profile: Standard, budgets: { max_page_label_ranges: 0 } }) {
		Err(InvalidNavigation(LabelLimitExceeded({ attempted: 1, limit: 0 }))) => True
		_ => False
	}
	prefix_rejected = match Pdf.prepare_with_report(labelled, { options: { fonts: test_fonts, profile: Archive, budgets: { max_page_label_prefix_bytes: 1 } } }) {
		Err(InvalidNavigation(LabelPrefixTooLong({ attempted: 2, limit: 1, range: 0 }))) => True
		_ => False
	}
	outline_rejected = match Pdf.prepare_with_report(outlined, { options: { fonts: test_fonts, profile: Archive } }) {
		Err(InvalidDocument({ diagnostics: [{ code: FeatureUnavailable, feature: Feature("document.blank_navigation"), details: ["outline"], .. }], .. })) => True
		_ => False
	}
	options = Pdf.Options.{ fonts: test_fonts, profile: Archive, budgets: { max_page_label_prefix_bytes: 2 } }
	prepared = Pdf.prepare(labelled, options)?
	reported = Pdf.prepare_with_report(
		labelled,
		{ options: options },
	)?
	Pdf.Prepared.(plan) = prepared
	objects = Str.from_utf8(KernelEmit.object_text(plan)?)?
	ranges_rejected and prefix_rejected and outline_rejected
		and objects.contains("/PageLabels << /Nums [0 << /P (A-) /S /D /St 7 >>] >>")
		and Pdf.to_bytes_prepared(prepared)? == Pdf.to_bytes_prepared(reported.prepared)?
}

## A long prefix can fit its reserved width while exceeding the formatter's
## byte budget. Raise the independent reference limit to emit that field.
expect {
	prefix = Str.repeat("i", 129)
	doc = Pdf.document({
		contents: [
			Pdf.rich_paragraph([Pdf.page_reference({ destination: "end", numbering: PageLabel, width: 400 })]),
			Pdf.destination_paragraph({ name: "end", text: "Destination" }),
		],
		language: "en",
		page_labels: [{ prefix, start_number: 1, start_page: 0, style: NoNumber }],
		title: "Visible reference budget",
	})
	rejected = match Pdf.prepare(doc, { fonts: test_fonts, profile: Standard, budgets: { max_page_label_prefix_bytes: 129 } }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("layout.reference_label"), .. }], .. })) => True
		_ => False
	}
	options = Pdf.Options.{ fonts: test_fonts, profile: Standard, budgets: { max_page_label_prefix_bytes: 129, max_reference_page_label_bytes: 129 } }
	rejected and Pdf.prepare_with_report(
		doc,
		{ options: options },
	).is_ok()
}

## Flow limits are independent and report the exhausted bound at the
## first flow-changing atom. They do not affect fixed-width references.
expect {
	build = |reference| Pdf.document({
		contents: [
			Pdf.rich_paragraph([Pdf.text("See page "), reference]),
			Pdf.destination_paragraph({ name: "end", text: "Destination" }),
		],
		language: "en",
		title: "Flow reference budgets",
	})
	flow = build(Pdf.flow_page_reference({ destination: "end" }))
	fixed = build(Pdf.page_reference({ destination: "end", width: 24 }))
	budget_error = |budgets, message| match Pdf.prepare(flow, { fonts: test_fonts, profile: Standard, budgets }) {
		Err(InvalidDocument({ diagnostics: [{ code: BudgetExceeded, feature: Feature("layout.reference_stabilization_budget"), details: ["contents[0].inlines[1]"], message: text, .. }], .. })) => text.contains(message)
		_ => False
	}
	default_bytes = Pdf.to_bytes_with(flow, { fonts: test_fonts, profile: Standard })?
	widened = Pdf.to_bytes_with(flow, { fonts: test_fonts, profile: Standard, budgets: { max_flow_reference_passes: 20, max_flow_reference_state_units: U64.highest, max_flow_reference_layout_work: U64.highest } })?
	fixed_bytes = Pdf.to_bytes_with(fixed, { fonts: test_fonts, profile: Standard })?
	no_flow_budget = Pdf.to_bytes_with(fixed, { fonts: test_fonts, profile: Standard, budgets: { max_flow_reference_passes: 0, max_flow_reference_state_units: 0, max_flow_reference_layout_work: 0 } })?
	budget_error({ max_flow_reference_passes: 1 }, "stabilization passes. The effective limit is 1")
		and budget_error({ max_flow_reference_state_units: 10 }, "state words per pass. The effective limit is 10")
		and budget_error({ max_flow_reference_layout_work: 1 }, "accumulated layout work. The effective limit is 1")
		and widened == default_bytes and fixed_bytes == no_flow_budget
}

drawing_path_rejected : Try(a, Pdf.Error), Str, Str -> Bool
drawing_path_rejected = |result, feature, location| match result {
	Err(InvalidDocument({ diagnostics: [{ code: InvalidRelationship, feature: Feature(actual), details: [path], .. }], .. })) => actual == feature and path == location
	_ => False
}

## Report the first invalid segment at its authored drawing path.
expect {
	point = Layout.point({ x: 1, y: 1 })
	rect = Layout.rect({ x: 1, y: 1, width: 10, height: 10 })
	start = Scene.PathBuilder.start
	paths : List((Scene.PathBuilder, U64))
	paths = [
		(start.rectangle(rect).close(), 1),
		(start.line_to(point), 0),
		(start.cubic_to({ control_1: point, control_2: point, end: point }), 0),
		(start.move_to(point).close().close(), 2),
	]
	var $passed = True
	for (builder, segment) in paths {
		drawing = Scene.Drawing.empty.path({ path: builder.finish(), style: Scene.solid_fill("#000000") })
		doc = depth_test_flow(drawing)
		$passed = $passed and drawing_path_rejected(Pdf.to_bytes(doc, test_fonts), "drawing.path_order", "contents[0].drawing.commands[0].segments[${segment.to_str()}]")
	}
	$passed
}

## Locate a path-order error within a nested drawing.
expect {
	point = Layout.point({ x: 1, y: 1 })
	rect = Layout.rect({ x: 1, y: 1, width: 10, height: 10 })
	path = Scene.PathBuilder.start.rectangle(rect).line_to(point).finish()
	drawing = Scene.Drawing.empty.group({
		drawing: Scene.Drawing.empty.path({ path, style: Scene.solid_fill("#000000") }),
		offset: point,
	})
	surfaces = [
		(depth_test_fixed, "pages[0].placements[0].drawing.commands[1].segments[1]"),
		(depth_test_decoration, "contents[0].drawing.commands[1].segments[1]"),
		(depth_test_panel, "contents[0].panel.commands[1].segments[1]"),
		(depth_test_furniture, "templates.first.header.start[0].commands[1].segments[1]"),
	]
	surfaces.all(|(build, location)| drawing_path_rejected(Pdf.prepare_with_report(build(drawing), { options: { fonts: test_fonts } }), "drawing.path_order", location))
}

## Preserve page template and backdrop identity in drawing errors.
expect {
	drawing = Scene.Drawing.empty.rectangle({
		bounds: { origin: Layout.point({ x: 0, y: 0 }), size: { height: Layout.Unit.from_raw(I64.lowest), width: 0 } },
		color: "#000000",
	})
	doc = Pdf.document({
		contents: [Pdf.paragraph("Text above the footer.")],
		language: "en",
		page_templates: Templates({
			first: Pdf.first_page_template({ footer: Pdf.region({ height: 10, backdrop: Backdrop(drawing) }) }),
			continuation: Pdf.page_template({}),
		}),
		title: "Backdrop rectangle bounds",
	})
	drawing_path_rejected(Pdf.to_bytes(doc, test_fonts), "drawing.path_geometry", "templates.first.footer.backdrop.commands[0].segments[0]")
}

rejects_authored_geometry : Document, Pdf.Options, Conformance.DiagnosticCode, Str, Str -> Bool
rejects_authored_geometry = |doc, options, expected_code, expected_feature, expected_path| {
	rejected = |result| match result {
		Err(InvalidDocument({ diagnostics: [{ code, feature: Feature(feature), details: [path], .. }], .. })) =>
			code == expected_code and feature == expected_feature and path == expected_path
		_ => False
	}
	report_props = Pdf.ReportProps.{ options }
	rejected(Pdf.prepare(doc, options)) and rejected(Pdf.prepare_with_report(doc, report_props))
}

## Identify the invalid theme measurement before column or page layout.
expect {
	doc = Pdf.document({ contents: [Pdf.paragraph("Body")], language: "en-AU", title: "Theme geometry" })
	columns = Pdf.multi_column({ first: 206, gutter: 16, second: 186, contents: [Pdf.paragraph("Body in columns")] })
	column_doc = Pdf.document({ contents: [columns], language: "en-AU", title: "Column theme geometry" })
	heading_doc = Pdf.document({ contents: [Pdf.heading(1, "Heading")], language: "en-AU", title: "Heading theme geometry" })
	rejects_theme : Document, Theme, Str, Str -> Bool
	rejects_theme = |authored, theme, feature, path| {
		options = Pdf.Options.{ fonts: test_fonts, theme }
		rejects_authored_geometry(authored, options, LayoutConstraintViolated, feature, path)
	}
	rejects_theme(column_doc, { body: { leading: 0 } }, "layout.theme_text_leading", "theme.body.leading")
		and rejects_theme(doc, { body: { leading: Layout.Unit.from_raw(I64.lowest) } }, "layout.theme_text_leading", "theme.body.leading")
		and rejects_theme(heading_doc, { headings: { all: { leading: 0 } } }, "layout.theme_text_leading", "theme.headings.all.leading")
		and rejects_theme(heading_doc, { headings: { h1: Own({ leading: 0 }) } }, "layout.theme_text_leading", "theme.headings.h1.leading")
		and rejects_theme(doc, { body: { leading: 8 } }, "layout.theme_text_leading", "theme.body.leading")
		and rejects_theme(column_doc, { body: { size: 100 } }, "layout.theme_text_leading", "theme.body.leading")
		and rejects_theme(column_doc, { title: { leading: 1 } }, "layout.theme_text_leading", "theme.title.leading")
		and rejects_theme(heading_doc, { headings: { all: { size: 100 } } }, "layout.theme_text_leading", "theme.headings.all.leading")
		and rejects_theme(heading_doc, { headings: { h1: Own({ leading: 3 }) } }, "layout.theme_text_leading", "theme.headings.h1.leading")
		and rejects_theme(doc, { bullet_indent: 1000 }, "layout.theme_bullet_indent", "theme.bullet_indent")
		and rejects_theme(doc, { bullet_indent: 0 }, "layout.theme_bullet_indent", "theme.bullet_indent")
		and rejects_theme(doc, { paragraph_spacing: -1000000 }, "layout.theme_paragraph_spacing", "theme.paragraph_spacing")
		and rejects_theme(doc, { page_margin: { bottom: -675555 } }, "layout.page_margin", "theme.page_margin.bottom")
		and rejects_theme(doc, { link: { underline: Underline({ offset: 8, thickness: Layout.Unit.from_raw(I64.highest) }) } }, "text.link_underline", "theme.link.underline.thickness")
}

## Reject negative table geometry even when the document has no tables.
expect {
	doc = Pdf.document({ contents: [Pdf.source_block({ text: "" })], language: "en", title: "Table geometry" })
	rejects : Theme.TableStyle, Str, Str -> Bool
	rejects = |table, feature, path| rejects_authored_geometry(doc, { fonts: test_fonts, theme: { table } }, LayoutConstraintViolated, feature, path)
	bad = Rule({ color: Color.gray16(0), width: Layout.Unit.points(-2147483648) })
	rejects({ rule: bad }, "layout.table_rule", "theme.table.rule.width")
		and rejects({ frame: bad }, "layout.table_rule", "theme.table.frame.width")
		and rejects({ column_rule: bad }, "layout.table_rule", "theme.table.column_rule.width")
		and rejects({ body_rule: bad }, "layout.table_rule", "theme.table.body_rule.width")
		and rejects({ row_gap: -1000000 }, "layout.table_row_gap", "theme.table.row_gap")
		and rejects({ row_gap: Layout.Unit.from_raw(I64.highest) }, "layout.table_row_gap", "theme.table.row_gap")
		and rejects({ cell_padding: Layout.Unit.points(-1887605317) }, "layout.table_cell_padding", "theme.table.cell_padding")
}

## Check one source line against the frame before multiplying by the line count.
expect {
	doc = Pdf.document({ contents: [Pdf.source_block({ text: "a\nb", leading: Layout.Unit.millipoints(I64.highest) })], language: "en", title: "Source" })
	rejects_authored_geometry(doc, { fonts: test_fonts }, LayoutConstraintViolated, "source.oversize", "contents[0]")
}

## Check a fixed column width before preparing a table.
expect {
	make_doc = |width| Pdf.document({
		contents: [
			Pdf.table({
				body_rows: [Pdf.row([Pdf.cell([])])],
				caption: Pdf.no_caption,
				columns: [{ align: Center, width: Fixed(width) }],
				header_rows: [Pdf.row([Pdf.header_cell(Both, [Pdf.text("Column")])])],
			}),
		],
		language: "en-AU",
		title: "Fixed table column",
	})
	rejects = |width| rejects_authored_geometry(make_doc(width), { fonts: test_fonts }, LayoutConstraintViolated, "layout.table_fixed_width", "contents[0].columns[0].width")
	rejects(0) and rejects(-1354744815)
		and (Pdf.to_bytes_prepared(Pdf.prepare(make_doc(80), { fonts: test_fonts })?)?).len() > 1000
}

## Check the region height and gap before placing furniture.
expect {
	make_doc = |gap, height| {
		region = Pdf.region({ height, start: [Pdf.furniture_text([Pdf.text("Furniture")])] })
		Pdf.document({
			contents: [Pdf.paragraph("Opening body"), Pdf.page_break, Pdf.paragraph("Continuation body")],
			language: "en-AU",
			title: "Template geometry",
			page_templates: Templates({
				first: Pdf.first_page_template({}),
				continuation: Pdf.page_template({ gap, header: region, footer: region }),
			}),
		})
	}
	giant = Layout.Unit.from_raw(I64.highest)
	rejects_authored_geometry(make_doc(giant, 16), { fonts: test_fonts }, LayoutConstraintViolated, "layout.template_body_space", "templates.continuation.gap")
		and rejects_authored_geometry(make_doc(4, giant), { fonts: test_fonts }, LayoutConstraintViolated, "layout.template_body_space", "templates.continuation")
		and (Pdf.to_bytes_prepared(Pdf.prepare(make_doc(4, 16), { fonts: test_fonts })?)?).len() > 1000
}

## Validate image stride and alpha data before emitting the figure.
expect {
	drawing = |row_stride, alpha| Scene.Drawing.empty.image({
		image: Image.Source.gray8({ alpha, dimensions: { width: 1, height: 2 }, pixels: [0, 128], row_stride }),
		placement: Layout.rect({ x: 0, y: 0, width: 10, height: 8 }),
	})
	figure = |art| Pdf.document({
		contents: [Pdf.figure({ alt: "Gray pixels", caption: Pdf.no_caption, drawing: art })],
		language: "en-AU",
		title: "Packed image stride",
	})
	bad_color = drawing(U64.highest, NoAlpha)
	bad_alpha = drawing(1, PackedAlpha({ row_stride: U64.highest, bytes: [0, 255] }))
	footer = Pdf.region({ height: 16, backdrop: Backdrop(bad_alpha) })
	furniture = Pdf.document({
		contents: [Pdf.paragraph("Body")],
		language: "en-AU",
		title: "Packed image stride in a backdrop",
		page_templates: Templates({
			first: Pdf.first_page_template(Pdf.FirstPageTemplateProps.{ footer }),
			continuation: Pdf.page_template({}),
		}),
	})
	good = drawing(1, PackedAlpha({ row_stride: 1, bytes: [0, 255] }))
	rejects_authored_geometry(figure(bad_color), { fonts: test_fonts }, InvalidRelationship, "image.row_stride", "contents[0].drawing.commands[0].image.row_stride")
		and rejects_authored_geometry(figure(bad_alpha), { fonts: test_fonts }, InvalidRelationship, "image.row_stride", "contents[0].drawing.commands[0].image.alpha.row_stride")
		and rejects_authored_geometry(furniture, { fonts: test_fonts }, InvalidRelationship, "image.row_stride", "templates.first.footer.backdrop.commands[0].image.alpha.row_stride")
		and (Pdf.to_bytes_prepared(Pdf.prepare(figure(good), { fonts: test_fonts })?)?).len() > 1000
}

## Locate a path that moves without drawing a segment.
expect {
	point = Layout.point({ x: 1, y: 1 })
	move_only = Scene.Drawing.empty.path({ path: Scene.PathBuilder.start.move_to(point).finish(), style: Scene.solid_fill("#000000") })
	flat = Scene.Drawing.empty.rectangle({ bounds: Layout.rect({ x: 0, y: 0, width: 90, height: 0 }), color: "#000000" })
	drawing = Scene.Drawing.empty.group({ offset: Layout.point({ x: 0, y: 1 }), drawing: flat })
	anchored = Pdf.document({
		contents: [Pdf.anchored_figure([Pdf.text("The order flow:")], { drawing, alt: "Receive an order, then dispatch it.", caption: "Figure 3. Order flow" })],
		language: "en-AU",
		title: "Anchored figure path",
	})
	drawing_path_rejected(Pdf.to_bytes(depth_test_flow(move_only), test_fonts), "drawing.path_geometry", "contents[0].drawing.commands[0]")
		and drawing_path_rejected(Pdf.to_bytes(anchored, test_fonts), "drawing.path_geometry", "contents[0].figure.drawing.commands[1].segments[0]")
}
