# Polkadot Solidity Hackathon 2026 — Fair Launch Protocol

## DEADLINE: March 20, 2026 12:00 UTC (HOURS AWAY)

## What to Build
A **bonding curve token launch protocol** on Polkadot Hub EVM testnet. Think pump.fun but cleaner — fair, permissionless token launches with bonding curve pricing.

### Core Contracts (Solidity, EVM Track 1)
1. **BondingCurveFactory.sol** — Deploy new token launches with one tx
2. **BondingCurveToken.sol** — ERC20 token with built-in bonding curve
   - Linear or sigmoid bonding curve (price increases with supply)
   - Buy tokens: send PAS (native token), get tokens minted along curve
   - Sell tokens: burn tokens, receive PAS back along curve
   - When market cap hits graduation threshold → liquidity auto-migrates to a DEX pool
3. **FairLaunchPool.sol** — Optional: graduated liquidity pool (simple x*y=k AMM)

### Key Features
- No presale, no team allocation — everyone buys on the same curve
- Anti-rug: liquidity is locked in the curve contract
- Graduation mechanism: when enough liquidity accumulates, token "graduates" to a proper AMM pool
- Clean, minimal implementation — no bloat

### Tech Stack
- **Hardhat** for compilation and deployment
- **Solidity ^0.8.20** for contracts
- **ethers.js v6** for interaction scripts
- Deploy to **Polkadot Hub Passet Hub Testnet** (EVM-compatible)
  - RPC: https://testnet-passet-hub-eth-rpc.polkadot.io
  - Chain ID: 420420421
  - Explorer: https://blockscout-passet-hub.parity-testnet.parity.io
- **Single-file HTML frontend** with ethers.js from CDN

### Frontend (webapp/index.html)
- Connect wallet (MetaMask)
- Create new token launch (name, symbol, curve params)
- Buy/sell tokens on active curves
- See price chart (simple canvas/SVG)
- List all active launches
- Style: clean, dark theme, monospace aesthetic

### Project Structure
```
contracts/
  BondingCurveFactory.sol
  BondingCurveToken.sol
hardhat.config.js
package.json
scripts/
  deploy.js
webapp/
  index.html
test/
  BondingCurve.test.js
README.md
```

### Submission Requirements (DoraHacks)
- GitHub repo link (this repo)
- Working deployed contracts on testnet
- Demo-able frontend
- Clear README with:
  - What it does
  - How to use it
  - Contract addresses
  - Architecture diagram (ASCII is fine)

## Priority Order
1. Get Hardhat set up and contracts compiling
2. Write and test BondingCurveToken with buy/sell
3. Write BondingCurveFactory
4. Deploy to Passet Hub testnet
5. Build frontend
6. Write README
7. Git commit everything

## RPC & Network Details
- Network: Passet Hub Testnet (Polkadot)
- RPC URL: https://testnet-passet-hub-eth-rpc.polkadot.io
- Chain ID: 420420421
- Native Token: PAS (like ETH for gas)
- Get testnet PAS from faucet (check Discord or https://faucet.polkadot.io)
- EVM compatible — standard Solidity, standard deployment

## Important
- Keep it SIMPLE. A working minimal product beats a complex broken one.
- Test locally with Hardhat first, then deploy to testnet.
- The bonding curve math must be correct — this is the core value.
- Do NOT use external dependencies beyond OpenZeppelin for ERC20.
- Frontend should work standalone (single HTML file, CDN imports only).
