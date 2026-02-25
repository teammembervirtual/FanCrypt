FanCrypt

A decentralized cryptocurrency price movement betting platform built on the Stacks blockchain. Users can create and participate in prediction markets for crypto asset price movements.

🚀 Features

Decentralized Betting: Create prediction markets for cryptocurrency price movements TimeBounded Markets: Set custom duration periods for price predictions Binary Outcomes: Bet on whether prices will go up or down Proportional Payouts: Winners share the total pool proportionally to their stake Oracle Resolution: Contract owner resolves bets with actual price data Transparent Statistics: View betting statistics and participant data

📋 Table of Contents

Overview](overview) How It Works](howitworks) Contract Functions](contractfunctions) Getting Started](gettingstarted) Usage Examples](usageexamples) Security Features](securityfeatures) Error Codes](errorcodes) Testing](testing) Deployment](deployment) Contributing](contributing) License](license) Support](support)

🔍 Overview

FanCrypt enables users to: Create betting markets for any cryptocurrency asset Place STXdenominated bets on price direction (up/down) Automatically distribute winnings based on actual price outcomes Participate in a transparent, blockchainbased prediction market

The contract manages bet creation, participant tracking, resolution, and payout distribution entirely onchain.

⚙️ How It Works

Market Creation: Users create betting markets by specifying: Asset symbol (e.g., "BTC", "ETH") Starting price (in microSTX) Bet duration (in blocks)

Betting Phase: Participants place bets by: Choosing price direction (up/down) Staking STX tokens Joining before the deadline

Resolution: Contract owner resolves bets by: Providing the actual end price Determining winning predictions Enabling payout claims

Payouts: Winners claim proportional shares of the total betting pool

📡 Contract Functions

ReadOnly Functions

Function Description

getbet Retrieve bet details by ID getuserbet Get user's specific bet information getbetstats View betting statistics and pool sizes getnextbetid Get the next available bet ID getcontractbalance View total contract balance

Public Functions

Function Description Access

createbet Create a new betting market Anyone placebet Place a bet on price direction Anyone resolvebet Resolve bet with actual price data Owner only claimwinnings Claim winnings from resolved bets Participants emergencywithdraw Emergency fund withdrawal Owner only

🏁 Getting Started

Prerequisites

Clarinet](https://github.com/hirosystems/clarinet) Stacks development environment Stacks Wallet](https://www.hiro.so/wallet) For mainnet/testnet interactions Basic understanding of Clarity smart contracts

Installation

Clone the repository: bash git clone https://github.com/yourusername/FanCrypt.git cd FanCrypt

Initialize Clarinet project: bash clarinet new fancrypt cd fancrypt

Add the contract: bash Copy the contract code to contracts/fancrypt.clar

Configure Clarinet.toml: toml contracts.fancrypt] path = "contracts/fancrypt.clar" depends_on = ]

💡 Usage Examples

Creating a Bet

clarity ;; Create a BTC price bet lasting 144 blocks (~24 hours) (contractcall? .fancrypt createbet "BTC" u50000000 u144)

Placing a Bet

clarity ;; Bet 1000 microSTX that BTC price will go up (contractcall? .fancrypt placebet u1 true u1000000)

;; Bet 2000 microSTX that BTC price will go down
(contractcall? .fancrypt placebet u1 false u2000000)

Resolving a Bet

clarity ;; Owner resolves bet with actual end price (contractcall? .fancrypt resolvebet u1 u55000000)

Claiming Winnings

clarity ;; Claim winnings from resolved bet (contractcall? .fancrypt claimwinnings u1)

🔒 Security Features

Access Control: Critical functions restricted to contract owner Input Validation: Comprehensive parameter validation State Checks: Prevents doublespending and invalid operations Time Locks: Enforces betting deadlines and resolution timing Balance Tracking: Maintains accurate contract balance accounting

❌ Error Codes

Code Constant Description

u100 ERR_UNAUTHORIZED Unauthorized access attempt u101 ERR_INVALID_BET Invalid bet parameters u102 ERR_BET_CLOSED Betting period has ended u103 ERR_BET_NOT_FOUND Bet ID does not exist u104 ERR_ALREADY_RESOLVED Bet already resolved u105 ERR_NOT_EXPIRED Bet duration not yet expired u106 ERR_INSUFFICIENT_FUNDS Insufficient STX balance

🧪 Testing

Unit Tests

bash Run all tests clarinet test

Run specific test file clarinet test tests/fancrypt_test.ts

Test Coverage

Bet creation and validation Betting mechanics and edge cases Resolution logic and payouts Access control and security Error handling and edge cases

Integration Testing

bash Start local development network clarinet integrate

Deploy and interact with contract clarinet console

🚀 Deployment

Testnet Deployment

Configure testnet in Clarinet.toml: toml network] name = "testnet"

Deploy contract: bash clarinet deployments generate lowcost clarinet deployments apply p deployments/default.testnetplan.yaml

Mainnet Deployment

bash Generate mainnet deployment plan clarinet deployments generate lowcost mainnet

Review and apply deployment clarinet deployments apply p deployments/default.mainnetplan.yaml

📊 Gas Optimization

Efficient data structure usage Minimal external calls Optimized mathematical operations Batch operations where possible

🔮 Future Enhancements

Multiasset betting markets Automated oracle integration Timeweighted average pricing Advanced betting strategies Mobilefriendly interface Analytics dashboard

🤝 Contributing

We welcome contributions Please see our Contributing Guidelines](CONTRIBUTING.md).

Development Process

Fork the repository
Create a feature branch (git checkout b feature/amazingfeature)
Commit changes (git commit m 'Add amazing feature')
Push to branch (git push origin feature/amazingfeature)
Open a Pull Request
Code Standards

Follow Clarity best practices Add comprehensive tests Update documentation Ensure gas efficiency

📜 License

This project is licensed under the MIT License see the LICENSE](LICENSE) file for details.

🆘 Support

Getting Help

📖 Documentation](https://docs.stacks.co) 💬 Discord Community](https://discord.gg/stacks) 🐛 Issue Tracker](https://github.com/yourusername/FanCrypt/issues) 📧 Email Support](mailto:support@fancrypt.io)

Reporting Issues

Please use our issue template](.github/ISSUE_TEMPLATE.md) when reporting bugs or requesting features.

⚠️ Disclaimer

This contract is for educational and experimental purposes. Cryptocurrency betting involves significant financial risk. Users should:

Understand smart contract risks Never bet more than they can afford to lose Verify all contract interactions Consider regulatory implications

Use at your own risk. The developers assume no liability for financial losses.