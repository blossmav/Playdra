# Playdra 🎮

**Playdra** is a revolutionary decentralized game development platform that democratizes game funding through community-driven approval and level-based milestone releases. Built on the Stacks blockchain using Clarity smart contracts, Playdra empowers both game developers and the gaming community to create, fund, and launch innovative gaming experiences together.

## 🚀 What is Playdra?

Playdra transforms traditional game development funding by introducing a transparent, community-controlled system where:

- **Developers** submit game pitches and receive milestone-based funding
- **Gamers** back projects with STX tokens and vote on project approval
- **Community approval** (68% threshold) determines which projects get greenlit
- **Level-by-level releases** ensure accountability and progress tracking
- **Decentralized governance** eliminates traditional publisher gatekeeping

## 🎯 Key Features

### For Game Developers
- **Pitch Your Vision**: Submit detailed game concepts with funding requirements
- **Milestone-Based Funding**: Receive payments as you complete each game level
- **Direct Community Access**: Connect directly with your player base
- **Flexible Project Structure**: Support for 1-12 level game architectures
- **Demo Integration**: Upload playable demos for community testing

### For Gamers & Backers
- **Democratic Voting**: Your backing amount determines your voting power
- **Early Access**: Get first access to game demos and content
- **Community Governance**: Help decide which games get made
- **Transparent Process**: Track project progress in real-time
- **Investment Protection**: Funds only released when milestones are met

### Platform Benefits
- **Decentralized**: No central authority controls funding decisions
- **Transparent**: All transactions and votes recorded on blockchain
- **Community-Driven**: Gamers decide what games get made
- **Risk Mitigation**: Milestone-based releases reduce project failure impact
- **Fair Distribution**: Proportional voting based on financial commitment

## 🏗️ How It Works

### 1. Game Pitch Submission
Developers submit their game concept including:
- Game title (minimum 8 characters)
- Genre and concept description (minimum 20 characters)
- Total funding requirement (up to 900M STX)
- Number of levels/milestones (1-12 levels)

### 2. Community Playtesting Period
- **Duration**: ~12.5 days (1,200 blocks)
- **Minimum Backing**: 400 STX to participate in voting
- **Voting Power**: Proportional to backing amount
- **Demo Access**: Developers can upload playable demos

### 3. Greenlight Decision
- **Approval Threshold**: 68% of weighted votes must be positive
- **Automatic Execution**: Smart contract determines outcome
- **Project Status**: GREENLIT or CANCELLED based on community vote

### 4. Level-by-Level Development
- **Milestone Design**: Developers design each level with budget allocation
- **Demo Upload**: Working demonstrations uploaded for each level
- **Payment Release**: Studio Director releases payments upon completion
- **Progress Tracking**: Real-time status updates for all stakeholders

### 5. Project Completion
- **Final Status**: Projects marked as "LEGENDARY" upon completion
- **Community Recognition**: Successful projects gain platform reputation
- **Developer Rewards**: Full funding distributed based on milestone completion

## 🛠️ Technical Architecture

### Smart Contract Structure

#### Data Maps
- **GameProjects**: Core project information and voting tallies
- **LevelDesigns**: Individual level specifications and status
- **GamerBacking**: Backer commitments and voting records
- **GamerProfiles**: User profile and commitment history

#### Key Constants
```clarity
MIN_GAMER_BACKING: 400 STX        // Minimum to participate in voting
PLAYTEST_PERIOD: 1,200 blocks     // ~12.5 days voting window
GAMER_APPROVAL: 680/1000          // 68% approval threshold
MAX_GAME_FUNDING: 900M STX        // Maximum project funding
```

#### Project Lifecycle States
- **PLAYTESTING**: Community voting phase
- **GREENLIT**: Approved for development
- **CANCELLED**: Rejected by community
- **DEVELOPING**: Active development phase
- **LEGENDARY**: Successfully completed

## 📋 Usage Guide

### For Developers

#### 1. Submit a Game Pitch
```clarity
(contract-call? .playdra submit-game-pitch 
  "Epic Adventure Quest"           ;; game-title
  "An open-world RPG with..."     ;; genre-concept
  u50000000                       ;; total-funding (50M STX)
  u8)                            ;; level-count
```

#### 2. Design Individual Levels
```clarity
(contract-call? .playdra design-level
  u1                             ;; project-id
  u0                            ;; level-id (starting from 0)
  u6250000                      ;; level-budget (6.25M STX)
  "Forest temple with puzzles") ;; level-blueprint
```

#### 3. Upload Level Demos
```clarity
(contract-call? .playdra upload-level-demo
  u1                                    ;; project-id
  u0                                   ;; level-id
  "https://demo.example.com/level1")   ;; demo-link
```

### For Gamers/Backers

#### Cast Your Vote
```clarity
(contract-call? .playdra cast-gamer-vote
  u1        ;; project-id
  true      ;; upvote (true = support, false = against)
  u1000)    ;; backing-amount in STX
```

### For Studio Directors

#### Release Level Payment
```clarity
(contract-call? .playdra release-level-payment
  u1    ;; project-id
  u0)   ;; level-id
```

## 🔍 Read-Only Functions

### Check Project Status
```clarity
(contract-call? .playdra get-project u1)
```

### View Level Details
```clarity
(contract-call? .playdra get-level u1 u0)
```

### Check Greenlight Status
```clarity
(contract-call? .playdra get-greenlight-decision u1)
```

### View Gamer Backing
```clarity
(contract-call? .playdra get-gamer-backing u1 'SP1234...)
```

## ⚡ Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| 800 | ERR_DEVELOPER_ONLY | Action restricted to project developer |
| 801 | ERR_INVALID_PROJECT | Project ID does not exist |
| 802 | ERR_DUPLICATE_BACKING | Gamer has already backed this project |
| 803 | ERR_INSUFFICIENT_BACKING | Backing amount below minimum threshold |
| 804 | ERR_PLAYTEST_CLOSED | Voting period has ended |
| 805 | ERR_LEVEL_INVALID | Invalid level ID for project |
| 806 | ERR_PROJECT_NOT_GREENLIT | Project not approved by community |
| 807 | ERR_INVALID_FUNDING | Funding amount outside valid range |
| 808 | ERR_INVALID_LEVEL_COUNT | Level count outside valid range (1-12) |
| 809 | ERR_INVALID_TITLE | Game title too short |
| 810 | ERR_INVALID_CONCEPT | Concept description too short |

## 🔒 Security Features

### Access Controls
- **Developer Permissions**: Only project creators can design levels and upload demos
- **Studio Director Authority**: Centralized payment release for accountability
- **Single Vote Policy**: One vote per gamer per project prevents manipulation
- **Funding Limits**: Maximum project size prevents excessive capital risk

### Economic Security
- **Stake-Based Voting**: Voting power proportional to financial commitment
- **Escrow Mechanism**: Funds held in contract until milestone completion
- **Minimum Backing**: Prevents spam voting with trivial amounts
- **Transparent Tallying**: All votes publicly verifiable on blockchain

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for backing projects
- Access to Stacks blockchain testnet/mainnet

### Deployment
1. Clone the repository
2. Deploy `playdra.clar` to Stacks blockchain
3. Configure STUDIO_DIRECTOR address
4. Initialize project counter

### Integration
```javascript
// Example JavaScript integration
import { StacksTestnet } from '@stacks/network';
import { callContractFunction } from '@stacks/transactions';

const network = new StacksTestnet();
const contractAddress = 'SP...'; // Your deployed contract address
const contractName = 'playdra';
```

## 🤝 Community & Governance

### Voting Mechanics
- **Proportional Weight**: More backing = more voting power
- **Democratic Threshold**: 68% approval required
- **Time Bounds**: Limited voting window ensures timely decisions
- **Public Visibility**: All votes recorded on blockchain

### Platform Evolution
- **Community Proposals**: Suggest platform improvements
- **Developer Feedback**: Input on development tools and features
- **Gamer Experience**: Continuous improvement based on user feedback

## 📈 Tokenomics

### STX Token Utility
- **Project Backing**: Primary mechanism for supporting game development
- **Voting Power**: Determines influence in community decisions
- **Developer Payments**: Milestone-based compensation in STX
- **Platform Fees**: Future fee structure for platform sustainability

### Economic Incentives
- **Early Supporter Benefits**: First access to demos and content
- **Community Rewards**: Recognition for quality project evaluation
- **Developer Success**: Revenue sharing for successful projects

## 🗺️ Roadmap

### Phase 1: Core Platform ✅
- Basic smart contract functionality
- Project submission and voting
- Level-based milestone system
- Community approval mechanism

### Phase 2: Enhanced Features 🚧
- Advanced demo integration
- Developer reputation system
- Gamer profile enhancements
- Mobile-friendly interface

### Phase 3: Ecosystem Growth 🔮
- Cross-chain compatibility
- NFT integration for game assets
- Advanced governance features
- Partnership integrations

### Phase 4: Platform Maturation 🔮
- Automated quality metrics
- AI-assisted project evaluation
- Advanced tokenomics
- Global gaming partnerships
