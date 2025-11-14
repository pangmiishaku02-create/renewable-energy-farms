
## Overview

A blockchain-based platform enabling residents to purchase tokenized shares in solar and wind energy projects. This smart contract system allows communities to collectively own and benefit from renewable energy infrastructure through fractional ownership and proportional dividend distribution.

## System Architecture

The platform manages renewable energy farms where participants can:
- Purchase tokenized shares representing ownership stakes in energy projects
- Receive proportional dividends from energy sales revenue
- Trade shares through a decentralized marketplace
- Participate in governance decisions regarding farm operations
- Track real-time energy production and revenue metrics

## Core Features

### Share Tokenization
- Each farm issues a fixed supply of ownership shares
- Shares are fungible and transferable between participants
- Ownership percentage determines dividend allocation
- Minimum purchase requirements to ensure meaningful participation

### Revenue Distribution
- Automated dividend payments from energy sales
- Proportional distribution based on shareholding
- Transparent revenue tracking and reporting
- Quarterly distribution cycles with rollover capability

### Farm Management
- Registration of new solar/wind farm projects
- Production capacity and output monitoring
- Operational status tracking (active, maintenance, decommissioned)
- Administrative controls for farm operators

### Marketplace Operations
- List shares for sale at specified prices
- Purchase shares from other owners
- Cancel listings and update prices
- Transaction history and volume tracking

## Technical Specifications

### Data Structures

**Farm Registry**
- Unique farm identifier
- Location and capacity details
- Total share supply
- Current energy production metrics
- Operational status and timestamps

**Shareholding Records**
- Owner principal addresses
- Share quantities per farm
- Purchase history and timestamps
- Accumulated dividend claims

**Revenue Pool**
- Total revenue collected per farm
- Distributed dividend amounts
- Pending payouts by owner
- Distribution cycle timestamps

**Marketplace Listings**
- Seller addresses and share quantities
- Ask prices and listing status
- Active offer tracking
- Transaction completion records

### Security Model

- Role-based access control (contract owner, farm operators, shareholders)
- Validation checks for all state-changing operations
- Prevention of double-spending and unauthorized transfers
- Immutable audit trail for financial transactions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for transaction signing

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd renewable-energy-farms

# Check contract syntax
clarinet check

# Run test suite
npm test
```

### Usage Examples

**Register a New Farm**
```clarity
(contract-call? .renewable-energy-farms register-farm
  "Solar Farm Alpha"
  u1000000  ;; 1 MW capacity
  u100000   ;; 100,000 shares
)
```

**Purchase Shares**
```clarity
(contract-call? .renewable-energy-farms purchase-shares
  u1         ;; Farm ID
  u500       ;; Number of shares
)
```

**Claim Dividends**
```clarity
(contract-call? .renewable-energy-farms claim-dividends u1)
```

**List Shares for Sale**
```clarity
(contract-call? .renewable-energy-farms list-shares-for-sale
  u1         ;; Farm ID
  u100       ;; Shares to sell
  u1500000   ;; Price per share in microSTX
)
```

## Smart Contract Functions

### Administrative Functions
- `register-farm` - Create new energy farm projects
- `update-production` - Record energy output and revenue
- `set-farm-status` - Modify operational state
- `distribute-revenue` - Trigger dividend calculations

### Shareholder Functions
- `purchase-shares` - Buy ownership stakes
- `transfer-shares` - Send shares to another address
- `claim-dividends` - Withdraw accumulated earnings
- `list-shares-for-sale` - Create marketplace listing
- `buy-listed-shares` - Purchase from marketplace
- `cancel-listing` - Remove active sale offer

### Query Functions
- `get-farm-details` - Retrieve farm information
- `get-share-balance` - Check ownership quantity
- `get-pending-dividends` - View claimable earnings
- `get-marketplace-listing` - View active offers
- `get-total-farms` - Count registered projects

## Economic Model

### Revenue Flow
1. Energy farms generate revenue from power sales
2. Revenue is deposited into smart contract pools
3. Quarterly distributions triggered by administrators
4. Shareholders claim proportional dividends
5. Unclaimed dividends roll over to next cycle

### Share Pricing
- Initial offering prices set by farm operators
- Secondary market prices determined by supply/demand
- No artificial price floors or ceilings
- Transaction fees support platform maintenance

## Governance

Share ownership grants voting rights for:
- Expansion and upgrade decisions
- Operator selection and compensation
- Revenue distribution policy changes
- Emergency shutdown procedures

## Compliance & Sustainability

- Transparent reporting of energy production metrics
- Verification of renewable energy certificates
- Alignment with local energy regulations
- Carbon offset tracking and reporting

## Development Roadmap

**Phase 1: Core Platform** (Current)
- Share tokenization and ownership tracking
- Basic dividend distribution mechanism
- Simple marketplace functionality

**Phase 2: Enhanced Features**
- Advanced governance mechanisms
- Integration with energy grid data
- Real-time production monitoring
- Mobile application interface

**Phase 3: Ecosystem Expansion**
- Multi-chain deployment
- Institutional investor access
- Green bond issuance
- Carbon credit marketplace

## Support & Documentation

For detailed documentation, visit the `/docs` directory.

For technical support, please open an issue on the GitHub repository.

## License

This project is released under MIT License.

## Contributing

Contributions are welcome. Please review contributing guidelines before submitting pull requests.
