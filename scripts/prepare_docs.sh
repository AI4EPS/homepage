#!/usr/bin/env bash
# Resolve symlinks inside the submodules' docs folders before `mkdocs build`.
#
# The monorepo plugin does not follow symlinks, so a page or image reached through
# one is missing from the built site. Copy the notebooks, Markdown and images from
# the linked folders that pages rely on into place, and delete the other links.
# Data files are left out: with them the site would pass GitHub Pages' 1 GB limit.
#
# This modifies the submodule working trees; run it in CI or a throwaway checkout.
set -euo pipefail
cd "$(dirname "$0")/.."

find classes projects -type l -path '*/docs/*' -print0 |
  while IFS= read -r -d '' link; do
    case "$(basename "$link")" in
      notebooks | kubeflow)
        target="$(readlink -f "$link")"
        rm "$link"
        mkdir "$link"
        (cd "$target" && find . -type f \( -name '*.ipynb' -o -name '*.md' -o -iname '*.png' \
          -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.svg' \) -print0 |
          tar --null -T - -cf -) | tar -xf - -C "$link"
        echo "copied  $link"
        ;;
      *)
        rm "$link"
        echo "removed $link"
        ;;
    esac
  done
