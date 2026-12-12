#!/usr/bin/env bash
set -euo pipefail

action=${1:-}
transport=${2:-ssh}
case "$action" in
    prepare|activate) ;;
    *) echo "Usage: $0 prepare|activate [local|ssh]" >&2; exit 2 ;;
esac
case "$transport" in
    local) ;;
    ssh)
        : "${DEPLOY_SSH_TARGET:?Set DEPLOY_SSH_TARGET to user@host}"
        : "${DEPLOY_KNOWN_HOSTS:?Bind the verified server SSH host key in Jenkins}"
        ;;
    *) echo "Unknown release transport: $transport" >&2; exit 2 ;;
esac

: "${DEPLOY_ROOT:?Set DEPLOY_ROOT to the release directory}"

# DEPLOY_ROOT is passed as a quoted argument to the remote shell.
if [[ ! $DEPLOY_ROOT =~ ^(/[a-zA-Z0-9_.-]+)+$ || $DEPLOY_ROOT/ == */../* || $DEPLOY_ROOT/ == */./* ]]; then
    echo 'DEPLOY_ROOT must be an absolute path without spaces, . or .. components' >&2
    exit 2
fi

revision=$(git rev-parse HEAD)
release_script=$(cat <<'RELEASE'
set -eu
root=$1
revision=$2
action=$3
release="$root/releases/$revision"
requirements="$release/python/requirements.txt"
python_ready="$release/.python-ready"
umask 022

mkdir -p "$root/releases"
exec 9>"$root/.deploy.lock"
flock 9

case "$action" in
    prepare)
        if [ -d "$release" ]; then
            cat >/dev/null
        else
            staging=$(mktemp -d "$root/releases/.incoming.XXXXXX")
            trap 'rm -rf -- "$staging"' EXIT
            tar --no-same-owner -xf - -C "$staging"
            chmod 0755 "$staging"
            mv -T -- "$staging" "$release"
        fi

        if [ -f "$requirements" ] && [ ! -f "$python_ready" ]; then
            # Create the venv at its final path; pip scripts embed this path.
            python3 -m venv --clear "$release/.venv"
            "$release/.venv/bin/python" -m pip --disable-pip-version-check install --no-input -r "$requirements"
            "$release/.venv/bin/python" -m pip --disable-pip-version-check check
            touch "$python_ready"
        fi
        ;;
    activate)
        test -d "$release"
        if [ -f "$requirements" ] && [ ! -f "$python_ready" ]; then
            echo 'Cannot activate: Python dependencies were not installed successfully' >&2
            exit 1
        fi
        staging=$(mktemp -d "$root/.activate.XXXXXX")
        trap 'rm -rf -- "$staging"' EXIT
        ln -s "releases/$revision" "$staging/current"
        mv -Tf -- "$staging/current" "$root/current"
        printf 'Active release: %s\n' "$release"
        ;;
esac
RELEASE
)

input=/dev/null
if [[ $action == prepare ]]; then
    archive=$(mktemp)
    trap 'rm -f -- "$archive"' EXIT
    runtime_paths=$(git ls-tree -d --name-only "$revision" -- python java)
    if [[ -n $runtime_paths ]]; then
        mapfile -t paths <<< "$runtime_paths"
        git archive --format=tar --output="$archive" "$revision" -- "${paths[@]}"
    else
        tar -cf "$archive" --files-from /dev/null
    fi
    input=$archive
fi

if [[ $transport == local ]]; then
    sh -c "$release_script" deploy "$DEPLOY_ROOT" "$revision" "$action" < "$input"
else
    ssh -o BatchMode=yes -o StrictHostKeyChecking=yes \
        -o "UserKnownHostsFile=$DEPLOY_KNOWN_HOSTS" \
        -p "${DEPLOY_SSH_PORT:-22}" -- "$DEPLOY_SSH_TARGET" \
        "set -- '$DEPLOY_ROOT' '$revision' '$action'; $release_script" < "$input"
fi
