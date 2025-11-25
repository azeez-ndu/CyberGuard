# CyberGuard

CyberGuard is a decentralized intellectual property registry built on the Stacks blockchain for tokenizing and licensing cybersecurity techniques and threat detection algorithms. The platform enables security researchers and organizations to register, protect, and monetize their cybersecurity innovations through NFT-based IP ownership and flexible licensing mechanisms.

## Overview

CyberGuard provides a trustless marketplace for cybersecurity intellectual property, allowing creators to:
- Register and tokenize cybersecurity techniques, algorithms, and methodologies
- Set flexible licensing terms (exclusive, non-exclusive, or open-source)
- Earn royalties from IP usage
- Transfer ownership through NFT mechanics
- Track earnings and license grants on-chain

## Features

### IP Registration and Tokenization
- Register cybersecurity IP as SIP-009 compliant NFTs
- Comprehensive metadata storage including name, description, category, version, and documentation URI
- Support for multiple IP categories: threat detection, encryption, vulnerability scanning, and more
- Immutable creation records with block height timestamps

### Licensing System
- Flexible license types: exclusive, non-exclusive, and open-source
- Customizable royalty percentages (up to 50%)
- Configurable pricing in micro-STX
- License transferability controls
- Perpetual license grants with optional expiration support

### Revenue Management
- Automated royalty distribution to IP creators
- Platform fee system (default 2.5%, maximum 10%)
- On-chain earnings tracking per IP
- Transparent payment flow between licensees, creators, and platform

### Access Control
- Creator verification system
- Owner-only functions for updating IP metadata and license terms
- Authorization checks for all privileged operations
- Contract owner administrative functions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-009 (Non-Fungible Token)
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

### Smart Contract Architecture

The CyberGuard contract utilizes the following data structures:

**NFT Definition**
- Token: `cyberguard-ip` (uint-based token IDs)

**Data Variables**
- `last-token-id`: Counter for sequential token ID generation
- `platform-fee-percentage`: Platform fee in basis points (default 250 = 2.5%)

**Data Maps**
- `ip-registry`: Stores IP metadata (name, description, category, creator, timestamp, URI, version)
- `ip-licenses`: Stores licensing terms (type, royalty, price, transferability, status)
- `license-grants`: Tracks granted licenses with timestamps and expiration
- `ip-earnings`: Cumulative earnings per IP token
- `verified-creators`: Creator verification status

### Error Codes

- `u100`: Owner-only operation
- `u101`: Token or resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized access
- `u104`: Invalid license parameters
- `u105`: License expired
- `u106`: Insufficient payment

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v18 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CyberGuard
```

2. Navigate to the contract directory:
```bash
cd CyberGuard_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Start Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Registering Cybersecurity IP

```clarity
(contract-call? .CyberGuard register-ip
    "Advanced DDoS Detection Algorithm"
    u"Machine learning-based algorithm for detecting distributed denial-of-service attacks with 99% accuracy"
    "threat-detection"
    "ipfs://QmXyZ123..."
    "1.0.0"
    "non-exclusive"
    u500  ;; 5% royalty
    u1000000  ;; 1 STX price
)
```

### Purchasing a License

```clarity
(contract-call? .CyberGuard purchase-license u1)
```

### Updating IP Metadata

```clarity
(contract-call? .CyberGuard update-ip-metadata
    u1
    "Advanced DDoS Detection Algorithm v2"
    u"Enhanced machine learning-based algorithm with improved accuracy and lower false positives"
    "ipfs://QmNewHash..."
    "2.0.0"
)
```

### Updating License Terms

```clarity
(contract-call? .CyberGuard update-license-terms
    u1
    "exclusive"
    u1000  ;; 10% royalty
    u5000000  ;; 5 STX price
    true  ;; active
)
```

### Transferring IP Ownership

```clarity
(contract-call? .CyberGuard transfer
    u1
    tx-sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
)
```

## Contract Functions Documentation

### Public Functions

#### register-ip
Registers new cybersecurity IP and mints an NFT to the creator.

**Parameters:**
- `name` (string-ascii 100): IP name
- `description` (string-utf8 500): Detailed description
- `category` (string-ascii 50): IP category
- `uri` (string-ascii 256): Documentation URI (IPFS recommended)
- `version` (string-ascii 20): Version identifier
- `license-type` (string-ascii 50): License type
- `royalty-percentage` (uint): Royalty in basis points (max 5000 = 50%)
- `price` (uint): License price in micro-STX

**Returns:** `(response uint uint)` - Token ID on success

#### purchase-license
Purchases a license for registered IP, distributing payment between creator and platform.

**Parameters:**
- `token-id` (uint): IP token identifier

**Returns:** `(response bool uint)` - Success boolean

#### update-ip-metadata
Updates IP metadata (owner only).

**Parameters:**
- `token-id` (uint): IP token identifier
- `name` (string-ascii 100): Updated name
- `description` (string-utf8 500): Updated description
- `uri` (string-ascii 256): Updated documentation URI
- `version` (string-ascii 20): Updated version

**Returns:** `(response bool uint)` - Success boolean

#### update-license-terms
Updates licensing terms (owner only).

**Parameters:**
- `token-id` (uint): IP token identifier
- `license-type` (string-ascii 50): Updated license type
- `royalty-percentage` (uint): Updated royalty (max 5000)
- `price` (uint): Updated price in micro-STX
- `active` (bool): License availability status

**Returns:** `(response bool uint)` - Success boolean

#### transfer
Transfers IP ownership via NFT transfer.

**Parameters:**
- `token-id` (uint): IP token identifier
- `sender` (principal): Current owner
- `recipient` (principal): New owner

**Returns:** `(response bool uint)` - Success boolean

#### verify-creator
Verifies a creator's identity (contract owner only).

**Parameters:**
- `creator` (principal): Creator address to verify

**Returns:** `(response bool uint)` - Success boolean

#### set-platform-fee
Updates platform fee percentage (contract owner only).

**Parameters:**
- `new-fee-percentage` (uint): New fee in basis points (max 1000 = 10%)

**Returns:** `(response bool uint)` - Success boolean

### Read-Only Functions

#### get-ip-data
Retrieves IP metadata for a given token.

**Parameters:**
- `token-id` (uint): IP token identifier

**Returns:** `(optional {...})` - IP registry data

#### get-license-data
Retrieves license information for a given token.

**Parameters:**
- `token-id` (uint): IP token identifier

**Returns:** `(optional {...})` - License data

#### has-license
Checks if a user has an active license for an IP.

**Parameters:**
- `token-id` (uint): IP token identifier
- `user` (principal): User address

**Returns:** `bool` - License status

#### get-license-grant
Retrieves license grant details for a user.

**Parameters:**
- `token-id` (uint): IP token identifier
- `user` (principal): User address

**Returns:** `(optional {...})` - Grant details

#### get-ip-earnings
Retrieves total earnings for an IP.

**Parameters:**
- `token-id` (uint): IP token identifier

**Returns:** `uint` - Total earnings in micro-STX

#### is-verified-creator
Checks if a creator is verified.

**Parameters:**
- `creator` (principal): Creator address

**Returns:** `bool` - Verification status

#### get-last-token-id
Returns the most recently minted token ID.

**Returns:** `(response uint uint)` - Last token ID

#### get-platform-fee
Returns current platform fee percentage.

**Returns:** `(response uint uint)` - Fee in basis points

#### get-owner
Returns the owner of a token.

**Parameters:**
- `token-id` (uint): IP token identifier

**Returns:** `(response (optional principal) uint)` - Owner address

#### get-token-uri
Returns the documentation URI for a token.

**Parameters:**
- `token-id` (uint): IP token identifier

**Returns:** `(response (optional string-ascii) uint)` - Token URI

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .CyberGuard ...)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing and security audits are complete

3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Configuration

After deployment, the contract owner should:

1. Set appropriate platform fee:
```clarity
(contract-call? .CyberGuard set-platform-fee u250)  ;; 2.5%
```

2. Verify initial creators:
```clarity
(contract-call? .CyberGuard verify-creator 'SP...)
```

## Security Notes

### Best Practices

1. **Royalty Limits**: The contract enforces a maximum royalty of 50% (5000 basis points) to prevent exploitation.

2. **Platform Fee Cap**: Platform fees are capped at 10% (1000 basis points) to ensure reasonable costs.

3. **Authorization Checks**: All sensitive operations verify caller identity against NFT ownership or contract ownership.

4. **Payment Atomicity**: License purchases use STX transfers with automatic rollback on failure.

5. **Integer Overflow Protection**: Clarity's built-in overflow protection prevents arithmetic exploits.

### Security Considerations

1. **IP Documentation**: Store comprehensive IP documentation on IPFS or similar decentralized storage to ensure availability and immutability.

2. **License Verification**: Off-chain systems should verify license grants using the `has-license` read-only function before granting access.

3. **Version Control**: Maintain clear version histories when updating IP metadata to track changes over time.

4. **Creator Verification**: Utilize the creator verification system to establish trust and authenticity.

5. **Price Updates**: Monitor and adjust licensing prices based on market conditions and IP value.

### Known Limitations

1. **License Expiration**: The contract supports optional license expiration but does not automatically enforce it. Integrating systems must check expiration timestamps.

2. **Refunds**: License purchases are final with no built-in refund mechanism. Consider implementing a separate dispute resolution system.

3. **Metadata Size**: IP descriptions are limited to 500 UTF-8 characters. Use external URIs for comprehensive documentation.

4. **Category System**: IP categories are free-form strings. Consider implementing standardized category lists in client applications.

### Audit Recommendations

Before mainnet deployment:
- Conduct formal security audit of all contract functions
- Perform comprehensive integration testing with various edge cases
- Test gas costs for all operations under different scenarios
- Verify SIP-009 compliance with standard NFT tooling
- Review and test upgrade/migration paths if needed

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for development:

```bash
npm run test:watch
```

## License

ISC

## Contributing

Contributions are welcome. Please ensure:
- All tests pass before submitting pull requests
- New features include comprehensive tests
- Code follows Clarity best practices
- Documentation is updated accordingly

## Support

For issues, questions, or contributions, please open an issue in the repository.
