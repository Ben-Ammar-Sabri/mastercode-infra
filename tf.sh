#!/usr/bin/env bash
# Terraform en conteneur. Usage : ./tf.sh <dossier> <commande terraform…>
# Identifiants : profil AWS « mastercode » de ~/.aws, monté en lecture seule.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
dir=$1; shift
tty=(); [ -t 0 ] && tty=(-t)
exec docker run --rm -i "${tty[@]}" \
  -u "$(id -u):$(id -g)" -e HOME=/aws -e AWS_PROFILE=mastercode \
  -v "$HOME/.aws:/aws/.aws:ro" -v "$root:/work" -w "/work/$dir" \
  hashicorp/terraform:1.16.5@sha256:c7926feace05d0f7e73542842bf3945924e955a1f782cf000ccbb8d18fa42d77 "$@"
