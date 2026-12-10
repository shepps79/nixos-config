
# PORT, SUBNET and DEFAULT_INTERFACE come from second-screen.nix.
INTERFACE=${INTERFACE:-$DEFAULT_INTERFACE}
RESOLUTION=1920x1080@1
PANEL=eDP-1
CERT="$HOME/.local/share/krdpserver/krdp.crt"
KEY="$HOME/.local/share/krdpserver/krdp.key"
STATE="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/second-screen"

fail() { printf 'second-screen: %s\n' "$*" >&2; exit 1; }
shortcut() {
    qdbus org.kde.kglobalaccel /component/kwin \
        org.kde.kglobalaccel.Component.invokeShortcut "$1"
}
running() {
    [[ -r "$STATE/pid" ]] || return 1
    read -r runner stamp < "$STATE/pid" || return 1
    [[ "$runner" =~ ^[0-9]+$ && "$stamp" =~ ^[0-9]+$ ]] || return 1
    kill -0 "$runner" 2>/dev/null || return 1
    [[ "$(awk '{print $22}' "/proc/$runner/stat" 2>/dev/null)" == "$stamp" ]]
}
server_address() {
    SERVER_IP=${SERVER_IP:-$(ip -4 -o address show dev "$INTERFACE" scope global |
        awk 'NR == 1 {split($4, address, "/"); print address[1]}')}
    [[ -n "$SERVER_IP" ]] || fail "No IPv4 address on $INTERFACE."
}
client_command() {
    [[ -r "$CERT" ]] || fail "Missing certificate: $CERT (not regenerating it)."
    local fingerprint
    fingerprint=$(python3 - "$CERT" <<'PY'
import hashlib
import pathlib
import ssl
import sys
print(hashlib.sha256(ssl.PEM_cert_to_DER_cert(pathlib.Path(sys.argv[1]).read_text())).hexdigest())
PY
    )
    printf 'Run in Debian/WSL on Windows (enter the saved RDP password when asked):\n'
    printf 'xfreerdp3 /v:%s:%s /u:win11rdp /sec:tls /from-stdin:force /cert:fingerprint:sha256:%s /f\n' \
        "$SERVER_IP" "$PORT" "$fingerprint"
}

case "${1:-start}" in
    stop)
        if running; then
            kill -TERM "$runner"
            echo 'Stopping the server and resetting zoom.'
        else
            echo 'No script-managed server is running. A manually started server is not touched.'
        fi
        exit 0 ;;
    status)
        if running; then echo "Running (launcher PID $runner)."; else echo 'Not running via this script.'; fi
        exit 0 ;;
    client)
        server_address
        client_command
        exit 0 ;;
    start) ;;
    *) fail 'Usage: second-screen [start|stop|status|client]' ;;
esac

(( EUID != 0 )) || fail 'Run as your desktop user, without sudo.'
[[ ${XDG_SESSION_TYPE:-} == wayland ]] || fail 'Start this from your logged-in KDE Wayland desktop.'
for tool in krdpserver ip ss qdbus kwriteconfig6 kscreen-doctor python3 flock; do
    command -v "$tool" >/dev/null || fail "Missing command: $tool"
done
[[ -r "$CERT" && -r "$KEY" ]] || fail 'Existing KRDP certificate/key missing; not generating replacements.'
server_address
[[ -d "${STATE%/*}" ]] || fail 'Desktop runtime directory is unavailable.'
mkdir -p "$STATE"
chmod 700 "$STATE"
exec 9>"$STATE/lock"
flock -n 9 || fail 'Already running. Use second-screen status or stop.'
[[ -z "$(ss -H -ltn "sport = :$PORT")" ]] ||
    fail "Port $PORT is already in use. Stop the old server with Ctrl+C first."
[[ $(qdbus org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded zoom) == true ]] ||
    fail 'Enable the KDE Zoom effect first.'
client_command

server_pid='' watcher_pid=''
cleanup() {
    local result=$?
    trap - EXIT INT TERM
    [[ -z "$watcher_pid" ]] || { kill "$watcher_pid" 2>/dev/null || true; wait "$watcher_pid" 2>/dev/null || true; }
    [[ -z "$server_pid" ]] || { kill "$server_pid" 2>/dev/null || true; wait "$server_pid" 2>/dev/null || true; }
    shortcut view_actual_size >/dev/null 2>&1 || true
    rm -f "$STATE/pid"
    exit "$result"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf '%s %s\n' "$$" "$(awk '{print $22}' "/proc/$$/stat")" > "$STATE/pid"

kwriteconfig6 --file kwinrc --group Effect-zoom --key ZoomFactor 1.001
qdbus org.kde.KWin /Effects org.kde.kwin.Effects.reconfigureEffect zoom
shortcut view_actual_size
shortcut view_zoom_in

# Do not pass the launcher's lock to child processes.
( exec 9>&-; exec krdpserver --plasma --virtual-monitor "$RESOLUTION" \
    --address "$SERVER_IP" --port "$PORT" --certificate "$CERT" --certificate-key "$KEY" ) &
server_pid=$!
(
    exec 9>&-
    while kill -0 "$server_pid" 2>/dev/null; do
        if kscreen-doctor -o | grep -F "Virtual-$RESOLUTION" >/dev/null; then
            kscreen-doctor "output.$PANEL.position.1920,0" "output.Virtual-$RESOLUTION.position.0,0"
            shortcut view_actual_size
            shortcut view_zoom_in
            break
        fi
        sleep 1
    done
) &
watcher_pid=$!
printf '\nServer: %s:%s (listening address from %s).\n' "$SERVER_IP" "$PORT" "$INTERFACE"
printf 'Firewall is managed by NixOS: TCP %s from %s on Ethernet/Wi-Fi.\n' "$PORT" "$SUBNET"
printf 'Keep this terminal open. Ctrl+C (or second-screen stop) stops it and resets zoom.\n'
printf 'Stopping resets visible zoom to normal; the 1.001 zoom-step setting stays saved.\n'
wait "$server_pid"
