#!/bin/bash
H="$1"; LBL="$2"; RPC="https://bsc-rpc.publicnode.com"
declare -A T=( [USDT]="0x55d398326f99059fF775485246999027B3197955:18" [USDC]="0x8AC76a51cc950d9822D68b83fE1Ad97B32Cd580d:18" [BUSD]="0xe9e7CEA3DedcA5984780Bafc599bD69ADd087D56:18" [WBNB]="0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c:18" [BTCB]="0x7130d2A12B9BCbFAe4f2634d864A1Ee1Ce3Ead9c:18" [ETH]="0x2170Ed0880ac9A755fd29B2688956BD959F933F8:18" )
h=$(echo "$H"|sed 's/^0x//'|tr 'A-Z' 'a-z'); out=""
for k in "${!T[@]}"; do tok="${T[$k]%%:*}"; dec="${T[$k]##*:}"
  r=$(curl -s --max-time 15 -X POST "$RPC" -H 'content-type: application/json' --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_call\",\"params\":[{\"to\":\"$tok\",\"data\":\"0x70a08231000000000000000000000000$h\"},\"latest\"]}" | jq -r '.result // "0x0"')
  v=$(python3 -c "import sys;print(f'{int(sys.argv[1],16)/10**$dec:,.1f}')" "$r" 2>/dev/null || echo 0)
  case "$v" in 0.0|0|"") ;; *) out="$out $k=$v";; esac
done
echo "  [$LBL] $H ->$out"
