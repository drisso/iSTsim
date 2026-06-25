# Agent Instructions

## Project

Imaging-based spatial transcriptomics simulator R package

If you are in doubt about the details of the project, refer to @project_brief.md and @research_design_memo.md.

## Defaults

- Use R as the default programming language.
- Use Python when the task involves deep learning, image analysis, or libraries where Python is clearly the practical choice.
- When writing R code, follow Bioconductor-style best practices: clear function boundaries, documented inputs and outputs, vectorized code where appropriate, explicit dependencies, unit tests, and reproducible examples. For package-level work or when unsure, consult <https://contributions.bioconductor.org/>.
- Write Markdown documents as Quarto Markdown (`.qmd`) unless a plain Markdown file is explicitly required.

## Reproducibility and Testing

- Save every script used to generate any artifact in the repository.
- Document package versions and runtime dependencies so analyses can be reproduced.
- Aim for reproducible workflows across local and HPC execution.
- Test all produced code with unit tests appropriate to the language and scope of the change.

## Computing Environment

- The project may run code on a local HPC cluster managed by Slurm and equipped with GPUs.
- Prefer batch scripts and workflows that are reproducible on Slurm when work is computationally intensive.
- When it is more efficient and appropriate, use CUDA code or GPU-aware computing libraries rather than CPU-only implementations.
- Keep local and HPC execution paths documented clearly enough that a human can reproduce them.

## Research Boundaries

The agent may draft, inspect, transform, test, and review bounded artifacts such as code, scripts, tables, figures, documentation, and analysis outputs.

The human owns the research question, identification argument, data access rights, confidentiality decisions, interpretation of results, and final claims.
