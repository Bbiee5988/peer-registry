# Peer Registry

A decentralized identity and relationship management system built on the Stacks blockchain for secure peer tracking, interaction, and credential management.

## Overview

Peer Registry provides a blockchain-based solution for managing digital identities with immutable records, configurable relationships, and granular access controls. The system enables users to create, update, and interact with peer identities while maintaining robust permission mechanisms.

### Key Features
- Create and manage decentralized peer identities
- Establish and track peer relationships
- Set granular access and interaction permissions
- Maintain immutable identity and relationship records
- Support for metadata and additional identity information

### Use Cases
- Decentralized professional networking
- Academic and research credential verification
- Cross-platform identity management
- Trust and reputation systems
- Collaborative network environments

## Architecture

The system is built around a core smart contract that manages peer identities, relationships, and permissions. Here's how it works:

```mermaid
graph TD
    A[User] -->|Creates/Updates| B[Peer Registry Contract]
    B -->|Stores Identities| C[Blockchain]
    B -->|Manages| D[Peer Relationships]
    B -->|Controls| E[Access Permissions]
    B -->|Tracks| F[Identity Metadata]
```

### Core Components
- Peer Identity Registry
- Relationship Management
- Permission System
- Metadata Tracking
- Access Control

## Contract Documentation

### peer-registry.clar

The main contract handling peer identity and relationship management.

#### Permission Levels
- NONE (0): No access
- VIEW (1): Read-only access
- INTERACT (2): Can engage with peer
- ADMIN (3): Full control

#### Key Data Structures
- `peer-identities`: Stores peer identity metadata
- `peer-relationships`: Tracks relationships between peers
- `peer-permissions`: Manages access rights for peers

## Getting Started

### Prerequisites
- Clarinet
- Stacks wallet

### Installation
1. Clone the repository
2. Install dependencies
3. Deploy using Clarinet

```bash
clarinet deploy
```

### Basic Usage

1. Create a peer identity:
```clarity
(contract-call? .peer-registry create-peer 
    "peer-123" 
    "Alice Network Node" 
    (some "Research collaboration network")
    (some "https://example.com/alice-profile"))
```

2. Establish a relationship:
```clarity
(contract-call? .peer-registry establish-relationship
    "peer-123"
    "peer-456"
    "collaboration"
    (some "Joint research project"))
```

## Function Reference

### Peer Management
- `create-peer`: Register a new peer identity
- `update-peer`: Modify peer details
- `get-peer`: Retrieve peer information

### Relationship Management
- `establish-relationship`: Create a connection between peers
- `update-relationship`: Modify relationship details
- `get-relationship`: Retrieve relationship information

### Permission Management
- `grant-peer-permission`: Set access rights for a peer
- `remove-peer-permission`: Revoke peer access rights
- `can-view-peer`: Check view permissions
- `can-interact-with-peer`: Check interaction permissions

## Development

### Testing
Run the test suite using Clarinet:
```bash
clarinet test
```

### Local Development
1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contracts:
```clarity
(contract-call? .peer-registry ...)
```

## Security Considerations

### Key Security Features
- Immutable peer identity records
- Granular permission controls
- Owner-based administrative actions
- Relationship tracking
- Metadata flexibility

### Best Practices
1. Use unique and secure peer identifiers
2. Set appropriate permission levels
3. Regularly review and update peer relationships
4. Keep private keys secure
5. Validate external metadata sources

### Limitations
- On-chain storage has size constraints
- Relationship complexity limited by blockchain design
- Requires careful permission management