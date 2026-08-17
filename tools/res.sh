#!/bin/bash
# Unified resolver: res.sh CID ADDR  -> prints one summary line
CID="$1"; ADDR="$2"
KEY="R6PYYNEX4CNFAXX4YX3K8W4NXSBGGG4QGJ"; EV2="https://api.etherscan.io/v2/api"
BK="proapi_CXlzRYJyLN9T7Uxugw1KTDV51rjzCrMXVSKTfyf5Tn5CUzrqEWYCSWcXQUiKfmNB_fNH9s"
g(){ curl -s --max-time 40 "$@"; }
fmt(){ python3 -c "import sys;print(f'{int(sys.argv[1])/1e18:.3f}')" "$1" 2>/dev/null || echo "?"; }
if [ "$CID" = "8453" ]; then
  a=$(g "https://base.blockscout.com/api/v2/addresses/$ADDR")
  name=$(echo "$a" | jq -r '.name // "?"'); ver=$(echo "$a" | jq -r 'if .is_verified then "YES" else "no" end')
  coin=$(echo "$a" | jq -r '.coin_balance // "0"'); impl=$(echo "$a" | jq -r '(.implementations[0].address_hash // .implementations[0].address // "")')
  native=$(fmt "$coin")
  bn=$(g "https://base.blockscout.com/api?module=contract&action=getcontractcreation&contractaddresses=$ADDR&apikey=$BK" | jq -r 'if (.result|type)=="array" then .result[0].blockNumber else empty end')
  dt="?"; [ -n "$bn" ] && dt=$(g "https://base.blockscout.com/api/v2/blocks/$bn" | jq -r '.timestamp // empty' | cut -dT -f1)
  px="?"; [ -n "$impl" ] && [ "$impl" != "null" ] && px="1"
  printf "%s %s | %-30s v=%s px=%s | %s | native=%s | impl=%s\n" "$CID" "$ADDR" "$name" "$ver" "$px" "${dt:-?}" "$native" "$impl"
elif [ "$CID" = "56" ]; then
  src=$(g "$EV2?chainid=56&module=contract&action=getsourcecode&address=$ADDR&apikey=$KEY")
  name=$(echo "$src" | jq -r 'if (.result|type)=="array" then (.result[0].ContractName//"?") else "?" end')
  impl=$(echo "$src" | jq -r 'if (.result|type)=="array" then (.result[0].Implementation//"") else "" end')
  px=$(echo "$src" | jq -r 'if (.result|type)=="array" then (.result[0].Proxy//"0") else "0" end')
  ver=$(echo "$src" | jq -r 'if (.result|type)=="array" and ((.result[0].SourceCode//"")|length)>0 then "YES" else "no" end')
  bal=$(g -X POST "https://bsc-rpc.publicnode.com" -H 'content-type: application/json' --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getBalance\",\"params\":[\"$ADDR\",\"latest\"]}" | jq -r '.result // "0x0"')
  bald=$(python3 -c "import sys;print(int(sys.argv[1],16))" "$bal" 2>/dev/null || echo 0); native=$(fmt "$bald")
  printf "%s %s | %-30s v=%s px=%s | date=NA(bnb) | native=%s | impl=%s\n" "$CID" "$ADDR" "$name" "$ver" "$px" "$native" "$impl"
else
  ./resolve.sh "$CID" "$ADDR"
fi
