# VitaNex - Decentralized Medical Research Station Succession Protocol

![VitaNex Logo](https://img.shields.io/badge/VitaNex-Decentralized%20Medical%20Research-blue?style=for-the-badge)
![Stacks](https://img.shields.io/badge/Stacks-Blockchain-orange?style=for-the-badge)
![Clarity](https://img.shields.io/badge/Smart%20Contract-Clarity-green?style=for-the-badge)

## Overview

VitaNex is a sophisticated blockchain-based smart contract system designed for managing succession protocols and resource allocation in decentralized medical research station operations. Built on the Stacks blockchain using Clarity smart contracts, VitaNex ensures continuity of critical medical research operations through automated succession planning and secure resource distribution.

## 🎯 Key Features

### Automated Succession Management
- **Health Check Monitoring**: Automated tracking of research facility directors' status
- **Succession Protocol Activation**: Seamless transition of facility control when directors become unresponsive
- **Assistant Director Framework**: Built-in backup leadership structure

### Resource Allocation System
- **Supply Distribution Management**: Comprehensive tracking and allocation of research supplies
- **Multi-Type Resource Support**: Pharmaceuticals, equipment, specimens, data storage, lab modules, and research files
- **Inheritance Planning**: Secure allocation of resources to designated inheritors

### Security & Validation
- **Input Sanitization**: Comprehensive validation of all user inputs
- **Access Control**: Role-based permissions for facility operations
- **Protocol Safeguards**: Prevention of unauthorized succession protocol activation

## 🏗️ Architecture

### Core Components

#### 1. Facility Management
- **Establishment**: Initialize new research facilities with assistant directors
- **Status Tracking**: Monitor facility operational status and protocol activation
- **Deactivation**: Secure facility shutdown procedures

#### 2. Inheritance System
- **Inheritor Assignment**: Designate research staff as resource inheritors
- **Supply Distribution**: Allocate percentage-based resource distributions
- **Research Log Integration**: Document inheritance decisions with research notes

#### 3. Health Monitoring
- **Check-in Protocol**: Regular health status submissions by facility directors
- **Shift Duration Management**: Configurable research shift periods (30-365 days)
- **Timeout Detection**: Automatic succession trigger when directors become unresponsive

## 📋 Smart Contract Functions

### Public Functions

#### `establish-facility(assistant-director: principal)`
Establishes a new medical research facility in the VitaNex network.

**Parameters:**
- `assistant-director`: Principal address of the designated assistant director

**Returns:** `(ok true)` on success

**Errors:**
- `ERR-INVALID-ASSISTANT`: Assistant director cannot be the same as facility director
- `ERR-FACILITY-ALREADY-OPERATIONAL`: Facility already exists for this director

#### `assign-inheritor(inheritor: principal, distribution: uint, supply: string-ascii, log: optional string-utf8)`
Assigns an inheritor to receive specific resources upon succession protocol activation.

**Parameters:**
- `inheritor`: Principal address of the inheritor
- `distribution`: Percentage of resources (1-100)
- `supply`: Type of supply (see valid supply types)
- `log`: Optional research log entry (max 256 characters)

**Returns:** `(ok true)` on success

**Validation:**
- Distribution ratio must be between 1-100%
- Total facility distributions cannot exceed 100%
- Supply type must be from valid list
- Research log must be non-empty if provided

#### `submit-health-report(optional-shift: optional uint)`
Submits a health check report to maintain facility operational status.

**Parameters:**
- `optional-shift`: Optional research shift duration in seconds (30-365 days)

**Returns:** `(ok true)` on success

**Default:** Uses minimum shift duration if not specified

#### `execute-succession-protocol(facility-director: principal)`
Executes the succession protocol for an unresponsive facility director.

**Parameters:**
- `facility-director`: Principal address of the facility director

**Returns:** `(ok true)` on success

**Requirements:**
- Must be called by the designated assistant director
- Director must have exceeded their health check timeout
- Facility must have assigned inheritors

#### `deactivate-facility()`
Deactivates a facility from the VitaNex network.

**Returns:** `(ok true)` on success

**Requirements:**
- Can only be called by facility director
- Succession protocol must not be activated

#### `update-assistant-director(new-assistant: principal)`
Updates the assistant director for a facility.

**Parameters:**
- `new-assistant`: Principal address of the new assistant director

**Returns:** `(ok true)` on success

### Read-Only Functions

#### `get-facility(director: principal)`
Returns facility information for a given director.

#### `get-inheritor(facility-director: principal, inheritor: principal)`
Returns inheritor information for a specific facility and inheritor combination.

#### `is-facility-active(director: principal)`
Checks if a facility is currently active and operational.

#### `get-director-status(director: principal)`
Returns the health check status information for a facility director.

#### `get-valid-supply-types()`
Returns the list of valid supply types supported by VitaNex.

## 🔧 Valid Supply Types

VitaNex supports the following resource categories:

- **PHARMACEUTICALS**: Medical drugs and compounds
- **EQUIPMENT**: Research and medical equipment
- **SPECIMENS**: Biological specimens and samples  
- **DATA-STORAGE**: Research data and digital assets
- **LAB-MODULES**: Laboratory infrastructure components
- **RESEARCH-FILES**: Documentation and research papers

## ⚠️ Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100 | ERR-ACCESS-DENIED | Insufficient permissions for operation |
| 101 | ERR-FACILITY-ALREADY-OPERATIONAL | Facility already exists |
| 102 | ERR-FACILITY-NOT-FOUND | Facility does not exist |
| 103 | ERR-INVALID-RESEARCHER | Invalid researcher/inheritor address |
| 104 | ERR-PROTOCOL-ACTIVATED | Succession protocol already activated |
| 105 | ERR-INSUFFICIENT-SUPPLIES | Not enough supplies for operation |
| 106 | ERR-INVALID-SHIFT-DURATION | Shift duration outside valid range |
| 107 | ERR-ZERO-DISTRIBUTION | Distribution percentage cannot be zero |
| 108 | ERR-INVALID-ASSISTANT | Invalid assistant director |
| 109 | ERR-INVALID-SUPPLY-TYPE | Supply type not in valid list |
| 110 | ERR-INVALID-RESEARCH-LOG | Research log validation failed |
| 111 | ERR-INVALID-DISTRIBUTION-RATIO | Distribution ratio outside valid range |

## 🚀 Deployment

### Prerequisites
- Stacks blockchain access
- Clarity development environment
- STX tokens for transaction fees

### Deployment Steps

1. **Compile the Contract**
   ```bash
   clarinet check
   ```

2. **Run Tests**
   ```bash
   clarinet test
   ```

3. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

4. **Deploy to Mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## 🧪 Usage Examples

### Establishing a Research Facility

```clarity
;; Establish a new facility with assistant director
(contract-call? .vitanex establish-facility 'SP2ABC123...)
```

### Assigning Resource Inheritors

```clarity
;; Assign 25% of pharmaceuticals to researcher with log
(contract-call? .vitanex assign-inheritor 
    'SP2RESEARCHER123... 
    u25 
    "PHARMACEUTICALS" 
    (some u"Critical cancer research data and compounds"))
```

### Health Check Submission

```clarity
;; Submit health report with 60-day research shift
(contract-call? .vitanex submit-health-report (some u5184000))
```

### Succession Protocol Execution

```clarity
;; Execute succession protocol (called by assistant director)
(contract-call? .vitanex execute-succession-protocol 'SP2DIRECTOR123...)
```

## 🔒 Security Considerations

### Input Validation
- All user inputs are sanitized and validated
- Distribution ratios are capped at 100% total per facility
- Shift durations are bounded between 30-365 days
- Supply types are restricted to predefined valid options

### Access Control
- Only facility directors can manage their facilities
- Only assistant directors can execute succession protocols  
- Inheritor assignments require proper facility ownership
- Protocol activation requires timeout conditions

### Data Integrity
- Immutable blockchain storage ensures data persistence
- Comprehensive error handling prevents invalid state changes
- Sanitization functions provide fallback values for invalid inputs
