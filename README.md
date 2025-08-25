# Podcast Network Management System

A comprehensive Clarity smart contract system for managing podcast networks, advertising coordination, and revenue sharing on the Stacks blockchain.

## System Overview

This system provides a decentralized platform for podcast network management with the following core features:

### Core Contracts

1. **podcast-registry.clar** - Content creator onboarding and verification
2. **advertising-manager.clar** - Advertising inventory management and sales
3. **audience-analytics.clar** - Audience measurement and demographic analysis
4. **revenue-sharing.clar** - Payment processing and revenue distribution
5. **content-moderation.clar** - Content quality assurance and moderation

### Key Features

- **Creator Onboarding**: Streamlined verification process for podcast creators
- **Ad Inventory**: Dynamic advertising slot management with real-time pricing
- **Analytics**: Comprehensive audience measurement and demographic tracking
- **Revenue Distribution**: Automated payment processing with configurable splits
- **Content Moderation**: Community-driven quality assurance system

## Architecture

The system uses a modular approach where each contract handles a specific domain:

- Creators register through the podcast registry
- Advertising slots are managed independently with dynamic pricing
- Analytics data is collected and aggregated for insights
- Revenue is automatically distributed based on performance metrics
- Content moderation ensures platform quality

## Getting Started

1. Install dependencies: `npm install`
2. Run tests: `npm test`
3. Deploy contracts using Clarinet: `clarinet deploy`

## Testing

The test suite uses Vitest and covers all contract functions with comprehensive scenarios including edge cases and error conditions.
