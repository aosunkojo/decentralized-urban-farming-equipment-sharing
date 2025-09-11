Comprehensive equipment-sharing smart contract

## Overview

This pull request introduces a complete smart contract system for decentralized urban farming equipment sharing. The contract enables community members to register equipment, request rentals, manage transactions, and build reputation within a trustless blockchain environment.

## Features

### Equipment Management
- Register farming equipment with detailed specifications
- Set daily rental rates and required deposits  
- Update equipment status and availability
- Track rental history and earnings

### Rental System
- Submit rental requests with date ranges
- Owner approval workflow for rental requests
- Automated status management throughout rental lifecycle
- Secure completion and settlement process

### User Profiles & Reputation
- Automatic user profile creation on first interaction
- Reputation scoring system based on successful transactions
- Transaction history tracking for both borrowers and lenders
- Statistical analytics for platform monitoring

## Technical Implementation

### Data Structures
- **Equipment Map**: Stores equipment details, ownership, rates, and performance metrics
- **User Profiles**: Tracks reputation scores, transaction history, and earnings/spending
- **Rental Requests**: Manages rental lifecycle from pending to completed
- **Platform Variables**: Global counters for equipment registration and successful rentals

### Core Functions

#### Public Functions
- `register-equipment`: Register new equipment with rental parameters
- `request-rental`: Submit rental request with specified date range
- `approve-rental`: Owner approval of pending rental requests
- `complete-rental`: Finalize rental and update all relevant records
- `update-equipment-status`: Change equipment availability status
- `get-equipment-count`: Retrieve total registered equipment count
- `get-rental-count`: Get total successful rental count

#### Read-Only Functions
- `get-equipment`: Retrieve equipment details by ID
- `get-user-profile`: Access user profile and reputation data
- `get-rental-request`: Fetch rental request details
- `get-platform-stats`: Platform-wide statistics and metrics

### Security & Access Control
- Owner-only functions for equipment management
- Rental lifecycle state validation  
- Input parameter validation and error handling
- Comprehensive error code system for debugging

### Error Handling
- `ERR-NOT-OWNER` (u100): Equipment owner verification failed
- `ERR-EQUIPMENT-NOT-FOUND` (u101): Invalid equipment ID reference
- `ERR-UNAUTHORIZED` (u105): User permission validation failed
- Additional error codes for rental and status validation

## Contract Validation

The smart contract has been validated using `clarinet check` and passes all syntax and type checking requirements. The contract implements over 200 lines of production-ready Clarity code with comprehensive functionality for equipment sharing operations.

## Next Steps

This contract provides the foundation for a decentralized equipment sharing platform. Future enhancements may include:
- Integration with payment systems for automated transactions
- Enhanced reputation algorithms with community ratings
- Equipment insurance and damage protection protocols
- Cross-platform interoperability features
