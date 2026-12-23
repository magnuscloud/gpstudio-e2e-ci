#!/bin/sh
# Test harness, not part of GP Studio's output.
#
# Runs Modernize or Migrate on one of GP Studio's sample existing pipelines
# (templates/demos/<id>) exactly as the tool ships it, then puts a minimal
# working app of the same language in place of the sample's stub app code
# (the samples are fake repositories with no source). Pipeline files are left
# exactly as GP Studio wrote them, except where e2e/patches/<module>-<demo>.py
# removes a step of the sample's own that needs an account this repo lacks.
#
#   GPSTUDIO=/path/to/gpstudio GPSTUDIO_SRC=/path/to/assets-gp-studio \
#     sh e2e/demo-run.sh OUT modernize github-actions-node
#   ... sh e2e/demo-run.sh OUT migrate jenkins-java github-actions
#
# OUT receives the result; copy it onto a branch of this repository.
set -eu
out=$1 module=$2 demo=$3 to=${4:-}
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
# The folder name is the project name GP Studio reads: keep the sample's id.
cp -R "$GPSTUDIO_SRC/templates/demos/$demo" "$work/$demo"
case $module in
  modernize) "$GPSTUDIO" modernize --dir "$work/$demo" --apply --yes ;;
  # --overwrite-edited: replace files the new pipeline brings its own of
  # (the Dockerfile), as the migration checklist says to.
  migrate) "$GPSTUDIO" migrate --dir "$work/$demo" --to "$to" --apply --yes --overwrite-edited ;;
  *) echo "module must be modernize or migrate" >&2; exit 2 ;;
esac
case $demo in
  *-node) app=node ;;
  *-java) app=java ;;
esac
cp -R "$here/apps/$app/." "$work/$demo/"
# Steps of the sample's own that need accounts this repo lacks, if any.
patch="$here/patches/$module-$demo.py"
if [ -f "$patch" ]; then (cd "$work/$demo" && python3 "$patch"); fi
mkdir -p "$out"
cp -R "$work/$demo/." "$out/"
rm -rf "$work"
