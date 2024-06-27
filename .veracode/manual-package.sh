#!/bin/bash
set -e

pushd $(dirname "$0") >/dev/null 2>&1

# Set the root. git under windows returns Windos path causing rsync to fail.
# Use a case so we can expand to more platforms if needed.
unameOut="$(uname -s)"
case "${unameOut}" in
    CYGWIN*)   
      winpath=`git rev-parse --show-toplevel`
      repo_root=`cygpath -u $winpath`
    ;;
    *)   repo_root=`git rev-parse --show-toplevel`
esac

proj_name=$(basename "$repo_root")
output_base="$repo_root/.veracode/output"
output_dir="$output_base/$proj_name"
publish_dir="$output_base/manual"

# Step 1: Make a working copy
if [ -d "$output_base" ]; then
    # If it exists, clean up its contents
    echo Deleting $output_base directory
    rm -rf $output_base
fi

# Create the directory and make copy of go source.
echo Creating copy of source into $output_dir
mkdir -p "$output_dir"
rsync -avm --include="*/" --include="*.cbl" --include="*.cob" --include="*.cobol" --include="*.pco" --include="*.cpy" --exclude="*"  "$repo_root/." "$output_dir" >/dev/null 2>&1

pushd "$output_base" >/dev/null 2>&1
# Step 3: Archive the application directory.
zip_file="$proj_name.zip"
echo Creating archive $publish_dir/$zip_file
mkdir -p "$publish_dir"
zip -r "$publish_dir/$zip_file" ./$proj_name >/dev/null 2>&1

# Delete the intermediate files
exec rm -rf "$output_dir"

popd >/dev/null 2>&1
