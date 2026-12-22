# Shared interactive Bash and Zsh helpers.
if [[ -z ${VIRTUAL_ENV:-} && -z ${CONDA_PREFIX:-} && -x "$HOME/.local/share/uv/shell/bin/python" ]]; then
    case ":$PATH:" in
        *":$HOME/.local/share/uv/shell/bin:"*) ;;
        *) export PATH="$HOME/.local/share/uv/shell/bin:$PATH" ;;
    esac
fi

ua() {
    local target="${1:-.venv}"
    case "$target" in
        .*|*/*) ;;
        *) target="$HOME/.local/share/uv/envs/$target" ;;
    esac
    if [[ ! -f "$target/bin/activate" ]]; then
        if [[ -e "$target" ]]; then echo "Missing $target/bin/activate" >&2; return 1; fi
        uv venv --managed-python --seed -- "$target" || return
    fi
    # shellcheck source=/dev/null
    . "$target/bin/activate"
}
ca() { ua "$@"; }
pip() {
    if [[ -n ${VIRTUAL_ENV:-} && ! -x "$VIRTUAL_ENV/bin/pip" ]]; then uv pip "$@"
    else python -m pip "$@"; fi
}
uaz() {
    local target="${1:-}"
    if [[ -z "$target" ]]; then echo "Pass a project name or path" >&2; return 1; fi
    if [[ ! -d "$target" ]]; then target=$(zoxide query -- "$target") || return; fi
    [[ -n "$target" ]] && cd -- "$target" && ua
}
caz() { uaz "$@"; }
uvenvs() { if [[ -d "$HOME/.local/share/uv/envs" ]]; then command ls -1 "$HOME/.local/share/uv/envs"; fi; }
balanced() (
    local workers key current
    workers=$(( $(getconf _NPROCESSORS_ONLN 2>/dev/null || sysctl -n hw.logicalcpu || echo 2) / 2 ))
    (( workers > 0 )) || workers=1
    for key in OMP_NUM_THREADS OPENBLAS_NUM_THREADS MKL_NUM_THREADS NUMEXPR_NUM_THREADS RAYON_NUM_THREADS CARGO_BUILD_JOBS CMAKE_BUILD_PARALLEL_LEVEL GOMAXPROCS VITEST_MAX_THREADS VITEST_MAX_FORKS PYTEST_XDIST_AUTO_NUM_WORKERS; do
        if [[ -n ${ZSH_VERSION:-} ]]; then
            # Zsh uses (P) for indirect expansion.
            # shellcheck disable=SC2296
            current=${(P)key}
        else
            current=${!key}
        fi
        if [[ -z "$current" || ( "$current" =~ ^[0-9]+$ && "$current" -gt "$workers" ) ]]; then
            export "$key=$workers"
        fi
    done
    "$@"
)

# uv + Ruff helpers
uvs() {
    uv sync "$@"
}

uvr() {
    uv run "$@"
}

uvt() {
    uv run pytest "$@"
}

rufffix() {
    uv run ruff check . --fix && uv run ruff format .
}
