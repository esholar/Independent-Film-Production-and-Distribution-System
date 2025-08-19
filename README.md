# Independent Film Production and Distribution System

A comprehensive blockchain-based system for managing independent film production, funding, and distribution using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a transparent, decentralized platform for independent filmmakers to manage their entire production lifecycle from initial funding through distribution and revenue sharing.

## Core Features

### 1. Film Registry (`film-registry.clar`)
- Register new film projects with metadata
- Track film status and ownership
- Manage film information updates

### 2. Funding & Investment (`funding-investment.clar`)
- Crowdfunding campaigns for film projects
- Investor participation tracking
- Funding milestone management
- Investment return calculations

### 3. Production Milestones (`production-milestones.clar`)
- Define and track production phases
- Budget allocation and expenditure tracking
- Milestone completion verification
- Progress reporting

### 4. Revenue Sharing (`revenue-sharing.clar`)
- Transparent revenue distribution
- Cast and crew profit participation
- Investor return calculations
- Automated payment distribution

### 5. Distribution Rights (`distribution-rights.clar`)
- Licensing agreement management
- Territory and platform rights
- Festival submission tracking
- Award and recognition recording

## Data Structures

### Film Project
- Unique film ID
- Title, genre, description
- Director and producer information
- Budget requirements
- Current status

### Investment
- Investor principal
- Investment amount
- Investment timestamp
- Expected return percentage

### Milestone
- Milestone ID and description
- Budget allocation
- Completion status
- Verification requirements

### Revenue Share
- Participant principal
- Share percentage
- Total earnings
- Payments received

### Distribution License
- License ID
- Territory/platform
- License duration
- Revenue terms

## Usage

1. **Film Registration**: Filmmakers register their projects with basic information and funding goals
2. **Funding Campaign**: Investors can contribute to film projects and receive participation tokens
3. **Production Tracking**: Milestones are created and tracked throughout production
4. **Revenue Distribution**: Once the film generates revenue, profits are automatically distributed
5. **Rights Management**: Distribution rights are managed and licensed to various platforms

## Security Features

- Principal-based access control
- Input validation and error handling
- Transparent fund management
- Immutable transaction records

## Testing

The system includes comprehensive tests using Vitest to ensure contract functionality and security.

## Configuration

- `Clarinet.toml`: Clarinet configuration for local development
- `package.json`: Node.js dependencies for testing
