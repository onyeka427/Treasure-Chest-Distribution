# Treasure Chest Distribution Contract

A pirate-themed token distribution smart contract built on the Stacks blockchain. This contract allows ship captains to distribute digital treasure to their worthy crew members through an engaging pirate-themed interface.

## ⚓ Overview

The Treasure Chest Distribution Contract transforms the mundane process of token distribution into an exciting pirate adventure. Ship captains can manage their crew, allocate treasure rights, and oversee treasure raids while maintaining full security and compliance with SIP-010 token standards.

## Features

### Captain Powers
- **Crew Management**: Recruit and dismiss pirates from your crew roster
- **Treasure Allocation**: Grant specific treasure rights to individual pirates
- **Voyage Planning**: Set up treasure hunts with defined parameters and time limits
- **Emergency Controls**: Recover remaining treasure and extend voyage duration

### Pirate Actions  
- **Treasure Raids**: Claim allocated treasure portions from the ship's chest
- **Status Tracking**: Check treasure claims and remaining entitlements
- **Crew Verification**: Confirm membership in the ship's crew

### Security Features
- **Access Control**: Role-based permissions with captain authority
- **Treasure Validation**: SIP-010 token compliance and blessing verification
- **Anti-Theft Protection**: Prevents unauthorized treasure claims
- **Voyage Management**: Time-locked distributions with expiration controls

## Contract Functions

### Captain Functions
```clarity
;; Set up the treasure map (token contract)
(set-treasure-map (treasure <treasure-trait>))

;; Plan a new treasure hunting voyage  
(prepare-treasure-hunt (total-bounty uint) (bounty-per-raid uint) (voyage-duration uint))

;; Recruit a new pirate to the crew
(recruit-to-crew (pirate principal))

;; Grant treasure rights to a worthy pirate
(grant-treasure-rights (pirate principal) (bounty uint))

;; Lock the treasure chest (end distribution)
(lock-treasure-chest)
```

### Pirate Functions
```clarity
;; Raid the treasure chest for your share
(raid-treasure-chest (treasure <treasure-trait>))
```

### Read-Only Functions
```clarity
;; Check how much treasure a pirate has claimed
(get-treasure-status (pirate principal))

;; Verify if someone is a worthy pirate
(is-worthy-pirate (pirate principal))

;; Check crew membership status
(is-crew-member (pirate principal))

;; Get comprehensive treasure hunt information
(get-treasure-info)
```

## Quick Start

### 1. Deploy the Contract
```bash
clarinet deploy --testnet treasure-chest-contract
```

### 2. Set Your Treasure Map (Token)
```clarity
(contract-call? .treasure-chest-contract set-treasure-map .your-token-contract)
```

### 3. Plan Your Treasure Hunt
```clarity
(contract-call? .treasure-chest-contract prepare-treasure-hunt 
  u1000000    ;; total bounty
  u10000      ;; bounty per raid
  u1000       ;; voyage duration in blocks
)
```

### 4. Recruit Your Crew
```clarity
(contract-call? .treasure-chest-contract recruit-to-crew 'SP1PIRATE...)
(contract-call? .treasure-chest-contract grant-treasure-rights 'SP1PIRATE... u50000)
```

### 5. Let the Raiding Begin!
Pirates can now call `raid-treasure-chest` to claim their allocated treasure.

## Security Considerations

- **Captain Authority**: Only the ship captain can manage crew and treasure allocation
- **Blessed Treasures**: Only approved tokens can be distributed through the contract  
- **Voyage Limits**: Distributions are time-bound to prevent indefinite claims
- **Claim Tracking**: Prevents double-spending and tracks all treasure movements
- **Input Validation**: All parameters are validated to prevent invalid operations

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 200 | ERR-NOT-CAPTAIN | Only the ship captain can perform this action |
| 201 | ERR-TREASURE-TAKEN | Pirate has already claimed maximum treasure |
| 202 | ERR-NOT-WORTHY-PIRATE | Pirate is not eligible for this treasure |
| 203 | ERR-INSUFFICIENT-TREASURE | Not enough treasure allocated for this claim |
| 204 | ERR-EMPTY-CHEST | Treasure chest has been depleted |
| 205 | ERR-CHEST-LOCKED | Treasure distribution has been disabled |
| 206 | ERR-NO-TREASURE-MAP | Token contract has not been set |
| 207 | ERR-CURSED-TREASURE | Invalid or unapproved token contract |
| 208 | ERR-INVALID-BOUNTY | Treasure amount is outside valid range |
| 209 | ERR-VOYAGE-EXPIRED | Distribution period has ended |
| 210 | ERR-FORBIDDEN-WATERS | Invalid or restricted address |

## Use Cases

- **Gaming Communities**: Distribute rewards for game achievements
- **Pirate-themed DAOs**: Manage community treasury distributions  
- **Adventure Projects**: Token distribution for exploration or quest completion
- **Maritime Communities**: Reward systems for sailing or nautical projects
- **Themed Airdrops**: Fun alternative to standard token distributions
