# BTCDeFiPool

BTCDeFiPool is a cross-chain AMM liquidity pool enabling Bitcoin DeFi through Stacks protocols. This decentralized automated market maker (AMM) enables Bitcoin-based DeFi operations through cross-chain liquidity pools, allowing users to provide liquidity, swap tokens, and earn fees on the Stacks blockchain.

## Features

- **Automated Market Maker (AMM)**: Constant product formula for token swapping
- **Liquidity Provision**: Add and remove liquidity to earn trading fees
- **Token Swapping**: Swap between token pairs with 0.3% trading fees
- **Cross-chain Support**: Bridge Bitcoin assets to Stacks ecosystem
- **Pool Token Rewards**: Receive pool tokens representing liquidity positions
- **Slippage Protection**: Built-in slippage tolerance for trades
- **Real-time Quotes**: Get swap quotes before executing trades

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Trading Fee**: 0.3% (30 basis points)
- **Minimum Liquidity**: 1,000 units

## Architecture

The BTCDeFiPool contract implements a standard AMM design with the following components:

- **Pool Token**: Fungible token representing liquidity provider shares
- **Reserves**: Two-token reserves (Token X and Token Y)
- **Fee Structure**: 0.3% fee on all swaps distributed to liquidity providers
- **Access Control**: Owner-initialized pools with public trading functions

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development toolkit
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks CLI](https://docs.stacks.co/build-apps/references/stacks-cli)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BTCDeFiPool
```

2. Navigate to the contract directory:
```bash
cd BTCDeFiPool_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Initialize Pool (Owner Only)

```clarity
(contract-call? .BTCDeFiPool initialize-pool u1000000 u500000)
```

### Add Liquidity

```clarity
(contract-call? .BTCDeFiPool add-liquidity u100000 u50000 u140000)
```

### Remove Liquidity

```clarity
(contract-call? .BTCDeFiPool remove-liquidity u50000 u45000 u22000)
```

### Swap Token X for Token Y

```clarity
(contract-call? .BTCDeFiPool swap-x-for-y u10000 u4900)
```

### Swap Token Y for Token X

```clarity
(contract-call? .BTCDeFiPool swap-y-for-x u5000 u9800)
```

### Get Pool Information

```clarity
(contract-call? .BTCDeFiPool get-reserves)
(contract-call? .BTCDeFiPool get-pool-stats)
```

## Contract Functions Documentation

### Public Functions

#### `initialize-pool`
```clarity
(initialize-pool (token-x-amount uint) (token-y-amount uint))
```
- **Description**: Initialize the liquidity pool with initial reserves (owner only)
- **Parameters**:
  - `token-x-amount`: Initial amount of token X
  - `token-y-amount`: Initial amount of token Y
- **Returns**: Initial liquidity tokens minted

#### `add-liquidity`
```clarity
(add-liquidity (token-x-amount uint) (token-y-amount uint) (min-liquidity uint))
```
- **Description**: Add liquidity to the pool and receive pool tokens
- **Parameters**:
  - `token-x-amount`: Amount of token X to add
  - `token-y-amount`: Amount of token Y to add
  - `min-liquidity`: Minimum pool tokens to receive (slippage protection)
- **Returns**: Pool tokens minted

#### `remove-liquidity`
```clarity
(remove-liquidity (liquidity-amount uint) (min-token-x uint) (min-token-y uint))
```
- **Description**: Remove liquidity from pool and burn pool tokens
- **Parameters**:
  - `liquidity-amount`: Pool tokens to burn
  - `min-token-x`: Minimum token X to receive
  - `min-token-y`: Minimum token Y to receive
- **Returns**: Tuple with token amounts received

#### `swap-x-for-y`
```clarity
(swap-x-for-y (token-x-in uint) (min-token-y-out uint))
```
- **Description**: Swap token X for token Y
- **Parameters**:
  - `token-x-in`: Amount of token X to swap
  - `min-token-y-out`: Minimum token Y to receive
- **Returns**: Amount of token Y received

#### `swap-y-for-x`
```clarity
(swap-y-for-x (token-y-in uint) (min-token-x-out uint))
```
- **Description**: Swap token Y for token X
- **Parameters**:
  - `token-y-in`: Amount of token Y to swap
  - `min-token-x-out`: Minimum token X to receive
- **Returns**: Amount of token X received

### Read-Only Functions

#### `get-reserves`
```clarity
(get-reserves)
```
- **Description**: Get current pool reserves and total supply
- **Returns**: Tuple with reserve-x, reserve-y, and total-supply

#### `get-user-liquidity`
```clarity
(get-user-liquidity (user principal))
```
- **Description**: Get liquidity balance for a specific user
- **Parameters**: `user`: Principal address
- **Returns**: User's pool token balance

#### `get-quote-x-to-y`
```clarity
(get-quote-x-to-y (token-x-amount uint))
```
- **Description**: Get quote for swapping token X to token Y
- **Parameters**: `token-x-amount`: Amount of token X
- **Returns**: Expected token Y output (including fees)

#### `get-quote-y-to-x`
```clarity
(get-quote-y-to-x (token-y-amount uint))
```
- **Description**: Get quote for swapping token Y to token X
- **Parameters**: `token-y-amount`: Amount of token Y
- **Returns**: Expected token X output (including fees)

#### `is-pool-initialized`
```clarity
(is-pool-initialized)
```
- **Description**: Check if pool has been initialized
- **Returns**: Boolean indicating initialization status

#### `get-pool-stats`
```clarity
(get-pool-stats)
```
- **Description**: Get comprehensive pool statistics
- **Returns**: Tuple with all pool data including reserves, fees, and timestamps

## Error Codes

| Code | Error | Description |
|------|--------|-------------|
| u100 | ERR-UNAUTHORIZED | Caller not authorized for this operation |
| u101 | ERR-INSUFFICIENT-BALANCE | Insufficient balance for operation |
| u102 | ERR-INSUFFICIENT-LIQUIDITY | Pool has insufficient liquidity |
| u103 | ERR-INVALID-AMOUNT | Invalid amount provided |
| u104 | ERR-SLIPPAGE-TOO-HIGH | Slippage exceeds tolerance |
| u105 | ERR-POOL-NOT-FOUND | Pool does not exist |
| u106 | ERR-ALREADY-INITIALIZED | Pool already initialized |
| u107 | ERR-NOT-INITIALIZED | Pool not yet initialized |
| u108 | ERR-ZERO-AMOUNT | Amount cannot be zero |

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage:

```bash
npm run test:report
```

Run tests in watch mode:

```bash
npm run test:watch
```

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment

1. Initialize the pool with initial liquidity:
```bash
clarinet console
```

2. Call the initialize-pool function with desired amounts

## Security Notes

### Audit Recommendations

- **Smart Contract Audit**: This contract should undergo professional security audit before mainnet deployment
- **Access Controls**: Only the contract owner can initialize pools
- **Slippage Protection**: All trading functions include slippage tolerance parameters
- **Integer Overflow**: Clarity handles integer overflow protection natively
- **Reentrancy**: Clarity's design prevents reentrancy attacks

### Best Practices

1. **Test Thoroughly**: Use comprehensive test coverage before deployment
2. **Start Small**: Initialize pools with small amounts initially
3. **Monitor Activity**: Track pool activity and reserves regularly
4. **Fee Management**: 0.3% fee rate is hardcoded and cannot be changed
5. **Liquidity Management**: Ensure adequate liquidity for smooth operations

### Known Limitations

- Pool initialization is one-time only and cannot be reset
- Trading fees are fixed at 0.3% and cannot be adjusted
- No emergency pause functionality
- No governance mechanisms for parameter changes

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions and support:
- Open an issue on GitHub
- Review the Stacks documentation
- Check the Clarinet documentation

## Disclaimer

This software is provided "as is" without warranty. Use at your own risk. Always conduct thorough testing and security audits before deploying to mainnet with real funds.