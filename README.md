# DeFi fund-moving contracts — candidate sweep (ETH · BNB · Arbitrum · Base)

Defensive-security discovery pass. Goal: a **broad list** of contracts that hold real money **and**
run their own custom fund-moving logic, for a later stage to read code and decide which are worth an
audit. This is not an audit and makes no exploitability claim. The bar here is **plausibility, not
proof**; the job is to hand over the *contract that holds/moves the money* — resolved one hop past the
address a data source names — plus its siblings, so the next stage sees systems, not isolated addresses.

- **Chains:** Ethereum (1), BNB Chain (56), Arbitrum (42161), Base (8453)
- **Lanes:** (1) tokens with traded pools · (2) tokenless protocols — lending/vaults/RWA/yield/perps/staking · (3) bridges & cross-chain
- **Date of sweep:** 2026-08-17
- **Machine-readable companion:** [`candidates.csv`](./candidates.csv)

---

## How to read this / confidence markers

Every address below was resolved on-chain during the sweep. For each I give role, deployment date
(from the **creation transaction** where pinnable — never a listing/verification date), what it holds
and how that was confirmed, a one-line description of its custom logic, its siblings, whether it shares
a codebase, and any sign of prior review (audit / bounty / incident) or the absence of one.

- **[MONEY]** = confirmed on-chain to hold/control funds now. **[MONEY→hop]** = the named contract is a
  factory/registry/router; the funds sit one further hop out (instance/join/clone) — flagged for the next stage.
- **[UNVERIFIED]** = source not published on the queried chain (kept deliberately — custom money-logic nobody can read is worth the next stage's time).
- **[REVIEWED]** = a public audit/incident exists (still a candidate — powerful admin / known team / prior audit are *not* exclusions per the brief). **[UNATTENDED]** = no audit/incident/review surfaced in this sweep.
- **[WOUND-DOWN]** / **[FLAG]** = holdings are now thin or there is a material caveat; kept for context, not weighted up.

Holdings figures are spot balances at sweep time (token `balanceOf` / native balance), used only to
separate live money from corpses — **not** a ranking criterion. Size is not a criterion; a small pool
behind hand-rolled logic outranks a large one behind a mature template.

---

## Methodology & tooling constraints (be honest about reach)

**Discovery.** Seeded from the DeFiLlama protocol universe (8,063 protocols) filtered to custom-fund-logic
categories (Lending, CDP, Yield/Aggregator, Derivatives, Options, Synthetics, RWA, Liquid Staking,
Farm, Bridge, Reserve Currency, etc.) with >$100k TVL on a target chain, then weighted toward the
**unaudited + long-established** cohort. DeFiLlama's `address` field is, as the brief warned, almost
always the **governance/token** (AlpacaToken, ContangoToken, VelaToken, PremiaErc20, SushiToken…), **not**
the money contract — so every protocol was followed one hop to the vault/engine/pool via its DeFiLlama
TVL-adapter hard-coded addresses + targeted lookups, and each resolved on-chain.

**On-chain resolution / confirmation by chain (free-tier tooling — this shaped reach):**

| Chain | Source/verify | Creation date | Balances/state |
|---|---|---|---|
| Ethereum (1) | Etherscan V2 ✅ | Etherscan V2 `getcontractcreation` ✅ (exact) | Etherscan V2 `eth_call balanceOf` ✅ |
| Arbitrum (42161) | Etherscan V2 ✅ | Etherscan V2 ✅ (exact) | ✅ |
| Base (8453) | Blockscout ✅ | Blockscout `getcontractcreation`→block ts ✅ (exact) | Base RPC `balanceOf` ✅ (Blockscout token list is spam-polluted) |
| **BNB (56)** | Etherscan V2 `getsourcecode` ✅ | **❌ not API-pinnable** — free key gates creation/txlist on BNB, and no free public **archive** RPC answered historical `eth_getCode` (all returned "missing trie node"/rate-limits). Dates below are **known launch eras**, marked. | public BNB RPC `eth_getBalance`/`eth_call` ✅ |

**What this structurally could not reach (gaps, stated plainly):**
- **BNB exact creation dates** — see above; given as launch era.
- **Lane 1 (bespoke tokens with pools)** is under-covered: DeFiLlama files reflection/rebase/mint-tax
  tokens under Yield/SoFi/RWA or not at all, so a DeFiLlama-seeded search misses much of that population.
  friend.tech, UniPower, BTCST, stUSDT partially cover it; a token-first sweep (DEX-factory `PairCreated`
  logs) would extend it.
- **One-more-hop money** was not chased beyond the first hop where the pattern is a factory/registry/clone
  (Contango→Yield joins, Radpie→Pendle positions, Premia→pool instances, Velvet→portfolio instances,
  Alpaca→AF2.0 money-market, Wildcat→per-borrower markets). Each is flagged `[MONEY→hop]` for the next stage.
- This is a **sample** of ~30 protocol systems out of ~1,100 chain/protocol rows above the $100k floor
  (and thousands more below it). It is broad, not exhaustive; low bar by design.

---

# Candidates (grouped by chain → protocol system)

## Ethereum

### Opyn Squeeth — power-perpetual derivatives  ·  [REVIEWED]
- **Controller** `0x64187ae08781B09368e6253F9E94951243A493D5` — verified proxy → impl `0x21a8d15322c257abd2b22a56edde758398be0f32`. **Created 2022-01-11.** **[MONEY]** holds **247.2 ETH** native (on-chain balance). Custom logic: the collateral/settlement engine for short-squeeth vaults — mints/burns oSQTH against ETH collateral, applies power-perpetual (ETH²) funding.
- **Sibling** — oSQTH/ETH `UniswapV3Pool` `0x82c427adfdf2d245ec51d8046b41c4ee87f0d29c` (created 2022-01-11) — the traded pool the Controller's index reads.
- Prior review: **audited** (Opyn; public Trail-of-Bits / Akira reviews). Attended, but bespoke logic holding ETH for 3.5 yrs.

### Sushi BentoBox — token vault / lending infra  ·  [REVIEWED]
- **BentoBoxV1** `0xF5BCE5077908a1b7370B9ae04AdC565EBd643966` — verified. **Created 2021-03-23.** **[MONEY]** holds USDC 37.3k, USDT 5.9k, WBTC 0.5, WETH 62.2, DAI 2.6k (~$300k+, on-chain). Custom logic: master token vault with share accounting, flash loans and pluggable strategies underpinning Kashi lending.
- **Kin (same bytecode, other chain):** BentoBoxV1 on **Arbitrum** `0x74c764D41B77DBbb4fE771daB1939B00b146894A` — verified, created 2021-09-01, holds USDC/USDT/ARB/USDC.e. Shared codebase: BentoBox/DegenBox family, **widely forked** (Abracadabra et al.) — a flaw here recurs across forks. Prior review: audited.

### DeFi Franc (DCHF) — multi-collateral CDP stablecoin  ·  [UNATTENDED]
Liquity→Vesta fork; CHF-pegged stablecoin against ETH/WBTC. All core contracts **created 2022-09-25**.
- **ActivePool** `0x77E034c8A1392d99a2C776A6C1593866fEE36a33` — **[MONEY]** holds **6.26 ETH + 2.5 WBTC** (on-chain).
- **StabilityPool (ETH)** `0x6a9f9d6f5d672a9784c5e560a9648de6cbe2c548` — **[MONEY]** holds **16.48 ETH**.
- **TroveManager** `0x99838142189adE67c1951f9c57c3333281334F7F` · **StabilityPoolManager** `0x202FbFF035188f9f0525E144C8B3F8249a74aD21` · **BorrowerOperations** `0x9eB2Ce1be2DD6947e4f5Aabe33106f48861DFD74` · **DefaultPool** `0xC1f785B74a01dd9FAc0dE6070bC583fe9eaC7Ab5` · **CollSurplusPool** `0xA622c3bdBFBE749B1984bc127bFB500e196F594b` · token **DCHF** `0x045da4bFe02B320f4403674B3b7d121737727A36`.
- Custom logic: trove/stability-pool liquidation engine. Shared codebase: Vesta (itself a Liquity fork) — flaws inherit/diverge from that lineage. Prior review: **no independent DeFi-Franc audit surfaced; DeFiLlama lists 0.** Bespoke CDP, real collateral, ~3 yrs, unattended — strong fit.

### Wildcat — undercollateralized credit markets  ·  [REVIEWED] [MONEY→hop]
- **WildcatArchController** (registry/factory) `0xfEB516d9D946dD487A9346F6fee11f40C6945eE4` — verified, **created 2023-11-30**.
- **WildcatMarket** instance `0x262dd546703760adda0c06279508e04bd1f60dee` — verified, created 2025-07-18, holds USDC 164 (this market small; markets are **per-borrower** and hold lender deposits — enumerate funded ones via the ArchController). Custom logic: borrower-defined undercollateralized lending terms. Prior review: audited (Code4rena 2023, Cantina).

### Origin Ether (OETH) — rebasing LST vault  ·  [REVIEWED] [MONEY→hop]
- **OETHVaultProxy** `0x39254033945aa2e4809cc2977e7087bee48bd7ab` — proxy → impl `0x0e979edf516f88119fa2843fa3f08a9643f8e575`, **created 2023-04-17**. Holds a WETH buffer (5.6) — bulk of backing sits in strategies.
- **ConvexEthMetaStrategyProxy** `0x1827F9eA98E0bf96550b2FC20F7233277FcD7E63` (created 2023-05-13) — strategy that custodies the yield-bearing collateral. Custom logic: rebasing supply + AMO/strategy allocation. Shared stack with superOETHb on Base (below). Prior review: audited (OZ/ToB/Certora); Origin's OUSD had a 2020 reentrancy hack — attended.

### Opyn Convexity — first-gen options factories  ·  [REVIEWED] [MONEY→hop] [WOUND-DOWN]
- **OptionsFactory** `0xb529964F86fbf99a6aA67f72a27e59fA3fa4FEaC` (**created 2020-02-10**) and `0xcC5d905b9c2c8C9329Eb4e25dc086369D6C7777C` (**2020-03-16**). Among the **oldest** live custom-money contracts in this list. Factories deploy oToken option series; **collateral lives in the individual oTokens** (one hop). Prior review: Opyn v1 had the well-known Aug-2020 double-exercise bug (~$370k, reimbursed). Largely deprecated — next stage should enumerate live oTokens for residual collateral.

### Cega V1 — exotic option vaults (FCN)  ·  [REVIEWED] [WOUND-DOWN]
- **FCNProduct** vaults `0x042021d59731d3fFA908c7c4211177137Ba362Ea` (2023-03-19), `0x56F00A399151EC74cf7bE8DC38225363E84975E6` (2023-03-19), `0xAB8631417271Dbb928169F060880e289877Ff158` (2023-03-24) — hold USDC; sampled one at USDC 84 (**largely settled/wound down**). Custom logic: fixed-coupon-note structured-option settlement. Prior review: Cega audited. Kept as a bespoke pattern; flag thin current holdings.

### Metronome Synth — overcollateralized synth CDP  ·  [MONEY→hop]
- Token **msUSD** `0xab5eb14c09d416f0ac63661e57edb7aecdb9befa`; **msUSD-Debt** `0xDa09586fF22f4521DABe2538692D8114BaB294DA` (proxy, created 2022-10-07). Money = Metronome "Pool"/Engine + msdDeposit collateral vaults (USDC/DAI/ETH/WBTC/sfrxETH/Vesper) — **exact pool/vault address not pinned in this sweep**; next stage should resolve `msUSD.pool()`. Custom logic: multi-collateral synth minting. Also deployed on Base. Prior review: some audits exist; DeFiLlama lists 0.

### stUSDT — RWA rebasing yield  ·  [FLAG]
- **StUSDTProxy** `0x25ec98773d7b4ced4cafab96a2a1c0945f145e10` — proxy → impl `0xf68799bc48045f873413e212a85784d96a911750`, **created 2023-07-27** (Ethereum leg; the bulk of stUSDT is on TRON). Custom logic: rebasing distribution of off-chain RWA (T-bill) yield; centralized admin. Include with caveat (off-chain backing, admin control).

### Meter Passport — ChainBridge bridge  ·  [REVIEWED-incident] [FLAG]
- **TokenVault** `0x805c7ecba41f9321bb098ec1cf31d86d9407de2f` (**created 2021-05-21**); **Bridge** proxy `0xd46ba6d942050d489dbd938a2c909a5d5039a161` (impl dated 2019-06-14 = shared ChainBridge template). Custom logic: ChainBridge lock/mint handlers. **Public incident: $4.4M hack Feb 5 2022** (mint bug in the auto-wrap BNB/ETH feature). Current major-asset holdings ~0 → borderline/near-corpse; kept for context, flagged.

---

## Arbitrum

### Vela Exchange — perp DEX vault  ·  ★ strongest single money contract found
- **Vault** proxy `0x724dc807b04555b71ed48a6896b6f41593b8c637` — verified, → impl `0xadcb7e98a462aa2375d03145083ee68a2148f077`, **created 2023-06-28**. **[MONEY]** holds **USDC 37,344,128 (~$37.3M)** (on-chain).
- **Sibling** — Settings proxy `0xC4ABADE3a15064F9E3596943c699032748b13352` (created 2023-05-29); token **VELA** `0x088cd8f5eF3652623c22D48b1605DCfE860Cd704`. Custom logic: VLP mint/redeem, perp collateral custody, funding/settlement. Prior review: docs reference audits; specific report **not verified in this sweep**. Large money + bespoke perp engine.

### HMX — cross-margin perp DEX  ·  [REVIEWED]
- **VaultStorage** proxy `0x56CC5A9c0788e674f17F7555dC8D3e2F1C0313C0` — verified, **created 2023-06-22**. **[MONEY]** holds USDC 57k, USDT 79k, WBTC, ARB 5k, USDC.e 44k (~$180k+).
- Siblings: proxy `0xE7D96684A56e60ffBAAe0fC0683879da48daB383` (2023-06-22); **HLP MarketToken** `0x47c031236e19d024b42f8AE6780E44A573170703` (2023-07-04). Custom logic: cross-margin perp accounting + HLP liquidity. Prior review: audited.

### Contango V1 — expirable leverage on Yield  ·  [MONEY→hop]
- **Contango** proxy `0x30E7348163016B3b6E1621A3Cb40e8CF33CE97db` (**created 2022-08-31**) → impl `0x9b004b70ef34d7d26948a2e5eab2bc4443cc4b69`; **ContangoLadle** `0x93343c08e2055b7793a3336d659be348fc1b08f9` (created 2022-08-30). Money routes into **Yield Protocol v2 Joins** (one hop). Custom logic: fixed-rate/expirable leverage positions built atop Yield's Cauldron/Ladle. Prior review: Contango + Yield audited. Old (Aug 2022).

### Premia V3 — options AMM  ·  [REVIEWED] [MONEY→hop]
- **PoolFactoryProxy** `0xae4fb6622f25f397587f11638da8ce88c27b5645` — verified, → impl `0x2486e68f0d38370935cd2d7f9c7f6b318b2137b4`, **created 2023-08-10**. Factory deploying option pools; **liquidity sits in the pool instances** (one hop). Custom logic: concentrated-liquidity options AMM. Prior review: audited multiple times.

### Rysk V1 — options dynamic-hedging vault  ·  [REVIEWED] [WOUND-DOWN]
- **LiquidityPool** `0xC10b976C671cE9bFf0723611F01422ACbaE100A5` — verified, **created 2022-09-22** (old). Currently ~0 of common assets (team moved to Rysk Beyond). Custom logic: options market-making + delta hedging. Prior review: audited. Wound-down flag.

### Syno Finance — Aave-V3-fork lending  ·  [UNATTENDED]
- **Pool** proxy `0x1e3f1f1cA8C62aABCB3B78D87223E988Dfa3780E` — verified, → impl `0x1cc991b3846c56b5ad59506ff43d6b5ae25b02ad`, **created 2024-01-24**. **[MONEY]** holds USDC 20k, WETH 2.3, ARB 12.8k (~$50k). Shared codebase: Aave V3 fork (bugs mostly cleared upstream, but fork mods are where risk sits). Prior review: **none surfaced.** Small, unattended.

### Radpie — Pendle yield (Magpie ecosystem)  ·  [REVIEWED-ecosystem-incident] [MONEY→hop]
- Proxy `0x18a192dFe0BE1E5E9AA424738FdAd800646283b2` → impl `0xa9aa407d8f49af6dac16dd2677b140724e599912`, **created 2023-07-08**. Money = staked Pendle positions held by the pool contracts (one hop). Shared codebase: Magpie stack. **Sibling ecosystem incident: Penpie $27M reentrancy hack, Sep 2024** — attended-via-ecosystem; flag.

---

## Base

### friend.tech V1 — bonding-curve shares  ·  [UNATTENDED-ish]
- **FriendtechSharesV1** `0xCF205808Ed36593aa40a44F10c7f7C2F67d4A4d4` — verified, **created 2023-08-10**. **[MONEY]** holds **913.6 ETH** native (on-chain). Custom logic: bespoke quadratic bonding curve (buy/sell shares, protocol+subject fees) — single-file, hand-rolled. Prior review: **no formal audit** despite very large historical flows; heavily watched but under-audited. Lane 1 exemplar.

### Origin superOETHb — rebasing LST vault  ·  [REVIEWED]
- **OETHBaseVaultProxy** `0x98a0CbeF61bD2D21435f433bE4CD42B56B38CC93` — verified, → impl `0xfdBE6A80e1D22ff652Cbff44FEaD2E52287393E8`, **created 2024-07-31**. **[MONEY]** holds 74.8 WETH buffer (bulk in AMO strategy). Shared codebase with ETH OETH stack. Prior review: audited. Newer.

### BMX — GMX/MUX-fork perp  ·  [MONEY→hop]
- Token **BMX** `0x548f93779fbc992010c07467cbaf329dd5f059b7`; component proxy `0x6D63921D8203044f6AbaD8F346d3AEa9A2719dDD` (created 2024-05-02). The funded **Vault** (GMX-style collateral custody) was **not cleanly pinned** this sweep — next stage should resolve the Vault from the Reader/Router. Shared codebase: GMX v1 / MUX / Morphex lineage. Prior review: fork lineage.

### Spectra V2 · Limitless · Trueo — protocol-level (Base)  ·  [MONEY→hop]
- **Spectra V2** (yield tokenization, 2024): principal/yield tokens + pools among many addresses (e.g. proxy `0x64FCC3A02eeEba05Ef701b7eed066c6ebD5d4E51`); money in PT pools. Custom logic: yield stripping. Audited.
- **Limitless** (prediction markets, 2024+): market/collateral wrappers (`0x5d6C6a4fEA600E0b1A3Ab3eF711060310E27886A` WrappedCollateral); money in the market-maker/negRisk contracts.
- **Trueo** (prediction markets, 2025): UniV2Pair `0x1FAE246b1b2D0ce47126bBb109850Da355352D77` + StakingRewards `0x688F5B490Edb7F466A89a6Db4fb30829558aF014`; money in market contracts.
- Handed over at protocol level; the precise funded contract is a one-hop resolution for the next stage.

---

## BNB Chain
*Creation dates are launch eras — exact creation-tx pinning was not reachable on BNB with the free tooling (see Methodology). Source is readable (Etherscan `getsourcecode`); balances confirmed via public BNB RPC.*

### Alpaca Finance — leveraged yield farming + money market  ·  [REVIEWED] [MONEY→hop]
- Classic ibToken **Vault (ibBUSD)** `0x7C9e73d4C71dae564d41F78d56439bB4ba87592f` — proxy → impl `0xf19c0106fad0892b6d9f5db0ae1c9a2cfd14635b` (now thin; deposits migrated). **FairLaunch** `0xA625AB01B08ce023B2a342Dbb12a16f2C8489A8F` (MasterChef-style). Current ~$10.9M sits in the **AF2.0 money-market** (exact MM address not pinned — enumerate from `alpaca-finance/bsc-alpaca-contract`). **Launch era 2021.** Custom logic: leveraged-farming vaults/workers + lending. Shared codebase: PancakeSwap MasterChef base + custom worker/vault logic. Prior review: audited (PeckShield et al.). Old, BNB-native, large surface.

### Meson — cross-chain swap bridge  ·  [MONEY]
- **MesonSwap** proxy `0x25aB3Efd52e6470681CE037cD546Dc60726948D3` (`ProxyToMeson` → impl `0x685ffe830e9d8b510df67d5d7453535456fa3bcc`). **[MONEY]** holds USDC 27k, USDT 95k, BTCB, BUSD (~$122k) + 7.8 BNB (on-chain). Custom logic: HTLC-style cross-chain swap **liquidity pools** per token. Shared codebase: Meson deploys near-identically across many chains — **young shared code → a flaw replicates everywhere** (worth noting per brief). Prior review: Meson has audits.

### ioTube — IoTeX bridge  ·  [MONEY]
- **TokenSafe** (custody vault) `0xFBe9A4138AFDF1fA639a8c2818a0C4513fc4CE4B` — **[MONEY]** holds USDC 15k, USDT 98k, WBNB 108 (~$180k, on-chain). Sibling: **TokenList** config `0x0d793F4D4287265B9bdA86b7a4083193E8743b34`. Custom logic: bridge cashier + safe custody (lock/mint). Prior review: none surfaced this sweep.

### Native Credit Pool (NativeX) — RFQ credit/LP pools  ·  [UNVERIFIED] [MONEY→hop]
- Pools `0x4Df7557734B382EB542BEa6c74786D398DF4CC19`, `0x57B8f68ef57Af2dB70BC9aAc891836661CA4cB51`, `0xbA1cf8A63227b46575AF823BEB4d83D1025eff09` — **small (63-byte) proxy-like, UNVERIFIED on BNB**; logic lives in an (unverified) implementation. Launch era 2024. Custom logic: on-chain credit/market-making LP pools. **Kept precisely because it's unreadable custom money-logic** — next stage: decode the proxy target and attempt a bytecode match.

### ApolloX / APX — perp (ALP) + bridge  ·  [UNVERIFIED-component] [MONEY→hop]
- Token APX/Aster `0x000ae314e2a2172a039b26378814c252734f556a`; unverified 63-byte proxy `0xb3879e95a4b8e3ee570c232b19d520821f540e48` among the bridge/vault family. ALP perp **Vault** holds trader collateral — exact funded vault not cleanly pinned this sweep. Custom logic: ALP perp vault + cross-chain bridge (APX Bridge spans all 4 chains). Prior review: ApolloX is a large audited venue, but the resolved component is unverified — flag.

### Velvet V2 — tokenized managed portfolios  ·  [UNATTENDED] [MONEY→hop]
- Portfolio factory **ERC1967Proxy** `0xE61472Ce45e559830ECF12F6a215Cd732F4D798B` → impl `0x286a97cfa3232d99b406cbae2f2e70e87f2e5b97` (launch era 2023). Money in **portfolio instances** (one hop). Custom logic: managed index/portfolio vaults with deposit/withdraw/rebalance. Prior review: DeFiLlama lists 0.

### Gambit Financial — GMX precursor (USDG leverage)  ·  [WOUND-DOWN] [MONEY→hop]
- Token **GMT** `0x99e92123eb77bc8f999316f622e5222498438784`; the **Vault** custodies USDG collateral (exact Vault not pinned). Launch era 2021; deprecated ("use GMX"), ~$199k residual. Custom logic: GLP-precursor vault — the **direct ancestor of GMX v1**, so its bespoke leverage/mint code is historically important. Kept for residual + lineage.

### BTCST — Bitcoin Standard Hashrate Token  ·  [WOUND-DOWN]
- Proxy `0x78650b139471520656b9e7aa7a5e9276814a38e9` → impl `BTCST` `0x85d4f83b0bf400d3af6fa12c44a28b490689c091` (launch era Jan 2021). Holds ~USDT 1.3k (near-corpse). Custom logic: staking/hashrate reward accrual. Largely defunct — low priority, listed for completeness.

### Kinza Finance — Aave-V3-fork lending  ·  [UNATTENDED]
- Aave-V3-fork lending pool on BNB (~$2.8M per DeFiLlama; launch era 2023). Money contract = the Pool proxy (collateral custody). **Pool address not resolved this sweep** — flagged for next stage. Shared codebase: Aave V3 fork; DeFiLlama lists 0 audits.

---

## Structural observations (families the next stage should expand)

- **BNB "Reserve Currency" (OHM-fork) family** — 100+ DeFiLlama entries; forks of the OlympusDAO
  bonding/staking template, most `audits=0`, many holding real treasury. A flaw in the shared
  OHM/zap/bond template replicates across every instance. Not individually resolved here; a high-yield
  vein for a template-first pass.
- **BentoBox/DegenBox family** (Sushi → Abracadabra and others): one custom vault codebase, many funded deployments.
- **Aave-V3 forks** (Syno, Kinza, …) and **GMX-v1 forks** (Gambit → BMX → HMX-adjacent, ApolloX): shared
  lineages where the *fork's* modifications are the interesting surface.
- **Meson / bridge families**: identical young code across chains — one flaw, many funded targets.

## Coverage summary

| Chain | Protocol systems resolved | Lanes hit |
|---|---|---|
| Ethereum | 10 (Squeeth, BentoBox, DeFi Franc, Wildcat, Origin OETH, Opyn Convexity, Cega, Metronome, stUSDT, Meter Passport) | 1,2,3 |
| Arbitrum | 7 (Vela, HMX, Contango, Premia, Rysk, Syno, Radpie) | 2 |
| Base | 6 (friend.tech, superOETHb, BMX, Spectra, Limitless, Trueo) | 1,2 |
| BNB | 8 (Alpaca, Meson, ioTube, Native Credit, ApolloX, Velvet, Gambit, BTCST, Kinza) | 2,3 |

Weighted toward long-established + unattended where the data allowed; newer entries (superOETHb, Syno,
Spectra, Limitless, Trueo, Native Credit) included but not organized around. See `candidates.csv` for the
flat, machine-readable list the next stage can iterate.
