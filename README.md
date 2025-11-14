# 🎵 Automated Royalty Splitter for Collaborations

> 💰 Smart contract for automatic on-chain revenue distribution to multiple contributors

## 📋 Overview

This Clarity smart contract enables automatic splitting and distribution of royalties among collaborators based on predefined percentages. Perfect for music producers, content creators, developers, or any collaborative project requiring transparent revenue sharing.

## ✨ Features

- 🎯 **Automatic Distribution**: Revenue automatically splits based on predefined percentages
- 👥 **Multi-Collaborator Support**: Add unlimited collaborators with custom percentage splits
- 🔒 **Owner Controls**: Contract owner can manage collaborators and percentages
- 📊 **Payment Tracking**: Complete history of all payments and distributions
- 🛡️ **Security**: Built-in validation and emergency controls
- 💼 **Flexible Management**: Activate/deactivate collaborators without removing them

## 🚀 Getting Started

### Prerequisites

- Clarinet installed
- Stacks testnet access
- Basic understanding of Clarity smart contracts

### Installation

1. Clone this repository
2. Navigate to the project directory
3. Deploy using Clarinet

```bash
clarinet deploy
```

## 💡 Usage

### Adding Collaborators

```clarity
(contract-call? .automated-royalty-splitter add-collaborator 'SP1CONTRIBUTOR1 u30)
(contract-call? .automated-royalty-splitter add-collaborator 'SP2CONTRIBUTOR2 u70)
```

### Receiving Payments

```clarity
(contract-call? .automated-royalty-splitter receive-payment)
```

### Distributing Royalties

```clarity
(contract-call? .automated-royalty-splitter distribute-royalties)
```

### Managing Collaborators

#### Update Percentage
```clarity
(contract-call? .automated-royalty-splitter update-collaborator-percentage 'SP1CONTRIBUTOR1 u40)
```

#### Deactivate/Activate Collaborator
```clarity
(contract-call? .automated-royalty-splitter deactivate-collaborator 'SP1CONTRIBUTOR1)
(contract-call? .automated-royalty-splitter activate-collaborator 'SP1CONTRIBUTOR1)
```

#### Remove Collaborator
```clarity
(contract-call? .automated-royalty-splitter remove-collaborator 'SP1CONTRIBUTOR1)
```

## 📖 Contract Functions

### Public Functions

| Function | Description | Access |
|----------|-------------|---------|
| `add-collaborator` | Add new collaborator with percentage | Owner Only |
| `update-collaborator-percentage` | Update existing collaborator's percentage | Owner Only |
| `remove-collaborator` | Remove collaborator completely | Owner Only |
| `activate-collaborator` | Activate deactivated collaborator | Owner Only |
| `deactivate-collaborator` | Deactivate collaborator temporarily | Owner Only |
| `receive-payment` | Accept payment to be distributed | Anyone |
| `distribute-royalties` | Trigger distribution to all active collaborators | Anyone |
| `withdraw-remaining-balance` | Withdraw undistributed funds | Owner Only |
| `emergency-withdraw` | Emergency withdrawal of all funds | Owner Only |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-collaborator` | Get collaborator information |
| `get-contract-balance` | Get current contract balance |
| `get-total-percentage` | Get total allocated percentage |
| `get-payment-info` | Get payment history by ID |
| `get-next-payment-id` | Get next payment ID |

## 🔧 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | `ERR_UNAUTHORIZED` | Caller is not authorized |
| 101 | `ERR_INVALID_PERCENTAGE` | Invalid percentage value |
| 102 | `ERR_INVALID_COLLABORATOR` | Invalid collaborator |
| 103 | `ERR_ALREADY_EXISTS` | Collaborator already exists |
| 104 | `ERR_NOT_FOUND` | Collaborator not found |
| 105 | `ERR_INSUFFICIENT_BALANCE` | Insufficient contract balance |
| 106 | `ERR_INVALID_AMOUNT` | Invalid amount |
| 107 | `ERR_TOTAL_PERCENTAGE_EXCEEDED` | Total percentage exceeds 100% |

## 🧪 Testing

Run tests using Clarinet:

```bash
clarinet test
```

## 📝 Example Scenario

1. **Setup**: Owner deploys contract
2. **Add Collaborators**: 
   - Artist A: 40%
   - Producer B: 30%  
   - Engineer C: 20%
   - Manager D: 10%
3. **Receive Payment**: Fan sends 1000 STX
4. **Auto Distribution**:
   - Artist A: 400 STX
   - Producer B: 300 STX
   - Engineer C: 200 STX
   - Manager D: 100 STX

## 🛡️ Security Features

- ✅ Owner-only administrative functions
- ✅ Percentage validation (1-100%)
- ✅ Total percentage cannot exceed 100%
- ✅ Emergency withdrawal capability
- ✅ Active/inactive collaborator status

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Add tests
5. Submit pull request

## 📄 License

MIT License - see LICENSE file for details

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)

---

Made with ❤️ for the collaborative creator economy
