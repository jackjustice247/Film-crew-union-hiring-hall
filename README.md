# Film Crew Union Hiring Hall

## Overview

The Film Crew Union Hiring Hall is a decentralized entertainment labor platform that connects union workers with production jobs. Built on the Stacks blockchain using Clarity smart contracts, this system ensures transparent and fair matching of crew members with productions based on skills, availability, and union seniority rules.

## Platform Description

This platform revolutionizes the traditional film and television crew hiring process by leveraging blockchain technology to create a transparent, auditable, and efficient system for matching union workers with production opportunities. The system maintains union integrity, tracks seniority automatically, and ensures all hiring follows established labor agreements and contract compliance rules.

## Key Features

### Worker Management
- **Union Membership Verification**: Automated verification of union status and credentials
- **Skill Set Tracking**: Comprehensive database of worker skills, certifications, and experience
- **Availability Scheduling**: Real-time tracking of worker availability and scheduling preferences
- **Seniority System**: Automatic calculation and tracking of union seniority for fair job allocation

### Production Job Management
- **Job Posting**: Productions can post available positions with specific skill requirements
- **Smart Matching**: Algorithm-based matching of workers to jobs based on multiple criteria
- **Position Requirements**: Detailed specification of job requirements, duration, and compensation
- **Crew Assignment**: Streamlined assignment process with automatic notification

### Compliance & Records
- **Contract Compliance**: Ensures all hiring follows union rules and labor agreements
- **Audit Trail**: Immutable blockchain record of all hiring decisions and worker assignments
- **Dispute Resolution**: Transparent system for handling conflicts and grievances
- **Historical Records**: Complete history of worker assignments and production staffing

## Smart Contracts

### crew-hiring-coordinator
The core contract responsible for:
- Matching qualified workers with available production positions
- Verifying union status and membership standing
- Calculating and enforcing seniority rules for job allocation
- Coordinating crew assignments across multiple productions
- Maintaining compliance with union contracts and labor agreements
- Tracking worker performance and production history

## Technical Architecture

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Consensus**: Proof of Transfer (PoX)

### Data Structures
- Worker profiles with union credentials and skill sets
- Production job listings with requirements and status
- Assignment records linking workers to specific jobs
- Seniority calculations based on union membership duration
- Compliance tracking for labor agreement adherence

### Security Features
- Immutable record of all transactions and assignments
- Role-based access control for workers, productions, and administrators
- Verification mechanisms for union credentials
- Transparent dispute resolution processes

## Use Cases

### For Union Workers
1. Register and verify union membership on the platform
2. Update skill sets, certifications, and availability
3. Receive job notifications based on qualifications and seniority
4. Accept or decline job assignments
5. Track work history and earnings

### For Production Companies
1. Post available crew positions with specific requirements
2. Review qualified worker matches based on platform algorithm
3. Make hiring decisions within union guidelines
4. Manage crew rosters and assignments
5. Maintain compliance records for labor audits

### For Union Administrators
1. Verify and manage member credentials
2. Monitor hiring compliance with labor agreements
3. Track seniority and membership status
4. Handle disputes and grievances
5. Generate reports for union operations

## Benefits

### Transparency
All hiring decisions are recorded on the blockchain, creating an immutable audit trail that prevents favoritism and ensures fair allocation of work opportunities.

### Efficiency
Automated matching reduces time spent on crew coordination, allowing productions to staff quickly and workers to find suitable jobs faster.

### Compliance
Smart contracts enforce union rules automatically, reducing violations and ensuring consistent adherence to labor agreements.

### Fairness
Seniority-based allocation and skill matching ensure qualified workers receive opportunities according to established union principles.

## Getting Started

### Prerequisites
- Node.js (v14 or higher)
- Clarinet CLI tool
- Stacks wallet for transaction signing

### Installation
```bash
# Clone the repository
git clone https://github.com/jackjustice247/Film-crew-union-hiring-hall.git

# Navigate to project directory
cd Film-crew-union-hiring-hall

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing
```bash
# Run all contract tests
clarinet test

# Run specific test file
clarinet test tests/crew-hiring-coordinator_test.ts
```

### Deployment
```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interface

### Public Functions
- `register-worker`: Register a new union worker with credentials
- `post-job`: Create a new production job listing
- `match-workers`: Find qualified workers for a specific job
- `assign-worker`: Assign a worker to a production job
- `verify-union-status`: Check current union membership status
- `calculate-seniority`: Compute union seniority for job allocation
- `update-availability`: Update worker availability status
- `complete-assignment`: Mark a job assignment as completed

### Read-Only Functions
- `get-worker-profile`: Retrieve worker information and credentials
- `get-job-details`: Get details of a production job listing
- `get-worker-assignments`: View current and historical assignments
- `check-compliance`: Verify compliance with union agreements
- `get-seniority-ranking`: Calculate worker position in seniority list

## Governance

The platform is governed by union representatives and production company stakeholders who can:
- Update contract compliance rules
- Modify seniority calculation algorithms
- Set skill requirement standards
- Establish dispute resolution procedures

## Future Enhancements

- Integration with payroll systems for direct compensation
- Mobile application for worker notifications and job acceptance
- Advanced analytics for production planning and crew forecasting
- Multi-union support for different entertainment industry guilds
- Reputation system based on production feedback
- Automated contract negotiation for individual assignments

## Support & Documentation

For detailed documentation, visit the [project wiki](https://github.com/jackjustice247/Film-crew-union-hiring-hall/wiki).

For issues and support, please open an issue on the [GitHub repository](https://github.com/jackjustice247/Film-crew-union-hiring-hall/issues).

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please read the CONTRIBUTING.md file for guidelines on how to contribute to this project.

## Contact

For questions or partnership inquiries, contact the development team through the GitHub repository or union administrative offices.
