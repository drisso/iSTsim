# Research Design Memo

## Research question

Can an R package simulate realistic imaging-based spatial transcriptomics data
by combining learned cell-shape models, spatial point-process models, and
cell-level gene count generation? Which user-controlled simulation options best
preserve observable properties of public Xenium example data while still
allowing controlled perturbations?

## Motivation and literature context

Imaging-based spatial transcriptomics workflows depend on segmentation,
cell-shape geometry, molecule assignment, spatial structure, and gene count
variation. Benchmarking these workflows is difficult when private imaging,
segmentation, or expression data cannot be shared. A reusable R simulator can
provide synthetic but realistic cell boundaries, spatial arrangements, molecule
or count outputs, and conversion paths into common Bioconductor spatial data
objects.

The project starts from the public `stellfou` workflow, which demonstrates
elliptical Fourier analysis of cell and nucleus segmentations in spatial
transcriptomics data. The package design will convert that modeling idea into a
simulation harness calibrated on public Xenium example data and exposed through
documented, reproducible R package functions.

**Key references (3-5):**

1. `stellfou` public package and site: <https://vjcitn.github.io/stellfou/>
   and <https://github.com/vjcitn/stellfou>.
2. `SFEData::XeniumOutput("v2")`: public Xenium demonstration data exposed
   through <https://github.com/pachterlab/SFEData>.
3. `SpatialFeatureExperiment::readXenium()`: canonical R interface for reading
   10x Xenium output into `SpatialFeatureExperiment` objects,
   <https://pachterlab.github.io/SpatialFeatureExperiment/reference/readXenium.html>.
4. `Momocs` and related R tooling for elliptical Fourier descriptors and shape
   analysis.
5. Bioconductor package-development guidance for reproducible R packages,
   tests, vignettes, and documented dependencies.

## Hypothesis / hypotheses

- **H1:** A simulator calibrated on the public Xenium example used by
  `stellfou` can generate synthetic cell boundaries, spatial cell fields, and
  cell by gene count matrices that preserve selected observable properties of
  the source data, such as shape summaries, point-pattern summaries, library
  sizes, sparsity, and gene-level count distributions.
- **H2:** User-controlled options for seed, number of cells, tissue window,
  point-process family, shape model, gene panel, expression model,
  overdispersion, dropout or detection efficiency, and output format can support
  controlled perturbations without violating deterministic reproducibility,
  geometry validity, or count-matrix consistency.

## Data description

| Field | Description |
| --- | --- |
| Source | Public `stellfou` package and site; public Xenium example data loaded through `SFEData::XeniumOutput("v2")`; `SpatialFeatureExperiment::readXenium()` as the canonical reader; optional future public imaging-based spatial transcriptomics examples from `SFEData`, Bioconductor experiment packages, or vendor examples. |
| Access | Public R packages, pkgdown documentation, source repositories, and public example data. Downloaded vendor-style output and package caches must stay outside git unless a small public fixture is explicitly created. |
| Key variables | Cell and nucleus segmentation geometries, cell boundary coordinates, elliptical Fourier descriptors, cell centroids, tissue window, point-process parameters, gene identifiers, count matrices, cell metadata, optional transcript coordinates, simulated latent expression states or cell types, detection/dropout parameters, and output object class. |
| Sample | Initial calibration on the public Xenium demonstration output used by `stellfou`; optional later calibration on additional public imaging-based spatial transcriptomics datasets. |
| Unit of observation | Calibration units are source cells, cell boundaries, nuclei, transcripts, and gene counts. Simulation output units are synthetic cells, synthetic transcripts or molecules, and cell by gene count entries. |
| Treatment group | Not a causal treatment design. Simulation conditions define controlled perturbation arms, such as alternative point processes, shape models, dropout levels, gene panels, or count-generation settings. |
| Comparison group | Baseline simulation settings calibrated to the public Xenium example, compared with perturbed simulation settings and source-data summaries. |
| Timing | No longitudinal timing in the first design. Runtime workflows should be reproducible locally and, for intensive fits or simulations, on Slurm/HPC. |
| Outcome | Synthetic cell shapes, spatial cell fields, molecule-level outputs when requested, cell by gene count matrices, and converted `SpatialFeatureExperiment`, `SingleCellExperiment`, or base matrix objects. Validation outcomes include deterministic seeds, expected dimensions, valid geometries, count consistency, and agreement with selected source-data summaries. |
| Confidentiality boundary | Public data and synthetic teaching data only. Agents must not read or edit unpublished tissue images, private segmentations, patient-level metadata, institution data, embargoed manuscripts, `.env`, `data/raw/`, `data/private/`, `cache/`, local Bioconductor caches, or downloaded vendor output not explicitly copied into a small public fixture. |

## Empirical / theoretical strategy

This is a simulation and software-methods project rather than a causal
empirical study. The first package prototype should use the public Xenium
example from `SFEData` as a calibration source matching the upstream `stellfou`
example. The workflow should:

1. Load public Xenium output with `SpatialFeatureExperiment::readXenium()`.
2. Extract cell and nucleus boundary information and derive shape descriptors.
3. Estimate reusable shape-model parameters from elliptical Fourier
   descriptors.
4. Simulate new cell outlines from the fitted shape model.
5. Generate cell centroids inside a user-specified tissue window using selected
   point-process families.
6. Assign cell types or latent expression states when requested.
7. Simulate transcript-level or cell-level count outcomes with configurable
   expression, overdispersion, dropout, or detection-efficiency settings.
8. Aggregate molecule-level output into cell by gene count matrices.
9. Return outputs as base matrices and, where appropriate,
   `SingleCellExperiment` or `SpatialFeatureExperiment` objects.

The design should favor explicit R function boundaries, documented inputs and
outputs, deterministic seed handling, vectorized code where appropriate, and
unit tests aligned with Bioconductor-style package practice.

## Identification strategy (if applicable)

This project does not make a causal identification claim. The relevant
estimand-like target is simulation fidelity with respect to pre-specified,
observable summaries of public calibration data, not a biological or clinical
effect.

Key assumptions:

- Public Xenium example data are adequate for the first calibration target and
  for demonstrating the package interface.
- Selected summaries of source geometry, spatial structure, and expression
  counts are sufficient proxies for the realism required by downstream
  workflow-benchmarking examples.
- Synthetic perturbations are interpreted as controlled software inputs, not as
  evidence about the true tissue-generating process.

Threats:

- A simulator can match marginal summaries while failing to reproduce important
  joint dependencies among cell shape, spatial position, cell state, and gene
  expression.
- Calibration on a single public Xenium example may not generalize across
  tissues, technologies, segmentation pipelines, or gene panels.
- Downloaded public data and local caches can accidentally become
  non-reproducible or too large for git if cache boundaries are not enforced.
- Synthetic data can be mistaken for biological evidence unless documentation
  clearly separates software validation from biological interpretation.

## Expected results

The expected research output is an installable R package with `DESCRIPTION`,
`NAMESPACE`, `R/`, `man/`, `tests/testthat/`, and `vignettes/`. The package
should include exported functions for fitting source-data summaries, simulating
cell shapes, simulating spatial point patterns, generating counts, and
converting outputs to `SpatialFeatureExperiment`, `SingleCellExperiment`, or
base matrix objects.

The first public example workflow should load `SFEData::XeniumOutput("v2")`,
estimate simulation parameters, generate synthetic cells, and return a cell by
gene count matrix. Verification evidence should cover deterministic seeds,
object dimensions, geometry validity, count-matrix consistency, and the absence
of bundled private data. A package vignette should document assumptions, user
options, limitations, and an adoption checklist for additional public
imaging-based spatial transcriptomics datasets.

## Limitations and robustness

The simulator is not expected to make biological claims about source tissues, to
replace full vendor pipelines, or to benchmark every spatial transcriptomics
simulator. The first version is limited to public calibration data and selected
observable summaries. Large vendor output directories should remain out of git,
and network-dependent examples should be skipped or use caches outside the
repository.

Robustness checks should include:

- Deterministic output under fixed seeds.
- Expected dimensions for cells, genes, molecules, and output objects.
- Valid polygon or boundary geometries after shape simulation.
- Count-matrix consistency between transcript-level and aggregated outputs.
- Comparisons between source and simulated summaries for shape descriptors,
  centroid distributions, point-pattern summaries, library sizes, gene totals,
  sparsity, and dropout or detection settings.
- Tests that package examples do not require private data, secrets, or bundled
  raw vendor directories.

## Agent and verification notes

- Files agents may read: `AGENTS.md`, `project_brief.md`,
  `research_design_memo.md`, future package planning files, public package
  documentation, and small public fixtures explicitly committed to the
  repository.
- Files agents may edit: `project_brief.md`, `research_design_memo.md`, future
  planning documents, and package files such as `README.md`, `DESCRIPTION`,
  `NAMESPACE`, `R/`, `man/`, `tests/testthat/`, `vignettes/`, and `docs/` after
  a scoped issue authorizes package implementation.
- Files agents must not touch: `.env`, unpublished tissue images, private
  segmentations, patient-level metadata, institution data, embargoed
  manuscripts, local package caches, or downloaded vendor output not explicitly
  copied into a small public example fixture.
- Raw data folders excluded: `data/raw/`, `data/private/`, `cache/`, local
  Bioconductor caches, and any downloaded vendor output directory.
- Verification command or reviewer: For this memo, manually compare against
  `project_brief.md` and the Padova `templates/research_design_memo.md`
  structure. For future package work, run `R CMD check`, focused `testthat`
  tests, and vignette/example checks with network-dependent data downloads
  skipped or cached outside git.
- Human-only claims to review: final research question, simulation-fidelity
  targets, data access rights, confidentiality decisions, interpretation of
  validation summaries, biological claims, and final manuscript or package
  claims.
