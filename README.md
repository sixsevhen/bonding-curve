# Fair Launch Protocol

Permissionless bonding curve token launches on Polkadot Hub — the first fair launch infrastructure built natively for the Polkadot ecosystem.

**Track 2: PVM Smart Contracts** — Polkadot Solidity Hackathon 2026

## What It Does

Anyone can launch a new ERC20 token with a built-in bonding curve. The price starts low and increases linearly as more tokens are bought. Tokens can always be sold back to the curve for a fair price. When enough liquidity accumulates, the token "graduates" to a proper trading pool.

```
Price
  │        ╱
  │      ╱
  │    ╱      ← price = basePrice + slope × supply
  │  ╱
  │╱
  └──────────── Supply
```

### Why Polkadot Hub?

- **Cross-VM architecture**: Bonding curve math runs through Polkadot Hub's dual EVM+PVM environment — compute-intensive curve calculations benefit from PVM's RISC-V efficiency
- **Native asset integration**: Uses PAS (native token) directly, no wrapped tokens
- **XCM-ready**: Tokens launched here can be bridged to any parachain via XCM
- **First mover**: No fair launch infrastructure exists on Polkadot today

### Key Properties

- **Fair**: No presale, no team allocation — first come, first served on the curve
- **Anti-rug**: Liquidity is locked in the bonding curve contract, not controlled by any team
- **Permissionless**: Anyone can launch a token in one transaction
- **Transparent**: All pricing is on-chain via a deterministic mathematical formula

## Architecture

```
┌─────────────────────────────────────┐
│         BondingCurveFactory          │
│  - createToken(name, symbol, ...)    │
│  - getAllTokens()                     │
│  - getTokensByCreator(addr)          │
└──────────────┬──────────────────────┘
               │ deploys
    ┌──────────▼──────────┐
    │  BondingCurveToken   │  (one per launch)
    │  - ERC20 standard    │
    │  - buy() → mint      │
    │  - sell() → burn     │
    │  - linear pricing    │
    │  - graduation check  │
    └─────────────────────┘
```

## Bonding Curve Math

Linear pricing formula:

```
price(supply) = basePrice + slope × supply

buyCost(amount) = basePrice × amount + slope × (currentSupply × amount + amount² / 2)
sellReturn(amount) = same formula applied in reverse
```

All math uses 18-decimal fixed-point (1e18 = 1 token = 1 PAS). Binary search is used to determine exact token amounts for a given PAS input, ensuring precision without rounding errors.

## Getting Started

### Prerequisites
- Node.js 18+
- MetaMask wallet
- PAS testnet tokens (from Polkadot faucet)

### Install & Test
```bash
npm install
npx hardhat compile
npx hardhat test
```

```
  BondingCurve Protocol
    Factory
      ✔ should create a new token
      ✔ should track tokens by creator
      ✔ should reject zero base price
    BondingCurveToken
      ✔ should have correct initial state
      ✔ should return current price at zero supply
      ✔ should allow buying tokens
      ✔ should increase price after buying
      ✔ should allow selling tokens
      ✔ should not allow selling more than balance
      ✔ buy and sell should be roughly reversible
      ✔ multiple buyers should work correctly

  11 passing
```

### Deploy to Passet Hub Testnet
```bash
export PRIVATE_KEY=your_private_key_here
npx hardhat run scripts/deploy.js --network passetHub
```

### Frontend
Open `webapp/index.html` in a browser with MetaMask installed. The app will prompt you to add Passet Hub Testnet to MetaMask automatically.

## Network Details

| Field | Value |
|-------|-------|
| Network | Passet Hub Testnet |
| RPC | `https://testnet-passet-hub-eth-rpc.polkadot.io` |
| Chain ID | `420420421` |
| Native Token | PAS |
| Explorer | `https://blockscout-passet-hub.parity-testnet.parity.io` |

## Project Structure

```
contracts/
  BondingCurveToken.sol    # ERC20 + bonding curve buy/sell
  BondingCurveFactory.sol  # Factory to deploy new tokens
scripts/
  deploy.js                # Deployment script
test/
  BondingCurve.test.js     # 11 passing tests
webapp/
  index.html               # Single-file frontend (MetaMask + ethers.js)
hardhat.config.js
```

## Tech Stack

- Solidity ^0.8.20 on Polkadot Hub EVM
- Hardhat for compilation, testing, deployment
- OpenZeppelin ERC20
- ethers.js v6
- Single-file HTML frontend (no build tools)

## License

MIT
