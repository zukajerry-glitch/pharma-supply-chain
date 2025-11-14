
A blockchain-based solution for tracking pharmaceutical drugs from manufacturer to end consumer, preventing counterfeit medicines and ensuring drug authenticity throughout the supply chain.

## Overview

This smart contract system provides an immutable ledger for pharmaceutical drug tracking, allowing stakeholders to verify drug origin, monitor storage conditions, and validate authenticity at every stage of the distribution process.

## Core Features

### Drug Registration
- Manufacturers register new drug batches with unique identifiers
- Complete drug information including formulation, expiry dates, and regulatory approvals
- Immutable record of production details and batch metadata

### Supply Chain Tracking
- Multi-stage tracking from production facility to pharmacy/hospital
- Real-time status updates at each checkpoint
- Temperature and storage condition monitoring
- Transportation and handling records

### Counterfeit Prevention
- Cryptographic verification of drug authenticity
- Chain-of-custody validation
- Unauthorized modification detection
- Tamper-proof audit trail

### Stakeholder Management
- Role-based access control for different participants
- Manufacturer, distributor, pharmacy, and regulatory authority roles
- Permission-based operations and data access
- Verification and approval workflows

## Technical Architecture

### Data Structures
- Drug batch registry with comprehensive metadata
- Supply chain checkpoint records
- Stakeholder authorization registry
- Transfer and custody logs

### Core Functions
- Batch registration and initialization
- Checkpoint recording and validation
- Ownership transfer management
- Status verification and querying
- Recall and alert mechanisms

## Use Cases

### For Manufacturers
- Register new drug batches with production details
- Transfer custody to authorized distributors
- Monitor product distribution
- Manage recall procedures

### For Distributors
- Verify drug authenticity upon receipt
- Record storage and transportation conditions
- Transfer products to downstream partners
- Maintain compliance documentation

### For Pharmacies and Hospitals
- Validate drug authenticity before dispensing
- Track inventory from verified sources
- Report suspicious products
- Access complete product history

### For Regulatory Authorities
- Audit complete supply chain history
- Verify compliance with regulations
- Track drug distribution patterns
- Coordinate recalls and safety alerts

## Security Features

- Immutable batch records preventing tampering
- Cryptographic verification of all transfers
- Role-based permission controls
- Automated compliance checking
- Complete audit trail for investigations

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation
```bash
git clone <repository-url>
cd pharma-supply-chain
clarinet check
```

### Testing
```bash
clarinet test
```

## Contract Functions

The main contract provides functions for:
- Registering pharmaceutical batches
- Recording supply chain checkpoints
- Transferring custody between stakeholders
- Verifying drug authenticity
- Querying batch history and status
- Managing stakeholder permissions
- Handling product recalls

## Compliance

This system helps maintain compliance with:
- Drug Supply Chain Security Act (DSCSA)
- Good Distribution Practice (GDP) requirements
- Serialization and traceability regulations
- Temperature monitoring requirements
- Chain-of-custody documentation

## Benefits

- **Transparency**: Complete visibility into drug journey
- **Authentication**: Cryptographic proof of drug legitimacy
- **Efficiency**: Streamlined verification processes
- **Safety**: Rapid recall and alert capabilities
- **Trust**: Immutable records building stakeholder confidence

## License

MIT License

# Pharmaceutical Supply Chain System

A blockchain-based solution for tracking pharmaceutical drugs from manufacturing through distribution to end delivery, ensuring authenticity, preventing counterfeits, and maintaining complete transparency across the supply chain.

## Overview

This smart contract system provides an immutable ledger for pharmaceutical products, allowing manufacturers, distributors, pharmacies, and regulators to track medication throughout its lifecycle. Each drug batch receives a unique identifier and records every touchpoint in its journey.

## Core Features

### Drug Registration
- Manufacturers register new drug batches with complete product information
- Unique batch identifiers prevent duplication
- Includes manufacturing date, expiration, composition, and quantity details

### Chain of Custody
- Records every transfer between supply chain participants
- Timestamps and location tracking for each movement
- Maintains handler information and condition reports

### Quality Verification
- Temperature and storage condition logging
- Quality checks at each transfer point
- Alert system for compromised batches

### Authenticity Validation
- Verification system to confirm legitimate products
- Counterfeit prevention through immutable records
- Public verification for end consumers and pharmacies

### Access Control
- Role-based permissions for different participants
- Manufacturer, distributor, pharmacy, and regulator roles
- Owner can authorize and revoke participant access

## Data Structure

### Drug Batch Information
- Batch ID (unique identifier)
- Drug name and composition
- Manufacturer details
- Manufacturing and expiration dates
- Quantity and dosage information
- Current status and location
- Temperature requirements

### Transfer Records
- Complete handling history
- Transfer timestamps
- Source and destination parties
- Condition verification
- Geographic location data

### Quality Metrics
- Storage compliance tracking
- Temperature log entries
- Integrity verification results
- Recall status monitoring

## Functions

### Administrative
- `initialize-participant`: Register authorized supply chain members
- `remove-participant`: Revoke participant access
- `update-participant-status`: Modify participant permissions

### Manufacturing
- `register-drug-batch`: Create new pharmaceutical batch entry
- `update-batch-status`: Modify batch lifecycle status
- `initiate-recall`: Flag batches for recall

### Distribution
- `transfer-custody`: Record batch ownership transfer
- `record-quality-check`: Log quality verification
- `update-storage-conditions`: Record environmental data

### Verification
- `verify-authenticity`: Confirm batch legitimacy
- `get-batch-history`: Retrieve complete transfer chain
- `check-batch-status`: Query current batch state

## Security

- Contract owner maintains system authority
- Participant authentication required for all actions
- Immutable audit trail for regulatory compliance
- Prevention of unauthorized modifications

## Use Cases

1. **Manufacturing**: Register new drug batches with complete specifications
2. **Distribution**: Track shipments across multiple intermediaries
3. **Pharmacy**: Verify product authenticity before dispensing
4. **Regulation**: Audit complete supply chain for compliance
5. **Recall Management**: Quickly identify and trace affected batches
6. **Consumer Protection**: Enable end-user verification of medications

## Benefits

- Eliminates counterfeit pharmaceuticals
- Ensures regulatory compliance
- Reduces recall response time
- Provides complete transparency
- Maintains product integrity
- Protects patient safety

## Getting Started

```bash
# Check contract syntax
clarinet check

# Run test suite
npm test

# Deploy to devnet
clarinet integrate
```

## License

MIT License
