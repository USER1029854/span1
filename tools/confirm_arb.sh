#!/bin/bash
H="$1"; LBL="$2"; KEY="R6PYYNEX4CNFAXX4YX3K8W4NXSBGGG4QGJ"; B="https://api.etherscan.io/v2/api"
declare -A T=( [USDC]="0xaf88d065e77c8cC2239327C5EDb3A432268e5831:6" [USDCe]="0xFF970A61A04b1cA14834A43f5dE4533eBDDB5CC8:6" [USDT]="0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9:6" [WETH]="0x82aF49447D8a07e3bd95BD0d56f35241523fBab1:18" [WBTC]="0x2f2a2543B76A4166549F7aaB2e75Bef0aefC5B0f:8" [ARB]="0x912CE59144191C1204E64559FE8253a0e49E6548:18" )
h=$(echo "$H"|sed 's/^0x//'|tr 'A-Z' 'a-z'); out=""
for k in "${!T[@]}"; do tok="${T[$k]%%:*}"; dec="${T[$k]##*:}"
  r=$(curl -s --max-time 30 "$B?chainid=42161&module=proxy&action=eth_call&to=$tok&data=0x70a08231000000000000000000000000$h&tag=latest&apikey=$KEY" | jq -r '.result // "0x0"')
  v=$(python3 -c "import sys;print(f'{int(sys.argv[1],16)/10**$dec:,.1f}')" "$r" 2>/dev/null || echo 0)
  case "$v" in 0.0|0|"") ;; *) out="$out $k=$v";; esac
done
echo "  [$LBL] $H ->$out"
