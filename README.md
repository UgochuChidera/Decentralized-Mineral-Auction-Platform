A transparent, blockchain-powered auction system for mineral rights and ore trading

## 🌟 Overview

The Decentralized Mineral Auction Platform revolutionizes how mineral rights and ores are traded by providing a transparent, secure, and automated auction system built on the Stacks blockchain. Say goodbye to opaque traditional auctions!

## ✨ Key Features

- 🔍 **Full Transparency** - All bids are visible on-chain for complete transparency
- 🤖 **Automatic Winner Selection** - Smart contract automatically selects the highest bidder
- 💰 **Secure Escrow System** - Funds are safely held in escrow until auction completion
- ⛰️ **Mineral Specific** - Designed specifically for mineral rights and ore auctions
- 🔒 **Trustless** - No intermediaries required, everything runs on smart contracts
- ⏰ **Automatic Auction Extension** - Auctions extend automatically when bids are placed near the end, ensuring fair bidding opportunities
- 💰 **Reserve Price Protection** - Sellers can set a minimum acceptable price, ensuring auctions only succeed if the reserve price is met

## 🚀 Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet (Hiro Wallet recommended)
- STX tokens for bidding

### Installation

1. Clone the repository
2. Navigate to the project directory
3. Run `clarinet check` to verify contract syntax

## 📋 Usage Instructions

### 🏗️ Creating an Auction

```clarity
(contract-call? .mineral-auction create-auction
  "Gold Ore"
  "High-grade gold ore from Nevada mining site - 500kg lot"
  u1000000  ;; minimum bid
  u2000000  ;; reserve price
  u144)     ;; 144 blocks duration (~24 hours)
```

### 💰 Placing a Bid

```clarity
(contract-call? .mineral-auction place-bid 
  u1         ;; auction-id
  u1500000)  ;; bid amount in microSTX
```

### 🏁 Finalizing an Auction

```clarity
(contract-call? .mineral-auction finalize-auction u1)
```

### 💸 Withdrawing Losing Bids

```clarity
(contract-call? .mineral-auction withdraw-losing-bid u1)
```

### 🚫 Cancelling an Auction

```clarity
(contract-call? .mineral-auction cancel-auction u1)
```

## 🔍 Read-Only Functions

### Get Auction Details
```clarity
(contract-call? .mineral-auction get-auction u1)
```

### Check if Auction is Active
```clarity
(contract-call? .mineral-auction is-auction-active u1)
```

### Get Current Highest Bidder
```clarity
(contract-call? .mineral-auction get-auction-winner u1)
```

### Check Time Remaining
```clarity
(contract-call? .mineral-auction get-time-remaining u1)
```

### Check if Auction is Cancelled
```clarity
(contract-call? .mineral-auction is-auction-cancelled u1)
```

## 📊 Contract Architecture

- **Auctions Map** - Stores all auction details including seller, mineral type, bids, and reserve price
- **Bids Map** - Tracks individual bids with timestamps
- **Escrow Map** - Manages escrowed funds for each bidder
- **Auction Cancellations Map** - Tracks cancelled auctions to prevent further interactions
- **Automatic Escrow** - Funds are automatically held until auction completion
- **Automatic Extension** - Auctions extend by 10 blocks if bid placed in last 10 blocks

## 🔐 Security Features

- ✅ Only auction creators can finalize their auctions
- ✅ Bids must be higher than current highest bid
- ✅ Automatic fund escrow prevents double-spending
- ✅ Time-locked auctions prevent premature finalization
- ✅ Losing bidders can withdraw their funds after auction ends
- ✅ Automatic auction extension prevents last-second sniping
- ✅ Sellers can cancel auctions with no bids to prevent wasted resources
- ✅ Reserve price mechanism prevents auctions from finalizing below seller's minimum acceptable price

## 🎯 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Only contract owner can perform this action |
| u101 | err-not-found | Auction or bid not found |
| u102 | err-unauthorized | User not authorized for this action |
| u103 | err-auction-ended | Auction has already ended |
| u104 | err-auction-not-ended | Auction hasn't ended yet |
| u105 | err-insufficient-bid | Bid amount too low |
| u106 | err-already-finalized | Auction already finalized |
| u107 | err-no-bids | No bids placed on auction |
| u108 | err-auction-cancelled | Auction has been cancelled |

## 🔗 Contract Functions Summary

### Public Functions
- `create-auction` - Create a new mineral auction
- `place-bid` - Place a bid on an active auction
- `finalize-auction` - Finalize an ended auction
- `withdraw-losing-bid` - Withdraw funds after losing an auction
- `cancel-auction` - Cancel an auction with no bids (seller only)

### Read-Only Functions
- `get-auction` - Get auction details
- `get-bid` - Get specific bid information
- `get-escrow-balance` - Check escrowed funds
- `is-auction-active` - Check if auction is still active
- `get-auction-winner` - Get auction winner
- `get-time-remaining` - Get blocks remaining in auction
- `is-auction-cancelled` - Check if auction was cancelled

## 🛠️ Development

### Testing
```bash
npm install
npm test
```

### Deployment
Deploy using Clarinet or Stacks CLI to Stacks mainnet/testnet

## 📝 License

MIT License - Build the future of mineral trading! 🚀

---

*Built with ❤️ for the Stacks ecosystem*
