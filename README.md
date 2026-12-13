# roc-pdf

Generate searchable PDF 2.0 reports, invoices and letters from pure
[Roc](https://www.roc-lang.org/). Author text, tables and figures with the `Pdf`
facade. roc-pdf paginates the document, embeds the fonts and returns
deterministic bytes.

**[Read the manual](https://lukewilliamboswell.github.io/roc-pdf/manual/)** ·
[API reference](https://lukewilliamboswell.github.io/roc-pdf/) ·
[Latest release](https://github.com/lukewilliamboswell/roc-pdf/releases/latest)

The default `AccessibleArchive` profile writes PDF/A-4 and PDF/UA-2
declarations for supported documents. Before writing any bytes, roc-pdf checks the
document structure, metadata and embedded resources.
Standards support is best effort. See the
[output profile guide](docs/authoring.adoc#authoring-output-profiles)
for other profiles and the WTPDF accessibility declaration.

If your project needs independent certification, open a
[GitHub issue](https://github.com/lukewilliamboswell/roc-pdf/issues) to
discuss the scope, funding, and who would own the work.

<table>
<tr>
<td><a href="examples/tax-invoice/tax-invoice.pdf"><img src="examples/tax-invoice/preview.png" alt="Tax invoice preview"></a><br><a href="examples/tax-invoice/main.roc">Tax invoice source</a></td>
<td><a href="examples/business-report/business-report.pdf"><img src="examples/business-report/preview.png" alt="Business report preview"></a><br><a href="examples/business-report/main.roc">Business report source</a></td>
<td><a href="examples/warranty-letter/warranty-letter.pdf"><img src="examples/warranty-letter/preview.png" alt="Business letter preview"></a><br><a href="examples/warranty-letter/main.roc">Business letter source</a></td>
</tr>
</table>

[Browse the complete example gallery.](docs/gallery.adoc#runnable-document-gallery)

## Install

Copy the package dependency URL and compiler requirement from the
[release you choose](https://github.com/lukewilliamboswell/roc-pdf/releases),
then follow its linked authoring guide. The manual explains
[how to create your first document](docs/getting-started.adoc).

To run an example from this checkout, use the compiler named in
[`.roc-version`](.roc-version) and run:

```sh
roc examples/tax-invoice/main.roc
```

This writes `tax-invoice.pdf` in the current directory. For contributor setup,
testing and release procedures, start with the
[contributing chapter](docs/contributing.adoc).

[Release notes](https://github.com/lukewilliamboswell/roc-pdf/releases) ·
[Universal Permissive License](LICENSE)
