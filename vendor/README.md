# Dependency notices and assets

This directory records notices for optional independent PDF test oracles and
retains reviewed production assets. Production font and colour data are
compiled into the pure Roc package. The repository contract checker verifies
tracked binary assets against `assets/provenance.json`.

For local reproduction, explicitly provision the pinned test archives with
`python3 scripts/provision_extended_tools.py --only TOOL`. Repeat `--only` to
select multiple tools. The default archive cache is
`.roc-pdf-tmp/extended-tools/downloads/`. The script checks size and SHA-256
before retaining a download or using cached bytes. Pass `--offline` to
require a verified local cache.

The tool names are `mupdf` (builds mutool), `pdfbox` (standalone JAR),
`pdfium` and `qpdf` (Linux x64 archives), and `verapdf` (installs the
greenfield validator). Exact upstream versions, sources, hashes and licenses
are listed in [the oracle pins](../assets/local-oracles.json). The
[veraPDF corpus notice](verapdf-corpus/NOTICE.md) links the upstream test files
for corpus investigations.

## Package dependencies

The production package depends on pure Roc packages, fetched by `roc` from
their immutable release URLs; they are not vendored or bundled. The URL's
final path segment is the bundle's content hash, so a changed archive cannot
satisfy the pin. `package/main.roc` and `package/all.roc` declare the same dependencies.

| Package | Version | Release bundle | Archive SHA-256 | License | Use |
| --- | --- | --- | --- | --- | --- |
| `roc-lang/unicode` | 4.4.0 | [9qGDBYdjWTJFMhauxdUMpWHDQuzRd4E4E2dtBDHNffnS.tar.zst](https://github.com/roc-lang/unicode/releases/download/4.4.0/9qGDBYdjWTJFMhauxdUMpWHDQuzRd4E4E2dtBDHNffnS.tar.zst) | `73a7d30b8e93e08bab73b9f548df3416bda3a06c6358ba020e12c2d4d5eaddbc` | UPL-1.0 | Scalar, segmentation, bidirectional, and case analysis |
| `lukewilliamboswell/roc-deflate` | 0.4.0-rc4 | [FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst](https://github.com/lukewilliamboswell/roc-deflate/releases/download/0.4.0-rc4/FoGWbhCP9K1Qk7HA9wcSxHYTpiwTHmCpfNUZx7rAGSSk.tar.zst) | `ef6d916b1629440ef0dab40e8416014dac227aeb60c2ecf19f2a28ecddf6d77d` | Apache-2.0 | DEFLATE compression behind `package/KernelDeflate.roc` |

`roc-font` 0.3.0 resolves to commit
[`088422d75e87392799faba085c9e2fd21a9683f1`](https://github.com/lukewilliamboswell/roc-font/tree/088422d75e87392799faba085c9e2fd21a9683f1)
and the [immutable package archive](https://github.com/lukewilliamboswell/roc-font/releases/download/0.3.0/2ofTgesjS6payq9QQBJF3azSxoDW4EEjmvLVYDC8xJN8.tar.zst)
(SHA-256 `7f007de06031413bb02f1fb33b50f1c3d80fe29611827e1976899fbfca95fdcc`).
The release's [license and notices](https://github.com/lukewilliamboswell/roc-font/blob/088422d75e87392799faba085c9e2fd21a9683f1/THIRD_PARTY_LICENSES.md)
govern the shaper and its Unicode 18.0.0 data. The PDF adapter uses the
already registered exact Inter Regular bytes. The optional differential
oracle uses HarfBuzz 14.6.0 via uharfbuzz 0.56.3 and never runs from the package.

`roc-deflate` 0.4.0-rc4 (fork commit `78e74dd`) is a fork of
`niclas-ahden/roc-deflate` carrying Richard Feldman's pure-Roc port of
libdeflate (upstream `rtfeldman/roc-deflate@1b39584`), which is
byte-identical to libdeflate at levels 0 to 12. rc2's compressed output is
byte-identical to rc1's; it sizes the level 10 to 12 matchfinder buffers
to the input instead of libdeflate's fixed maximum, and works around
roc-lang/roc#11933 and roc-lang/roc#11934. rc3 builds on Roc
nightly-2026-10-18 without warnings, and rc4 reuses its tables across blocks
(level 10 allocates 30 times per stream instead of 114). Both are
byte-identical to rc2's output at every level. The package calls it from
exactly one place, `KernelDeflate.compress_raw`, at the fixed level
`KernelDeflate.level`.

Upgrade policy: move to an upstream `niclas-ahden/roc-deflate` release as soon
as one includes the libdeflate port, and treat any version or level change as
a byte-contract change: every snapshot, gallery PDF, and allocation baseline is
regenerated and reviewed, and `docs/contributor-output.adoc#contributor-output-size` records the
size and work movement.

## Example dependencies

The gallery's argument-taking Roc applications use [Weaver 0.11.0](https://github.com/lukewilliamboswell/weaver/releases/tag/0.11.0)
under UPL-1.0 with the upstream MIT notice. Each application pins the
[release bundle](https://github.com/lukewilliamboswell/weaver/releases/download/0.11.0/7CdYzjBAJmprmnK45oTpmH6BXt76ZASN2Ck5uZQEoWsK.tar.zst)
(SHA-256 `d77a3cf330aa09b7688900a11765d4760f6625887ca73bdac3e4b8bb08f55234`).

## Retained artifacts

Retained font inputs include:

- The ten static faces from the pinned roc-font release, retained as fixture
  inputs for independent font checks;
- Inter 4.1 Regular, retained byte-for-byte from its official release archive
  under OFL-1.1 as the original regression-fixture source; and
- `Roc PDF Sans Regular`, a renamed deterministic regression subset generated by
  `scripts/build_builtin_font.py` with fontTools 4.61.1. Its exact Unicode
  selection and transformation procedure are reviewable in that script. The
  modified font does not use Inter's Reserved Font Name. The script writes it to
  `package/RocPdfSans-Regular.ttf`, where the private
  `package/KernelBuiltInFont.roc` module byte-imports it for retained private
  regression fixtures, and records its length and digest in
  `assets/provenance.json`. The ordinary facade selects the pinned roc-font faces.
  Compiler-checked expects still pull the regression fixture into the bundle;
  the bundle consumer verifies that exact dependency closure and Roc's
  unchanged default 10 MiB package limit.

Current retained production color inputs are:

- `package/sRGB2014.icc`, the International Color Consortium's official sRGB
  v2 profile, retained byte-for-byte under the ICC's unrestricted
  copy/distribute/embed license. `scripts/build_srgb_profile.py` verifies it
  and emits the private `package/KernelSrgbProfile.roc` module, which
  byte-imports it, so the packaged sRGB profile is compiled package data rather
  than a runtime file dependency. Its retrieval and verification chain is recorded in
  `vendor/icc/NOTICE.md`.

Gallery examples keep the fonts they use beside their app roots, in
`examples/<name>/fonts/`, so an example directory is self-contained for a
bundle consumer. Each file is an unmodified static TTF (only the styles the
example uses) copied byte-for-byte from the official release archive below,
under OFL-1.1, with the upstream license text beside it. Because the files
are unmodified, the Reserved Font Names of the Source families do not
restrict them. Each archive was downloaded twice over HTTPS and both copies
had the SHA-256 digest listed; `assets/provenance.json` records every font
file's own length and digest.

| Family | Examples | Release archive | Archive SHA-256 |
| --- | --- | --- | --- |
| Inter 4.1 | product-brief | [Inter-4.1.zip](https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip) | `9883fdd4a49d4fb66bd8177ba6625ef9a64aa45899767dde3d36aa425756b11e` |
| Literata 3.103 | field-guide, warranty-letter | [3.103.zip](https://github.com/googlefonts/literata/releases/download/3.103/3.103.zip) | `f7fb973cafb26cf785cbebaeaf51c18f87c15a3bcf4d82a7d4857564db5b056d` |
| Noto Sans 2.015 (hinted) | release-notes | [NotoSans-v2.015.zip](https://github.com/notofonts/latin-greek-cyrillic/releases/download/NotoSans-v2.015/NotoSans-v2.015.zip) | `0c34df072a3fa7efbb7cbf34950e1f971a4447cffe365d3a359e2d4089b958f5` |
| Noto Serif 2.015 (hinted) | quarterly-report | [NotoSerif-v2.015.zip](https://github.com/notofonts/latin-greek-cyrillic/releases/download/NotoSerif-v2.015/NotoSerif-v2.015.zip) | `0e9a43c8a4b94ac76f55069ed1d7385bbcaf6b99527a94deb5619e032b7e76c1` |
| Public Sans 2.001 | brand-brief | [public-sans-v2.001.zip](https://github.com/uswds/public-sans/releases/download/v2.001/public-sans-v2.001.zip) | `88cacdf7cd03b31af8f1f83e1f51e0eb5a6052565a6c014c90c385f1ff2d13a5` |
| Source Code Pro 2.042 | brand-brief, business-report, chunked-export, operations-handbook, product-brief, release-notes | [TTF-source-code-pro-2.042R-u_1.062R-i.zip](https://github.com/adobe-fonts/source-code-pro/releases/download/2.042R-u%2F1.062R-i%2F1.026R-vf/TTF-source-code-pro-2.042R-u_1.062R-i.zip) (license from the release tag's `LICENSE.md`) | `0c85bac90d15c040b82939aa92bc8404420fccc02e37bbcb9c93a7f21abb52c6` |
| Source Sans 3 3.052 | business-report, operations-handbook, tax-invoice | [TTF-source-sans-3.052R.zip](https://github.com/adobe-fonts/source-sans/releases/download/3.052R/TTF-source-sans-3.052R.zip) (license from the `3.052R` tag's `LICENSE.md`) | `1b0dd1ec44b39f1dd98bbd153a1a3815f083639874ddee02c842bd601bad3d21` |

Earlier selections were narrowed by two package limits that are now lifted:
the font validator rejected odd-length Macintosh-platform `name` records
(IBM Plex, JetBrains Mono, Noto Sans Italic 2.015;
`docs/contributor-layout.adoc#contributor-font-inspection`), and the subsetter required the
`cvt `, `fpgm`, `gasp`, and `prep` hinting tables (Fraunces 1.000, the Source
Serif 4 desktop TTFs, unhinted Noto; `docs/contributor-layout.adoc#contributor-font-subsetting`).

Keep source font files byte-for-byte intact. When upgrading a test oracle,
review the upstream license and notices, verify the new immutable release,
update its oracle pin and attribution together, and rerun the affected
evidence. Source-font upgrades also update the tracked binary and its
provenance record in the same change.

Whole Roc/Zig toolchains, JDK distributions, and container images are too
large and platform-specific for Git. Hermetic deployments should preload those
exactly pinned dependencies into an immutable runner image.

The facade obtains Inter and Merriweather Regular/Bold/Italic/Bold Italic
and Fira Code Regular/Bold, with their OFL notices, from the pinned
`roc-font` package. These are byte-identical to the previously shipped
faces. Merriweather retains its Reserved Font Name. The copies in
`vendor/fonts/roc-font/static/` are inputs to independent font validators.
`vendor/fonts/roc-font/upstream-pins.json` records the dependency archive,
upstream releases and exact file digests. Run
`scripts/build_roc_font_instances.py --check` for offline digest checks.
Pass `--bundle PATH` to compare every fixture with the pinned archive.

The rc3 variable inputs, pins and instancing recipe remain under
`vendor/fonts/roc-font/` as historical evidence. They are not production assets
and do not enter the package bundle. See [the integration record](../docs/contributor-layout.adoc#contributor-roc-font).
