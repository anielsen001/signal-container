#!/usr/bin/env bash
# Build (if needed) and run Signal Desktop in podman.
# All state lives in ~/.local/share/signal-container (config, DB, keys).
set -euo pipefail
cd "$(dirname "$0")"

IMAGE=signal:latest
DATA="${SIGNAL_DATA:-$HOME/.local/share/signal-container}"
SHARE="${SIGNAL_SHARE:-$HOME/Signal-Share}"   # files you can upload/download
RUNDIR="/run/user/$(id -u)"

[[ "${1:-}" == "--build" ]] || podman image exists "$IMAGE" || set -- --build
[[ "${1:-}" == "--build" ]] && podman build --no-cache -t "$IMAGE" -f Containerfile .

mkdir -p "$DATA" "$SHARE"

args=(--rm --name signal --userns=keep-id --user "$(id -u):$(id -g)"
  --hostname signal-desktop   # stable hostname => stable linked-device identity
  -v "$DATA:/home/ubuntu/.config/Signal:Z"
  -v "$SHARE:/home/ubuntu/Downloads:Z"
  -e HOME=/home/ubuntu -e XDG_RUNTIME_DIR=/tmp/xdg
  --device /dev/dri
  --security-opt label=disable
  --network host
  -e DISPLAY -e WAYLAND_DISPLAY
  -v /tmp/.X11-unix:/tmp/.X11-unix
  -v "$RUNDIR/${WAYLAND_DISPLAY:-wayland-0}:/tmp/xdg/${WAYLAND_DISPLAY:-wayland-0}"
  -e PULSE_SERVER=unix:/tmp/xdg/pulse/native
  -v "$RUNDIR/pulse/native:/tmp/xdg/pulse/native")

[[ -n "${XAUTHORITY:-}" && -f "$XAUTHORITY" ]] && args+=(-v "$XAUTHORITY:$XAUTHORITY:ro" -e XAUTHORITY)

# Clear a leftover container (e.g. from a failed start, which --rm doesn't
# clean up), but refuse to clobber one that's actually running.
if podman container exists signal; then
  if [[ "$(podman inspect -f '{{.State.Running}}' signal)" == true ]]; then
    echo "Signal is already running (container 'signal')." >&2; exit 1
  fi
  podman rm signal >/dev/null
fi

exec podman run "${args[@]}" "$IMAGE"
