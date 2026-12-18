#!/bin/sh
set -eu

read_secret() {
    secret_file="$1"
    if [ ! -r "$secret_file" ]; then
        echo "Required Docker secret is unavailable: $secret_file" >&2
        exit 1
    fi
    tr -d '\r\n' < "$secret_file"
}

rpc_user=$(read_secret /run/secrets/rpc_user)
rpc_password=$(read_secret /run/secrets/rpc_password)

cat > /etc/coiledcoin2/coiledcoin2.conf <<EOF
server=1
wallet=arqop-pool
listen=1
bind=0.0.0.0:8370
discover=0
upnp=0
listenonion=0
port=8370
rpcport=8371
rpcbind=127.0.0.1
rpcbind=10.240.66.2
rpcallowip=127.0.0.1
rpcallowip=10.240.66.0/24
fallbackfee=0.00001
rpcuser=${rpc_user}
rpcpassword=${rpc_password}
addnode=clc2seed.shears.co.uk:8370
printtoconsole=1
logtimestamps=1
EOF

unset rpc_user rpc_password
exec /usr/local/bin/"$@" -datadir=/var/lib/coiledcoin2 -conf=/etc/coiledcoin2/coiledcoin2.conf
