#!/usr/bin/env bash
# ollama-box: a gum UI for running ollama (CUDA) in a rootless podman container.
# Run without arguments for the menu, or see "ollama-box help".

# Errors are handled explicitly: a cancelled gum prompt must not end the script.
set +e
set -uo pipefail

CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/ollama-box/config"
CONTAINER="ollama-box"
LABEL="ollama-box.managed"
PREVIOUS_TAG="localhost/ollama-box:previous"
ACCENT=212

# ---------- Settings (defaults, overridden by the config file) ----------

SETTING_KEYS=(IMAGE DATA_DIR BACKUP_FILE PORT CONTEXT KV_CACHE KEEP_ALIVE NETWORK SPEED_STATS)

IMAGE="docker.io/ollama/ollama:latest"
DATA_DIR="/mnt/AI/ollama"                  # Holds the "models" folder
BACKUP_FILE="/mnt/AI/ollama-image.tar"
PORT="11434"
CONTEXT="16384"
KV_CACHE="q8_0"
KEEP_ALIVE="30m"
NETWORK="online"                           # online | isolated
SPEED_STATS="on"                           # Show tokens/s after each chat reply

load_config() {
  [[ -f $CONFIG_FILE ]] || return 0
  local key value known
  # Parsed rather than sourced, so the file can never run code.
  while IFS='=' read -r key value; do
    for known in "${SETTING_KEYS[@]}"; do
      [[ $key == "$known" ]] && printf -v "$key" '%s' "$value"
    done
  done <"$CONFIG_FILE"
}

save_config() {
  local key
  mkdir -p "$(dirname "$CONFIG_FILE")" || return 1
  for key in "${SETTING_KEYS[@]}"; do
    printf '%s=%s\n' "$key" "${!key}"
  done >"$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
}

# ---------- UI helpers ----------

info() { gum style --foreground "$ACCENT" "› $*"; }
ok()   { gum style --foreground 42 "✓ $*"; }
warn() { gum style --foreground 214 "! $*" >&2; }
fail() { gum style --foreground 196 "✗ $*" >&2; return 1; }

is_tty() { [[ -t 0 && -t 1 ]]; }

confirm() {
  is_tty || { fail "This needs a confirmation. Run it in a terminal."; return 1; }
  gum confirm --selected.background "$ACCENT" "$@"
}

choose() {
  local header=$1; shift
  gum choose --height 15 --header "$header" \
    --cursor.foreground "$ACCENT" --header.foreground "$ACCENT" "$@"
}

pause() {
  echo
  gum style --faint "Press any key to go back"
  read -rsn1
}

# Run something the user may leave with Ctrl+C, without ending this script.
interruptible() {
  local status
  trap : INT
  "$@"
  status=$?
  trap - INT
  return "$status"
}

# ---------- Podman helpers ----------

state() {
  podman container inspect -f '{{.State.Status}}' "$CONTAINER" 2>/dev/null || echo missing
}

running() { [[ $(state) == running ]]; }

image_id() { podman image inspect -f '{{.Id}}' "$1" 2>/dev/null; }

# ollama inside the container. in_box is for reading output, in_box_tty for the user.
in_box() { podman exec "$CONTAINER" ollama "$@"; }

in_box_tty() {
  local flags=(-i)
  is_tty && flags+=(-t)
  podman exec "${flags[@]}" "$CONTAINER" ollama "$@"
}

active_network() {
  podman container inspect -f "{{index .Config.Labels \"$LABEL\"}}" "$CONTAINER" 2>/dev/null
}

port_in_use() { (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; }

require_running() {
  running && return 0
  is_tty || { fail "The container isn't running. Start it with: ollama-box start"; return 1; }
  confirm "The container isn't running. Start it?" || return 1
  cmd_start
}

# Prints cuda, cpu or unknown, from the line ollama logs when it starts.
gpu_mode() {
  local line
  line=$(podman logs "$CONTAINER" 2>&1 | grep 'inference compute' | tail -n 1)
  case ${line,,} in
    *library=cuda*) echo cuda ;;
    *library=cpu*)  echo cpu ;;
    *)              echo unknown ;;
  esac
}

# ---------- Container commands ----------

cmd_start() {
  if running; then ok "Already running."; return 0; fi

  if [[ ! -d $DATA_DIR ]]; then
    fail "$DATA_DIR doesn't exist. Is the drive mounted?"
    return 1
  fi
  if ! podman image exists "$IMAGE"; then
    confirm "The ollama image isn't downloaded yet. Download it now? (several GB)" || return 1
    interruptible podman pull "$IMAGE" || { fail "Download failed."; return 1; }
  fi
  if [[ $NETWORK == online ]] && port_in_use; then
    fail "Port $PORT is already in use, probably by ollama itself."
    warn "Quit 'oser', or run: doas systemctl stop ollama"
    return 1
  fi

  # Settings only apply when a container is created, so replace a stopped one.
  # Nothing is lost: models live in $DATA_DIR, outside the container.
  if [[ $(state) != missing ]]; then
    if [[ -z $(active_network) ]]; then
      fail "A container named $CONTAINER exists that this script didn't create."
      return 1
    fi
    podman rm "$CONTAINER" >/dev/null || return 1
  fi

  local args=(
    --detach --pull=never
    --name "$CONTAINER"
    --label "$LABEL=$NETWORK"
    --device nvidia.com/gpu=all
    --volume "$DATA_DIR:/root/.ollama"
    --env "OLLAMA_CONTEXT_LENGTH=$CONTEXT"
    --env "OLLAMA_KV_CACHE_TYPE=$KV_CACHE"
    --env "OLLAMA_KEEP_ALIVE=$KEEP_ALIVE"
    --env OLLAMA_FLASH_ATTENTION=1
    --env OLLAMA_NUM_PARALLEL=1
  )
  if [[ $NETWORK == isolated ]]; then
    args+=(--network none)
  else
    args+=(--publish "127.0.0.1:$PORT:11434")
  fi

  local output
  if ! output=$(podman run "${args[@]}" "$IMAGE" 2>&1); then
    fail "Podman couldn't start the container:"
    printf '%s\n' "$output" >&2
    if [[ $output == *nvidia.com/gpu* ]]; then
      warn "The GPU wasn't found. Check: doas systemctl status nvidia-container-toolkit-cdi-generator"
    fi
    return 1
  fi

  # shellcheck disable=SC2016 # Expanded by the inner bash, not here.
  if ! gum spin --title "Waiting for ollama..." -- bash -c '
      for _ in {1..60}; do
        podman exec "$1" ollama list >/dev/null 2>&1 && exit 0
        sleep 0.5
      done
      exit 1' _ "$CONTAINER"; then
    fail "ollama didn't respond within 30 seconds. See: ollama-box logs"
    return 1
  fi

  if [[ $NETWORK == isolated ]]; then
    ok "Running, isolated from the network."
  else
    ok "Running at http://127.0.0.1:$PORT"
  fi
  case $(gpu_mode) in
    cuda) ok "Using the GPU through CUDA." ;;
    cpu)  warn "ollama did NOT find the GPU and is using the CPU. See: ollama-box logs" ;;
    *)    warn "Couldn't tell whether the GPU is in use. Check 'ollama-box status' after loading a model." ;;
  esac
}

cmd_stop() {
  if ! running; then ok "Already stopped."; return 0; fi
  gum spin --title "Stopping..." -- podman stop --time 10 "$CONTAINER"
  if running; then fail "Couldn't stop the container."; else ok "Stopped. VRAM is free again."; fi
}

cmd_restart() { cmd_stop && cmd_start; }

offer_restart() {
  running || return 0
  if confirm "Restart the container now to apply this?"; then
    cmd_restart
  else
    info "It will apply the next time you start the container."
  fi
}

cmd_status() {
  local current body
  current=$(state)
  body="Container   $current"
  if [[ $current == running ]]; then
    body+=$'\n'"Version     $(in_box --version 2>/dev/null | awk 'END { print $NF }')"
    body+=$'\n'"Compute     $(gpu_mode)"
    body+=$'\n'"Network     $(active_network)"
  else
    body+=$'\n'"Network     $NETWORK"
  fi
  body+=$'\n'"Context     $CONTEXT tokens, $KV_CACHE cache"
  body+=$'\n'"Models in   $DATA_DIR"
  if podman image exists "$IMAGE"; then
    body+=$'\n'"Image       saved locally"
  else
    body+=$'\n'"Image       not downloaded"
  fi
  if command -v nvidia-smi >/dev/null; then
    body+=$'\n'"VRAM        $(nvidia-smi --query-gpu=memory.used,memory.total \
      --format=csv,noheader 2>/dev/null | head -n 1 | sed 's/, / of /')"
  fi
  gum style --border rounded --border-foreground "$ACCENT" --padding "0 2" "$body"

  [[ $current == running ]] || return 0
  local loaded
  loaded=$(in_box ps 2>/dev/null)
  if (( $(wc -l <<<"$loaded") < 2 )); then
    info "No model is loaded."
    return 0
  fi
  printf '%s\n' "$loaded"
  if [[ ${loaded#*$'\n'} == *CPU* ]]; then
    warn "Part of a model is on the CPU, which is slow. Try a smaller context:"
    warn "ollama-box cap"
  fi
}

cmd_logs() {
  [[ $(state) != missing ]] || { fail "There is no container yet."; return 1; }
  if [[ ${1:-} == -f ]]; then
    info "Following the log. Press Ctrl+C to stop."
    interruptible podman logs --tail 50 --follow "$CONTAINER"
    return 0
  fi
  if is_tty; then
    podman logs --tail 300 "$CONTAINER" 2>&1 | gum pager
  else
    podman logs --tail 300 "$CONTAINER" 2>&1
  fi
}

# ---------- Model commands ----------

model_names() { in_box list 2>/dev/null | awk 'NR > 1 { print $1 }'; }

pick_model() {
  local rows
  is_tty || [[ -t 0 ]] || { fail "Give a model name."; return 1; }
  rows=$(in_box list 2>/dev/null | awk 'NR > 1 { printf "%-60s %s %s\n", $1, $3, $4 }')
  [[ -n $rows ]] || { fail "No models yet. Download one with: ollama-box pull"; return 1; }
  gum filter --height 15 --header "$1" --placeholder "Type to search, Esc twice to cancel" \
    --indicator.foreground "$ACCENT" <<<"$rows" | awk '{ print $1 }'
}

# Sets REPLY_MODEL from the argument, or asks.
resolve_model() {
  require_running || return 1
  REPLY_MODEL=${2:-}
  [[ -n $REPLY_MODEL ]] || REPLY_MODEL=$(pick_model "$1")
  [[ -n $REPLY_MODEL ]]
}

cmd_chat() {
  resolve_model "Chat with which model?" "${1:-}" || return 1
  local args=(run "$REPLY_MODEL")
  [[ $SPEED_STATS == on ]] && args+=(--verbose)
  # Without this, ollama would try to download a mistyped name.
  if ! in_box show "$REPLY_MODEL" >/dev/null 2>&1; then
    fail "$REPLY_MODEL isn't downloaded. Get it with: ollama-box pull $REPLY_MODEL"
    return 1
  fi
  info "Type /bye to leave."
  interruptible in_box_tty "${args[@]}"
}

cmd_pull() {
  require_running || return 1
  if [[ $(active_network) == isolated ]]; then
    confirm "The container is isolated. Switch to online and restart it?" || return 1
    NETWORK=online
    save_config
    cmd_restart || return 1
  fi
  local model=${1:-}
  if [[ -z $model ]]; then
    model=$(gum input --width 70 --header "Model to download (from ollama.com, or hf.co/user/repo:quant)" \
      --placeholder "qwen3.5:9b") || return 1
  fi
  [[ -n $model ]] || return 1
  if interruptible in_box_tty pull "$model"; then
    ok "Downloaded $model"
  else
    fail "Couldn't download $model"
  fi
}

cmd_list() { require_running && in_box list; }

cmd_show() {
  resolve_model "Show details of which model?" "${1:-}" && in_box show "$REPLY_MODEL"
}

cmd_unload() {
  require_running || return 1
  local loaded model
  loaded=$(in_box ps 2>/dev/null | awk 'NR > 1 { print $1 }')
  [[ -n $loaded ]] || { ok "No model is loaded."; return 0; }
  while read -r model; do
    in_box stop "$model" >/dev/null 2>&1 && ok "Unloaded $model"
  done <<<"$loaded"
}

cmd_remove() {
  resolve_model "Delete which model?" "${1:-}" || return 1
  confirm --default=false "Delete $REPLY_MODEL from disk?" || return 1
  if in_box rm "$REPLY_MODEL" >/dev/null 2>&1; then
    ok "Deleted $REPLY_MODEL"
  else
    fail "Couldn't delete $REPLY_MODEL"
  fi
}

# Create a variant with its own context size. It shares the original's weights,
# so it takes up almost no extra disk space.
cmd_cap() {
  resolve_model "Limit the context of which model?" "${1:-}" || return 1
  local base=$REPLY_MODEL size=${2:-} name=${3:-} suggested
  if [[ -z $size ]]; then
    size=$(choose "Context size for $base" 4096 8192 16384 32768 65536) || return 1
  fi
  [[ $size =~ ^[1-9][0-9]*$ ]] || { fail "The context size must be a number."; return 1; }

  suggested=${base##*/}
  suggested=${suggested%:latest}
  suggested="${suggested//:/-}-$((size / 1024))k"
  if [[ -z $name ]]; then
    if is_tty; then
      name=$(gum input --width 70 --header "Name for the new variant" --value "$suggested") || return 1
    else
      name=$suggested
    fi
  fi
  [[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._:/-]*$ ]] || { fail "That name isn't valid."; return 1; }

  if grep -qxF -e "$name" -e "$name:latest" <<<"$(model_names)"; then
    confirm --default=false "$name already exists. Replace it?" || return 1
  fi

  # shellcheck disable=SC2016 # Expanded by the container's shell, not here.
  if printf 'FROM %s\nPARAMETER num_ctx %s\n' "$base" "$size" |
    podman exec -i "$CONTAINER" sh -c '
      file=$(mktemp) && cat >"$file" && ollama create "$1" -f "$file" >/dev/null 2>&1
      status=$?
      rm -f "$file"
      exit $status' _ "$name"; then
    ok "Created $name with a context of $size."
    info "Chat with it using: ollama-box chat $name"
  else
    fail "Couldn't create $name. Is $base downloaded?"
  fi
}

# ---------- Image commands ----------

cmd_update() {
  local before after oldest
  before=$(image_id "$IMAGE")
  interruptible podman pull "$IMAGE" || { fail "Update failed. Your current image is unchanged."; return 1; }
  after=$(image_id "$IMAGE")
  if [[ $before == "$after" ]]; then ok "Already up to date."; return 0; fi
  if [[ -n $before ]]; then
    oldest=$(image_id "$PREVIOUS_TAG")
    podman tag "$before" "$PREVIOUS_TAG"
    # Drop the version before the previous one. Podman refuses if it's in use.
    [[ -n $oldest && $oldest != "$before" && $oldest != "$after" ]] &&
      podman rmi "$oldest" >/dev/null 2>&1
    ok "Updated. The old version is kept: ollama-box rollback"
  else
    ok "Downloaded. It's saved locally, so you won't need the internet again."
  fi
  offer_restart
}

cmd_rollback() {
  local current previous
  previous=$(image_id "$PREVIOUS_TAG")
  current=$(image_id "$IMAGE")
  [[ -n $previous ]] || { fail "There is no previous version to go back to."; return 1; }
  confirm "Switch back to the previous ollama version?" || return 1
  podman tag "$previous" "$IMAGE" || return 1
  [[ -n $current ]] && podman tag "$current" "$PREVIOUS_TAG"
  ok "Switched. Run rollback again to undo it."
  offer_restart
}

cmd_backup() {
  local target=${1:-$BACKUP_FILE}
  podman image exists "$IMAGE" || { fail "The image isn't downloaded yet."; return 1; }
  if [[ -e $target ]]; then
    confirm "$target exists. Replace it?" || return 1
  fi
  # Written next to the target first, so a failure can't ruin an existing backup.
  rm -f "$target.part"
  if gum spin --show-error --title "Saving the image to $target..." -- \
    podman save --output "$target.part" "$IMAGE" && mv "$target.part" "$target"; then
    ok "Saved $target ($(du -h "$target" | cut -f1))"
  else
    rm -f "$target.part"
    fail "Backup failed."
  fi
}

cmd_restore() {
  local source=${1:-$BACKUP_FILE}
  [[ -f $source ]] || { fail "No backup found at $source"; return 1; }
  gum spin --show-error --title "Loading $source..." -- podman load --input "$source" ||
    { fail "Restore failed."; return 1; }
  if podman image exists "$IMAGE"; then
    ok "Restored from $source"
    offer_restart
  else
    fail "Loaded, but that backup doesn't contain $IMAGE"
  fi
}

# ---------- Settings ----------

edit_setting() {
  local key=$1 header=$2 pattern=$3 value
  value=$(gum input --width 70 --header "$header" --value "${!key}") || return 1
  [[ $value =~ $pattern ]] || { fail "That value isn't valid."; sleep 1.5; return 1; }
  printf -v "$key" '%s' "$value"
}

cmd_settings() {
  is_tty || { cat "$CONFIG_FILE" 2>/dev/null || info "Using the defaults."; return 0; }
  local pick value changed=false
  while true; do
    clear
    pick=$(choose "Settings" \
      "Context size     $CONTEXT" \
      "Cache precision  $KV_CACHE" \
      "Keep loaded      $KEEP_ALIVE" \
      "Network          $NETWORK" \
      "Port             $PORT" \
      "Speed stats      $SPEED_STATS" \
      "Data folder      $DATA_DIR" \
      "Backup file      $BACKUP_FILE" \
      "Image            $IMAGE" \
      "Back") || break
    case $pick in
      Context*) edit_setting CONTEXT "Default context size in tokens. Bigger uses more VRAM." '^[1-9][0-9]*$' ;;
      Cache*)
        value=$(choose "q8_0 halves the context's VRAM use compared with f16" q8_0 f16 q4_0) && KV_CACHE=$value ;;
      Keep*) edit_setting KEEP_ALIVE "How long an idle model stays in VRAM (30m, 2h, -1 = forever)" '^(-1|[0-9]+[smh]?)$' ;;
      Network*)
        value=$(choose "Isolated has no internet and no API: chat works, but downloads and Open WebUI don't" \
          online isolated) && NETWORK=$value ;;
      Port*) edit_setting PORT "Port for the API on this computer" '^[1-9][0-9]{0,4}$' ;;
      Speed*) if [[ $SPEED_STATS == on ]]; then SPEED_STATS=off; else SPEED_STATS=on; fi ;;
      Data*) edit_setting DATA_DIR "Folder that contains 'models'" '^/[^:]+$' ;;
      Backup*) edit_setting BACKUP_FILE "Where to save image backups" '^/.+$' ;;
      Image*) edit_setting IMAGE "Image, for example with a fixed version instead of latest" '^[a-z0-9][a-zA-Z0-9._:/@-]+$' ;;
      *) break ;;
    esac || continue
    save_config || { fail "Couldn't save $CONFIG_FILE"; return 1; }
    changed=true
  done
  [[ $changed == true ]] && offer_restart
  return 0
}

# ---------- Menus ----------

models_menu() {
  local pick
  while true; do
    clear
    pick=$(choose "Models" "Download a model" "List models" "Show details" \
      "Limit context (fixes slow models)" "Unload from VRAM" "Delete a model" "Back") || return 0
    case $pick in
      Download*) cmd_pull ;;
      List*)     cmd_list ;;
      Show*)     cmd_show ;;
      Limit*)    cmd_cap ;;
      Unload*)   cmd_unload ;;
      Delete*)   cmd_remove ;;
      *)         return 0 ;;
    esac
    pause
  done
}

image_menu() {
  local pick
  while true; do
    clear
    pick=$(choose "Ollama image" "Update ollama" "Go back to the previous version" \
      "Back up to a file" "Restore from a file" "Back") || return 0
    case $pick in
      Update*)    cmd_update ;;
      "Go back"*) cmd_rollback ;;
      "Back up"*) cmd_backup ;;
      Restore*)   cmd_restore ;;
      *)          return 0 ;;
    esac
    pause
  done
}

main_menu() {
  is_tty || { cmd_help; return 1; }
  local pick power
  while true; do
    clear
    cmd_status
    echo
    if running; then power=("Stop" "Restart"); else power=("Start"); fi
    pick=$(choose "What would you like to do?" "Chat" "${power[@]}" "Models" "Logs" \
      "Ollama image" "Settings" "Quit") || break
    case $pick in
      Chat)      cmd_chat; pause ;;
      Start)     cmd_start; pause ;;
      Stop)      cmd_stop; pause ;;
      Restart)   cmd_restart; pause ;;
      Models)    models_menu ;;
      Logs)      cmd_logs || pause ;;
      Ollama*)   image_menu ;;
      Settings)  cmd_settings ;;
      *)         break ;;
    esac
  done
}

cmd_help() {
  cat <<'EOF'
ollama-box: run ollama (CUDA) in a podman container

  ollama-box                        Open the menu

Container
  start | stop | restart | status
  logs [-f]                         Show the log, or follow it

Models (asks if you leave out the name)
  chat [model]
  pull [model]
  list
  show [model]
  cap [model] [size] [new-name]     Make a variant with a smaller context
  unload                            Free the VRAM
  rm [model]

Ollama image
  update | rollback
  backup [file] | restore [file]

  settings | help
EOF
}

# ---------- Entry point ----------

for tool in podman gum; do
  if ! command -v "$tool" >/dev/null; then
    echo "ollama-box needs '$tool', which isn't installed." >&2
    exit 1
  fi
done

load_config

command=${1:-menu}
[[ $# -gt 0 ]] && shift
case $command in
  menu)              main_menu ;;
  start)             cmd_start ;;
  stop)              cmd_stop ;;
  restart)           cmd_restart ;;
  status)            cmd_status ;;
  logs)              cmd_logs "$@" ;;
  chat | run)        cmd_chat "$@" ;;
  pull)              cmd_pull "$@" ;;
  list | ls)         cmd_list ;;
  show)              cmd_show "$@" ;;
  cap)               cmd_cap "$@" ;;
  unload)            cmd_unload ;;
  rm | remove)       cmd_remove "$@" ;;
  update)            cmd_update ;;
  rollback)          cmd_rollback ;;
  backup)            cmd_backup "$@" ;;
  restore)           cmd_restore "$@" ;;
  settings)          cmd_settings ;;
  help | -h | --help) cmd_help ;;
  *)                 fail "Unknown command: $command"; cmd_help >&2; exit 1 ;;
esac
