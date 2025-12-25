#!/usr/bin/env sh
set -eu

: "${FLB_PROFILE:=claude-trace}" # defaultはclaude-trace
CONF_DIR=/fluent-bit/etc/conf.d
CONF_FILE="${CONF_DIR}/${FLB_PROFILE}/${FLB_PROFILE}.conf"

if [ ! -f "${CONF_FILE}" ]; then
  echo "Profile not found: ${CONF_FILE}" >&2
  exit 1
fi

exec /fluent-bit/bin/fluent-bit -c ${CONF_FILE} "$@"