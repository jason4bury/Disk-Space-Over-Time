#!/bin/sh
# Starts Disk Space Over Time as the ordinary user "node" (uid 1000) instead of root.
#
# The container starts as root only to make the data folder (DATA_DIR) belong to that user, as
# versions before 1.02 ran as root and the files they wrote belong to root. Only the data folder
# is changed: the drives are only ever asked for their size and free space, which any user can do.
# Then it drops to the user and starts the app.
#
# PUID and PGID (in .env) run it as a different user and group instead, such as your NAS user.
# If that user can't write to the data folder, the app runs as root as it did before, and the log
# says why.
set -e

# Started as a user already (docker run --user, or user: in docker-compose.yml): just start.
if [ "$(id -u)" != "0" ]; then exec "$@"; fi

uid="${PUID:-1000}"
gid="${PGID:-1000}"
data="${DATA_DIR:-/data}"

as_user() { setpriv --reuid="$uid" --regid="$gid" --clear-groups "$@"; }
why_root() { echo "Running as root: user $uid $1. Set PUID and PGID to a user that can, to run as a normal user." >&2; }

mkdir -p "$data"
find "$data" \( ! -user "$uid" -o ! -group "$gid" \) -exec chown -h "$uid:$gid" {} + 2>/dev/null || true

if ! as_user sh -c ': > "$1/.write-test" && rm -f "$1/.write-test"' sh "$data" 2>/dev/null; then
  why_root "can't write to $data"
  exec "$@"
fi

if [ "$uid" = "1000" ]; then HOME=/home/node; else HOME=/tmp; fi
export HOME
exec setpriv --reuid="$uid" --regid="$gid" --clear-groups "$@"
