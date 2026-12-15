#!/usr/bin/env bash
# Shared helpers for the EX2A demo scripts.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT/EX2A/tools/env.sh" >/dev/null
CH="$ROOT/EX2A/challenges"

_pause() {
    if [ "${DEMO_AUTO:-0}" = "1" ]; then
        sleep 1
        return
    fi
    echo
    read -r -p "按 Enter 继续..." _
    echo
}

_title() {
    clear
    printf '\n============================================================\n'
    printf '  %s\n' "$1"
    printf '============================================================\n\n'
}

_cmd() {
    printf '\n$ %s\n' "$*"
}

_run_exp() {
    local dir="$1"
    local wait_seconds="${2:-1}"

    _cmd "cd ${dir#"$ROOT"/} && python exp.py"
    echo "（自动输入: id / echo PWNED / exit）"

    if [ "${DEMO_PIPE:-0}" = "1" ]; then
        # For testing in a sandbox without a usable /dev/ptmx.
        sed -E 's/process\(([^)]*)\)/process(\1, stdout=PIPE)/' "$dir/exp.py" > /tmp/_ex2a_demo_exp.py
        (cd "$dir" && { sleep "$wait_seconds"; echo id; sleep 0.3; echo "echo PWNED"; sleep 0.3; echo exit; } | python /tmp/_ex2a_demo_exp.py)
    else
        (cd "$dir" && { sleep "$wait_seconds"; echo id; sleep 0.3; echo "echo PWNED"; sleep 0.3; echo exit; } | python exp.py)
    fi
}
