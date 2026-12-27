#!/usr/bin/env bash
# Install the standalone TMDB and batch commands and their Python dependencies.
set -euo pipefail
umask 022

if [[ $# == 1 && ( $1 == -h || $1 == --help ) ]]; then
    printf 'Usage: sudo scripts/install-cli.sh\nInstalls bin/query-tmdb, bin/new-batch and .venv under /opt/prod/r3el.\n'
    exit 0
fi
if [[ $# != 0 ]]; then
    printf 'Usage: sudo scripts/install-cli.sh\n' >&2
    exit 2
fi
checkout_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
install_dir=/opt/prod/r3el

install -d -m 755 -- "$install_dir" "$install_dir/bin"
if [[ ! -x $install_dir/.venv/bin/python ]]; then
    python3 -m venv "$install_dir/.venv"
fi
"$install_dir/.venv/bin/python" -m pip install -r "$checkout_dir/requirements-cli.txt"

modules=(
    interface/TMDB.py interface/TMDBCredentials.py entity/TMDBReference.py
    cli/NewBatch.py interface/BatchControl.py interface/BatchConfiguration.py entity/BatchRequest.py
    interface/Configuration.py interface/Network.py constants/DR3el.py constants/DMessage.py
    constants/DZMQ.py zmq/ZMQClient.py zmq/ZMQMsg.py
)
for module in "${modules[@]}"; do
    install -D -m 644 -- "$checkout_dir/r3el/$module" "$install_dir/r3el/$module"
done
install -D -m 644 -- "$checkout_dir/scripts/query-tmdb.py" "$install_dir/scripts/query-tmdb.py"
install -m 644 -- "$checkout_dir/requirements-cli.txt" "$install_dir/requirements-cli.txt"
install -m 755 -- "$checkout_dir/scripts/query-tmdb" "$install_dir/bin/query-tmdb"
install -m 755 -- "$checkout_dir/scripts/new-batch" "$install_dir/bin/new-batch"

"$install_dir/bin/new-batch" --help
"$install_dir/bin/query-tmdb" --help
printf '\nInstalled commands in %s/bin: new-batch and query-tmdb\nquery-tmdb credentials: TMDB_TOKEN, /etc/r3el/tmdb.env, or ~/.tmdb.\n' "$install_dir"
