#!/bin/bash
H="$1"; LBL="$2"
curl -s --max-time 25 "https://base.blockscout.com/api/v2/addresses/$H/token-balances" \
 | jq -r --arg L "$LBL" 'if type=="array" then ([.[]|{s:(.token.symbol//"?"),v:((.value|tonumber)/(pow(10;(.token.decimals//"18"|tonumber))))}]|sort_by(-.v)|.[:6]|map("\(.s)=\(.v|floor)")|join(" ")) else "err" end | "  [\($L)] '"$H"' -> \(.)"' 2>/dev/null
