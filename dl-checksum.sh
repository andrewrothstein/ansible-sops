#!/usr/bin/env sh
set -e
MIRROR=https://github.com/getsops/sops/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver=$1
    local lchecksums=$2
    local os=$3
    local arch=$4
    local platform="${os}.${arch}"
    local file="sops-${ver}.${platform}"
    local url="$MIRROR/$ver/$file"
    local sum
    sum=$(awk -v f="$file" '{ n = $2; sub(/^[*]/, "", n); sub(/^.*\//, "", n); if (n == f) print $1 }' "$lchecksums")

    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$';
    then
        echo "ERROR: no valid sha256 for ${file} in sops-${ver}.checksums.txt" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver=$1
    # https://github.com/getsops/sops/releases/download/v3.13.3/sops-v3.13.3.checksums.txt
    local url="$MIRROR/$ver/sops-${ver}.checksums.txt"
    local lchecksums="$DIR/sops-${ver}.checksums.txt"

    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$url"

    printf "  %s:\n" "$ver"
    dl "$ver" "$lchecksums" darwin arm64
    dl "$ver" "$lchecksums" darwin amd64
    dl "$ver" "$lchecksums" linux amd64
    dl "$ver" "$lchecksums" linux arm64
}

for v in "${@:-v3.13.3}"
do
    dl_ver "$v"
done
