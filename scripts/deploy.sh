#!/usr/bin/env bash
# Deploy p/settle and r/kitty under your address namespace.
#
#   scripts/deploy.sh <dev|testnet|mainnet> <gnokey key name> [--dry-run]
#
# The source tree uses the placeholder paths gno.land/p/kitty/settle and
# gno.land/r/kitty/kitty. This script copies both packages to a temporary
# folder, rewrites the placeholder to the namespace in config/paths.json
# (your g1 address) and uploads them with `gnokey maketx addpkg`. A package
# already on chain is skipped.
#
# Mainnet paths are permanent and the deploy locks a storage deposit in real
# GNOT: the script asks you to type the namespace back before it sends. That
# answer is read from the terminal (/dev/tty), never from stdin, so it cannot
# be piped in; without a terminal a mainnet deploy stops.
# Nothing here reads or stores secrets: gnokey asks for your key password.
#
# --dry-run lints and tests the rewritten packages with $GNO (default: gno on
# PATH; point it at a mainnet-branch binary to check against mainnet), then
# simulates the p/settle upload. Nothing is broadcast.
#
# Environment:
#   GNO=/path/to/gno        gno binary for the dry run's lint and tests
#   GNOKEY_HOME             gnokey home holding the key (optional)
#   KITTY_NAMESPACE=g1...   overrides "namespace" in config/paths.json
#   GNOKEY_PASSWORD_STDIN=1 gnokey reads the key password from stdin, one
#                           line per transaction (local dev/testnet runs only;
#                           refused on mainnet). Line order:
#                             --dry-run: 1 line (the p/settle simulation).
#                             deploy:    1 line for p/settle, then 1 line for
#                                        r/kitty; a package already on chain
#                                        takes no line, and a retry after a
#                                        stale-sequence error takes 1 more
#                                        line right after the failed one.
#
# Retries: an addpkg that fails with a stale account sequence ("unauthorized"
# or "sequence" in gnokey's output) is retried once after 8 seconds. Any
# other failure (type check, gas, deposit, funds, password) stops at once:
# retrying would fail the same way and could pay the fee twice.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="$ROOT/config/paths.json"
GNO="${GNO:-gno}"

usage() {
  echo "usage: $0 <dev|testnet|mainnet> <gnokey key name> [--dry-run]" >&2
  exit 2
}

net="${1:-}"
key="${2:-}"
dry="${3:-}"
[[ -n "$key" ]] || usage
case "$net" in
  dev | testnet | mainnet) ;;
  *) usage ;;
esac
case "$dry" in
  "" | --dry-run) ;;
  *) usage ;;
esac

# cfg key [key...]: prints config/paths.json[key][key]... (no eval: the keys
# are walked one by one as plain strings).
cfg() {
  python3 -I - "$CONFIG" "$@" <<'PY'
import json, sys
path, keys = sys.argv[1], sys.argv[2:]
with open(path) as f:
    d = json.load(f)
for k in keys:
    if not isinstance(d, dict) or k not in d:
        sys.exit("config/paths.json has no " + "/".join(keys))
    d = d[k]
print(d)
PY
}

ns="${KITTY_NAMESPACE:-$(cfg namespace)}"
src_ns="$(cfg sourceNamespace)"
chain_id="$(cfg networks "$net" chainId)"
remote="$(cfg networks "$net" remote)"
gnoweb="$(cfg networks "$net" gnoweb)"
gas_fee="$(cfg deploy gasFee)"
gas_wanted="$(cfg deploy gasWanted)"
max_deposit="$(cfg deploy maxDeposit)"
home_flag=()
[[ -n "${GNOKEY_HOME:-}" ]] && home_flag=(-home "$GNOKEY_HOME")
# For scripted local runs only: read the key password from stdin.
pw_flag=()
if [[ "${GNOKEY_PASSWORD_STDIN:-}" == "1" ]]; then
  if [[ "$net" == "mainnet" ]]; then
    echo "GNOKEY_PASSWORD_STDIN=1 is refused on mainnet: run without it and type the password." >&2
    exit 1
  fi
  pw_flag=(-insecure-password-stdin)
fi

# gk runs gnokey. With GNOKEY_PASSWORD_STDIN=1 it reads exactly one line from
# the script's stdin and gives only that line to gnokey (gnokey itself would
# swallow every line at once, leaving none for the next transaction).
gk() {
  if [[ ${#pw_flag[@]} -eq 0 ]]; then
    gnokey "$@"
    return
  fi
  local pw
  if ! IFS= read -r pw; then
    echo "GNOKEY_PASSWORD_STDIN=1: no password line left on stdin" >&2
    return 1
  fi
  gnokey "$@" <<<"$pw"
}

if [[ -z "$ns" ]]; then
  echo "Set \"namespace\" in config/paths.json to your g1 address first." >&2
  exit 1
fi
if [[ ! "$ns" =~ ^g1[a-z0-9]{38}$ ]]; then
  echo "namespace must be a g1 address (username namespaces are not open yet): $ns" >&2
  exit 1
fi

# The key must own the namespace: only that address can deploy under it.
key_addr="$(gnokey list ${home_flag[@]+"${home_flag[@]}"} | awk -v k="$key" '$2==k {for(i=1;i<=NF;i++) if($i=="addr:") print $(i+1)}')"
if [[ "$key_addr" != "$ns" ]]; then
  echo "key '$key' has address '${key_addr:-?}', but the namespace is $ns" >&2
  exit 1
fi

settle_path="gno.land/p/$ns/settle"
kitty_path="gno.land/r/$ns/kitty"

echo "Network:   $net ($chain_id, $remote)"
echo "Packages:  $settle_path"
echo "           $kitty_path"

if [[ "$net" == "mainnet" && "$dry" != "--dry-run" ]]; then
  echo
  echo "Mainnet package paths are PERMANENT and the deploy locks real GNOT."
  if ! { : </dev/tty; } 2>/dev/null; then
    echo "No terminal to confirm on: a mainnet deploy must be confirmed by hand. Nothing was sent." >&2
    exit 1
  fi
  confirm=""
  read -r -p "Type the namespace to confirm: " confirm </dev/tty || true
  if [[ "$confirm" != "$ns" ]]; then
    echo "Not confirmed. Nothing was sent." >&2
    exit 1
  fi
fi

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
for pkg in p/settle r/kitty; do
  mkdir -p "$stage/$pkg"
  cp "$ROOT/$pkg"/*.gno "$ROOT/$pkg/gnomod.toml" "$stage/$pkg/"
  for f in "$stage/$pkg"/*; do
    sed -i.bak \
      -e "s#p/$src_ns/settle#p/$ns/settle#g" \
      -e "s#r/$src_ns/kitty#r/$ns/kitty#g" \
      "$f"
    rm -f "$f.bak"
  done
done

if [[ "$dry" == "--dry-run" ]]; then
  # A dry run checks the rewritten packages and simulates the first upload.
  # (r/kitty cannot be simulated before p/settle exists on the chain.)
  partial=""
  if command -v "$GNO" >/dev/null 2>&1; then
    echo
    echo "== toolchain: $(command -v "$GNO") (GNOROOT=${GNOROOT:-unset})"
    "$GNO" version || echo "($GNO version is not available)" >&2
    touch "$stage/gnowork.toml"
    echo "== lint + test (rewritten packages)"
    if ! (cd "$stage" && "$GNO" lint ./p/settle ./r/kitty && "$GNO" test ./p/settle ./r/kitty); then
      echo "Dry run failed: lint or tests failed on the rewritten packages. Nothing was sent." >&2
      exit 1
    fi
  else
    echo "gno not found: lint/tests skipped (set GNO=/path/to/gno)" >&2
    partial=1
  fi
  echo
  echo "== simulate addpkg $settle_path"
  if ! gk maketx addpkg ${home_flag[@]+"${home_flag[@]}"} ${pw_flag[@]+"${pw_flag[@]}"} \
    -pkgpath "$settle_path" -pkgdir "$stage/p/settle" \
    -gas-fee "$gas_fee" -gas-wanted "$gas_wanted" -max-deposit "$max_deposit" \
    -simulate only -broadcast -chainid "$chain_id" -remote "$remote" "$key"; then
    echo "Dry run failed: the simulated upload of $settle_path failed. Nothing was sent." >&2
    exit 1
  fi
  if [[ -n "$partial" ]]; then
    echo "Dry run PARTIAL: upload simulated, but lint and tests were skipped (gno not found). Nothing was sent."
  else
    echo "Dry run done: lint, tests and simulated upload passed. Nothing was sent."
  fi
  exit 0
fi

on_chain() {
  local q
  q="$(gnokey query vm/qfile -data "$1" -remote "$remote" 2>/dev/null || true)"
  [[ "$q" == *gnomod.toml* ]]
}

deploy() {
  local path="$1" dir="$2"
  echo
  if on_chain "$path"; then
    echo "== $path is already on $net: skipping (paths cannot be overwritten)"
    return
  fi
  echo "== addpkg $path"
  local try out status log
  log="$stage/addpkg.log"
  for try in 1 2; do
    # Output is shown live (gnokey's password prompt included) and kept in
    # $log so the failure can be classified.
    status=0
    gk maketx addpkg ${home_flag[@]+"${home_flag[@]}"} ${pw_flag[@]+"${pw_flag[@]}"} \
      -pkgpath "$path" -pkgdir "$dir" \
      -gas-fee "$gas_fee" -gas-wanted "$gas_wanted" -max-deposit "$max_deposit" \
      -broadcast \
      -chainid "$chain_id" -remote "$remote" \
      "$key" 2>&1 | tee "$log" || status=$?
    out="$(cat "$log")"
    if [[ $status -eq 0 ]]; then
      return
    fi
    # The transaction may have landed even though gnokey reported an error
    # (e.g. a timeout waiting for the block).
    if on_chain "$path"; then
      echo "($path is on chain despite the error above)"
      return
    fi
    # A transaction sent right after another can be signed with a stale
    # account sequence and come back "unauthorized": wait a block, try once
    # more. Anything else would fail the same way again: stop now.
    if [[ $try == 1 ]] && grep -qiE 'unauthorized|sequence' <<<"$out"; then
      echo "Stale account sequence: retrying in 8 seconds..." >&2
      sleep 8
      continue
    fi
    break
  done
  echo "addpkg $path failed (gnokey exit $status, attempt $try of 2; output above)." >&2
  exit 1
}

deploy "$settle_path" "$stage/p/settle"
deploy "$kitty_path" "$stage/r/kitty"

echo
echo "Done. Open: $gnoweb/r/$ns/kitty"
