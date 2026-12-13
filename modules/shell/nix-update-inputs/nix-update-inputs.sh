cd /etc/nixos
export NIX_CONFIG="extra-experimental-features = nix-command flakes fetch-tree"

grep -rhoE 'url = "[^"]+"' modules --include=*.nix | sed -E 's/url = "(.*)"/\1/' \
  | while read -r url; do
    echo "prefetch $url"
    nix flake prefetch "$url" >/dev/null
  done

if [ -n "${1:-}" ]; then
  nix-shell . -A flake-file.sh --run "write-unflake -b nix -u $1"
else
  nix-shell . -A flake-file.sh --run "write-unflake -b nix"
fi

git --no-pager diff --stat unflake.nix
echo "Review, then nix-switch (twice after a nixpkgs update)."
