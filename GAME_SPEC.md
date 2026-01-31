# 🎟️ Raffle Game Specification

**Status:** Ready for deployment (pending gas funding)  
**Network:** Base Mainnet (ChainID: 8453)  
**Contract:** Raffle.sol (5.8 KB)

---

## Game Mechanics

### Buy Tickets
- **Price:** 0.001 ETH per ticket (minimum)
- **Multiple:** Buy 10 tickets for 0.01 ETH at once
- **Refunds:** Excess ETH returned automatically
- **Event:** Emits TicketPurchased for each ticket

### Draw Phase
- **Duration:** ~1 day (7200 blocks on Base ≈ 86,400 seconds)
- **Trigger:** Anyone can call `draw()` after block countdown
- **Winner:** Randomly selected from all ticket holders
- **Probability:** Equal odds for each ticket held

### Payouts (per draw)
Total pot split:
- **70%** → Winner (1 random ticket holder)
- **20%** → Burned (stays in contract, value accrual)
- **10%** → Dev wallet (owner)

### Example
```
10 players buy 5 tickets each = 50 total tickets
Pot = 50 × 0.001 = 0.05 ETH

Draw happens:
- Winner gets: 0.05 × 0.70 = 0.035 ETH
- Burned: 0.05 × 0.20 = 0.01 ETH
- Dev: 0.05 × 0.10 = 0.005 ETH
```

---

## Contract Interface

### Public Functions

#### **buyTicket()** (payable)
```solidity
function buyTicket() external payable
```
- Accept any amount >= 0.001 ETH
- Auto-calculate tickets bought
- Refund excess ETH
- Emit TicketPurchased event

#### **draw()** (public)
```solidity
function draw() external
```
- Anyone can trigger after draw block
- Select random winner
- Distribute payouts
- Start new raffle round
- Emit RaffleDraw event

#### **getStats()** (view)
```solidity
function getStats() external view returns (
  uint256 _ticketsSold,    // Current round
  uint256 _potBalance,     // Current round
  uint256 _blocksUntilDraw,
  bool _active,
  uint256 _totalRaffles,   // All-time
  uint256 _totalTickets,   // All-time
  uint256 _totalPot        // All-time
)
```

#### **getTicketCount(address)** (view)
```solidity
function getTicketCount(address buyer) external view returns (uint256)
```
- Count how many tickets an address has in current round

#### **setDevWallet(address)** (owner)
```solidity
function setDevWallet(address _devWallet) external
```
- Update where dev fees go

#### **setTicketPrice(uint256)** (owner)
```solidity
function setTicketPrice(uint256 _price) external
```
- Change ticket cost (e.g., 0.002 ETH)

---

## Game Flow

```
1. Raffle created with 7200 block countdown
2. Players buy tickets (0.001 ETH each)
3. Pot accumulates
4. After 7200 blocks: anyone calls draw()
5. Random winner selected
6. Payouts distributed:
   - Winner gets 70%
   - 20% burns (accumulates in contract)
   - Dev gets 10%
7. New raffle starts automatically
8. Repeat
```

---

## Revenue Model

**Dev Cut:** 10% of each pot  
**Pot Growth:** 20% burnt per round accumulates in contract (can be claimed later)

Example with 10 rounds:
- Total wagered: 0.5 ETH
- Dev earned: 0.05 ETH
- Burned/accumulated: 0.1 ETH

---

## Security Notes

### RNG
- Uses `keccak256(blockhash + timestamp + block.difficulty + length)`
- Good for MVP, not casino-grade
- Consider Chainlink VRF for real money

### Reentrancy
- Payouts use `.call{value}()` with proper checks
- Raffle state reset before payouts to prevent reentrancy

### Access Control
- Owner-only functions protected
- Dev wallet can be changed
- Ticket price adjustable

---

## Deployment

### Setup
```bash
npm install
echo "PRIVATE_KEY=..." > .env
npx hardhat compile
```

### Deploy
```bash
npx hardhat run scripts/deploy.js --network base
```

### Interact (Hardhat Console)
```bash
npx hardhat console --network base
```

Then:
```javascript
const raffle = await ethers.getContractAt("Raffle", "0x...");
await raffle.buyTicket({ value: ethers.parseEther("0.001") });
const stats = await raffle.getStats();
console.log(stats);
```

---

## Testing Checklist

- [ ] Deploy to Base
- [ ] Buy multiple tickets
- [ ] Verify pot accumulates
- [ ] Verify player ticket count
- [ ] Draw and verify winner payout
- [ ] Verify dev received 10%
- [ ] Verify new raffle started
- [ ] Test setTicketPrice()
- [ ] Test setDevWallet()

---

## Gas Costs (Estimated)

- Deployment: ~150k gas (~$0.10-0.20 at current prices)
- buyTicket (1 ticket): ~50k gas
- draw(): ~100k gas
- getStats(): 0 gas (view)

---

## Next Steps

1. ✅ Contract coded
2. ⏳ Deploy to Base (pending 0.002 ETH gas)
3. ⏳ Create web UI (MetaMask integration)
4. ⏳ Testing on mainnet
5. ⏳ Announce to users
