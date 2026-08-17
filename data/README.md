# Provenance / reproducibility

- `adapter_harvest.txt` — per-protocol anchor + DeFiLlama TVL-adapter addresses harvested during discovery.
- `shortlist_slugs.txt` — the DeFiLlama slugs shortlisted for resolution.
- `../tools/*.sh` — the resolver/confirmation scripts used:
  - `res.sh CID ADDR` — unified chain-dispatching resolver (Etherscan V2 for ETH/ARB, Blockscout for Base, Etherscan source + public RPC for BNB).
  - `confirm_eth.sh|confirm_arb.sh|confirm_bnb.sh|confirm_base_rpc.sh HOLDER` — spot token-balance confirmation via `eth_call balanceOf`.
- Source universe (`api.llama.fi/protocols`, ~8.5MB) is regenerable and intentionally not committed.

API keys were passed via the sweep task and are NOT stored in these files.
