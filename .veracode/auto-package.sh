#!/bin/bash
set -e

# Determine source and target directories.
pushd $(dirname "$0") >/dev/null 2>&1

# Set the root. git under windows returns Windos path causing rsync to fail.
# Use a case so we can expand to more platforms if needed.
unameOut="$(uname -s)"
case "${unameOut}" in
    CYGWIN*)   
      winpath=`git rev-parse --show-toplevel`
      repo_root=`cygpath -w $winpath`
    ;;
    *)   repo_root=`git rev-parse --show-toplevel`
esac

output_dir="$repo_root/.veracode/output/auto"
popd

pushd $repo_root

# Run the packager.
veracode package --source $repo_root --type directory --output $output_dir --trust
