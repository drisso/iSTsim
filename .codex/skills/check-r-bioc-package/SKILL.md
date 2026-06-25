---
name: check-r-bioc-package
description: Run and interpret R package validation for Bioconductor-style projects. Use when Codex is asked to check, validate, release-check, submission-check, or diagnose an R package with R CMD build, R CMD check, BiocCheck, or Bioconductor package guidelines.
---

# Check R Bioc Package

## Overview

Use this skill to run a disciplined local validation pass for an R package:
build the source tarball, run `R CMD check`, then run `BiocCheck` on the
built tarball. Treat `BiocCheck` as complementary to `R CMD check`; run
`R CMD check` first.

## Workflow

1. Read project instructions first, including `AGENTS.md` and `README.md` when
   present.
2. Locate the package root. Prefer the current working directory when it
   contains `DESCRIPTION`; otherwise search upward or ask for the package path.
3. Check prerequisites without installing them silently:
   - `R` and `Rscript` must be available.
   - The R package `BiocCheck` must be installed.
   - If dependencies are missing, report the exact missing dependency and ask
     before installing packages or using network access.
4. Prefer the bundled helper script for repeatable checks:

```bash
.codex/skills/check-r-bioc-package/scripts/run_r_bioc_checks.sh --package-dir .
```

5. Use strict checks by default. Add skip flags only when appropriate for the
   local environment or project policy, and state the compromise in the final
   answer:

```bash
.codex/skills/check-r-bioc-package/scripts/run_r_bioc_checks.sh --package-dir . --no-manual
.codex/skills/check-r-bioc-package/scripts/run_r_bioc_checks.sh --package-dir . --no-build-vignettes --bioc-no-check-vignettes
```

6. For new Bioconductor submissions, include `--bioc-new-package`:

```bash
.codex/skills/check-r-bioc-package/scripts/run_r_bioc_checks.sh --package-dir . --bioc-new-package
```

7. If not using the helper script, run the same sequence manually from a clean
   output directory:

```bash
R CMD build /path/to/package
R CMD check /path/to/package_0.0.0.tar.gz
Rscript -e 'BiocCheck::BiocCheck("/path/to/package_0.0.0.tar.gz", `quit-with-status` = TRUE)'
```

## Output Review

Inspect the generated logs in this order:

1. `build.log`: package build failures block all later checks.
2. `rcmd-check.log`: `ERROR` and `WARNING` are blocking for package quality;
   `NOTE` entries require triage.
3. `bioccheck.log`: `ERROR` and `WARNING` must be addressed; most `NOTE`
   entries should also be addressed before Bioconductor submission.

Summarize the result with:

- Commands run and any skip flags used.
- Exit status for build, `R CMD check`, and `BiocCheck`.
- Paths to the check output directory, `.Rcheck` directory, and `.BiocCheck`
  directory when present.
- Blocking issues first, ordered by source and severity.
- Missing prerequisites or skipped network-dependent examples.

## Guardrails

- Do not read or write private data directories while checking examples or
  vignettes. Follow the repository's data boundary instructions.
- Do not install or update R packages unless the user asked for that or approved
  the required network access.
- Do not delete check artifacts unless the user asks. They are useful for
  reproducing failures.
- If vignettes, manuals, long-running tests, or network-dependent examples are
  skipped, make that explicit and treat the result as a partial check.

## Resources

- `scripts/run_r_bioc_checks.sh`: build, check, run `BiocCheck`, and write logs
  into a per-run output directory.
