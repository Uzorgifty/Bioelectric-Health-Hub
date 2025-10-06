# Bioelectronic Health Data Platform

A decentralized smart contract platform for secure management of bioelectronic device data, enabling device registration, health data submission, controlled access permissions, research collaborations, and transparent device maintenance tracking.

## Overview

This Clarity smart contract provides a comprehensive infrastructure for managing bioelectronic devices and their associated health data on the Stacks blockchain. It enables secure device registration, encrypted health data storage, granular access control, and financial transactions for data access.

## Core Features

### Device Management
- Register bioelectronic devices with complete specifications
- Track device ownership and transfer history
- Update operational status and firmware versions
- Maintain regulatory certification records
- Record device maintenance and service logs

### Health Data Management
- Submit encrypted health data from registered devices
- Configure privacy levels and access pricing
- Track data quality ratings and access statistics
- Store metadata and encrypted data hashes
- Support multiple data categories (ECG, EEG, EMG, neural, biometric, sensor)

### Access Control
- Request temporary access to health data
- Time-bound access permissions with expiration
- Privacy-based access restrictions
- Revocable access grants by data owners
- Payment-based access for restricted data

### Financial System
- Platform wallet for users
- STX deposit and withdrawal functionality
- Automated payment processing for data access
- Platform fee collection on transactions
- Revenue sharing for research partnerships

### Research Collaborations
- Establish partnership agreements between data owners and researchers
- Configure revenue sharing percentages
- Set partnership durations
- Track active and terminated partnerships
- Support multiple collaboration categories (research, commercial, academic, clinical)

## Contract Constants

### Error Codes
- `ERR-UNAUTHORIZED-ACCESS` (u100): Caller lacks required permissions
- `ERR-DEVICE-NOT-REGISTERED` (u101): Referenced device does not exist
- `ERR-DEVICE-ALREADY-REGISTERED` (u102): Device already exists in registry
- `ERR-INSUFFICIENT-FUNDS` (u103): Insufficient balance for transaction
- `ERR-INVALID-INPUT-PARAMETERS` (u104): Invalid function parameters
- `ERR-HEALTH-DATA-NOT-FOUND` (u105): Referenced health data does not exist
- `ERR-ACCESS-PERMISSION-DENIED` (u106): Access request denied
- `ERR-DEVICE-NOT-OPERATIONAL` (u107): Device is not in active status
- `ERR-PAYMENT-PROCESSING-FAILED` (u108): Payment transaction failed

### Platform Configuration
- Base platform fee: 100 basis points (1%)
- Minimum data access price: 1,000,000 micro-STX
- Auto-incrementing device and health data IDs

## Public Functions

### Device Registration and Management

#### register-new-bioelectronic-device
Registers a new bioelectronic device on the platform.

**Parameters:**
- `device-category` (string-ascii 50): Type of device
- `model-name` (string-ascii 100): Device model name
- `serial-number` (string-ascii 100): Manufacturer serial number
- `firmware-version` (string-ascii 20): Current firmware version
- `certification-type` (string-ascii 20): Regulatory certification (FDA, CE, experimental, none)
- `encryption-key` (string-ascii 64): Public encryption key

**Returns:** Device ID (uint)

#### modify-device-operational-status
Updates the operational status of a registered device.

**Parameters:**
- `device-identifier` (uint): Device ID
- `updated-status` (string-ascii 20): New operational status

**Returns:** Boolean success indicator

#### execute-device-ownership-transfer
Transfers device ownership to another principal.

**Parameters:**
- `device-identifier` (uint): Device ID
- `recipient-principal` (principal): New owner address
- `transfer-reason` (string-ascii 100): Justification for transfer

**Returns:** Boolean success indicator

### Health Data Operations

#### submit-health-data-record
Submits new health data captured from a bioelectronic device.

**Parameters:**
- `source-device-id` (uint): Source device ID
- `data-category` (string-ascii 50): Type of health data
- `encrypted-hash` (string-ascii 64): IPFS or storage hash
- `quality-rating` (uint): Data quality (0-100)
- `privacy-level` (uint): Privacy restriction level (0-2)
- `access-price` (uint): Cost to access data (0 or >= minimum)
- `metadata` (string-ascii 500): Additional information

**Returns:** Health data ID (uint)

#### request-health-data-access
Requests temporary access to protected health data.

**Parameters:**
- `health-data-identifier` (uint): Health data ID
- `access-permission-type` (string-ascii 20): Type of permission
- `access-duration-blocks` (uint): Duration in blocks

**Returns:** Boolean success indicator

#### revoke-health-data-access
Revokes previously granted access to health data.

**Parameters:**
- `health-data-identifier` (uint): Health data ID
- `requester-principal` (principal): User to revoke access from

**Returns:** Boolean success indicator

#### modify-health-data-pricing
Updates the access price for existing health data.

**Parameters:**
- `health-data-identifier` (uint): Health data ID
- `updated-price` (uint): New access price

**Returns:** Boolean success indicator

### Wallet Operations

#### deposit-platform-funds
Deposits STX tokens into user's platform wallet.

**Parameters:**
- `deposit-amount` (uint): Amount in micro-STX

**Returns:** Boolean success indicator

#### withdraw-platform-funds
Withdraws available STX tokens from user's platform wallet.

**Parameters:**
- `withdrawal-amount` (uint): Amount in micro-STX

**Returns:** Boolean success indicator

### Research Partnerships

#### establish-research-partnership
Creates a research partnership agreement with revenue sharing.

**Parameters:**
- `researcher-principal` (principal): Researcher address
- `partnership-category` (string-ascii 50): Collaboration type
- `data-owner-revenue-share` (uint): Revenue share in basis points
- `partnership-duration` (optional uint): End block height

**Returns:** Boolean success indicator

#### terminate-research-partnership
Terminates an active research partnership.

**Parameters:**
- `researcher-principal` (principal): Researcher address

**Returns:** Boolean success indicator

### Device Maintenance

#### record-device-maintenance
Records maintenance or service performed on a device.

**Parameters:**
- `device-identifier` (uint): Device ID
- `service-category` (string-ascii 50): Type of service (routine, repair, upgrade, calibration, emergency)
- `service-description` (string-ascii 500): Service details
- `service-cost` (uint): Cost of service
- `next-service-due` (uint): Next scheduled service block

**Returns:** Boolean success indicator

### Administrative Functions

#### toggle-platform-emergency-halt
Toggles emergency halt mode (contract owner only).

**Returns:** Current halt status (boolean)

#### modify-platform-fee-rate
Updates the platform fee percentage (contract owner only).

**Parameters:**
- `updated-fee-rate` (uint): New fee rate in basis points (max 1000 = 10%)

**Returns:** Boolean success indicator

## Read-Only Functions

### get-device-information
Retrieves complete device information by device ID.

### get-health-data-record
Retrieves complete health data record by data ID.

### get-platform-wallet-balance
Retrieves current platform wallet balance for a user.

### verify-health-data-access
Checks if a user has valid access permission to health data.

### get-partnership-details
Retrieves research partnership details between two principals.

### get-device-operational-status
Retrieves current operational status of a device.

### get-platform-statistics
Retrieves platform-wide statistics including total devices, health records, and current configuration.

### validate-health-data-submission
Validates health data submission parameters before processing.

### get-access-grant-details
Retrieves access grant information for a specific data-requester pair.

## Data Structures

### Device Record
- device-owner: principal
- device-category: string-ascii 50
- device-model-name: string-ascii 100
- manufacturer-serial-number: string-ascii 100
- current-firmware-version: string-ascii 20
- operational-status: string-ascii 20
- registration-block-height: uint
- last-modified-block-height: uint
- regulatory-certification: string-ascii 20
- encryption-public-key: string-ascii 64

### Health Data Record
- source-device-id: uint
- data-owner-principal: principal
- health-data-category: string-ascii 50
- capture-timestamp: uint
- encrypted-data-hash: string-ascii 64
- data-quality-rating: uint
- privacy-restriction-level: uint
- access-fee-amount: uint
- total-access-requests: uint
- additional-metadata: string-ascii 500

### Access Grant
- access-granted: bool
- grant-timestamp: uint
- expiration-timestamp: uint
- permission-type: string-ascii 20
- paid-amount: uint

## Security Features

- Owner-only administrative functions
- Device ownership verification
- Emergency halt mechanism for platform operations
- Encrypted data storage via hashes
- Time-bound access permissions
- Privacy level restrictions
- Payment-based access control
- Principal address validation
- Zero-address protection

## Usage Examples

### Registering a Device
```clarity
(register-new-bioelectronic-device 
    "cardiac-monitor" 
    "CardioSense Pro X1" 
    "CS2024-12345" 
    "v2.1.0" 
    "FDA" 
    "a3f9b2c1d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1")
```

### Submitting Health Data
```clarity
(submit-health-data-record 
    u1 
    "ECG" 
    "QmX7Zd9PqR8sT3uV4wX5yZ6aB7cD8eF9gH0iJ1kL2mN3oP4qR5sT6uV7wX8yZ9aB" 
    u95 
    u1 
    u5000000 
    "24-hour Holter monitoring data, normal sinus rhythm")
```

### Requesting Data Access
```clarity
(request-health-data-access u1 "research" u144)
```