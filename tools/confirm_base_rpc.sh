#!/bin/bash
H="$1"; LBL="$2"; RPC="https://base-rpc.publicnode.com"
declare -A T=( [WETH]="0x4200000000000000000000000000000000000006:18" [USDC]="0x833589fCD6eDb6E08f4c7C32D4f71b54bdA02913:6" [cbBTC]="0xcbB7C0000aB88B473b1f5aFd9ef808440eed33Bf:8" [superOETHb]="0xDBFeFD2e8460a6Ee4955A68582F85708BAEA60A3:18" [USDbC]="0xd9aAEc86B65D86f6A7B5B1b0c42FFA531710b6CA:6" )
h=$(echo "$H"|sed 's/^0x//'|tr 'A-Z' 'a-z'); out=""
for k in "${!T[@]}"; do tok="${T[$k]%%:*}"; dec="${T[$k]##*:}"
  r=$(curl -s --max-time 15 -X POST "$RPC" -H 'content-type: application/json' --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_call\",\"params\":[{\"to\":\"$tok\",\"data\":\"0x70a08231000000000000000000000000$h\"},\"latest\"]}" | jq -r '.result // "0x0"')
  v=$(python3 -c "import sys;print(f'{int(sys.argv[1],16)/10**$dec:,.1f}')" "$r" 2>/dev/null || echo 0)
  case "$v" in 0.0|0|"") ;; *) out="$out $k=$v";; esac
done
echo "  [$LBL] $H ->$out"
