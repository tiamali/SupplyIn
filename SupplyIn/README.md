# SupplyIn

A blockchain-based product authentication and supply chain management platform built on the Stacks blockchain using Clarity smart contracts.

## Overview

SupplyIn provides a transparent and immutable system for tracking products throughout the supply chain. The platform enables manufacturers to register products, authenticate their origin, and allow consumers to verify product authenticity using blockchain technology.

## Features

- **Manufacturer Registration & Authentication**: Secure onboarding process for manufacturers with certification verification
- **Consumer Management**: Register and manage consumer profiles linked to preferred manufacturers
- **Product Registration**: Create immutable product records with detailed specifications
- **Supply Chain Tracking**: Track products from manufacturer to consumer
- **IPFS Integration**: Store additional product data on IPFS with hash references on-chain
- **Authentication System**: Multi-level authentication ensuring only verified manufacturers can register products

## Smart Contract Architecture

### Data Structures

#### Manufacturers
```clarity
{
  company-name: string-ascii 100,
  certification-code: string-ascii 50,
  authenticated: bool,
  onboarded-at: uint
}
```

#### Consumers
```clarity
{
  full-name: string-ascii 100,
  consumer-id: string-ascii 50,
  preferred-manufacturer: principal,
  joined-at: uint
}
```

#### Products
```clarity
{
  consumer: principal,
  manufacturer: principal,
  product-category: string-ascii 50,
  product-name: string-ascii 100,
  specifications: string-ascii 100,
  manufacture-date: uint,
  expiry-date: uint,
  quality-rating: string-ascii 10,
  authenticated: bool,
  ipfs-hash: string-ascii 100
}
```

## Public Functions

### Manufacturer Functions

#### `register-manufacturer`
Register a new manufacturer on the platform.

**Parameters:**
- `company-name` (string-ascii 100): Company name
- `cert-code` (string-ascii 50): Certification code

**Returns:** `(ok true)` on success

**Errors:**
- `err-manufacturer-exists (u102)`: Manufacturer already registered

**Example:**
```clarity
(contract-call? .supplytrack register-manufacturer "Acme Corp" "CERT-12345")
```

#### `authenticate-manufacturer`
Authenticate a registered manufacturer (contract owner only).

**Parameters:**
- `manufacturer` (principal): Address of manufacturer to authenticate

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Only contract owner can call
- `err-manufacturer-not-found (u103)`: Manufacturer not registered

**Example:**
```clarity
(contract-call? .supplytrack authenticate-manufacturer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Consumer Functions

#### `register-consumer`
Register a new consumer (authenticated manufacturers only).

**Parameters:**
- `consumer` (principal): Consumer wallet address
- `full-name` (string-ascii 100): Consumer's full name
- `consumer-id` (string-ascii 50): Unique consumer identifier

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-manufacturer (u109)`: Caller is not an authenticated manufacturer

**Example:**
```clarity
(contract-call? .supplytrack register-consumer 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "John Doe"
  "CONS-67890")
```

### Product Functions

#### `register-product`
Register a new product (authenticated manufacturers only).

**Parameters:**
- `consumer` (principal): Consumer receiving the product
- `product-category` (string-ascii 50): Product category
- `product-name` (string-ascii 100): Product name
- `specifications` (string-ascii 100): Product specifications
- `expiry-date` (uint): Expiry date (block height)
- `quality-rating` (string-ascii 10): Quality rating
- `ipfs-hash` (string-ascii 100): IPFS hash for additional data

**Returns:** `(ok product-id)` - Returns the newly created product ID

**Errors:**
- `err-not-manufacturer (u109)`: Caller is not an authenticated manufacturer
- `err-consumer-not-found (u104)`: Consumer not registered

**Example:**
```clarity
(contract-call? .supplytrack register-product
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "Electronics"
  "Smartphone X"
  "6GB RAM, 128GB Storage"
  u100000
  "Grade-A"
  "QmXoypizjW3WknFiJnKLwHCnL72vedxjQkDDP1mXWo6uco")
```

## Read-Only Functions

### `get-manufacturer`
Retrieve manufacturer details.

**Parameters:**
- `manufacturer` (principal): Manufacturer address

**Returns:** `(ok (some manufacturer-data))` or `(ok none)`

### `get-consumer`
Retrieve consumer details.

**Parameters:**
- `consumer` (principal): Consumer address

**Returns:** `(ok (some consumer-data))` or `(ok none)`

### `get-product`
Retrieve product details by ID.

**Parameters:**
- `product-id` (uint): Product ID

**Returns:** `(ok (some product-data))` or `(ok none)`

### `get-consumer-products`
Get all products associated with a consumer.

**Parameters:**
- `consumer` (principal): Consumer address

**Returns:** `(ok (some (list uint)))` - List of product IDs

### `get-manufacturer-products`
Get all products manufactured by a manufacturer.

**Parameters:**
- `manufacturer` (principal): Manufacturer address

**Returns:** `(ok (some (list uint)))` - List of product IDs

### `get-manufacturer-count`
Get total number of registered manufacturers.

**Returns:** `(ok uint)`

### `get-product-count`
Get total number of registered products.

**Returns:** `(ok uint)`

### `get-consumer-count`
Get total number of registered consumers.

**Returns:** `(ok uint)`

### `check-manufacturer-authenticated`
Check if a manufacturer is authenticated.

**Parameters:**
- `manufacturer` (principal): Manufacturer address

**Returns:** `(ok bool)`

### `get-contract-owner`
Get the contract owner address.

**Returns:** `(ok principal)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-authorized | Caller not authorized |
| u102 | err-manufacturer-exists | Manufacturer already registered |
| u103 | err-manufacturer-not-found | Manufacturer not found |
| u104 | err-consumer-not-found | Consumer not found |
| u105 | err-product-exists | Product already exists |
| u106 | err-product-not-found | Product not found |
| u107 | err-invalid-status | Invalid status |
| u108 | err-already-authenticated | Already authenticated |
| u109 | err-not-manufacturer | Caller is not an authenticated manufacturer |

## Workflow

### 1. Manufacturer Onboarding
1. Manufacturer calls `register-manufacturer` with company details
2. Contract owner reviews and calls `authenticate-manufacturer`
3. Manufacturer is now authorized to register consumers and products

### 2. Consumer Registration
1. Authenticated manufacturer calls `register-consumer` for their customer
2. Consumer profile is created with preferred manufacturer linkage

### 3. Product Registration
1. Authenticated manufacturer calls `register-product` for a specific consumer
2. Product is assigned unique ID and stored on blockchain
3. Product ID is added to both consumer and manufacturer product lists
4. IPFS hash links to additional off-chain product data

### 4. Product Verification
1. Any party can call read-only functions to verify product authenticity
2. Product details, manufacturer info, and blockchain timestamp provide proof of authenticity

## Limitations

- Maximum 100 products per consumer
- Maximum 1000 products per manufacturer
- String fields have character limits (see data structures)
- Only contract owner can authenticate manufacturers
- Only authenticated manufacturers can register consumers and products

## Security Considerations

- Contract owner has special privileges for manufacturer authentication
- Manufacturer authentication required for critical operations
- Immutable product records prevent tampering
- Principal-based access control ensures proper authorization
- Block height timestamps provide temporal verification

## Use Cases

- **Pharmaceutical Supply Chain**: Track medications from factory to patient
- **Luxury Goods Authentication**: Verify authenticity of high-value products
- **Food Safety Tracking**: Monitor food products through distribution chain
- **Electronics Verification**: Authenticate genuine electronics and prevent counterfeits
- **Regulatory Compliance**: Maintain immutable audit trails for regulated products

## Deployment

1. Deploy the contract to Stacks blockchain
2. Note the contract address and contract owner principal
3. Configure frontend/backend to interact with contract functions
4. Set up IPFS node or use IPFS service for off-chain data storage

## Testing

Test the contract using the Clarinet testing framework:

```bash
clarinet test
```