#!/usr/bin/env bash
# Bungkus hasil package cross86 (.tzst) menjadi paket konten Winlator (.wcp, tar.xz + profile.json).
# Pemakaian: make-wcp.sh <cross86-X.tzst> <versionName> <versionCode> <outdir> [lse|nolse]
set -euo pipefail

archive="${1:?path .tzst}"
ver_name="${2:?versionName}"
ver_code="${3:?versionCode (integer)}"
out_dir="${4:?outdir}"
lse_mode="${5:-nolse}"
desc="cross86 x86/x86-64 -> ARM64 translator (ARM64EC + WoW64)"
# Winlator membaca tag [lse] dan menolak paket ini di CPU tanpa fitur atomics (ARMv8.0).
[[ "$lse_mode" == "lse" ]] && desc="$desc [lse]"

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
tar --zstd -xf "$archive" -C "$stage"

files=()
for f in cross86-arm64ec.dll cross86-wow64.dll cross86-cache-service.exe; do
  [[ -f "$stage/$f" ]] && files+=("$f")
done
[[ " ${files[*]} " == *" cross86-arm64ec.dll "* && " ${files[*]} " == *" cross86-wow64.dll "* ]] || {
  echo "DLL cross86 tidak lengkap di $archive" >&2; exit 1; }

{
  printf '{\n  "type": "Cross86",\n  "versionName": "%s",\n  "versionCode": %s,\n' "$ver_name" "$ver_code"
  printf '  "description": "%s",\n  "files": [\n' "$desc"
  n=${#files[@]}; i=0
  for f in "${files[@]}"; do
    i=$((i+1)); sep=","; [[ $i -eq $n ]] && sep=""
    printf '    {"source": "%s", "target": "${system32}/%s"}%s\n' "$f" "$f" "$sep"
  done
  printf '  ]\n}\n'
} > "$stage/profile.json"

mkdir -p "$out_dir"
wcp="$out_dir/cross86-$ver_name.wcp"
tar -cJf "$wcp" -C "$stage" profile.json "${files[@]}"
( cd "$out_dir" && sha256sum "$(basename "$wcp")" > "$(basename "$wcp").sha256" )
echo "$wcp"
tar -tJf "$wcp"
