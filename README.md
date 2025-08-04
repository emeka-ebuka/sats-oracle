# SatsOracle

> **Professional Bitcoin Price Prediction Platform on Stacks**

A sophisticated decentralized prediction market built on Stacks that enables users to stake STX tokens on Bitcoin price movements. Features oracle-based price resolution, proportional reward distribution, and automated fee collection.

![Stacks](https://img.shields.io/badge/Stacks-Blockchain-orange)
![Clarity](https://img.shields.io/badge/Clarity-Smart%20Contract-blue)
![Version](https://img.shields.io/badge/Version-1.0.0-green)
![License](https://img.shields.io/badge/License-ISC-yellow)

## 🎯 Overview

SatsOracle transforms Bitcoin price speculation into a transparent, trustless prediction market. Users can create time-bound markets with specific price points and stake STX on whether Bitcoin will move up or down. Winners receive proportional rewards based on their stake percentage, while the platform collects a small fee for maintenance.

Perfect for traders, analysts, and Bitcoin enthusiasts who want to monetize their market insights through decentralized prediction mechanics.

## ✨ Features

- **Decentralized Market Creation**: Customizable time windows for prediction markets
- **Oracle-Verified Settlements**: Trusted Bitcoin price resolution system
- **Proportional Rewards**: Fair distribution based on stake percentage
- **Built-in Fee Mechanism**: Sustainable platform revenue model
- **Comprehensive Admin Controls**: Flexible market parameter management
- **Full Transparency**: Complete on-chain data storage and verification

## 🏗️ Architecture

```text
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Market        │    │   Prediction    │    │   Oracle        │
│   Creation      │    │   Placement     │    │   Resolution    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   STX Staking   │◄──►│   Smart         │◄──►│   Reward        │
│                 │    │   Contract      │    │   Distribution  │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v18 or higher)
- [Stacks Wallet](https://wallet.hiro.so/) for testnet/mainnet deployment

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/emeka-ebuka/sats-oracle.git
   cd sats-oracle
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Run tests**

   ```bash
   npm test
   ```

4. **Check contract syntax**

   ```bash
   clarinet check
   ```

## 🔧 Contract Interface

### Core Functions

#### `create-market`

Creates a new prediction market (owner only).

```clarity
(create-market (start-price uint) (start-block uint) (end-block uint))
```

#### `make-prediction`

Place a prediction on market direction.

```clarity
(make-prediction (market-id uint) (prediction (string-ascii 4)) (stake uint))
```

- `prediction`: "up" or "down"
- `stake`: Amount in micro-STX (≥ minimum stake)

#### `resolve-market`

Resolve market with final Bitcoin price (oracle only).

```clarity
(resolve-market (market-id uint) (end-price uint))
```

#### `claim-winnings`

Claim rewards for successful predictions.

```clarity
(claim-winnings (market-id uint))
```

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-market` | Retrieve market information |
| `get-user-prediction` | Get user's prediction details |
| `get-contract-balance` | Current contract STX balance |
| `get-market-count` | Total number of markets |
| `get-minimum-stake` | Minimum stake requirement |
| `get-fee-percentage` | Platform fee percentage |
| `get-oracle-address` | Current oracle address |

### Administrative Functions

| Function | Description | Access |
|----------|-------------|--------|
| `set-oracle-address` | Update oracle address | Owner only |
| `set-minimum-stake` | Update minimum stake | Owner only |
| `set-fee-percentage` | Update fee percentage (max 100%) | Owner only |
| `withdraw-fees` | Withdraw accumulated fees | Owner only |

## 📊 Data Structures

### Market Structure

```clarity
{
  start-price: uint,      ; Initial Bitcoin price
  end-price: uint,        ; Final Bitcoin price (after resolution)
  total-up-stake: uint,   ; Total STX staked on "up"
  total-down-stake: uint, ; Total STX staked on "down"
  start-block: uint,      ; Market start block height
  end-block: uint,        ; Market end block height
  resolved: bool          ; Resolution status
}
```

### Prediction Structure

```clarity
{
  prediction: (string-ascii 4), ; "up" or "down"
  stake: uint,                  ; Amount staked in micro-STX
  claimed: bool                 ; Reward claim status
}
```

## 🎮 Usage Examples

### Creating a Market

```clarity
;; Create a 1000-block market starting at $50,000
(contract-call? .sats-oracle create-market u50000 u1000 u2000)
```

### Making a Prediction

```clarity
;; Stake 5 STX on Bitcoin going "up"
(contract-call? .sats-oracle make-prediction u0 "up" u5000000)
```

### Claiming Winnings

```clarity
;; Claim rewards for market #0
(contract-call? .sats-oracle claim-winnings u0)
```

## 🧪 Testing

The project includes comprehensive test coverage using Vitest and Clarinet SDK.

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Structure

```text
tests/
├── sats-oracle.test.ts     # Main contract tests
└── ...                     # Additional test files
```

## 🔒 Security Considerations

### Access Controls

- **Owner-only functions**: Market creation, parameter updates, fee withdrawal
- **Oracle-only functions**: Market resolution
- **Time-based restrictions**: Prediction windows enforced by block height

### Validation Checks

- Market time window validation
- Stake amount verification
- Prediction format validation
- Double-claim prevention
- Sufficient balance verification

### Error Handling

| Error Code | Description |
|------------|-------------|
| `u100` | Owner-only function |
| `u101` | Market/prediction not found |
| `u102` | Invalid prediction format |
| `u103` | Market closed or resolved |
| `u104` | Rewards already claimed |
| `u105` | Insufficient balance |
| `u106` | Invalid parameter |

## 💰 Economic Model

### Fee Structure

- **Default fee**: 2% of winnings
- **Minimum stake**: 1 STX (1,000,000 micro-STX)
- **Fee destination**: Contract owner

### Reward Calculation

```text
winnings = (user_stake × total_pool) ÷ winning_pool
fee = winnings × fee_percentage ÷ 100
payout = winnings - fee
```

## 🚀 Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Environment Configuration

Update the respective environment files:

- `settings/Testnet.toml`
- `settings/Mainnet.toml`

## 🛣️ Roadmap

- [ ] **v1.1**: Multi-asset prediction markets
- [ ] **v1.2**: Liquidity provider rewards
- [ ] **v1.3**: Advanced oracle integration
- [ ] **v1.4**: Cross-chain compatibility
- [ ] **v2.0**: Governance token implementation

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.

## 🔗 Links

- **Documentation**: [Stacks Docs](https://docs.stacks.co/)
- **Clarity Language**: [Clarity Reference](https://docs.stacks.co/clarity/)
- **Testnet Explorer**: [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)
- **Community**: [Stacks Discord](https://discord.gg/stacks)

## 📞 Support

For questions and support:

- Create an issue in this repository
- Join the [Stacks Discord](https://discord.gg/stacks)
- Follow [@StacksOrg](https://twitter.com/StacksOrg) on Twitter
