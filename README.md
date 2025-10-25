# Unity Pods

Decentralized collective support system enabling communities to form resilient financial pods with shared resources and coordinated relief on Stacks.

## Overview

Unity Pods facilitates the creation of support pods where collective members pledge resources and access relief during hardships. Coordinators manage pod operations within structured validity periods, ensuring timely and fair assistance.

## Vision

Building financial resilience through collective action - where communities support each other through transparent, programmatic mutual aid.

## Features

- **Pod Formation**: Create customized support structures
- **Pledge System**: Contribution-based membership
- **Relief Tickets**: Request assistance when needed
- **Coordinator Governance**: Designated oversight roles
- **Validity Periods**: Time-bound operations
- **Audit Trail**: Complete operation transparency

## Core Functions

### Ecosystem Management
- `ignite-ecosystem`: Activate the network (architect only)
- `spawn-pod`: Create a new support pod
- `rotate-coordinator`: Transfer coordinator role

### Membership Operations
- `signal-interest`: Apply to join a pod
- `induct-member`: Coordinator approves candidates

### Relief System
- `lodge-ticket`: Submit relief request
- `adjudicate-ticket`: Coordinator evaluates tickets

### Data Retrieval
- `inspect-pod`: View pod information
- `inspect-ticket`: Check ticket status
- `inspect-audit`: Access audit records
- `audit-total`: Count of all audited operations

## How Unity Pods Work

### 1. Pod Spawning
Coordinators spawn pods with:
- Designation (name/description)
- Pledge amount requirement
- Relief limit per ticket
- Validity period duration

### 2. Building Collectives
- Members signal interest
- Pay pledge amount upfront
- Coordinator reviews candidates
- Approved members inducted
- Pledges added to collective reserves

### 3. Relief Process
- Collective members lodge tickets
- Tickets within relief limit
- Must occur within validity period
- Coordinator adjudicates merit
- Decisions within validity period
- Authorized tickets disbursed immediately

## Configuration Parameters

### Pod Setup
```clarity
designation: (string-ascii 50)     ;; Pod name
pledge-amount: uint                 ;; Required contribution
relief-limit: uint                  ;; Max ticket amount
coordinator: principal              ;; Administrator
validity-period: uint               ;; Timeframe (seconds)
```

### Key Constraints
- Relief limit > pledge amount
- Coordinators cannot be members
- Tickets must be within formation-time + validity-period
- Adjudication must occur within submission-time + validity-period

## Security Model

### Access Controls
- Architect exclusively ignites ecosystem
- Only coordinators induct members and adjudicate
- Members must pass coordinator review
- Role conflicts programmatically prevented

### Financial Safeguards
- Contract custody of all pledges
- Balance validation before disbursements
- Relief limits protect reserve levels
- Transparent reserve tracking

### Time-Based Enforcement
- Pods have defined validity periods
- Ticket lodging deadlines enforced
- Adjudication deadlines enforced
- Expired operations auto-fail

## Use Cases

### Community Applications
- **Mutual Aid Networks**: Community emergency support
- **Worker Cooperatives**: Member assistance programs
- **Faith Communities**: Congregational relief funds
- **Alumni Networks**: Educational emergency aid
- **Hobby Groups**: Equipment/supply assistance
- **Creative Collectives**: Artist support networks

### Relief Scenarios
- Medical emergencies
- Housing crises
- Equipment replacement
- Professional development
- Family emergencies
- Natural disaster recovery

## Getting Started

### Installation
```bash
# Clone and deploy
git clone <repository>
cd unity-pods
clarinet contract deploy unity-pods.clar
```

### Initialize Ecosystem
```clarity
;; Ignite the ecosystem
(contract-call? .unity-pods ignite-ecosystem)
```

### Create Your First Pod
```clarity
;; Spawn a support pod
(contract-call? .unity-pods spawn-pod
  "Creative Collective Relief"
  u100000         ;; 0.1 STX pledge
  u500000         ;; 0.5 STX relief limit
  'SP1COORDINATOR...
  u7776000)       ;; 90-day validity
```

### Member Journey
```clarity
;; 1. Signal interest in pod
(contract-call? .unity-pods signal-interest u1)

;; 2. Coordinator inducts member
;; (coordinator calls: induct-member u1 'SP2MEMBER...)

;; 3. Lodge relief ticket when needed
(contract-call? .unity-pods lodge-ticket u1 u400000)

;; 4. Coordinator adjudicates
;; (coordinator calls: adjudicate-ticket u1 true)
```

## Best Practices

### For Coordinators
✓ Carefully vet candidates before induction
✓ Adjudicate tickets promptly
✓ Maintain clear off-chain criteria
✓ Monitor collective reserves
✓ Set achievable relief limits
✓ Rotate role if stepping down
✓ Document decisions transparently

### For Collective Members
✓ Join pods aligned with values
✓ Lodge tickets for genuine needs
✓ Respect relief limits
✓ Contribute to pod community
✓ Build trust through participation
✓ Understand validity periods

### For Pod Design
✓ Start with modest pledge amounts
✓ Set relief limits providing meaningful help
✓ Choose appropriate validity periods
✓ Select trusted, available coordinators
✓ Define eligibility criteria clearly
✓ Plan for long-term sustainability

## Timeframe Planning

### Validity Periods
Control:
- Duration for ticket lodging after formation
- Duration for adjudication after submission

### Common Configurations
- **Short-term**: 30 days (2,592,000 seconds)
- **Quarterly**: 90 days (7,776,000 seconds)
- **Annual**: 365 days (31,536,000 seconds)

### Time Calculations
```
1 hour = 3,600 seconds
1 day = 86,400 seconds
1 week = 604,800 seconds
1 month = 2,592,000 seconds (30 days)
1 year = 31,536,000 seconds
```

## Transparency & Auditing

### Audit Trail
Every operation logged:
- Pod spawning
- Interest signaling
- Member induction
- Ticket lodging
- Ticket adjudication
- Coordinator rotation

### Audit Data
- Operation tags
- Pod and ticket references
- Entity principals
- Monetary values
- Block timestamps

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Max Members**: 200 per pod
- **Error Codes**: 16 distinct
- **Data Maps**: 3 (pods, tickets, audit)
- **Public Functions**: 8
- **Read Functions**: 4

## Testing

### Run Tests
```bash
# Validate contract syntax
clarinet check

# Execute test suite
clarinet test

# Run specific tests
clarinet test tests/unity-pods_test.ts
```

### Test Coverage
✅ Ecosystem ignition
✅ Pod spawning with parameters
✅ Interest signaling with pledge
✅ Member induction by coordinator
✅ Ticket lodging within limits
✅ Ticket adjudication with disbursement
✅ Coordinator rotation
✅ Validity period enforcement
✅ Balance validation
✅ Role separation
✅ Edge case handling

## Limitations

- Single coordinator per pod (transferable)
- Fixed validity periods (non-adjustable)
- No automatic re-pledging
- Maximum 200 members per pod
- Detailed terms documented off-chain

## Roadmap

### Version 2.0
- Multi-coordinator consensus
- Adjustable validity periods
- Member voting on large tickets
- Cross-pod emergency pooling

### Version 3.0
- Reputation system
- Automated pledge renewal
- Mobile app integration
- Analytics dashboard
- Notification system

### Version 4.0
- AI-assisted adjudication
- Predictive modeling
- Insurance integrations
- Cross-chain support

## Contributing

We welcome contributions:
- **Issues**: Report bugs via GitHub
- **Features**: Propose in Discussions
- **Code**: Submit pull requests
- **Docs**: Improve documentation

### Development Setup
```bash
git clone <repository>
cd unity-pods
clarinet requirements
clarinet check
clarinet test
```

## License

MIT License - free for community use

## Community

- **GitHub**: Code and issues
- **Discord**: Community discussions
- **Docs**: Comprehensive guides
- **Twitter**: Updates and news

## Support

### Getting Help
1. Review documentation
2. Search GitHub issues
3. Ask in Discord
4. Open new issue with details

### Bug Reports
Include:
- Function name
- Input parameters
- Expected behavior
- Actual behavior
- Error messages
- Network (testnet/mainnet)

## FAQ

**Q: What's the difference between Unity Pods and other mutual aid contracts?**
A: Unity Pods focuses on validity periods and the "pod" metaphor - small, cohesive groups with coordinator oversight and time-bound operations.

**Q: Can I be in multiple pods?**
A: Yes, members can join multiple pods and signal interest in as many as they want.

**Q: What happens when validity period expires?**
A: No new tickets can be lodged, and pending tickets cannot be adjudicated. The pod becomes inactive.

**Q: Can coordinators extend validity periods?**
A: No, validity periods are fixed at creation. Future versions may add this feature.

**Q: How are disputes resolved?**
A: Coordinators have final decision authority. Off-chain governance and social pressure serve as accountability mechanisms.

## Acknowledgments

Inspired by cooperative economics, mutual aid traditions, and decentralized governance principles. Built on Stacks with love for community resilience.

## Disclaimer

This software is provided "as is" without warranties. Users should understand smart contract risks and conduct due diligence. Not financial or legal advice.