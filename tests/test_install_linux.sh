#!/usr/bin/env bash

set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR=""
cleanup() {
    if [[ -n "$TMP_DIR" ]]; then
        rm -rf "$TMP_DIR"
    fi
}
trap cleanup EXIT

test_preserves_user_groupings_on_update() {
    TMP_DIR="$(mktemp -d)"

    local payload_root="$TMP_DIR/payload"
    local src="$payload_root/EDMCModernOverlay"
    mkdir -p "$src"
    printf '{}' >"$src/overlay_groupings.json"

    local dest="$TMP_DIR/EDMCModernOverlay"
    mkdir -p "$dest"
    local user_file="$dest/overlay_groupings.user.json"
    printf '{"user":"keep"}' >"$user_file"

    rsync_update_plugin "$src" "$dest"

    if [[ ! -f "$user_file" ]]; then
        echo "overlay_groupings.user.json was removed" >&2
        exit 1
    fi
    local content
    content="$(cat "$user_file")"
    if [[ "$content" != '{"user":"keep"}' ]]; then
        echo "overlay_groupings.user.json was altered: $content" >&2
        exit 1
    fi
}

test_edmc_commands() {
    is_edmc_command python3 EDMarketConnector.py
    is_edmc_command "/home/user/My Tools/bin/python3.13" -u "/opt/EDMC Tools/EDMarketConnector.py" --debug
    is_edmc_command /usr/bin/edmarketconnector
    is_edmc_command /usr/bin/python3 /usr/bin/edmarketconnector
    is_edmc_command python3 -m EDMarketConnector

    if is_edmc_command dolphin /home/user/EDMarketConnector/plugins ||
       is_edmc_command vim /src/EDMarketConnector.py ||
       is_edmc_command python3 other.py EDMarketConnector.py ||
       is_edmc_command python3 EDMarketConnectorXpy ||
       is_edmc_command python3 EDMarketConnector.py.bak; then
        echo "Unrelated command was detected as EDMC" >&2
        exit 1
    fi
}

test_edmc_recheck() (
    local running=true
    local prompted=false
    ASSUME_YES=false
    is_edmc_running() {
        if [[ "$running" == true ]]; then
            is_edmc_command python3 EDMarketConnector.py
        else
            is_edmc_command dolphin /home/user/EDMarketConnector/plugins
        fi
    }
    prompt_yes_no() {
        prompted=true
        running="$still_running"
    }
    local still_running=false
    ensure_edmc_not_running <<< "" >/dev/null
    [[ "$prompted" == true ]] || exit 1

    running=true
    still_running=true
    if (ensure_edmc_not_running <<< "") >/dev/null 2>&1; then
        echo "Installer continued while EDMC was still running" >&2
        exit 1
    fi
)

test_detection_unavailable() (
    local lookup=none output
    pgrep() {
        case "$lookup" in
            none) return 1 ;;
            error) return 2 ;;
            missing) return 127 ;;
            unreadable) echo 999999999 ;;
        esac
    }
    ASSUME_YES=false
    # No matches must continue without prompting, even with stdin closed.
    ensure_edmc_not_running </dev/null
    for lookup in error missing unreadable; do
        if (ensure_edmc_not_running <<< n) >/dev/null 2>&1; then
            echo "Installer ignored declined confirmation for $lookup" >&2
            exit 1
        fi
        ensure_edmc_not_running <<< y >/dev/null
    done
    ASSUME_YES=true
    output=$(ensure_edmc_not_running </dev/null)
    [[ "$output" == *"Continuing without automatic"* ]]
)

test_detection_fails_on_recheck() (
    local closed=false
    ASSUME_YES=false
    is_edmc_running() {
        if [[ "$closed" == true ]]; then return 2; fi
        return 0
    }
    prompt_yes_no() {
        if [[ "$closed" == true ]]; then return 1; fi
        closed=true
    }
    if (ensure_edmc_not_running <<< "") >/dev/null 2>&1; then
        echo "Installer skipped confirmation after failed recheck" >&2
        exit 1
    fi
)

MODERN_OVERLAY_INSTALLER_IMPORT=1 source "$SCRIPT_DIR/scripts/install_linux.sh"
test_preserves_user_groupings_on_update
test_edmc_commands
test_edmc_recheck
test_detection_unavailable
test_detection_fails_on_recheck
