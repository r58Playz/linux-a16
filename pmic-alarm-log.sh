#!/usr/bin/env bash
set -euo pipefail

tracefs=/sys/kernel/tracing
instance=$tracefs/instances/pmic-alarm-log
printk_switch=/proc/sys/kernel/tracepoint_printk
zone=pmh0104-i0-thermal

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

usage() {
    cat <<'EOF'
Usage: pmic-alarm-log.sh start | stop | report [boot]

Boot once with: tp_printk tp_printk_stop_on_boot
Run start as root before the workload. The kernel logs the events after
start exits. Run stop as root when finished, or report -1 after a reboot.
EOF
}

lock_tracing() {
    (( EUID == 0 )) || die "Run this command as root."
    [[ -d $tracefs/instances && -w $printk_switch ]] ||
        die "tracefs or the tracepoint printk switch is unavailable."
    exec 9>/run/lock/pmic-alarm-log.lock
    flock -x 9
}

enable_event() {
    local event=$1 filter=$2
    printf '%s\n' "$filter" > "$instance/events/$event/filter"
    printf '1\n' > "$instance/events/$event/enable"
}

stop_logging() {
    printf '0\n' > "$printk_switch"
    rmdir "$instance"
}

start_logging() {
    lock_tracing
    if [[ " $(</proc/cmdline) " != *" tp_printk "* ]]; then
        die "Boot with tp_printk tp_printk_stop_on_boot first."
    fi
    [[ ! -d $instance ]] || die "Logging is already armed. Run stop first."
    [[ $(<"$printk_switch") == 0 ]] ||
        die "Tracepoint printk is already enabled by another session."

    # The printk switch is global, so avoid forwarding other ftrace sessions.
    local enable_file
    for enable_file in "$tracefs/events/enable" "$tracefs"/instances/*/events/enable; do
        [[ -e $enable_file ]] || continue
        [[ $(<"$enable_file") == 0 ]] ||
            die "Other trace events are enabled ($enable_file). Stop that capture first."
    done

    mkdir "$instance"
    trap stop_logging EXIT
    enable_event regmap/regmap_reg_read 'name == "0-08" && reg == 0xa08'
    enable_event thermal/thermal_temperature "thermal_zone == \"$zone\""
    # THERMAL_TRIP_CRITICAL in include/uapi/linux/thermal.h.
    enable_event thermal/thermal_zone_trip "thermal_zone == \"$zone\" && trip_type == 3"
    printf '1\n' > "$instance/tracing_on"
    printf '1\n' > "$printk_switch"
    [[ $(<"$printk_switch") == 1 ]] ||
        die "The kernel did not enable tracepoint printk."

    trap - EXIT
    printf '%s\n' "PMIC kernel logging is armed. Avoid starting other trace sessions while it is active."
}

report() {
    local boot=${1:-0}
    local pattern="0-08 reg=a08 val=|thermal_zone=$zone |$zone: critical temperature reached|HARDWARE PROTECTION"
    journalctl --no-pager -k -b "$boot" -o short-monotonic --grep "$pattern" |
        awk '
            BEGIN { split("0 1 1 2 2 3 3 3", stage) }
            match($0, /0-08 reg=a08 val=[[:xdigit:]]+/) {
                status = substr($0, RSTART, RLENGTH)
                sub(/.*=/, "", status)
                high = tolower(substr("0" status, length(status), 1))
                state = (index("0123456789abcdef", high) - 1) % 8
                $0 = $0 " [alarm stage " stage[state + 1] "]"
            }
            { print }
        '
}

case ${1:-} in
    start) [[ $# == 1 ]] || die "Usage: $0 start"; start_logging ;;
    stop)
        [[ $# == 1 ]] || die "Usage: $0 stop"
        lock_tracing
        [[ ! -d $instance ]] || stop_logging
        ;;
    report) [[ $# -le 2 ]] || die "Usage: $0 report [boot]"; report "${2:-0}" ;;
    -h|--help) usage ;;
    *) usage >&2; exit 2 ;;
esac
