# Cell Phone Repair and Accessory Services System

A comprehensive Clarity smart contract system for managing cell phone repair services, appointments, warranty tracking, and parts inventory.

## System Overview

This system provides a complete solution for cell phone repair shops to manage their operations on the blockchain, ensuring transparency, trust, and efficient service delivery.

## Core Features

### 1. Repair Appointments Management
- Schedule and track repair appointments
- Assign technicians and set priorities
- Real-time status updates throughout the repair process

### 2. Diagnostic Coordination
- Record diagnostic results and findings
- Track diagnostic fees and completion status
- Link diagnostics to repair estimates

### 3. Warranty Tracking
- Monitor warranty status for devices and repairs
- Automatic warranty validation and claims
- Extended warranty options and management

### 4. Parts Inventory Management
- Real-time parts availability tracking
- Automatic reorder notifications
- Price management and supplier coordination

### 5. Pricing and Timeline Transparency
- Dynamic pricing based on repair complexity
- Accurate timeline estimates with real-time updates
- Customer notification system for delays or changes

### 6. Data Backup and Transfer Services
- Secure data backup coordination
- Device-to-device transfer management
- Data recovery service tracking

### 7. Insurance Claims Processing
- Insurance claim initiation and tracking
- Replacement device coordination
- Claim status updates and documentation

## Smart Contracts

### 1. `repair-appointments.clar`
Manages the core appointment scheduling and tracking functionality.

### 2. `warranty-manager.clar`
Handles warranty validation, claims, and extended warranty services.

### 3. `parts-inventory.clar`
Manages parts availability, pricing, and supplier relationships.

### 4. `pricing-engine.clar`
Calculates repair costs and provides timeline estimates.

### 5. `data-services.clar`
Coordinates data backup, transfer, and recovery services.

## Data Structures

### Appointments
- Customer information and contact details
- Device specifications and reported issues
- Assigned technician and priority level
- Status tracking and timeline estimates

### Warranties
- Device warranty information and coverage
- Repair warranty terms and conditions
- Claim history and status tracking

### Parts Inventory
- Part specifications and compatibility
- Stock levels and reorder thresholds
- Supplier information and lead times

### Pricing
- Base repair costs and complexity multipliers
- Parts pricing and labor rates
- Timeline estimates and rush order fees

## Getting Started

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `npm test` to execute the test suite
5. Deploy contracts using `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract workflows
- Edge case and error condition testing

## Security Considerations

- All sensitive operations require proper authorization
- Customer data is handled with privacy protection
- Financial transactions include fraud prevention measures
- Audit trails are maintained for all operations

## License

MIT License - See LICENSE file for details
