#!/bin/bash
set -e

# Create bitcoin.conf from environment variables if provided
BITCOIN_DATA=${BITCOIN_DATA:-/home/bitcoin/.bitcoin}

# Ensure data dir exists with correct ownership
mkdir -p "${BITCOIN_DATA}"
chown -R bitcoin:bitcoin "${BITCOIN_DATA}"

# Copy config if not already present (allows override via volume mount)
if [ ! -f "${BITCOIN_DATA}/bitcoin.conf" ]; then
    cp /entrypoint-bitcoin.conf "${BITCOIN_DATA}/bitcoin.conf"
fi

exec gosu bitcoin "$@"
