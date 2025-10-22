# Ledger Scout

## Overview
Ledger Scout is a blockchain explorer smart contract that indexes and tracks on-chain activities. It provides a comprehensive view of transactions, contract deployments, and address interactions, making blockchain data easily queryable and analyzable.

## Features

### Transaction Indexing
- Records all transaction details including sender, recipient, amount, and type
- Tracks transaction history per address (up to 100 transactions)
- Maintains block-level transaction summaries
- Provides timestamp and block height for each transaction

### Contract Registry
- Registers deployed contracts with metadata
- Tracks contract deployers and deployment timestamps
- Categorizes contracts by type
- Monitors contract interaction counts
- Supports contract verification status

### Address Analytics
- Comprehensive address statistics including total sent/received amounts
- Transaction count per address
- First seen and last active timestamps
- Complete transaction history tracking

### Block Summaries
- Aggregates transaction counts per block
- Calculates total volume per block
- Tracks unique addresses per block

### Interaction Tracking
- Records contract-to-user interactions
- Maintains interaction counts between specific addresses and contracts
- Enables analysis of contract usage patterns

## Core Functions

### Read-Only Functions
- `get-transaction`: Retrieve transaction details by ID
- `get-contract-info`: Get contract registration information
- `get-address-transactions`: List all transactions for an address
- `get-address-stats`: Get comprehensive statistics for an address
- `get-block-summary`: View block-level aggregate data
- `get-total-transactions`: Total indexed transactions
- `get-total-contracts`: Total registered contracts
- `get-interaction-count`: Get interaction count between contract and address

### Public Functions
- `index-transaction`: Record a new transaction with full metadata
- `register-contract`: Register a new contract deployment
- `record-interaction`: Log an interaction with a contract
- `verify-contract`: Mark a contract as verified (admin only)
- `toggle-indexing`: Enable/disable indexing (admin only)

## Use Cases

### For Users
- Track personal transaction history
- Monitor address activity and statistics
- Discover contract interactions
- Analyze spending patterns

### For Developers
- Build custom blockchain explorers
- Create analytics dashboards
- Monitor contract usage
- Track deployment activity

### For Auditors
- Verify contract deployments
- Analyze transaction patterns
- Investigate address relationships
- Generate compliance reports

### For Researchers
- Study network activity
- Analyze transaction volumes
- Research contract adoption rates
- Track ecosystem growth

## Data Structures

### Transaction Index
Stores complete transaction records with sender, recipient, amount, type, and timing information.

### Contract Registry
Maintains a catalog of deployed contracts with deployer info, deployment time, verification status, and usage metrics.

### Address Statistics
Aggregates key metrics per address including total sent/received, transaction count, and activity timeline.

### Block Summary
Provides block-level analytics including transaction counts and volume.

### Interaction Map
Tracks relationships between contracts and interacting addresses.

## Security Features
- Owner-only admin functions
- Indexing toggle for emergency shutdown
- Input validation on all public functions
- Duplicate prevention for contract registration
- Maximum list sizes to prevent overflow

## Technical Highlights
- Efficient data indexing with multiple map structures
- Support for up to 100 transactions per address
- Block-level aggregation for performance
- Optional recipient field for flexible transaction types
- Automatic statistics updates on transaction indexing

## Future Enhancements
- Token transfer tracking
- NFT registry integration
- Advanced search capabilities
- Multi-signature transaction support
- GraphQL-style query interface
- Historical data export functionality