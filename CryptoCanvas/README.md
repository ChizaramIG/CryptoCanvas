# CryptoCanvas 🖼️

A decentralized platform for creating and minting generative digital art NFTs on the Stacks blockchain.

## Overview

CryptoCanvas empowers artists and template creators to collaborate in producing unique, algorithmically generated digital art. Template creators can register their generative art algorithms, while artists can use these templates to mint distinctive NFTs with customizable parameters and commission structures.

## Features

### 🎨 Core Functionality
- **Generative Art Creation**: Create unique digital art using registered templates
- **NFT Minting**: Mint canvases as SIP-009 compliant NFTs
- **Commission System**: Set custom commission rates for artists (up to 10%)
- **Template Registry**: Creators can register and monetize their generative art templates

### 📈 Gallery Management
- **Deployment Statistics**: Track template usage and artist activity
- **Fee Management**: Gallery commission system with adjustable rates
- **Supply Control**: Configurable maximum canvas collection size
- **Access Control**: Toggle template availability

## Smart Contract Functions

### Public Functions

#### Artist Functions
- `create-canvas(template-id, generation-params, token-uri, artist-commission-percentage)` - Mint a new generative art canvas
- `transfer-canvas(canvas-id, sender, recipient)` - Transfer ownership of a canvas

#### Template Creator Functions  
- `register-art-template(template-id, template-title, template-details, usage-cost)` - Register a new generative art template
- `toggle-template-status(template-id)` - Enable/disable registered template

#### Admin Functions
- `update-gallery-fee(new-percentage)` - Update gallery commission rate (max 20%)
- `toggle-template-status(template-id)` - Admin override for template status

### Read-Only Functions

#### Canvas Information
- `get-canvas-owner(canvas-id)` - Get the owner of a canvas
- `get-canvas-token-uri(canvas-id)` - Get the token URI for a canvas  
- `get-canvas-info(canvas-id)` - Get comprehensive canvas information
- `get-latest-canvas-id()` - Get the most recently minted canvas ID

#### Statistics & Analytics
- `get-artist-canvas-count(artist)` - Get total canvases created by an address
- `get-template-deployment-stats(template-id)` - Get deployment count for a template
- `get-gallery-metrics()` - Get overall gallery statistics

#### Template Registry
- `get-art-template(template-id)` - Get details about a registered template

## Usage Examples

### Registering an Art Template

```clarity
(contract-call? .cryptocanvas register-art-template 
    "geometric-v2" 
    "Geometric Patterns" 
    "Creates intricate geometric patterns with configurable symmetry" 
    u2000000) ;; 2 STX fee
```

### Creating a Canvas

```clarity
(contract-call? .cryptocanvas create-canvas 
    "geometric-v2" 
    u67890 ;; Generation parameters
    "ipfs://QmNewExample..." ;; Token URI
    u750) ;; 7.5% commission
```

## Fee Structure

- **Gallery Commission**: 5% of template fees (adjustable up to 20%)
- **Artist Commissions**: Up to 10% set by the artist
- **Template Fees**: Set by template creators

## Data Storage

### Canvas Data
- Token URI and generation parameters
- Template algorithm used
- Original artist and commission rates
- Generation parameters for reproducibility

### Template Registry
- Creator information and contact
- Template title and description
- Fee structure and availability status
- Deployment statistics

## Security Features

- **Access Control**: Only authorized users can perform sensitive operations
- **Input Validation**: All parameters are validated before processing
- **Supply Limits**: Configurable maximum collection size prevents unlimited minting
- **Fee Caps**: Maximum limits on gallery fees and commission rates

## Architecture

### Template System
Templates define the generative algorithms that create unique art pieces. Each template:
- Has a unique identifier and creator
- Defines usage costs and availability
- Tracks deployment statistics
- Can be toggled on/off by creator or admin

### Canvas Creation Flow
1. Artist selects a template and provides generation parameters
2. Payment is processed (template fee split between creator and gallery)
3. NFT is minted with unique canvas ID
4. Metadata is stored linking canvas to template and parameters
5. Statistics are updated for tracking purposes

## Roadmap

- [ ] Advanced parameter validation for templates
- [ ] Batch canvas creation capabilities  
- [ ] Secondary market commission enforcement
- [ ] Template rating and discovery system
- [ ] Integration with external art generation APIs

## Contributing

We welcome contributions! 