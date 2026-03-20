# Fair Launch Protocol

A permissionless bonding curve token launch protocol on Polkadot Hub EVM. Think pump.fun but fairer — no presale, no team allocation, everyone buys on the same curve.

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

### Key Properties
- **Fair**: No presale, no team allocation — first come, first served on the curve
- **Anti-rug**: Liquidity is locked in the bonding curve contract
- **Permissionless**: Anyone can launch a token in one transaction
- **Transparent**: All pricing is on-chain via a deterministic formula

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

All math uses 18-decimal fixed-point (1e18 = 1 token = 1 PAS).

## How to Use

### Prerequisites
- Node.js 18+
- MetaMask wallet
- PAS testnet tokens (from Polkadot faucet)

### Setup & Test
```bash
npm install
npx hardhat compile
npx hardhat test
```

### Deploy to Passet Hub Testnet
```bash
export PRIVATE_KEY=your_private_key_here
npx hardhat run scripts/deploy.js --network passetHub
```

### Use the Frontend
1. Open `webapp/index.html` in a browser
2. Connect MetaMask to Passet Hub Testnet:
   - RPC: https://testnet-passet-hub-eth-rpc.polkadot.io
   - Chain ID: 420420421
   - Currency: PAS
3. Enter the deployed Factory contract address when prompted
4. Create tokens, buy, sell, and watch the price curve

## Contract Addresses (Testnet)

> Deploy and update these addresses:
> - **BondingCurveFactory**: `TBD`
> - **Sample Token (FAIR)**: `TBD`

## Network Details

| Field | Value |
|-------|-------|
| Network | Passet Hub Testnet |
| RPC | https://testnet-passet-hub-eth-rpc.polkadot.io |
| Chain ID | 420420421 |
| Native Token | PAS |
| Explorer | https://blockscout-passet-hub.parity-testnet.parity.io |

## Project Structure

```
contracts/
  BondingCurveToken.sol    # ERC20 + bonding curve buy/sell
  BondingCurveFactory.sol  # Factory to deploy new tokens
scripts/
  deploy.js                # Deployment script
test/
  BondingCurve.test.js     # Test suite (11 tests)
webapp/
  index.html               # Single-file frontend (MetaMask + ethers.js)
hardhat.config.js          # Hardhat configuration
```

## Tech Stack
- Solidity ^0.8.20
- Hardhat 2.x
- OpenZeppelin Contracts (ERC20)
- ethers.js v6
- Single-file HTML frontend

## License
MIT
