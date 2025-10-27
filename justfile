# Global settings

set shell := ["bash", "-eu", "-o", "pipefail", "-O", "nullglob", "-c"]
set unstable := true

PKG_NAME := `awk -F'"' '/^name *=/{print $2; exit}' typst.toml`
PKG_VERSION := `awk -F'"' '/^version *=/{print $2; exit}' typst.toml`

# Tool knobs (overridable by env)

TT := env_var_or_default("TT", "tt")
TT_JOBS := env_var_or_default("TT_JOBS", "4")
TYPST := env_var_or_default("TYPST", "typst")
TYPSTYLE := env_var_or_default("TYPSTYLE", "typstyle")
WATCHEXEC := env_var_or_default("WATCHEXEC", "watchexec")
FD := env_var_or_default("FD", "fd")

# Paths

BUILD_DIR := "build"
DIST_DIR := "dist"
DOCS_DIR := "docs"
EXAMPLES_DIR := "examples"
THUMBNAIL_ENTRY := "thumbnail.typ"
TEST_DIR := "tests"

# Private tool check helpers
[private]
[script('bash')]
check-typstyle:
    if ! command -v "{{ TYPSTYLE }}" >/dev/null 2>&1; then
      echo "✗ Missing typstyle formatter '{{ TYPSTYLE }}'." >&2
      exit 1
    fi

[private]
[script('bash')]
check-tt:
    if ! command -v "{{ TT }}" >/dev/null 2>&1; then
      echo "✗ Missing tytanic runner: '{{ TT }}'." >&2
      exit 1
    fi

[private]
[script('bash')]
check-typst:
    if ! command -v "{{ TYPST }}" >/dev/null 2>&1; then
      echo "✗ Missing typst compiler:'{{ TYPST }}'." >&2
      exit 1
    fi

[private]
[script('bash')]
check-watchexec:
    if ! command -v "{{ WATCHEXEC }}" >/dev/null 2>&1; then
      echo "✗ Missing '{{ WATCHEXEC }}'." >&2
      exit 1
    fi

[private]
[script('bash')]
check-fd:
    if ! command -v "{{ FD }}" >/dev/null 2>&1; then
      echo "✗ Missing '{{ FD }}'." >&2
      exit 1
    fi

# Aliases

alias t := test
alias f := fmt
alias c := check
alias b := build
alias dist := package
alias w := watch

# List just recipes
[default]
help:
    @just --list --unsorted

# Format Typst sources with typstyle.
[group('ci')]
fmt: check-typstyle
    {{ TYPSTYLE }} --inplace .

# Check formatting without modifying files.
[group('ci')]
fmt-check: check-typstyle
    {{ TYPSTYLE }} --check .

# Run the test suite via tytanic.
[group('ci')]
test: check-tt
    {{ TT }} run --jobs {{ TT_JOBS }}

# Update new snapshot outputs for tests.
[group('ci')]
update: check-tt
    {{ TT }} update

# Watch sources and rerun tests on change.
[group('dev')]
watch: check-watchexec check-tt
    {{ WATCHEXEC }} \
      --watch src \
      --watch "{{ TEST_DIR }}" \
      --watch examples \
      --watch docs \
      --ignore 'tests/**/diff/**' \
      --ignore 'tests/**/out/**' \
      --ignore 'tests/**/ref/**' \
      --delay-run 2s \
      --clear \
      -- {{ TT }} run --jobs "{{ TT_JOBS }}"

# Compile documentation to PDF.
[group('artifacts')]
docs: check-typst check-fd
    test -d "{{ DOCS_DIR }}" && { \
      mkdir -p "{{ BUILD_DIR }}/docs" && \
      {{ FD }} \
        --extension typ \
        --max-depth 1 \
        . "{{ DOCS_DIR }}" \
        --exec {{ TYPST }} compile --root . {} "{{ BUILD_DIR }}/docs/{/.}.pdf"; \
    } || true

# Render example documents to PDF.
[group('artifacts')]
examples: check-typst check-fd
    test -d "{{ EXAMPLES_DIR }}" && { \
      mkdir -p "{{ BUILD_DIR }}/examples" && \
      {{ FD }} \
        --extension typ \
        --max-depth 1 \
        . "{{ EXAMPLES_DIR }}" \
        --exec {{ TYPST }} compile --root . {} "{{ BUILD_DIR }}/examples/{/.}.pdf"; \
    } || true

# Generate the package thumbnail PNG.
[group('artifacts')]
thumbnail: check-typst
    {{ TYPST }} compile --root . --format png "{{ EXAMPLES_DIR }}/{{ THUMBNAIL_ENTRY }}" "./thumbnail.png"

# Build docs, examples, and thumbnail.
[group('artifacts')]
build: docs examples thumbnail

# Run formatting, tests, and build checks.
[group('ci')]
check: fmt-check test thumbnail

# Remove build directory and test artifacts.
[group('housekeeping')]
clean: check-fd
    rm -rf "{{ BUILD_DIR }}" "{{ DIST_DIR }}"
    {{ FD }} --no-ignore --type dir --regex '(diff|out)$' "{{ TEST_DIR }}" --exec rm -rf {}

# Package tracked files to dist/<version>.
[group('release')]
[script('bash')]
package: check check-fd
    version="{{ PKG_VERSION }}"
    out_root="{{ DIST_DIR }}"
    out_dir="${out_root}/${version}"

    mapfile -t files < <(
      {{ FD }} --hidden \
         --exclude '.git' \
         --exclude '.jj' \
         --exclude 'dist' \
         --exclude 'build' \
         --exclude 'docs' \
         --exclude 'examples' \
         --exclude 'tests' \
         --exclude 'bin' \
         --exclude 'justfile' \
         --exclude '.gitignore' \
         --exclude 'just-*' \
         --type f \
         --max-depth 10 \
         --strip-cwd-prefix \
         . || true)

    if [ "${#files[@]}" -eq 0 ]; then
      echo "No files to package." >&2
      exit 1
    fi

    rm -rf "$out_dir"
    mkdir -p "$out_dir"

    printf '%s\n' "${files[@]}" \
      | rsync -a --delete --files-from=- ./ "$out_dir"/

    echo "Packaged {{ PKG_NAME }} ${version} -> $out_dir"
