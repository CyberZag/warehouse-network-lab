#!/usr/bin/env bash
# Read-only network checks for the warehouse lab.
# Collects IP configuration, a gateway ping, a DNS lookup, and a traceroute
# into a timestamped text report. Does not change addresses, routes, or DNS.

set -u

dns_name="example.com"
trace_target=""
out_dir="reports"

usage() {
  cat <<'EOF'
Usage: net-diag.sh [-n dns-name] [-t trace-target] [-o output-dir]

  -n   Name to look up. Default: example.com
       example.com is a documentation name, so the script works before
       corp.contoso.local exists. Use -n dc01.corp.contoso.local once lab DNS is up.
  -t   Traceroute target. Default: the same value as -n
  -o   Directory for the report. Default: reports (under the current directory)

Exit codes:
  0   The report was written. This does not mean the network is healthy.
  1   The report could not be written.
  2   The command line was not valid.

The script is read-only. It does not release a DHCP lease, flush DNS, or
change routes. A failed ping is recorded in the report and the script
still exits 0 if the file was written.
EOF
}

while getopts ":n:t:o:h" opt; do
  case "$opt" in
    n) dns_name="$OPTARG" ;;
    t) trace_target="$OPTARG" ;;
    o) out_dir="$OPTARG" ;;
    h)
      usage
      exit 0
      ;;
    :)
      printf 'Missing value for -%s\n' "$OPTARG" >&2
      usage >&2
      exit 2
      ;;
    *)
      printf 'Unknown option -%s\n' "$OPTARG" >&2
      usage >&2
      exit 2
      ;;
  esac
done

shift $((OPTIND - 1))
if [[ "$#" -gt 0 ]]; then
  printf 'Unexpected argument: %s\n' "$1" >&2
  usage >&2
  exit 2
fi

if [[ -z "$dns_name" || -z "$out_dir" ]]; then
  printf 'DNS name and output directory must not be empty.\n' >&2
  usage >&2
  exit 2
fi

if [[ -z "$trace_target" ]]; then
  trace_target="$dns_name"
fi

stamp="$(date '+%Y%m%d-%H%M%S')"
if ! mkdir -p -- "$out_dir"; then
  printf 'Could not create %s\n' "$out_dir" >&2
  exit 1
fi

report="${out_dir}/net-diag-${stamp}.txt"
host_name="$(hostname 2>/dev/null || printf 'unknown')"

append() {
  printf '%s\n' "$1" >>"$report"
}

run_cmd() {
  local desc="$1"
  shift
  {
    printf '\n--- %s ---\n' "$desc"
    printf '+'
    printf ' %q' "$@"
    printf '\n'
    "$@"
    printf 'exit: %s\n' "$?"
  } >>"$report" 2>&1
}

if ! : >"$report"; then
  printf 'Could not write %s\n' "$report" >&2
  exit 1
fi

append "Warehouse network lab diagnostic report"
append "Lab, not production. Read-only. IPv4 lab checks."
append "Started: $(date '+%Y-%m-%d %H:%M:%S %Z')"
append "Hostname: ${host_name}"

append ""
append "===== IP configuration ====="
if command -v ip >/dev/null 2>&1; then
  run_cmd "addresses" ip addr
  run_cmd "routes" ip route
else
  append "The ip command is not installed."
  if command -v ifconfig >/dev/null 2>&1; then
    run_cmd "ifconfig" ifconfig
  fi
  if [[ -r /proc/net/route ]]; then
    run_cmd "kernel IPv4 routes" cat /proc/net/route
  fi
fi

append ""
append "===== Default gateway ====="
gateway=""
if command -v ip >/dev/null 2>&1; then
  gateway="$(ip -4 route show default 2>/dev/null | awk '$1 == "default" && $2 == "via" { print $3; exit }')"
fi
# Fallback when iproute2 is not installed. /proc/net/route stores the
# gateway as a little-endian hex word. Destination 00000000 is the default.
if [[ -z "$gateway" && -r /proc/net/route ]]; then
  gw_hex="$(awk '$2 == "00000000" { print $3; exit }' /proc/net/route)"
  if [[ -n "${gw_hex}" && "${gw_hex}" != "00000000" && "${#gw_hex}" -eq 8 ]]; then
    gateway="$(printf '%d.%d.%d.%d' \
      "0x${gw_hex:6:2}" "0x${gw_hex:4:2}" "0x${gw_hex:2:2}" "0x${gw_hex:0:2}")"
    append "Gateway was read from /proc/net/route because ip was not available."
  fi
fi
if [[ -n "$gateway" ]]; then
  append "Gateway used for the ping: ${gateway}"
else
  append "Gateway used for the ping: not found"
fi

append ""
append "===== Ping default gateway ====="
if [[ -z "$gateway" ]]; then
  append "Skipped. No IPv4 default gateway was found."
elif ! command -v ping >/dev/null 2>&1; then
  append "Skipped. ping is not installed."
else
  # -c 4: four probes. -W 2: wait up to 2 seconds each (iputils on Linux).
  run_cmd "ping gateway" ping -c 4 -W 2 "$gateway"
fi

append ""
append "===== DNS lookup ====="
append "Name: ${dns_name}"
if [[ -r /etc/resolv.conf ]]; then
  run_cmd "resolv.conf" cat /etc/resolv.conf
else
  append "No readable /etc/resolv.conf."
fi
if command -v resolvectl >/dev/null 2>&1; then
  run_cmd "resolvectl status" resolvectl status
fi
if command -v nslookup >/dev/null 2>&1; then
  run_cmd "nslookup" nslookup "$dns_name"
elif command -v dig >/dev/null 2>&1; then
  append "nslookup is not installed. Falling back to dig."
  run_cmd "dig" dig "$dns_name"
elif command -v getent >/dev/null 2>&1; then
  append "nslookup and dig are not installed. Falling back to getent."
  append "getent uses the system resolver and does not show which DNS server answered."
  run_cmd "getent hosts" getent hosts "$dns_name"
else
  append "No DNS lookup command is installed (nslookup, dig, or getent)."
fi

append ""
append "===== Traceroute ====="
append "Target: ${trace_target}"
append "Numeric output (-n) so a DNS problem does not stall the trace."
if command -v traceroute >/dev/null 2>&1; then
  run_cmd "traceroute" traceroute -n -w 2 -m 10 "$trace_target"
elif command -v tracepath >/dev/null 2>&1; then
  append "traceroute is not installed. Falling back to tracepath."
  run_cmd "tracepath" tracepath -n -m 10 "$trace_target"
else
  append "Neither traceroute nor tracepath is installed."
fi

append ""
append "Finished: $(date '+%Y-%m-%d %H:%M:%S %Z')"
append "A failed ping or lookup above is a finding. It is not a script failure."

printf 'Report written to %s\n' "$report"
