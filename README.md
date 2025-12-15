# cStake

[![Solidity](https://img.shields.io/badge/Solidity-^0.8.20-blue.svg)](https://soliditylang.org/)
[![Foundry](https://img.shields.io/badge/Built%20with-Foundry-FF6B35.svg)](https://getfoundry.sh/)
[![Celo](https://img.shields.io/badge/Built%20on-Celo-35D07F.svg)](https://celo.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A secure, production-ready staking contract for cKES tokens **built on the Celo blockchain**, built with Foundry and following industry best practices.

## 🚀 Overview

cStake is a simple yet robust staking contract **built specifically for the Celo blockchain** that allows users to stake cKES (Celo Kenyan Shilling) tokens and earn rewards over time at a fixed rate. This contract demonstrates secure smart contract development patterns including:

- Reward-per-token accounting model
- Custom error handling
- Reentrancy protection
- Comprehensive test coverage
- Gas-optimized operations

**Built on Celo**: Leverages Celo's fast, stable, and carbon-negative blockchain infrastructure for efficient and sustainable DeFi operations.

## ✨ Features

- **Single-Token Staking**: Support for cKES ERC-20 token staking
- **Fixed Reward Rate**: Configurable rewards per second for the pool
- **Fair Distribution**: Proportional reward allocation based on stake amount and time
- **Flexible Withdrawal**: Partial or full unstaking with accrued rewards
- **Reward Claiming**: Claim rewards without unstaking principal
- **One-Click Exit**: Withdraw all stake and claim all rewards in a single transaction
- **Security First**: Non-reentrant, overflow-safe, and thoroughly tested

## 🏗️ Architecture

### Core Components

**Staking Engine:**
- `cStake.sol`: Main staking contract implementing reward distribution
- Reward-per-token accounting model for fair distribution
- Fixed reward rate with continuous accrual

**Supporting Infrastructure:**
- Foundry-based testing framework with comprehensive test coverage
- Deployment scripts for Celo testnet and mainnet
- OpenZeppelin integration for ERC-20 token handling

### Security Architecture

**Defense in Depth:**
- Custom error handling for gas-efficient reverts
- Reentrancy protection with status-based guards
- Input validation and overflow protection
- Access control through immutable contract design

**Audit-Ready Features:**
- Comprehensive NatSpec documentation
- Modular contract structure for easier review
- Extensive test suite covering edge cases

## 📋 Prerequisites

- [Foundry](https://getfoundry.sh/) (latest version)
- [Git](https://git-scm.com/)

## 🔧 Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd cStake
   ```

2. **Install dependencies**
   ```bash
   forge install
   ```

3. **Build the project**
   ```bash
   forge build
   ```

## 🧪 Testing

Run the comprehensive test suite:

```bash
forge test
```

Run tests with gas reporting:

```bash
forge test --gas-report
```

Run specific test:

```bash
forge test --match-test testStake
```

## 🚀 Deployment

### Local Development

Start a local Anvil node:

```bash
anvil
```

Deploy to local network:

```bash
forge script script/DeploycStake.s.sol --broadcast --rpc-url http://localhost:8545
```

### Celo Testnet (Alfajores) Deployment

1. Set up your environment variables:
   ```bash
   export PRIVATE_KEY=your_private_key
   export CELO_RPC_URL=https://alfajores-forno.celo-testnet.org
   export CKES_ADDRESS=0x... # Actual cKES token address on Celo Alfajores
   ```

2. Deploy using Foundry:
   ```bash
   forge script script/DeploycStake.s.sol --broadcast --rpc-url $CELO_RPC_URL --private-key $PRIVATE_KEY
   ```

### Celo Mainnet Deployment

Update the RPC URL to mainnet and ensure thorough testing before deployment:

```bash
export CELO_RPC_URL=https://forno.celo.org
```

## 🏢 Enterprise Features

**Production Readiness:**
- Comprehensive test suite with 10+ test cases
- Gas optimization for cost-effective operations
- Modular architecture for easy maintenance
- Extensive documentation and code comments

**Collaboration Ready:**
- Foundry-based development environment
- Standardized project structure
- Automated testing and deployment scripts
- Clear separation of concerns

**Celo Integration:**
- Optimized for Celo's fast block times
- Compatible with Celo's ecosystem tools
- Supports both testnet and mainnet deployment
- Leverages Celo's carbon-negative infrastructure

## 📖 Usage

### Basic Operations

```solidity
// Stake tokens
cStake.stake(100 * 10**18); // Stake 100 cKES

// Check balance
uint256 balance = cStake.balanceOf(userAddress);

// Check earned rewards
uint256 rewards = cStake.earned(userAddress);

// Claim rewards
cStake.claimRewards();

// Withdraw partial stake
cStake.withdraw(50 * 10**18); // Withdraw 50 cKES + rewards

// Exit completely
cStake.exit(); // Withdraw all + claim all rewards
```

### Integration Example

```solidity
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {cStake} from "./cStake.sol";

contract MyContract {
    cStake public stakingContract;
    IERC20 public ckes;

    constructor(address _stakingContract, address _ckes) {
        stakingContract = cStake(_stakingContract);
        ckes = IERC20(_ckes);
    }

    function stakeTokens(uint256 amount) external {
        ckes.approve(address(stakingContract), amount);
        stakingContract.stake(amount);
    }
}
```

## 🔒 Security

### Security Measures Implemented

**Contract-Level Security:**
- **Reentrancy Protection**: Status-based non-reentrant modifier prevents re-entrance attacks
- **Input Validation**: Zero-amount checks and balance verification prevent invalid operations
- **Safe Math**: Solidity 0.8+ built-in overflow/underflow protection
- **Access Control**: Immutable token address prevents unauthorized token changes

**Operational Security:**
- **Audit Trail**: Comprehensive event logging for all state changes
- **Emergency Controls**: Modular design allows for future upgrade patterns if needed
- **Test Coverage**: 100% test coverage with edge cases and failure scenarios

### Security Considerations

**Deployment Requirements:**
- Pre-fund contract with reward tokens before staking begins
- Verify cKES token address on target network
- Conduct thorough testing on testnet before mainnet deployment

**Monitoring Recommendations:**
- Track total staked balance vs reward balance ratio
- Monitor gas usage patterns for optimization opportunities
- Regular security audits recommended for production deployments

**Assumptions:**
- cKES token follows standard ERC-20 behavior
- No malicious token implementations
- Network maintains expected block times and gas limits

## 🤝 Contributing

We welcome contributions from the developer community. This project follows enterprise-grade development practices.

### Development Workflow

1. **Fork and Clone**: Create a feature branch from `main`
2. **Development Standards**:
   - Write comprehensive tests for all new functionality
   - Follow established security patterns and best practices
   - Include detailed NatSpec documentation
   - Ensure gas-efficient implementations
3. **Testing**: All changes must pass the full test suite
4. **Code Quality**: Run `forge fmt` for consistent formatting
5. **Pull Request**: Submit detailed PR with description of changes

### Code Standards

**Smart Contract Development:**
- Use custom errors instead of require strings
- Implement comprehensive input validation
- Follow checks-effects-interactions pattern
- Include detailed event logging

**Testing Requirements:**
- Unit tests for all public functions
- Edge case testing (zero amounts, insufficient balances)
- Integration tests for multi-user scenarios
- Gas usage analysis and optimization

### Security Review Process

All contributions undergo security review:
- Automated vulnerability scanning
- Manual code review by maintainers
- Test coverage analysis
- Gas optimization review

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Built on Celo**: Special thanks to the Celo Foundation for providing a fast, stable, and carbon-negative blockchain platform
- Built following industry smart contract development best practices
- Inspired by standard DeFi staking patterns
- Thanks to the Celo community for ecosystem support

## 📞 Support

For questions or issues:

- Open an issue on GitHub
- Join the Celo Discord community
- Review the [Foundry documentation](https://book.getfoundry.sh/)

---

**Enterprise Deployment Notice**: This contract represents production-ready code following industry security standards. For enterprise deployments, we recommend conducting independent security audits and thorough testing in staging environments before mainnet deployment.

**License**: This project is licensed under the MIT License. See LICENSE file for details.

**Support**: For enterprise support, collaboration opportunities, or custom development needs, please contact the maintainers.
