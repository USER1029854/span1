#!/bin/bash
# confirm_eth.sh HOLDER LABEL  -> prints nonzero balances of common ETH assets
H="$1"; LBL="$2"; KEY="R6PYYNEX4CNFAXX4YX3K8W4NXSBGGG4QGJ"; B="https://api.etherscan.io/v2/api"
declare -A T=( [USDC]="0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48:6" [USDT]="0xdAC17F958D2ee523a2206206994597C13D831ec7:6" [WETH]="0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2:18" [DAI]="0x6B175474E89094C44Da98b954EedeAC495271d0F:18" [WBTC]="0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599:8" [stETH]="0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84:18" [rETH]="0xae78736Cd615f374D3085123A210448E74Fc6393:18" )
h=$(echo "$H"|sed 's/^0x//'|tr 'A-Z' 'a-z'); out=""
for k in "${!T[@]}"; do tok="${T[$k]%%:*}"; dec="${T[$k]##*:}"
  r=$(curl -s --max-time 30 "$B?chainid=1&module=proxy&action=eth_call&to=$tok&data=0x70a08231000000000000000000000000$h&tag=latest&apikey=$KEY" | jq -r '.result // "0x0"')
  v=$(python3 -c "import sys;print(f'{int(sys.argv[1],16)/10**$dec:,.1f}')" "$r" 2>/dev/null || echo 0)
  case "$v" in 0.0|0|"") ;; *) out="$out $k=$v";; esac
done
echo "  [$LBL] $H ->$out"
