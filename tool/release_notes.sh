#!/usr/bin/env bash
# Prints the text of a release page: bash tool/release_notes.sh 1.2.1
# The app only shows what is between the first two "<!-->", which GitHub hides.
set -euo pipefail

version=$1
releases=https://github.com/megameganime/JimBro/releases

# the text of this version, then of the earlier ones with the same first two numbers
changes=$(awk -v version="$version" -v releases="$releases" '
  function series(name) { sub(/\.[0-9]+$/, "", name); return name }
  { sub(/\r$/, "") }
  /^## / {
    name = substr($0, 4)
    if (name == version) { found = 1; next }
    if (!found) next
    if (series(name) != series(version)) exit
    print "<!-->\n\n## And in [v" name "](" releases "/tag/v" name ")"
    next
  }
  found
' "$(dirname "$0")/../CHANGELOG.md")
[ -n "$changes" ] || { echo "CHANGELOG.md doesn't have version $version" >&2; exit 1; }

cat <<END
Check out the [past release notes]($releases) if you're upgrading from an earlier version.

<!-->
$changes

<!-->

> [!TIP]
>
> ### Which file to download
>
> - **Android:** \`jimbro-v$version.apk\`
> - **Windows:** \`jimbro-v$version-windows-x64.zip\`. Unpack it and open \`jim_bro.exe\`
> - **Linux:** \`jimbro-v$version-linux-x64.tar.gz\`. Unpack it and open \`jim_bro\`
>
> Install a new version over the old one. Your data stays where it is.
END
