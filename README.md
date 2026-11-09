Signal Desktop in a rootless podman container.

    ./run.sh            # builds on first run, then launches
    ./run.sh --build    # force rebuild (to pick up Signal updates)

State persists in `~/.local/share/signal-container` (bind-mounted to
`~/.config/Signal`). Link your phone once; it stays linked. Don't delete that
directory, and keep the container hostname stable. Open Signal on your phone
at least every few weeks or the linked device gets dropped.
