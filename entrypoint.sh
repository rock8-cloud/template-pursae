#!/bin/sh
set -eu

json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

if [ -n "${S3_BUCKET:-}" ] && [ -z "${PURSAE_CDN_SETTINGS:-}" ]; then
  path_style=true
  [ "${S3_FORCE_PATH_STYLE:-true}" = "false" ] && path_style=false
  PURSAE_CDN_SETTINGS=$(printf '{"provider":"minio","endpoint":"%s","region":"%s","bucket":"%s","access-key-id":"%s","secret-access-key":"%s","use-path-style":%s,"copy-to-s3":true,"remove-local-file":true,"serve-from-s3":false,"local-delivery":"proxy"}' \
    "$(json_escape "$S3_ENDPOINT")" \
    "$(json_escape "${S3_REGION:-us-east-1}")" \
    "$(json_escape "$S3_BUCKET")" \
    "$(json_escape "$S3_ACCESS_KEY")" \
    "$(json_escape "$S3_SECRET_KEY")" \
    "$path_style")
  export PURSAE_CDN_SETTINGS

  # Pursae CDN is a built-in plugin, off on a fresh site. Activation needs an installed site,
  # so retry until the installer has run.
  (
    attempts=0
    until pursae plugin activate gocdn >/dev/null 2>&1; do
      attempts=$((attempts + 1))
      [ "$attempts" -ge 720 ] && exit 0
      sleep 10
    done
    echo "template-pursae: Pursae CDN active, media is stored in the S3 bucket" >&2
  ) &
fi

exec pursae serve "$@"
