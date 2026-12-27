#!/usr/bin/env bash
# Deploy R3el's batch and control services after account/DB provisioning.
set -euo pipefail
umask 022

usage() {
    printf 'Usage: sudo scripts/install-services.sh\n'
}
fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}
if [[ $# == 1 && ( $1 == -h || $1 == --help ) ]]; then
    usage
    exit 0
fi
[[ $# == 0 ]] || { usage >&2; exit 2; }
[[ $EUID == 0 ]] || fail "Run service installation as root."
checkout_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
install_dir=$(cd -- "$checkout_dir" && python3 -B - <<'PY'
from pathlib import Path
from r3el.constants.DR3el import DR3el

path = Path(DR3el.BASE_DIR)
checkout = Path.cwd().resolve()
resolved = path.resolve()
if not path.is_absolute() or len(resolved.parts) < 4 or resolved == checkout or resolved in checkout.parents or checkout in resolved.parents:
    raise SystemExit("DR3el.BASE_DIR must be an absolute installation path separate from the checkout, at least three levels deep.")
print(resolved)
PY
)
[[ -d $install_dir && -f /etc/r3el/database.env ]] || fail "Run install.sh first."
getent passwd r3el >/dev/null || fail "Run install.sh first to create the r3el account."
getent group r3el >/dev/null || fail "Missing r3el group; run install.sh first."

# Validate/create production listener settings before stopping any services.
(cd -- "$checkout_dir" && python3 -B -m r3el.interface.Configuration --prepare)
chmod 644 -- "$install_dir/conf/r3el.json"

python3 -B "$checkout_dir/scripts/install-tmdb.py"

if [[ ! -x $install_dir/.venv/bin/python ]]; then
    python3 -m venv "$install_dir/.venv"
fi
"$install_dir/.venv/bin/python" -m pip install -r "$checkout_dir/requirements.txt"
chgrp -R r3el "$install_dir/.venv"
chmod -R g+rX "$install_dir/.venv"
# Deploy the modules and presentation assets used by both R3el services.
modules=(
    cli/NewBatch.py
    server/R3elServer.py
    server/ControlServer.py server/EventPages.py
    server/ReplyReasoning.py
    server/static/r3el.png server/templates/control.html server/templates/logo.html
    server/templates/workspace.html server/templates/workspace_error.html
    server/templates/catalogue.html server/templates/catalogue_movie.html server/templates/catalogue_error.html
    server/templates/base.html server/templates/styles.html server/templates/local_time.html
    server/templates/events.html server/templates/event.html server/templates/error.html
    server/templates/messages/default.html
    server/templates/messages/files_retrieved.html
    server/templates/messages/batch_failed.html
    server/templates/messages/batch_started.html
    server/templates/messages/batch_completed.html
    server/templates/messages/attempt_started.html
    server/templates/messages/attempt_failed.html
    server/templates/messages/reply_received.html
    server/templates/messages/prompt_sent.html
    server/templates/messages/multiple_choice_prompt_sent.html
    server/templates/messages/current_date_prompt_sent.html
    server/templates/messages/tool_completed.html
    server/templates/messages/tool_started.html
    server/templates/messages/submission_accepted.html
    server/templates/messages/multiple_choice.html
    server/templates/messages/submission_rejected.html
    server/templates/messages/tool_received.html
    server/templates/messages/item_started.html
    server/templates/messages/item_completed.html
    server/templates/messages/batch_cancelled.html
    server/templates/messages/tmdb_search.html server/templates/messages/tmdb_result.html
    server/templates/messages/file_copy.html server/templates/messages/file_delete.html server/templates/messages/file_move.html server/templates/messages/artifact_download.html
    server/templates/messages/db_create_record.html
    server/templates/messages/tmdb_details.html
    server/templates/messages/directory_scan_started.html server/templates/messages/directory_scan_completed.html
    server/templates/messages/directories_scanned.html server/templates/messages/batch_resumed.html
    server/templates/messages/identification_group_completed.html
    app/TVEpisodeMapping.py app/prompts/DirectoryEpisodesTV.py
    app/Prompt.py
    app/BatchControlHandler.py app/BatchProcessor.py app/BatchRunner.py app/MessageHandler.py
    interface/Configuration.py interface/Network.py interface/BatchConfiguration.py interface/BatchControl.py entity/BatchRequest.py constants/DMessage.py
    app/BatchIdentification.py app/ToolConversation.py app/MovieSelection.py app/MultipleChoiceHandler.py app/MatchingJobs.py
    app/EditCatalogueMovie.py interface/CatalogueEditDb.py interface/CatalogueEditFiles.py
    app/RetryIdentification.py app/ClearWorkspace.py app/DeleteCatalogue.py
    interface/CatalogueDeletionDb.py interface/CatalogueFileDeletion.py
    activity/TVPattern.py activity/TVSchema.py app/TVImport.py
    app/prompts/DirectoryContextTV.py app/prompts/DirectoryMovieYear.py entity/CatalogueSeries.py
    interface/TVCatalogue.py interface/TVCatalogueDb.py
    activity/DirectoryDiscovery.py activity/DirectoryMediaMove.py interface/DirectoryFiles.py interface/SourceDirectoryCleanup.py
    entity/MediaAttachment.py app/prompts/DirectoryContextTwoParts.py
    app/SubmissionHandler.py app/ValidateIdentification.py
    app/prompts/CurrentDate.py app/prompts/Focus.py app/prompts/FileContext.py app/prompts/SubmitIdentificationPrompt.py
    app/prompts/InvalidIdentification.py app/prompts/MultipleChoice.py app/prompts/Example.py
    app/tools/__main__.py app/tools/server.py
    app/tools/SubmitIdentification.py app/tools/SubmitMultipleChoice.py
    interface/LLM.py interface/IdentificationTools.py interface/MCPTools.py
    entity/Identification.py activity/EventWriter.py constants/DZMQ.py
    zmq/ZMQClient.py zmq/ZMQServer.py zmq/ZMQMsg.py
    constants/DR3el.py constants/DLlama.py constants/DDbMgr.py constants/DEventCategory.py constants/DEventName.py
    entity/EventCategory.py entity/LogEvent.py
    interface/DbMgr.py interface/EventLogDb.py interface/FileMgr.py
    activity/EventSchema.py activity/EventReport.py activity/ServerLifecycle.py
    activity/WorkspaceSchema.py interface/WorkspaceDb.py
    activity/CatalogueSchema.py interface/CatalogueDb.py interface/WatchedDb.py interface/TMDBCatalogue.py entity/CatalogueMovie.py
    activity/MovieFormats.py activity/MovieNaming.py interface/CatalogueFiles.py entity/MovieFiles.py
    entity/BatchStopped.py
    entity/MediaFile.py entity/MediaFileBatch.py
    entity/MediaFileAction.py activity/BatchPreparation.py
    entity/TMDBMatch.py interface/TMDB.py interface/TMDBCredentials.py app/BatchMatching.py
    server/templates/match.html
    entity/TMDBReference.py interface/TMDBReferenceDb.py
    activity/TMDBReferenceSchema.py activity/TMDBReferenceRefresh.py server/MatchResults.py
)
# Stop previous services before replacing their modules. Batches are started manually.
for unit in r3el-server.service r3el-control.service; do
    if [[ -e /etc/systemd/system/$unit || -L /etc/systemd/system/$unit ]]; then
        systemctl stop "$unit"
    fi
done
for module in "${modules[@]}"; do
    install -D -m 644 -- "$checkout_dir/r3el/$module" "$install_dir/r3el/$module"
done
install -m 644 -- "$checkout_dir/requirements.txt" "$install_dir/requirements.txt"
install -m 644 -- "$checkout_dir/requirements-cli.txt" "$install_dir/requirements-cli.txt"
install -D -m 755 -- "$checkout_dir/scripts/services.sh" "$install_dir/scripts/services.sh"
install -D -m 755 -- "$checkout_dir/scripts/query-tmdb.py" "$install_dir/scripts/query-tmdb.py"
install -D -m 755 -- "$checkout_dir/scripts/new-batch" "$install_dir/bin/new-batch"

# Read credentials as data and initialize the schema explicitly before any batch is started.
"$install_dir/.venv/bin/python" - "$install_dir" <<'PYSCHEMA'
import os
from pathlib import Path
import subprocess
import sys

environment = os.environ.copy()
for line in Path('/etc/r3el/database.env').read_text().splitlines():
    key, value = line.split('=', 1)
    environment[key] = value
for line in Path('/etc/r3el/tmdb.env').read_text().splitlines():
    key, value = line.split('=', 1)
    environment[key] = value
subprocess.run([sys.executable, '-B', '-m', 'r3el.activity.EventSchema'],
               cwd=sys.argv[1], env=environment, check=True)
subprocess.run([sys.executable, '-B', '-m', 'r3el.activity.WorkspaceSchema'],
               cwd=sys.argv[1], env=environment, check=True)
subprocess.run([sys.executable, '-B', '-m', 'r3el.activity.CatalogueSchema'],
               cwd=sys.argv[1], env=environment, check=True)
subprocess.run([sys.executable, '-B', '-m', 'r3el.activity.TMDBReferenceRefresh'],
               cwd=sys.argv[1], env=environment, check=True)
PYSCHEMA

unit_dir=$(mktemp -d)
trap 'rm -rf -- "$unit_dir"' EXIT
python3 - "$checkout_dir" "$install_dir" "$unit_dir" <<'PY'
from pathlib import Path
import sys

checkout, app, target = sys.argv[1:]
sys.path.insert(0, checkout)
from r3el.constants.DLlama import DLlama
# Escape paths for systemd's quoted values and specifier expansion.
app = app.replace('\\', '\\\\').replace('"', '\\"').replace('%', '%%')
for unit in ('r3el-server.service', 'r3el-control.service'):
    source = Path(checkout) / 'systemd' / unit
    (Path(target) / unit).write_text(source.read_text().replace('@APP@', app).replace('@LLM_PORT@', str(DLlama.PORT)))
PY
systemd-analyze verify "$unit_dir/r3el-server.service" "$unit_dir/r3el-control.service"
for unit in r3el-server.service r3el-control.service; do
    install -m 644 -- "$unit_dir/$unit" "/etc/systemd/system/$unit"
done
systemctl daemon-reload
systemctl disable r3el-server.service
systemctl enable --now r3el-control.service
control_port=$(cd -- "$checkout_dir" && python3 -B -c 'from r3el.interface.Network import Network; print(Network.binding("http")[1])')
printf 'R3el Control started: http://<server>:%s/\n' "$control_port"
printf 'Installed idle r3el-server.service at %s.\n' "$install_dir"
llm_port=$(cd -- "$checkout_dir" && python3 -B -c 'from r3el.constants.DLlama import DLlama; print(DLlama.PORT)')
printf 'Model inference is managed separately by LlamaSrv: https://llamasrv.osoyalce.com/\n'
printf 'The default R3EL_LLM_URL uses LlamaSrv inference at http://127.0.0.1:%s; /etc/r3el/server.env can override it.\n' "$llm_port"
printf 'Start LlamaSrv separately and wait for the configured model URL /health to return HTTP 200 before starting r3el-server.service.\n'
