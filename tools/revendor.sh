#!/bin/sh
# tools/revendor.sh <tag-or-commit> -- re-vendor the standard from mas-bandwidth/serialize.
#
# Copies STANDARD.md, IMPLEMENTING.md, conformance/ and conformance-controls/
# VERBATIM from a fetch of the reference at that ref (DESIGN.md, "The
# vendored standard"), then prints the diff against the tree. It never edits anything
# else: the corpus pin in DESIGN.md and SERIALIZE_REF in ci.yml are changed by
# hand, in the same commit, and make check-ci holds them equal.
set -eu

if [ $# -ne 1 ]; then
	echo "usage: tools/revendor.sh <tag-or-commit>   (for example v2.0.0)"
	exit 2
fi
ref=$1
root=$(cd "$(dirname "$0")/.." && pwd)
scratch=$root/build/revendor
rm -rf "$scratch"
mkdir -p "$root/build"
git init --quiet "$scratch"
git -C "$scratch" fetch --quiet --depth 1 https://github.com/mas-bandwidth/serialize.git "$ref"
git -C "$scratch" checkout --quiet FETCH_HEAD

rm -rf "$root/conformance" "$root/conformance-controls"
cp -R "$scratch/conformance" "$root/conformance"
cp -R "$scratch/conformance-controls" "$root/conformance-controls"
cp "$scratch/STANDARD.md" "$scratch/IMPLEMENTING.md" "$root"/

cd "$root"
git status --short -- STANDARD.md IMPLEMENTING.md conformance conformance-controls
echo "re-vendored from mas-bandwidth/serialize $ref ($(git -C "$scratch" rev-parse HEAD))"
