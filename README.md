# Docker — Bitcoin Core + LND + ThunderHub

A self-contained Docker Compose stack running **Bitcoin Core**, **LND** (Lightning Network Daemon), and **ThunderHub** (Lightning node management UI), each in its own isolated directory with dedicated config files.

---

## Directory Structure

```
.
├── docker-compose.yml          # Orchestrates all three services
├── .env.example                # Environment variable template
├── .gitignore
│
├── bitcoin/                    # Bitcoin Core service
│   ├── Dockerfile
│   ├── entrypoint.sh
│   └── config/
│       └── bitcoin.conf        # Bitcoin Core configuration
│
├── lnd/                        # LND service
│   ├── Dockerfile
│   ├── entrypoint.sh
│   └── config/
│       └── lnd.conf            # LND configuration
│
├── thunderhub/                 # ThunderHub UI service
│   ├── Dockerfile
│   └── config/
│       └── thubConfig.yaml     # ThunderHub accounts config
│
└── data/                       # Persistent data (git-ignored)
    ├── bitcoin/                # Bitcoin Core chain data
    └── lnd/                    # LND wallet & channel data
```

---

## Quick Start

### 1. Copy and configure environment

```bash
cp .env.example .env
```

Edit `.env` and **change all passwords**:
- `BITCOIN_RPC_PASSWORD`
- `THUNDERHUB_MASTER_PASSWORD`

### 2. Sync passwords to config files

The `bitcoin.conf` and `lnd.conf` also contain the RPC password — update them to match:

- `bitcoin/config/bitcoin.conf` → `rpcpassword=`
- `lnd/config/lnd.conf` → `bitcoind.rpcpass=`
- `thunderhub/config/thubConfig.yaml` → `masterPassword:`

### 3. Build and start

```bash
docker compose up --build -d
```

### 4. Access ThunderHub

Open your browser at: http://localhost:3000

---

## Service Details

| Service      | Container    | Ports                                      |
|-------------|-------------|--------------------------------------------|
| Bitcoin Core | `bitcoin`   | 8333 (P2P), 8332 (RPC), 28332/28333 (ZMQ) |
| LND          | `lnd`       | 9735 (P2P), 10009 (gRPC), 8080 (REST)     |
| ThunderHub   | `thunderhub`| 3000 (Web UI)                              |

---

## Useful Commands

```bash
# View logs
docker compose logs -f bitcoin
docker compose logs -f lnd
docker compose logs -f thunderhub

# Run bitcoin-cli
docker exec -it bitcoin bitcoin-cli -rpcuser=bitcoinrpc -rpcpassword=<password> getblockchaininfo

# Run lncli
docker exec -it lnd lncli --network=mainnet getinfo

# Create LND wallet (first run only)
docker exec -it lnd lncli --network=mainnet create

# Stop all services
docker compose down

# Stop and remove all data volumes (DESTRUCTIVE)
docker compose down -v
```

---

## First Run Notes

1. **Bitcoin Core** will start syncing the blockchain. Full sync takes days on mainnet — use testnet for development.
2. **LND** waits for Bitcoin Core to be healthy before starting.
3. **LND wallet creation**: On first start you must create a wallet:
   ```bash
   docker exec -it lnd lncli --network=mainnet create
   ```
   Save your seed phrase securely!
4. **ThunderHub** waits for LND to be healthy before becoming accessible.

---

## Network Options

To use **testnet** or **regtest** instead of mainnet:

1. In `.env`: set `BITCOIN_NETWORK=testnet`
2. In `bitcoin/config/bitcoin.conf`: uncomment `testnet=1`
3. In `lnd/config/lnd.conf`: change to `bitcoin.testnet=1` and comment out `bitcoin.mainnet=1`

---

## Security Recommendations

- Never expose RPC/gRPC ports publicly without a firewall or VPN
- Use strong randomly generated passwords: `openssl rand -hex 32`
- Restrict `rpcallowip` in `bitcoin.conf` to the Docker subnet in production
- Back up `data/lnd/` regularly — it contains your wallet and channel state
