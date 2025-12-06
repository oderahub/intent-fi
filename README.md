# Intent.fi

> AI-powered DeFi & RWA yield optimizer built on Mantle Network

Intent.fi is a next-generation DeFi platform that transforms natural language investment goals into optimized on-chain allocations across Real-World Assets (RWA) and DeFi protocols. Built for the Mantle hackathon, it leverages AI agents, compliance-first design, and intent-based transactions to democratize sophisticated portfolio management.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Solidity](https://img.shields.io/badge/Solidity-0.8.26-blue)](https://soliditylang.org/)
[![Next.js](https://img.shields.io/badge/Next.js-15.5.7-black)](https://nextjs.org/)
[![Mantle](https://img.shields.io/badge/Mantle-Network-red)](https://mantle.xyz/)

## 🎯 Overview

Traditional DeFi portfolio management requires deep technical knowledge, constant monitoring, and complex multi-protocol interactions. Intent.fi solves this by:

1. **Natural Language Intents**: Users describe goals in plain English (e.g., "I want 8% APY with low risk")
2. **AI-Powered Optimization**: Claude API analyzes intent and market conditions to generate optimal allocations
3. **Compliance-First**: Automatic KYC verification and jurisdiction-aware routing for RWA protocols
4. **Immutable Audit Trail**: All allocations logged to EigenDA for regulatory transparency
5. **One-Click Execution**: Signed EIP-712 transactions execute complex multi-protocol strategies

## ✨ Key Features

### 🤖 AI Agent Integration
- **Claude API** for natural language processing
- Context-aware strategy generation
- Real-time market data analysis
- Risk-adjusted portfolio optimization

### 🔐 Compliance & Security
- **KYC Soulbound Tokens (SBT)**: Non-transferable verification credentials
- **Chainalysis Sanctions Screening**: Real-time OFAC compliance (`0x40C57923924B5c5c5455c48D93317139ADDaC8fb`)
- **Jurisdiction-Aware Routing**:
  - Agora AUSD: Blocks 11 restricted countries
  - Ondo USDY: Restricts US persons
- **EIP-712 Typed Signatures**: Replay attack protection

### 📊 Protocol Integrations
- **DeFi**: mETH staking, cmETH restaking
- **RWA**: Agora AUSD (stablecoin), Ondo USDY (treasury yields)
- **Data Availability**: EigenDA for immutable audit logs
- **Oracle**: Chainalysis for sanctions compliance

### 🏗️ Smart Contract Architecture
- **IntentVault.sol**: Main intent-based deposit contract
- **Protocol Adapters** (planned): Modular adapters for each protocol
- **Stack-Optimized**: IR compiler enabled for complex logic
- **Gas Efficient**: Optimized for 200 runs

## 🛠️ Tech Stack

### Frontend
- **Next.js 15.5.7** - React 19, App Router, Server Components
- **wagmi v2** - React hooks for Ethereum
- **viem** - TypeScript Ethereum library
- **RainbowKit** - Wallet connection UI
- **TanStack Query** - Async state management
- **Tailwind CSS 3.x** - Utility-first styling

### Smart Contracts
- **Solidity 0.8.26** - Latest stable version
- **Hardhat** - Development environment
- **OpenZeppelin Contracts** - Security-audited primitives
- **TypeChain** - TypeScript bindings for contracts

### Infrastructure
- **Mantle Network** - L2 with native DA and low fees
- **Prisma ORM** - Type-safe database access
- **PostgreSQL** - Relational database
- **EigenDA** - Decentralized data availability

## 🚀 Quick Start

### Prerequisites
- **Node.js** 18+ (recommended: 20+)
- **pnpm** 8+ (`npm install -g pnpm`)
- **Git**
- **PostgreSQL** database
- **Mantle Testnet MNT** ([faucet](https://faucet.sepolia.mantle.xyz/))

### Installation

```bash
# Clone the repository
git clone git@github.com:oderahub/intent-fi.git
cd intent-fi

# Install dependencies
pnpm install

# Copy environment template
cp .env.example .env
```

### Environment Configuration

Create `.env` file with the following variables:

```env
# Database
DATABASE_URL="postgresql://user:password@localhost:5432/intentfi"

# API Keys
ANTHROPIC_API_KEY="your_anthropic_api_key"
NEXT_PUBLIC_WALLETCONNECT_ID="your_walletconnect_project_id"

# Blockchain (for deployment)
PRIVATE_KEY="your_deployer_private_key"
```

### Database Setup

```bash
# Push Prisma schema to database
pnpm db:push

# (Optional) Open Prisma Studio
pnpm prisma studio
```

### Smart Contract Compilation

```bash
# Compile contracts
pnpm contracts:compile

# Expected output: 11 artifacts, 46 TypeScript typings
```

### Development Server

```bash
# Start Next.js dev server
pnpm dev

# Open http://localhost:3000
```

## 📝 Smart Contract Details

### IntentVault Contract

**Address (Sepolia)**: *Deploy with `pnpm contracts:deploy`*

#### Key Functions

##### `depositWithIntent()`
Main entry point for intent-based deposits.

```solidity
function depositWithIntent(
    uint256 amount,                    // USDC amount (6 decimals)
    string calldata naturalLanguageIntent, // "I want 50% mETH, 50% AUSD"
    address[] calldata vaults,         // [mETHVault, agoraAUSDVault]
    uint256[] calldata weights,        // [5000, 5000] (basis points)
    uint256 deadline,                  // Signature expiration
    uint8 v, bytes32 r, bytes32 s     // EIP-712 signature
) external nonReentrant
```

**Flow:**
1. Validates amount, deadline, sanctions status
2. Checks KYC verification via SBT
3. Verifies jurisdiction eligibility for RWA protocols
4. Validates EIP-712 signature
5. Transfers USDC to contract
6. Logs allocation to EigenDA
7. Emits events for frontend/indexers

##### `withdraw()`
Withdraw deposited USDC.

```solidity
function withdraw(uint256 amount) external nonReentrant
```

##### `emergencyWithdraw()`
Withdraw entire balance in one transaction.

```solidity
function emergencyWithdraw() external nonReentrant
```

#### Admin Functions (Owner Only)

```solidity
// Set KYC SBT contract address
function setKYCSBT(address _kyc) external onlyOwner

// Configure protocol addresses
function setProtocolAddress(string calldata protocol, address addr) external onlyOwner
```

#### Constants

```solidity
MAX_DEPOSIT = 100_000e6;  // 100K USDC
SANCTIONS = 0x40C57923924B5c5c5455c48D93317139ADDaC8fb  // Chainalysis
EIGENDA = 0x5613d7cA2D5E23E2382e9c797e36898D6Feb0a08    // Mantle DA
```

#### Events

```solidity
event Deposited(address indexed user, uint256 amount, string intent);
event AllocationExecuted(address indexed user, bytes32 indexed blobHash, string intent);
event Withdrawn(address indexed user, uint256 amount);
event ProtocolAddressUpdated(string indexed protocol, address addr);
```

#### Custom Errors

```solidity
error ZeroAmount();
error ExceedsLimit();
error Sanctioned();
error NotVerified();
error JurisdictionRestricted();
error InvalidSignature();
error InsufficientBalance();
error DeadlineExpired();
```

### EIP-712 Signature

Frontend must sign typed data with the following structure:

```typescript
const domain = {
  name: 'Intent.fi',
  version: '1',
  chainId: 5003, // Mantle Sepolia
  verifyingContract: '0x...' // Deployed IntentVault address
};

const types = {
  Intent: [
    { name: 'amount', type: 'uint256' },
    { name: 'intent', type: 'string' },
    { name: 'vaults', type: 'address[]' },
    { name: 'weights', type: 'uint256[]' },
    { name: 'deadline', type: 'uint256' }
  ]
};

const value = {
  amount: '1000000000', // 1000 USDC (6 decimals)
  intent: 'I want 50% mETH, 50% AUSD with 8% APY target',
  vaults: ['0x...', '0x...'],
  weights: [5000, 5000],
  deadline: Math.floor(Date.now() / 1000) + 3600
};

const signature = await signer._signTypedData(domain, types, value);
```

## 🏛️ Architecture

### Frontend Architecture

```
src/
├── app/
│   ├── layout.tsx          # Root layout with providers
│   ├── page.tsx            # Landing page
│   ├── providers.tsx       # Web3 + React Query providers
│   └── globals.css         # Global styles
├── lib/
│   ├── chains.ts           # Mantle network definitions
│   ├── wagmi.ts            # wagmi configuration
│   └── contracts.ts        # Contract ABIs and addresses
```

### Smart Contract Architecture

```
packages/contracts/
├── contracts/
│   └── IntentVault.sol     # Main vault contract
├── scripts/
│   └── deploy.ts           # Deployment script
├── test/                   # (Coming soon)
└── hardhat.config.ts       # Hardhat configuration
```

### Database Schema

```prisma
model User {
  id        String   @id @default(cuid())
  address   String   @unique
  createdAt DateTime @default(now())
  intents   Intent[]
}

model Intent {
  id            String   @id @default(cuid())
  userId        String
  user          User     @relation(fields: [userId], references: [id])
  amount        Decimal
  targetAPY     Int
  riskLevel     Int
  liquidityPref Int
  status        String   @default("pending")
  txHash        String?
  createdAt     DateTime @default(now())
}
```

## 🔄 Development Workflow

### Available Scripts

```bash
# Frontend Development
pnpm dev                    # Start Next.js dev server
pnpm build                  # Production build
pnpm start                  # Start production server
pnpm lint                   # ESLint checks

# Smart Contracts
pnpm contracts:compile      # Compile Solidity contracts
pnpm contracts:deploy       # Deploy to Mantle Sepolia
pnpm contracts:test         # Run contract tests (coming soon)

# Database
pnpm db:push                # Push Prisma schema to database
pnpm db:studio              # Open Prisma Studio GUI
pnpm db:generate            # Generate Prisma Client

# Full Stack
pnpm install                # Install all dependencies
```

### Deployment to Mantle Sepolia

```bash
# 1. Set environment variables in .env
PRIVATE_KEY="0x..."  # Deployer private key with MNT

# 2. Compile contracts
pnpm contracts:compile

# 3. Deploy to Sepolia
pnpm contracts:deploy

# 4. Update contract address in src/lib/contracts.ts
# 5. Set protocol addresses via setProtocolAddress()
# 6. Set KYC SBT address via setKYCSBT()
```

### Network Configuration

**Mantle Sepolia (Testnet)**
- Chain ID: `5003`
- RPC: `https://rpc.sepolia.mantle.xyz`
- Explorer: `https://sepolia.mantlescan.xyz`
- Faucet: `https://faucet.sepolia.mantle.xyz`

**Mantle Mainnet**
- Chain ID: `5000`
- RPC: `https://rpc.mantle.xyz`
- Explorer: `https://mantlescan.xyz`

## 🗺️ Roadmap

### Phase 1: MVP (Current)
- [x] IntentVault smart contract with EIP-712
- [x] KYC SBT integration interfaces
- [x] EigenDA audit trail
- [x] Chainalysis sanctions screening
- [x] Next.js frontend scaffolding
- [x] Web3 wallet connection

### Phase 2: Protocol Adapters
- [ ] mETH staking adapter
- [ ] cmETH restaking adapter
- [ ] Agora AUSD swap adapter
- [ ] Ondo USDY investment adapter
- [ ] Automated rebalancing logic

### Phase 3: AI Integration
- [ ] Claude API intent parser
- [ ] Risk assessment engine
- [ ] APY prediction model
- [ ] Portfolio optimizer
- [ ] Natural language chat interface

### Phase 4: Advanced Features
- [ ] KYC SBT contract deployment
- [ ] Multi-signature governance
- [ ] Strategy backtesting
- [ ] Portfolio analytics dashboard
- [ ] Mobile app (React Native)

### Phase 5: Mainnet Launch
- [ ] Security audits (Certik, OpenZeppelin)
- [ ] Testnet bug bounty program
- [ ] Mainnet deployment
- [ ] Liquidity provider partnerships
- [ ] Marketing & user acquisition

## 🧪 Testing

### Smart Contract Tests (Coming Soon)

```bash
# Run all tests
pnpm contracts:test

# Run with gas reporting
REPORT_GAS=true pnpm contracts:test

# Run coverage
pnpm contracts:coverage
```

### Frontend Tests (Coming Soon)

```bash
# Unit tests
pnpm test

# E2E tests
pnpm test:e2e
```

## 🔒 Security Considerations

### Audits
- **Status**: Pre-audit (testnet only)
- **Planned**: Certik, OpenZeppelin audits before mainnet

### Known Limitations
1. Protocol adapters not yet implemented (funds held in vault)
2. KYC SBT contract placeholder (not deployed)
3. No multi-sig governance (owner is EOA)
4. No emergency pause mechanism

### Best Practices
- All state-changing functions use `nonReentrant` modifier
- EIP-712 signatures prevent replay attacks
- Deadline expiration checks prevent stale transactions
- Chainalysis integration blocks sanctioned addresses
- OpenZeppelin contracts for battle-tested primitives

## 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Mantle Network** - L2 infrastructure and hackathon support
- **Anthropic** - Claude API for AI-powered intent parsing
- **OpenZeppelin** - Security-audited smart contract libraries
- **EigenLayer** - EigenDA decentralized data availability
- **Chainalysis** - On-chain sanctions screening
- **Agora & Ondo** - RWA protocol partnerships

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow existing code style (ESLint + Prettier)
- Write tests for new features
- Update documentation for API changes
- Use conventional commit messages

## 📞 Contact & Support

- **GitHub Issues**: [Report bugs or request features](https://github.com/oderahub/intent-fi/issues)
- **Twitter**: [@intentfi](https://twitter.com/intentfi) *(coming soon)*
- **Discord**: [Join our community](https://discord.gg/intentfi) *(coming soon)*
- **Email**: support@intent.fi *(coming soon)*

## 🌟 Star History

If you find this project useful, please consider giving it a star ⭐

---

**Built with ❤️ for the Mantle Hackathon**

*Democratizing DeFi portfolio management through AI-powered intent-based transactions*
