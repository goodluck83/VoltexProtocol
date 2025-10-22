# VoltexProtocol

A decentralized energy credit exchange platform built on Stacks blockchain, featuring adaptive market mechanics and permissioned participant verification.

## Overview

VoltexProtocol enables peer-to-protocol trading of kilowatt energy credits through an autonomous smart contract system. The protocol implements dynamic pricing mechanisms that respond to market velocity, creating a self-regulating energy credit marketplace.

## Key Features

### Adaptive Market Mechanics
- **Dynamic Rate Calibration**: Kilowatt credit rates automatically adjust based on cumulative exchange volume
- **Volatility Triggers**: Configurable thresholds activate rate recalibration when trading velocity exceeds specified limits
- **Market Responsiveness**: 5% default rate modifier ensures price discovery reflects real-time demand

### Participant Verification System
- **Permissioned Trading**: Only verified participants can acquire or liquidate credits
- **Administrative Controls**: Protocol administrator manages participant verification lifecycle
- **Status Transparency**: Public read functions allow verification status queries

### Trading Operations
- **Acquire Credits**: Purchase kilowatt credits at current market rate with STX
- **Liquidate Credits**: Convert kilowatt credits back to STX at prevailing rate
- **Atomic Settlements**: All transactions execute atomically with built-in safety checks

## Smart Contract Architecture

### Core Variables
- `kilowatt-credit-rate`: Current price per kilowatt credit (default: 100 microSTX)
- `cumulative-exchange-volume`: Tracks total volume for rate recalibration
- `volatility-trigger-threshold`: Volume threshold triggering price adjustment (default: 1000)
- `adaptive-rate-modifier`: Percentage adjustment per recalibration event (default: 5%)

### Data Structures
- `participant-kilowatt-credits`: Maps participant addresses to credit balances
- `verified-participants`: Maintains registry of authorized trading participants

## Public Functions

### Trading Functions
```clarity
(acquire-kilowatt-credits (quantity uint))
```
Purchase kilowatt credits by transferring STX to protocol

```clarity
(liquidate-kilowatt-credits (quantity uint))
```
Sell kilowatt credits back to protocol for STX

### Administrative Functions
```clarity
(verify-participant (participant principal))
```
Add participant to verified registry

```clarity
(revoke-participant-verification (participant principal))
```
Remove participant from verified registry

```clarity
(override-credit-rate (updated-rate uint))
```
Manually set kilowatt credit rate

```clarity
(configure-adaptive-parameters (updated-threshold uint) (updated-modifier uint))
```
Adjust adaptive pricing mechanism parameters

### Read-Only Functions
```clarity
(query-kilowatt-credit-rate)
```
Returns current credit rate

```clarity
(query-participant-holdings (participant principal))
```
Returns participant's credit balance

```clarity
(query-verification-status (participant principal))
```
Checks if participant is verified

```clarity
(query-cumulative-volume)
```
Returns total exchange volume since last recalibration

```clarity
(query-adaptive-configuration)
```
Returns current adaptive pricing parameters

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-unauthorized-access | Caller lacks administrative privileges |
| u101 | err-insufficient-reserves | Insufficient STX or credit balance |
| u102 | err-invalid-quantity | Invalid transaction amount |
| u103 | err-transaction-failure | STX transfer failed |
| u104 | err-participant-not-verified | Participant not in verified registry |
| u105 | err-invalid-rate | Invalid rate value |
| u106 | err-duplicate-verification | Participant already verified |
| u107 | err-verification-not-found | Participant not in registry |

## Deployment

1. Deploy contract to Stacks blockchain
2. Verify contract administrator address
3. Configure initial adaptive parameters if needed
4. Add initial participants to verified registry
5. Begin trading operations

## Security Considerations

- Only protocol administrator can verify participants or modify system parameters
- All trading functions require participant verification
- Atomic transaction execution prevents partial state updates
- Rate recalibration occurs automatically post-transaction
- No external oracle dependencies - fully autonomous operation

## Use Cases

- Renewable energy certificate trading
- Peer-to-peer energy credit exchanges
- Carbon offset credit marketplaces
- Microgrid energy balancing markets
- Demand response program settlements