# 🎟️ Raffle Game

On-chain raffle game built with Solidity, deployed to Base Mainnet.

## Quick Start

```bash
npm install
npx hardhat compile
npx hardhat run scripts/deploy.js --network base
```

## Game Mechanics

### Buy Tickets
- **Price:** 0.001 ETH per ticket
- **Action:** Call `buyTicket()` with any ETH amount >= 0.001
- **Multiplicity:** Can buy multiple tickets in one transaction
- **Refunds:** Excess ETH auto-refunded

### Draw
- **Timing:** ~1 day (7200 blocks on Base)
- **Trigger:** Anyone can call `draw()` after countdown
- **Selection:** Random winner from all ticket holders
- **Probability:** Equal for each ticket held

### Payouts
- **70%** → Winner (1 random ticket holder)
- **20%** → Burned (value accumulation in contract)
- **10%** → Dev wallet

## Example Gameplay

```
Round 1:
- Player A buys 5 tickets (0.005 ETH)
- Player B buys 3 tickets (0.003 ETH)
- Total pot: 0.008 ETH
- After 7200 blocks, anyone calls draw()
- Winner selected randomly (maybe Player A's ticket)
- Payouts:
  - Winner: 0.008 * 0.70 = 0.0056 ETH
  - Burned: 0.008 * 0.20 = 0.0016 ETH
  - Dev: 0.008 * 0.10 = 0.0008 ETH
- New round starts automatically
```

## Contract Interface

### User Functions
- `buyTicket()` (payable) — Buy tickets
- `draw()` — Trigger winner draw (after countdown)
- `claimDividends()` — Claim dividend rewards
- `getStats()` — View game stats
- `getTicketCount(address)` — Check ticket balance
- `pendingDividends(address)` — View unclaimed rewards

### Admin Functions
- `setDevAddress(address)` — Update dev address
- `setTicketPrice(uint256)` — Change ticket cost
- (Owner only)

## Deployment

### Network: Base Mainnet
```
Chain ID: 8453
RPC: https://mainnet.base.org
Explorer: https://basescan.org
```

### Environment
```bash
# .env file
PRIVATE_KEY=your_private_key
BASE_RPC=https://mainnet.base.org
```

### Deploy
```bash
npx hardhat run scripts/deploy.js --network base
```

### Verify on BaseScan
```bash
npx hardhat verify --network base <CONTRACT_ADDRESS>
```

## Security

- ✅ Reentrancy-safe (`.call{value}()` with state updates)
- ✅ No token approvals needed (ETH only)
- ✅ Pauseable by owner (emergencies)
- ✅ Owner-only admin functions
- ✅ Dividend tracking preserves across rounds

## Gas Costs (Estimated)

| Action | Gas | Cost (Base) |
|--------|-----|-----------|
| Deploy | 150k | ~$0.001 |
| buyTicket(1) | 50k | ~$0.0001 |
| draw() | 100k | ~$0.0002 |
| claimDividends() | 40k | ~$0.0001 |

## Testing

```bash
npx hardhat test
```

Tests cover:
- ✅ Ticket purchasing
- ✅ Draw mechanics
- ✅ Payout distribution
- ✅ Dividend tracking
- ✅ Admin functions
- ✅ Edge cases

## Architecture

```
Raffle.sol
├── Ticket management (array + mapping)
├── Pot tracking (current + lifetime)
├── Draw logic (random selection)
├── Payout distribution (70/20/10)
├── Dividend system (cross-round tracking)
├── Admin controls (owner-gated)
└── Events (transparent logging)
```

## Future Improvements

- [ ] Chainlink VRF for production-grade randomness
- [ ] NFT tickets instead of fungible
- [ ] Leaderboards (all-time winners)
- [ ] Multi-pool raffles (fast/slow)
- [ ] ERC20 integration (buy with tokens)

## License

MIT

## Contact

Built by Prism Labs  
GitHub: [prism-labs-nik](https://github.com/prism-labs-nik)
# Auto-deploy test Sat Jan 31 06:09:05 PM EST 2026
