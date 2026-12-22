#!/usr/bin/env bash
host=$1
shift
sampler=$(dirname "$(readlink -f "$0")")/sampler.sh

if [[ -z $host ]]; then
    exec sh "$sampler" "$@"
fi

exec ssh -T -o BatchMode=yes -o ConnectTimeout=3 \
    -o ServerAliveInterval=3 -o ServerAliveCountMax=2 \
    -- "$host" "sh -s -- ${*@Q}" < "$sampler"
