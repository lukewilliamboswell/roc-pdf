# Roc compiler compatibility

Use the [.roc-version](../.roc-version) compiler for fixture baselines. Review
changes with the [fixture procedure](../docs/testing.adoc#review-fixture-changes).

[Release checks](workflows/checks.yml) test the candidate bundle with the
latest numbered Roc release. The [nightly workflow](workflows/nightly.yml)
checks the latest published final package with the latest Roc nightly on
Linux and macOS. It tracks failures in one issue. To reproduce a failure,
dispatch the workflow with both recorded tags.

See [publication and compiler checks](../docs/contributor-reference.adoc#contributor-automation-publication)
and the [shared repository settings](https://lukewilliamboswell.github.io/roc-automation/settings.html).
