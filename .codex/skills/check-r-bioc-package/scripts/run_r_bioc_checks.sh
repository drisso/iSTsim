#!/usr/bin/env bash
set -u

usage() {
    cat <<'USAGE'
Usage: run_r_bioc_checks.sh [options] [-- extra R CMD check args]

Options:
  --package-dir DIR            R package source directory. Default: current directory.
  --out-dir DIR                Directory for logs and check artifacts. Default: PACKAGE/check-results.
  --as-cran                    Pass --as-cran to R CMD check.
  --no-manual                  Pass --no-manual to R CMD check.
  --no-build-vignettes         Pass --no-build-vignettes to R CMD build.
  --bioc-new-package           Enable BiocCheck checks for new packages.
  --bioc-no-check-vignettes    Disable BiocCheck vignette checks.
  -h, --help                   Show this help.

Examples:
  run_r_bioc_checks.sh --package-dir .
  run_r_bioc_checks.sh --package-dir . --no-manual
  run_r_bioc_checks.sh --package-dir . --bioc-new-package -- --no-tests
USAGE
}

package_dir="."
out_dir=""
bioc_new_package="false"
bioc_no_check_vignettes="false"
build_args=()
check_args=()

while [ "$#" -gt 0 ]; do
    case "$1" in
        --package-dir)
            if [ "$#" -lt 2 ]; then
                echo "ERROR: --package-dir requires a value" >&2
                exit 2
            fi
            package_dir="$2"
            shift 2
            ;;
        --out-dir)
            if [ "$#" -lt 2 ]; then
                echo "ERROR: --out-dir requires a value" >&2
                exit 2
            fi
            out_dir="$2"
            shift 2
            ;;
        --as-cran)
            check_args+=("--as-cran")
            shift
            ;;
        --no-manual)
            check_args+=("--no-manual")
            shift
            ;;
        --no-build-vignettes)
            build_args+=("--no-build-vignettes")
            shift
            ;;
        --bioc-new-package)
            bioc_new_package="true"
            shift
            ;;
        --bioc-no-check-vignettes)
            bioc_no_check_vignettes="true"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            while [ "$#" -gt 0 ]; do
                check_args+=("$1")
                shift
            done
            ;;
        *)
            echo "ERROR: Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if ! command -v R >/dev/null 2>&1; then
    echo "ERROR: R is not available on PATH." >&2
    exit 2
fi

if ! command -v Rscript >/dev/null 2>&1; then
    echo "ERROR: Rscript is not available on PATH." >&2
    exit 2
fi

if [ ! -d "$package_dir" ]; then
    echo "ERROR: package directory does not exist: $package_dir" >&2
    exit 2
fi

package_dir="$(cd "$package_dir" && pwd -P)"
if [ ! -f "$package_dir/DESCRIPTION" ]; then
    echo "ERROR: DESCRIPTION not found in package directory: $package_dir" >&2
    exit 2
fi

if [ -z "$out_dir" ]; then
    out_dir="$package_dir/check-results"
fi
mkdir -p "$out_dir"
out_dir="$(cd "$out_dir" && pwd -P)"

run_dir="$out_dir/run-$(date +%Y%m%d-%H%M%S)"
if ! mkdir "$run_dir"; then
    echo "ERROR: could not create run directory: $run_dir" >&2
    exit 2
fi

echo "Package directory: $package_dir"
echo "Run directory: $run_dir"
echo

set +e
Rscript -e 'if (!requireNamespace("BiocCheck", quietly = TRUE)) quit(status = 1)' >/dev/null 2>&1
bioccheck_available=$?
set -e
if [ "$bioccheck_available" -ne 0 ]; then
    echo "ERROR: R package BiocCheck is not installed." >&2
    echo "Install it with: BiocManager::install(\"BiocCheck\")" >&2
    exit 2
fi

build_log="$run_dir/build.log"
check_log="$run_dir/rcmd-check.log"
bioc_log="$run_dir/bioccheck.log"

echo "Running R CMD build..."
set +e
(
    cd "$run_dir" &&
    R CMD build "${build_args[@]}" "$package_dir"
) >"$build_log" 2>&1
build_status=$?
set -e
echo "R CMD build exit status: $build_status"

if [ "$build_status" -ne 0 ]; then
    echo "Build failed. See: $build_log" >&2
    exit "$build_status"
fi

shopt -s nullglob
tarballs=("$run_dir"/*.tar.gz)
shopt -u nullglob
if [ "${#tarballs[@]}" -ne 1 ]; then
    echo "ERROR: expected exactly one built tarball in $run_dir, found ${#tarballs[@]}." >&2
    echo "See: $build_log" >&2
    exit 2
fi
tarball="${tarballs[0]}"
echo "Built tarball: $tarball"
echo

echo "Running R CMD check..."
set +e
(
    cd "$run_dir" &&
    R CMD check "${check_args[@]}" "$tarball"
) >"$check_log" 2>&1
check_status=$?
set -e
echo "R CMD check exit status: $check_status"
echo

echo "Running BiocCheck..."
set +e
BIOCCHECK_PACKAGE="$tarball" \
BIOCCHECK_DIR="$run_dir" \
BIOCCHECK_NEW_PACKAGE="$bioc_new_package" \
BIOCCHECK_NO_CHECK_VIGNETTES="$bioc_no_check_vignettes" \
Rscript -e '
pkg <- Sys.getenv("BIOCCHECK_PACKAGE")
check_dir <- Sys.getenv("BIOCCHECK_DIR")
new_package <- identical(Sys.getenv("BIOCCHECK_NEW_PACKAGE"), "true")
no_check_vignettes <- identical(Sys.getenv("BIOCCHECK_NO_CHECK_VIGNETTES"), "true")
args <- list(
    package = pkg,
    checkDir = check_dir,
    callr = TRUE,
    `quit-with-status` = TRUE
)
if (new_package) {
    args[["new-package"]] <- TRUE
}
if (no_check_vignettes) {
    args[["no-check-vignettes"]] <- TRUE
}
do.call(BiocCheck::BiocCheck, args)
' >"$bioc_log" 2>&1
bioc_status=$?
set -e
echo "BiocCheck exit status: $bioc_status"
echo

echo "Logs:"
echo "  build:     $build_log"
echo "  R check:   $check_log"
echo "  BiocCheck: $bioc_log"
echo "  run dir:   $run_dir"

if [ "$check_status" -ne 0 ] || [ "$bioc_status" -ne 0 ]; then
    exit 1
fi

exit 0
