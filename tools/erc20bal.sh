#!/bin/bash
# Usage: erc20bal.sh CHAINID HOLDER TOKEN [DECIMALS] [LABEL]
CID="$1"; HOLDER="$2"; TOKEN="$3"; DEC="${4:-18}"; LBL="${5:-tok}"; KEY="R6PYYNEX4CNFAXX4YX3K8W4NXSBGGG4QGJ"; B="https://api.etherscan.io/v2/api"
h=$(echo "$HOLDER" | sed 's/^0x//' | tr 'A-Z' 'a-z'); data="0x70a08231000000000000000000000000$h"
r=$(curl -s --max-time 40 "$B?chainid=$CID&module=proxy&action=eth_call&to=$TOKEN&data=$data&tag=latest&apikey=$KEY" | jq -r '.result // "0x0"')
python3 -c "
v=int('$r',16) if '$r' not in ('0x','','0x0',None) else 0
print(f'  $LBL: {v/10**$DEC:,.2f}')" 2>/dev/null || echo "  $LBL: parse-err ($r)"
