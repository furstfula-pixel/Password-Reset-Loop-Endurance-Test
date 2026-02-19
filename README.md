# Password Reset Loop Endurance Test

## Overview

The Password Reset Loop Endurance Test is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project chronicles and tracks the eternal "Forgot Password?" click cycle that plagues modern digital life, providing transparent and immutable records of password reset behaviors across different platforms.

## Project Description

In the digital age, password fatigue is a universal experience. This project leverages blockchain technology to create an auditable, transparent system for tracking password reset patterns. By recording these patterns on-chain, we can analyze user behavior, identify security vulnerabilities, and even add a touch of humor to the frustrating experience of password management.

The system consists of two complementary smart contracts that work together to provide comprehensive tracking:

1. **Same-Site Reset Repetition Count**: Tracks how many times users reset passwords for the same website or service within specific time periods
2. **Password Manager Irony Index**: Captures the ironic moments when users need to reset the password TO their password manager itself

## System Architecture

### Smart Contracts

#### 1. same-site-reset-repetition-count

This contract maintains a detailed log of password resets per site per month. It allows:
- Recording password reset events for specific sites
- Tracking monthly reset patterns
- Querying reset counts for analysis
- Identifying users who frequently reset passwords on the same platforms

**Key Features:**
- Time-based tracking (monthly intervals)
- Per-site granularity
- User-specific reset history
- Aggregated statistics

#### 2. password-manager-irony-index

This contract tracks the ultimate irony in password management - resetting the password to your password manager. It provides:
- Recording of password manager reset events
- Irony score calculation
- Historical tracking of password manager failures
- Analysis of password manager reliability

**Key Features:**
- Specialized tracking for password manager resets
- Irony scoring system
- User accountability
- Trend analysis over time

## Use Cases

### For Individual Users
- Track personal password reset patterns
- Identify which services cause the most password issues
- Gain awareness of password management habits
- Maintain a permanent record of password-related incidents

### For Security Researchers
- Analyze password reset patterns across populations
- Identify services with poor password UX
- Study password fatigue and its impact
- Research password manager adoption and effectiveness

### For Service Providers
- Understand user password difficulties
- Identify areas for UX improvement
- Benchmark against industry standards
- Improve password policy design

## Technical Stack

- **Blockchain**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite with Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Smart contract development tool
- Node.js (for running tests)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/furstfula-pixel/Password-Reset-Loop-Endurance-Test.git

# Navigate to project directory
cd Password-Reset-Loop-Endurance-Test

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Project Structure

```
Password-Reset-Loop-Endurance-Test/
├── contracts/              # Clarity smart contracts
│   ├── same-site-reset-repetition-count.clar
│   └── password-manager-irony-index.clar
├── tests/                  # Contract tests
├── settings/               # Network configuration
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml          # Project configuration
├── package.json           # Node dependencies
└── README.md              # This file
```

## Smart Contract Functions

### same-site-reset-repetition-count

- `record-reset`: Record a password reset event for a specific site
- `get-reset-count`: Query the number of resets for a user/site/month
- `get-user-total-resets`: Get total resets across all sites for a user
- `get-site-statistics`: Get aggregated statistics for a specific site

### password-manager-irony-index

- `record-manager-reset`: Record a password manager reset event
- `get-irony-score`: Calculate and retrieve user's irony score
- `get-reset-history`: View complete reset history
- `update-manager-info`: Update password manager details

## Development

### Creating New Contracts

```bash
clarinet contract new <contract-name>
```

### Checking Contracts

```bash
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Deploying

The contracts can be deployed to Devnet, Testnet, or Mainnet using Clarinet's deployment tools. Configuration for each network is stored in the `settings/` directory.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

### Development Workflow

1. Create a feature branch from `development`
2. Make your changes
3. Run `clarinet check` to ensure syntax is correct
4. Run tests to ensure functionality
5. Submit a pull request to `development` branch

## Security Considerations

- All data stored on-chain is public and immutable
- No sensitive password information is stored - only reset events
- Users are identified by their Stacks principal (address)
- Consider privacy implications before recording data

## Roadmap

- [ ] Add statistical analysis functions
- [ ] Implement reward mechanism for good password hygiene
- [ ] Create web interface for visualization
- [ ] Add support for more granular time tracking
- [ ] Integrate with popular password managers for automated tracking

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Acknowledgments

This project was created to bring awareness to the common struggle of password management in a humorous yet practical way, while demonstrating the capabilities of blockchain technology for transparent data tracking.

---

**Note**: This is a demonstration project. While functional, it should be thoroughly audited before any production use.
