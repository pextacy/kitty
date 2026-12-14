#!/usr/bin/env bash
# Replay the README's "night out" on a deployed Kitty realm, plus one voided
# typo, so there is a real demo kitty anyone can open.
#
#   scripts/demo.sh <dev|testnet|mainnet> [realm path]
#
# Needs four gnokey keys named ada, bo, cy and di, each with a few GNOT
# (about 2 GNOT each covers fees and storage deposits; Di also sends 40 GNOT
# to settle, and gets 4 back). The realm path defaults to the one built from
# config/paths.json -> namespace.
#
# On mainnet the script asks you to type 'yes' first. That answer is read
# from the terminal (/dev/tty), never from stdin; without a terminal a
# mainnet run stops before sending anything.
#
# Environment:
#   GNOKEY_HOME             gnokey home holding the four keys (optional)
#   DEMO_KEYS="a b c d"     use other key names, in the order ada bo cy di
#   GNOKEY_PASSWORD_STDIN=1 gnokey reads each key's password from stdin, one
#                           line per transaction (local dev/testnet runs only;
#                           refused on mainnet). The 8 lines, in order:
#                             1 ada  NewKitty
#                             2 ada  AddExpense (dinner)
#                             3 bo   AddExpense (drinks)
#                             4 cy   AddExpense (taxi)
#                             5 di   AddExpense (oops)
#                             6 di   Void
#                             7 di   Settle
#                             8 bo   RecordPayment
#
# Any failed call prints gnokey's full output and stops the script.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="$ROOT/config/paths.json"

usage() {
  echo "usage: $0 <dev|testnet|mainnet> [realm path]" >&2
  exit 2
}

net="${1:-}"
case "$net" in
  dev | testnet | mainnet) ;;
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

chain_id="$(cfg networks "$net" chainId)"
remote="$(cfg networks "$net" remote)"
gnoweb="$(cfg networks "$net" gnoweb)"
realm="${2:-}"
if [[ -z "$realm" ]]; then
  ns="$(cfg namespace)"
  if [[ -z "$ns" ]]; then
    echo "Give the realm path, or set \"namespace\" in config/paths.json." >&2
    exit 1
  fi
  realm="gno.land/r/$ns/kitty"
fi

home_flag=()
[[ -n "${GNOKEY_HOME:-}" ]] && home_flag=(-home "$GNOKEY_HOME")
pw_flag=()
if [[ "${GNOKEY_PASSWORD_STDIN:-}" == "1" ]]; then
  if [[ "$net" == "mainnet" ]]; then
    echo "GNOKEY_PASSWORD_STDIN=1 is refused on mainnet: run without it and type the passwords." >&2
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

read -r -a keys <<<"${DEMO_KEYS:-ada bo cy di}"
if [[ ${#keys[@]} -ne 4 ]]; then
  echo "DEMO_KEYS needs four key names" >&2
  exit 2
fi
addr() {
  gnokey list ${home_flag[@]+"${home_flag[@]}"} |
    awk -v k="$1" '$2==k {for(i=1;i<=NF;i++) if($i=="addr:") print $(i+1)}'
}
ada="${keys[0]}" bo="${keys[1]}" cy="${keys[2]}" di="${keys[3]}"
bo_addr="$(addr "$bo")" cy_addr="$(addr "$cy")" di_addr="$(addr "$di")"
for k in "$ada" "$bo" "$cy" "$di"; do
  [[ -n "$(addr "$k")" ]] || { echo "no gnokey key named '$k'" >&2; exit 1; }
done

echo "Network: $net ($chain_id)"
echo "Realm:   $realm"
if [[ "$net" == "mainnet" ]]; then
  echo
  echo "This sends 8 transactions on mainnet with real GNOT (fees, storage, a 40 GNOT settlement)."
  if ! { : </dev/tty; } 2>/dev/null; then
    echo "No terminal to confirm on: a mainnet demo must be confirmed by hand. Nothing was sent." >&2
    exit 1
  fi
  ok=""
  read -r -p "Type 'yes' to go on: " ok </dev/tty || true
  [[ "$ok" == "yes" ]] || { echo "Nothing was sent." >&2; exit 1; }
fi

# call <key> <func> [args...] [--send amount]: prints the call's return value
# (the number in gnokey's "(N int)" line), or nothing for a void function.
call() {
  local key="$1" fn="$2"; shift 2
  local args=() send=() out status
  while [[ $# -gt 0 ]]; do
    if [[ "$1" == "--send" ]]; then send=(-send "$2"); shift 2; continue; fi
    args+=(-args "$1"); shift
  done
  if [[ ${#pw_flag[@]} -eq 0 ]]; then
    echo "-- $key: $fn (enter $key's password)" >&2
  else
    echo "-- $key: $fn" >&2
  fi
  status=0
  out="$(gk maketx call ${home_flag[@]+"${home_flag[@]}"} ${pw_flag[@]+"${pw_flag[@]}"} \
    -pkgpath "$realm" -func "$fn" ${args[@]+"${args[@]}"} ${send[@]+"${send[@]}"} \
    -gas-fee 50000ugnot -gas-wanted 50000000 \
    -broadcast -chainid "$chain_id" -remote "$remote" "$key" 2>&1)" || status=$?
  if [[ $status -ne 0 || "$out" != *"OK!"* ]]; then
    printf '%s\n' "$out" >&2
    echo "call failed: $fn (gnokey exit $status)" >&2
    exit 1
  fi
  { grep -E 'GAS USED' <<<"$out" || true; } >&2
  sed -n 's/^(\([0-9][0-9]*\) int)$/\1/p' <<<"$out" | head -n 1
}

# Open the kitty; NewKitty returns its ID.
id="$(call "$ada" NewKitty "Friday night out" "ada" "$bo_addr:bo,$cy_addr:cy,$di_addr:di")"
[[ -n "$id" ]] || { echo "could not read the new kitty's ID" >&2; exit 1; }
echo "Kitty #$id"

call "$ada" AddExpense "$id" 84 me all "#food dinner at Mama's" >/dev/null
call "$bo" AddExpense "$id" 36.5 me "ada,bo,cy" "#drinks (di was driving)" >/dev/null
call "$cy" AddExpense "$id" 20 me "cy:5,di:15" "#transport taxi home" >/dev/null
# AddExpense returns the new event's ID: void exactly that one.
oops="$(call "$di" AddExpense "$id" 10 me all "oops")"
[[ -n "$oops" ]] || { echo "could not read the ID of the expense to void" >&2; exit 1; }
call "$di" Void "$id" "$oops" "typo" >/dev/null
call "$di" Settle "$id" ada --send 40000000ugnot >/dev/null # owes 36: 4 come back
call "$bo" RecordPayment "$id" cy 3.333333 "cash at the bar" >/dev/null

echo
audit="$(gnokey query vm/qeval -data "$realm.Audit($id)" -remote "$remote" 2>&1)" || {
  printf '%s\n' "$audit" >&2
  echo "Audit query failed" >&2
  exit 1
}
echo "Audit: $(sed -n 's/^data: //p' <<<"$audit")"
echo "Open:  $gnoweb/${realm#gno.land/}:$id"
echo "Left to do on the page: cy pays ada 14.833333 GNOT (one click), then ada closes the kitty."
