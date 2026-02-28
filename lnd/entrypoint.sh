#!/bin/bash
set -e

LND_DATA=${LND_DATA:-/home/lnd/.lnd}

# Ensure data dir exists with correct ownership
mkdir -p "${LND_DATA}"
chown -R lnd:lnd "${LND_DATA}"

exec gosu lnd "$@"
