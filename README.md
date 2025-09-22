# Catalyst Forge Engine

**Advanced Blockchain-Based Game Asset Enhancement System**

Catalyst Forge Engine is a revolutionary decentralized gaming platform that enables players to upgrade, evolve, and craft digital assets through resource consumption, probabilistic enhancement mechanics, and achievement-based progression. Built on the Stacks blockchain, it provides transparent upgrade probabilities with cryptographically secured randomness and immutable asset evolution tracking.

## Core Features

### Dynamic Asset Enhancement System
- **Multi-Level Progression**: Assets can be upgraded up to level 50 with increasing difficulty
- **Tier Evolution**: Common → Rare → Epic → Legendary → Mythical progression system
- **Probabilistic Upgrades**: Transparent success rates that decrease with higher levels
- **Cooldown Mechanics**: Prevents spam upgrades with time-based restrictions

### Comprehensive Asset Categories
- **Weapons**: High attack power with balanced upgrade costs
- **Armor**: Defensive focus with moderate enhancement requirements
- **Accessories**: Lower stats but higher success rates and cheaper upgrades
- **Consumables**: Single-use items with unique properties
- **Artifacts**: Rare items with special abilities and legendary potential

### Resource Management System
- **Multi-Resource Economy**: Crystals, Metals, Essence, Rare Gems, and Legendary Fragments
- **Dynamic Pricing**: Upgrade costs scale with asset level and category
- **Inventory Tracking**: Comprehensive resource management for each player
- **Administrative Controls**: Resource grants and economy balancing

### Transparent Enhancement Mechanics
- **Immutable History**: Complete record of all enhancement attempts
- **Cryptographic Randomness**: Blockchain-based random number generation
- **Success Rate Calculation**: Visible probability formulas for fair gameplay
- **Achievement Tracking**: Progress monitoring and milestone rewards

## Architecture

### Smart Contract Components

1. **Asset Registry** - Core asset data with stats, levels, and ownership
2. **Player Inventory** - Resource management and tracking system
3. **Enhancement History** - Immutable record of all upgrade attempts
4. **Category Configuration** - Asset type definitions and modifiers
5. **Probability Engine** - Fair random number generation and success calculations

### Asset Progression System

| Level Range | Success Rate | Upgrade Cost | Special Features |
|-------------|--------------|--------------|------------------|
| 1-10 | 70-60% | 100-1000 | Basic upgrades |
| 11-25 | 60-45% | 1200-2500 | Tier evolution available |
| 26-40 | 45-25% | 2600-4000 | Legendary status possible |
| 41-50 | 25-5% | 4100-5000 | Maximum power achieved |

## Getting Started

### Prerequisites

- Stacks CLI installed
- Clarinet development environment
- Node.js 18+
- Sufficient STX for transactions

## Gameplay Mechanics

### Enhancement Success Rates

```clarity
;; Base success rate calculation
base-rate = 70% - (current-level × 1%) + category-bonus + global-modifier

;; Category bonuses:
;; Weapons: +5% success rate
;; Armor: +3% success rate  
;; Accessories: +8% success rate
```

### Resource Economy

- **Crystals**: Primary upgrade currency, earned through gameplay
- **Metals**: Used for weapon and armor enhancements
- **Essence**: Required for magical item upgrades
- **Rare Gems**: Needed for tier evolution processes
- **Legendary Fragments**: Ultra-rare materials for mythical items

### Asset Categories & Specializations

#### Weapons
- **Stat Focus**: High attack power scaling
- **Upgrade Cost**: 120% of base cost
- **Success Bonus**: +5%
- **Special**: 3 ability slots, legendary at level 35

#### Armor
- **Stat Focus**: Defensive capabilities
- **Upgrade Cost**: 110% of base cost
- **Success Bonus**: +3%
- **Special**: 2 ability slots, legendary at level 40

#### Accessories
- **Stat Focus**: Balanced utility
- **Upgrade Cost**: 80% of base cost
- **Success Bonus**: +8%
- **Special**: 1 ability slot, legendary at level 30

## API Reference

### Read-Only Functions

```clarity
;; Get complete asset information
(get-asset-details (asset-id uint))

;; Check player's resource inventory
(get-player-inventory (player principal))

;; Preview upgrade cost before attempting
(calculate-upgrade-cost-preview (asset-id uint))

;; View enhancement history
(get-enhancement-record (sequence uint))
```

### Asset Management Functions

```clarity
;; Create new game asset
(forge-new-asset (name (string-ascii 100)) (category (string-ascii 20)) 
                 (attack uint) (defense uint))

;; Upgrade asset level (probabilistic)
(upgrade-asset-level (asset-id uint))

;; Evolve to higher tier (requires level 10+)
(evolve-asset-tier (asset-id uint))
```

### Administrative Functions

```clarity
;; Grant resources to players
(grant-resources (player principal) (crystals uint) (metals uint) (essence uint))

;; Toggle forge operations
(toggle-forge-operations)

;; Adjust global success rates
(adjust-global-success-rate (modifier uint))
```
