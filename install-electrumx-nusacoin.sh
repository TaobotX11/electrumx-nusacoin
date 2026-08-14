#!/usr/bin/env bash
# Full installer for ElectrumX serving Nusacoin (NUX).
<<<<<<< HEAD
# Tested target: Ubuntu/Debian. Run as root (sudo).
set -euo pipefail

ELECTRUMX_REF="${ELECTRUMX_REF:-master}"      # set to a tag to pin, e.g. ELECTRUMX_REF=1.20.x
=======
# Tested targets:
#   - Ubuntu 20.04 (Python 3.8.10)           -> ElectrumX 1.16.0 (auto-pinned)
#   - Ubuntu 22.04+/Debian 12+ (Python 3.10+) -> ElectrumX master (2.x)
# Run as root (sudo).
set -euo pipefail

# Leave ELECTRUMX_REF empty to auto-select by Python version:
#   Python >= 3.10  -> master (ElectrumX 2.x)
#   Python 3.8/3.9  -> 1.16.0 (last release supporting Python 3.8, e.g. Ubuntu 20.04)
# Or pin explicitly, e.g. ELECTRUMX_REF=1.16.0
ELECTRUMX_REF="${ELECTRUMX_REF:-}"
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
PREFIX=/opt/electrumx
SRC="$PREFIX/electrumx"
VENV="$PREFIX/venv"
CONF_DIR=/etc/electrumx-nux
DB_DIR=/var/lib/electrumx-nux
SVC_USER=electrumx

if [ "$(id -u)" -ne 0 ]; then echo "Run as root (sudo)."; exit 1; fi

echo "==> [1/8] System packages"
apt-get update -y
apt-get install -y git python3 python3-venv python3-dev build-essential \
    libleveldb-dev pkg-config openssl

<<<<<<< HEAD
echo "==> [2/8] User and directories"
=======
echo "==> [2/8] Python check, user and directories"
PY_VER=$(python3 -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])')
PY_MAJOR=${PY_VER%%.*}
PY_MINOR=$(python3 -c 'import sys; print(sys.version_info[1])')
if [ "$PY_MAJOR" -ne 3 ] || [ "$PY_MINOR" -lt 8 ]; then
    echo "ERROR: Python >= 3.8 required, found $PY_VER"; exit 1
fi
if [ -z "$ELECTRUMX_REF" ]; then
    if [ "$PY_MINOR" -ge 10 ]; then
        ELECTRUMX_REF=master
    else
        ELECTRUMX_REF=1.16.0
    fi
else
    case "$ELECTRUMX_REF" in
        master|2*)
            if [ "$PY_MINOR" -lt 10 ]; then
                echo "    WARNING: ElectrumX $ELECTRUMX_REF requires Python >= 3.10, you have $PY_VER."
                echo "             On this system use ELECTRUMX_REF=1.16.0 (or leave it unset)."
            fi
            ;;
    esac
fi
echo "    Python $PY_VER -> ElectrumX ref: $ELECTRUMX_REF"

>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
id -u "$SVC_USER" >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin "$SVC_USER"
mkdir -p "$PREFIX" "$CONF_DIR" "$DB_DIR"

echo "==> [3/8] Fetch ElectrumX ($ELECTRUMX_REF)"
if [ -d "$SRC/.git" ]; then
    git -C "$SRC" fetch --depth 1 origin "$ELECTRUMX_REF"
<<<<<<< HEAD
    git -C "$SRC" checkout -f "$ELECTRUMX_REF"
    git -C "$SRC" reset --hard "origin/$ELECTRUMX_REF" 2>/dev/null || true
=======
    # FETCH_HEAD works for branch and tag refs alike; -f drops the old coins.py patch
    git -C "$SRC" checkout -f FETCH_HEAD
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
else
    git clone --depth 1 --branch "$ELECTRUMX_REF" https://github.com/spesmilo/electrumx.git "$SRC"
fi

echo "==> [4/8] Add Nusacoin coin definition"
<<<<<<< HEAD
COINS="$SRC/src/electrumx/lib/coins.py"
if ! grep -q "^class Nusacoin(Coin):" "$COINS"; then
cat >> "$COINS" <<'PYEOF'
=======
# Version differences handled here:
#   master/2.x : src/ layout, PoW hook header_hash_rev, LevelDB via extra [leveldb]
#   1.16.x     : flat layout, PoW hook header_hash,     plyvel is a base dependency
if [ -f "$SRC/src/electrumx/lib/coins.py" ]; then
    COINS="$SRC/src/electrumx/lib/coins.py"
    PIP_SPEC="$SRC[leveldb]"
else
    COINS="$SRC/electrumx/lib/coins.py"
    PIP_SPEC="$SRC"
fi
if grep -q "def header_hash_rev" "$COINS"; then
    HASH_METHOD=header_hash_rev
else
    HASH_METHOD=header_hash
fi

if ! grep -q "^class Nusacoin(Coin):" "$COINS"; then
cat >> "$COINS" <<PYEOF
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)


class Nusacoin(Coin):
    NAME = "Nusacoin"
    SHORTNAME = "NUX"
    NET = "mainnet"
<<<<<<< HEAD
    GENESIS_HASH = ('0000017123d6f996589bc2e58bb5502218012ac7f527ab599a3be84c1951c669')
=======
    GENESIS_HASH = ('0000017123d6f996589bc2e58bb55022'
                    '18012ac7f527ab599a3be84c1951c669')
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
    P2PKH_VERBYTE = bytes.fromhex("35")
    P2SH_VERBYTES = (bytes.fromhex("4b"),)
    DESERIALIZER = lib_tx.DeserializerSegWit
    REQUIRED_DAEMON_INDEXES = ("txindex",)
<<<<<<< HEAD
    RPC_PORT = 8332
=======
    RPC_PORT = 28832
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
    TX_COUNT = 90261
    TX_COUNT_HEIGHT = 64700
    TX_PER_BLOCK = 2
    PEERS = []

    @classmethod
<<<<<<< HEAD
    def header_hash_rev(cls, header):
=======
    def ${HASH_METHOD}(cls, header):
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
        import dash_hash
        return dash_hash.getPoWHash(header)


class NusacoinTestnet(Nusacoin):
    SHORTNAME = "tNUX"
    NET = "testnet"
    P2PKH_VERBYTE = bytes.fromhex("6f")
    P2SH_VERBYTES = (bytes.fromhex("c4"),)
    RPC_PORT = 18332
    TX_COUNT = 1
    TX_COUNT_HEIGHT = 1
    TX_PER_BLOCK = 1
    PEERS = []
PYEOF
<<<<<<< HEAD
    echo "    coins.py patched."
=======
    echo "    coins.py patched (X11 hook: $HASH_METHOD)."
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
else
    echo "    Nusacoin already present, skipping."
fi

echo "==> [5/8] Python venv + dependencies"
[ -d "$VENV" ] || python3 -m venv "$VENV"
<<<<<<< HEAD
"$VENV/bin/pip" install --upgrade pip wheel -q
"$VENV/bin/pip" install -q "$SRC[leveldb]"
"$VENV/bin/pip" install -q dash_hash
"$VENV/bin/python" - <<'PYEOF'
from electrumx.lib.coins import Coin
c = Coin.lookup_coin_class("Nusacoin", "mainnet")
print("    coin loads OK ->", c.NAME, c.NET, "X11", c.DESERIALIZER.__name__)
=======
"$VENV/bin/pip" install --upgrade -q pip setuptools wheel
"$VENV/bin/pip" install -q "$PIP_SPEC"
"$VENV/bin/pip" install -q dash_hash
"$VENV/bin/python" - <<'PYEOF'
import sys
from electrumx.lib.coins import Coin
c = Coin.lookup_coin_class("Nusacoin", "mainnet")
hook = "header_hash_rev" if "header_hash_rev" in vars(c) else "header_hash"
pyver = ".".join(map(str, sys.version_info[:3]))
print("    coin loads OK ->", c.NAME, c.NET, "| X11 via", hook,
      "|", c.DESERIALIZER.__name__, "| Python", pyver)
>>>>>>> a8d21ee... ElectrumX server for Nusacoin (NUX)
PYEOF

echo "==> [6/8] SSL certificate"
if [ ! -f "$CONF_DIR/server.crt" ]; then
    openssl req -x509 -newkey rsa:2048 -keyout "$CONF_DIR/server.key" \
        -out "$CONF_DIR/server.crt" -days 1825 -nodes -subj "/CN=nusacoin-electrumx" >/dev/null 2>&1
    echo "    generated server.crt / server.key"
else
    echo "    cert exists, skipping."
fi

echo "==> [7/8] Config + service files"
if [ ! -f "$CONF_DIR/electrumx-nusacoin.env" ]; then
cat > "$CONF_DIR/electrumx-nusacoin.env" <<'ENVEOF'
COIN=Nusacoin
NET=mainnet
DAEMON_URL=http://CHANGE_ME_USER:CHANGE_ME_STRONG_PASSWORD@127.0.0.1:28832/
DB_DIRECTORY=/var/lib/electrumx-nux
DB_ENGINE=leveldb
SERVICES=tcp://:50001,ssl://:50002,rpc://localhost:8000
SSL_CERTFILE=/etc/electrumx-nux/server.crt
SSL_KEYFILE=/etc/electrumx-nux/server.key
CACHE_MB=1500
PEER_DISCOVERY=off
LOG_LEVEL=info
ENVEOF
    echo "    wrote env template (EDIT DAEMON_URL credentials)."
fi

cat > /etc/systemd/system/electrumx-nusacoin.service <<'SVCEOF'
[Unit]
Description=ElectrumX server (Nusacoin)
After=network-online.target nusacoind.service
Wants=network-online.target

[Service]
User=electrumx
Group=electrumx
EnvironmentFile=/etc/electrumx-nux/electrumx-nusacoin.env
ExecStart=/opt/electrumx/venv/bin/electrumx_server
Restart=on-failure
RestartSec=10
TimeoutStopSec=30
LimitNOFILE=65536
PrivateTmp=true
ProtectSystem=full
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
SVCEOF

echo "==> [8/8] Permissions"
chown -R "$SVC_USER":"$SVC_USER" "$CONF_DIR" "$DB_DIR"
chmod 600 "$CONF_DIR/server.key" "$CONF_DIR/electrumx-nusacoin.env"
systemctl daemon-reload

echo
echo "Done. Next:"
echo "  1) Edit $CONF_DIR/electrumx-nusacoin.env  -> set DAEMON_URL credentials"
echo "  2) Ensure nusacoind is synced with txindex=1"
echo "  3) systemctl enable --now electrumx-nusacoin"
echo "  4) journalctl -u electrumx-nusacoin -f"
