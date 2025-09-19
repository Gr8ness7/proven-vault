# ProvenVault: Blockchain Fitness Tracking

ProvenVault is a decentralized fitness tracking platform built on the Stacks blockchain that enables users to record exercises, participate in fitness challenges, and earn rewards for their achievements.

## Overview

ProvenVault revolutionizes fitness tracking by leveraging blockchain technology to create a transparent, verifiable, and rewarding fitness experience. The platform provides:

- Immutable exercise records
- Decentralized fitness challenges
- Transparent reward mechanisms
- Verifiable participant achievements
- Social fitness engagement

## Architecture

The ProvenVault platform is built around a core smart contract that manages user profiles, exercise logs, and fitness challenges.

```mermaid
graph TD
    A[User Registration] --> B[User Profile]
    B --> C[Log Exercises]
    B --> D[Join Challenges]
    C --> E[Update Challenge Progress]
    D --> E
    E --> F[Reward Distribution]
    G[Challenge Creation] --> H[Active Challenges]
    H --> D
```

### Core Components

1. **User Management**: Handles user registration and profile tracking
2. **Exercise Logging**: Records and validates physical activities
3. **Challenge System**: Manages creation, participation, and completion of fitness challenges
4. **Reward Mechanism**: Tracks achievement progress and potential token rewards

## Contract Documentation

### vault-tracker.clar

The primary smart contract managing ProvenVault's core functionality.

#### Key Features

- Secure user registration
- Exercise logging with type validation
- Fitness challenge creation and tracking
- Challenge participation monitoring
- Automated progress updates

#### Access Control

- Users can register, log exercises, and join challenges
- Challenge creators manage their challenges
- Contract deployer can extend exercise types

## Getting Started

### Prerequisites

- Clarinet
- Stacks wallet for interaction

### Installation

1. Clone the repository
2. Install dependencies with Clarinet
3. Deploy contracts to Stacks network

### Basic Usage

```clarity
;; Register a new user
(contract-call? .vault-tracker register-user "fitness_enthusiast")

;; Log an exercise
(contract-call? .vault-tracker log-exercise "running" u30 u300 none)

;; Create a challenge
(contract-call? .vault-tracker create-fitness-challenge 
    "30 Day Running Challenge" 
    "Complete 20 runs in 30 days" 
    u100 u130 u20 u15 u1000)

;; Join a challenge
(contract-call? .vault-tracker join-fitness-challenge u1)
```

## Function Reference

### Public Functions

#### `register-user`
```clarity
(define-public (register-user (username (string-utf8 50))))
```
Creates a new user profile.

#### `log-exercise`
```clarity
(define-public (log-exercise 
    (exercise-type (string-utf8 20)) 
    (duration-mins uint) 
    (calories-burned uint) 
    (optional-notes (optional (string-utf8 200)))))
```
Records a new exercise activity.

#### `create-fitness-challenge`
```clarity
(define-public (create-fitness-challenge 
    (name (string-utf8 100)) 
    (description (string-utf8 500))
    (start-timestamp uint)
    (end-timestamp uint)
    (exercise-goal uint)
    (min-exercise-duration uint)
    (reward-tokens uint)))
```
Creates a new fitness challenge.

#### `join-fitness-challenge`
```clarity
(define-public (join-fitness-challenge (challenge-id uint)))
```
Joins an existing fitness challenge.

### Read-Only Functions

#### `get-user-profile`
```clarity
(define-read-only (get-user-profile (user principal)))
```
Retrieves user profile information.

#### `get-exercise-log`
```clarity
(define-read-only (get-exercise-log (log-id uint) (user principal)))
```
Retrieves details of a specific exercise log.

#### `get-challenge-details`
```clarity
(define-read-only (get-challenge-details (challenge-id uint)))
```
Retrieves details of a specific challenge.

## Development

### Testing

Run tests using Clarinet:

```bash
clarinet test
```

### Local Development

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy contracts:
```bash
clarinet deploy
```

## Security Considerations

### Limitations

- One exercise record per day per user
- Challenge participation requires active user profile
- Challenge rewards are fixed at creation

### Best Practices

1. Always verify challenge parameters before joining
2. Ensure exercise data is accurate before submission
3. Monitor challenge end dates
4. Verify transaction success for all operations

### Data Validation

- Exercise types must be pre-approved
- Duration and calorie counts must be positive
- Challenge timestamps must be logical
- Username length is limited to 50 characters