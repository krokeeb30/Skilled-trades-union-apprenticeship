# Skilled Trades Union Apprenticeship

A labor training platform managing apprentice enrollment, on-the-job training hours, classroom instruction, and journeyman certification on the blockchain.

## Overview

This platform provides a transparent, immutable system for managing skilled trades apprenticeship programs using Clarity smart contracts. It enables unions, training coordinators, apprentices, and employers to track the complete apprenticeship journey from enrollment through journeyman certification.

## Features

### Core Functionality

- **Apprentice Enrollment**: Register new apprentices with trade specialization and program details
- **Training Hour Tracking**: Record and verify on-the-job training hours with employer validation
- **Classroom Instruction Management**: Track classroom course completion and attendance records
- **Competency Verification**: Document skill assessments and competency achievements
- **Journeyman Certification**: Automated certification when all requirements are met

### Key Benefits

- **Transparency**: All training records publicly verifiable on the blockchain
- **Portability**: Apprentices can prove their training history across employers
- **Accountability**: Immutable record of training hours and competency achievements
- **Automated Certification**: Smart contract verifies requirements and issues certifications
- **Union Oversight**: Centralized platform for managing multiple apprenticeship programs

## Smart Contracts

### apprenticeship-coordinator

The core contract that enrolls apprentices, tracks training hours, coordinates classroom instruction, verifies competencies, and certifies journeyman completion.

**Key Functions:**
- Enroll apprentices in training programs
- Record on-the-job training hours
- Track classroom instruction completion
- Verify skill competencies
- Issue journeyman certifications

## Use Cases

1. **Trade Unions**: Manage apprenticeship programs across multiple locals
2. **Apprentices**: Track progress toward journeyman certification
3. **Employers**: Report training hours and verify work experience
4. **Training Coordinators**: Monitor program compliance and progress
5. **Certification Bodies**: Verify completed apprenticeships

## Technology Stack

- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Blockchain**: Stacks
- **Testing**: Vitest

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/krokeeb30/Skilled-trades-union-apprenticeship.git

# Navigate to project directory
cd Skilled-trades-union-apprenticeship

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet integrate
```

## Project Structure

```
Skilled-trades-union-apprenticeship/
├── contracts/              # Clarity smart contracts
├── tests/                  # Contract test files
├── settings/              # Network configuration
├── Clarinet.toml          # Clarinet configuration
└── README.md              # Project documentation
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Write/update tests
5. Submit a pull request

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and Clarity for the Stacks blockchain ecosystem.
