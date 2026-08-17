#!/bin/bash
# Usage: resolve.sh CHAINID ADDRESS
CID="$1"; ADDR="$2"; KEY="R6PYYNEX4CNFAXX4YX3K8W4NXSBGGG4QGJ"; B="https://api.etherscan.io/v2/api"
get(){ curl -s --max-time 40 "$1"; }
src=$(get "$B?chainid=$CID&module=contract&action=getsourcecode&address=$ADDR&apikey=$KEY")
name=$(echo "$src" | jq -r 'if (.result|type)=="array" then (.result[0].ContractName//"?") else "?" end' 2>/dev/null)
impl=$(echo "$src" | jq -r 'if (.result|type)=="array" then (.result[0].Implementation//"") else "" end' 2>/dev/null)
proxy=$(echo "$src" | jq -r 'if (.result|type)=="array" then (.result[0].Proxy//"0") else "0" end' 2>/dev/null)
verified=$(echo "$src" | jq -r 'if (.result|type)=="array" and ((.result[0].SourceCode//"")|length)>0 then "YES" else "no" end' 2>/dev/null)
# creation with one retry
cre=$(get "$B?chainid=$CID&module=contract&action=getcontractcreation&contractaddresses=$ADDR&apikey=$KEY")
if [ "$(echo "$cre" | jq -r '.result|type' 2>/dev/null)" != "array" ]; then sleep 1.2; cre=$(get "$B?chainid=$CID&module=contract&action=getcontractcreation&contractaddresses=$ADDR&apikey=$KEY"); fi
ts=$(echo "$cre" | jq -r 'if (.result|type)=="array" then (.result[0].timestamp//empty) else empty end' 2>/dev/null)
dt="?"; [ -n "$ts" ] && dt=$(date -u -d @"$ts" +%Y-%m-%d 2>/dev/null || echo "?")
balraw=$(get "$B?chainid=$CID&module=account&action=balance&address=$ADDR&tag=latest&apikey=$KEY")
bal=$(echo "$balraw" | jq -r 'if (.result|type)=="string" and (.result|test("^[0-9]+$")) then .result else "0" end' 2>/dev/null)
native=$(python3 -c "import sys;print(f'{int(sys.argv[1])/1e18:.3f}')" "$bal" 2>/dev/null || echo "?")
printf "%s %s | %-30s v=%s px=%s | %s | native=%s | impl=%s\n" "$CID" "$ADDR" "$name" "$verified" "$proxy" "$dt" "$native" "$impl"
