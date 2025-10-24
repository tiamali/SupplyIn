;; SupplyIn - Product Authentication & Supply Chain Platform
;; A blockchain platform for tracking and authenticating products in the supply chain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-manufacturer-exists (err u102))
(define-constant err-manufacturer-not-found (err u103))
(define-constant err-consumer-not-found (err u104))
(define-constant err-product-exists (err u105))
(define-constant err-product-not-found (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-already-authenticated (err u108))
(define-constant err-not-manufacturer (err u109))

;; Data Variables
(define-data-var manufacturer-count uint u0)
(define-data-var product-count uint u0)
(define-data-var consumer-count uint u0)

;; Data Maps
(define-map manufacturers
  principal
  {
    company-name: (string-ascii 100),
    certification-code: (string-ascii 50),
    authenticated: bool,
    onboarded-at: uint
  }
)

(define-map consumers
  principal
  {
    full-name: (string-ascii 100),
    consumer-id: (string-ascii 50),
    preferred-manufacturer: principal,
    joined-at: uint
  }
)

(define-map products
  uint
  {
    consumer: principal,
    manufacturer: principal,
    product-category: (string-ascii 50),
    product-name: (string-ascii 100),
    specifications: (string-ascii 100),
    manufacture-date: uint,
    expiry-date: uint,
    quality-rating: (string-ascii 10),
    authenticated: bool,
    ipfs-hash: (string-ascii 100)
  }
)

(define-map consumer-products
  principal
  (list 100 uint)
)

(define-map manufacturer-products
  principal
  (list 1000 uint)
)

;; Private Functions
(define-private (is-manufacturer (address principal))
  (is-some (map-get? manufacturers address))
)

(define-private (is-authenticated-manufacturer (address principal))
  (match (map-get? manufacturers address)
    manufacturer (get authenticated manufacturer)
    false
  )
)

;; Public Functions

;; Register a manufacturer
(define-public (register-manufacturer (company-name (string-ascii 100)) (cert-code (string-ascii 50)))
  (let
    (
      (manufacturer-exists (is-some (map-get? manufacturers tx-sender)))
    )
    (asserts! (not manufacturer-exists) err-manufacturer-exists)
    (map-set manufacturers tx-sender
      {
        company-name: company-name,
        certification-code: cert-code,
        authenticated: false,
        onboarded-at: stacks-block-height
      }
    )
    (var-set manufacturer-count (+ (var-get manufacturer-count) u1))
    (ok true)
  )
)

;; Authenticate a manufacturer (only contract owner)
(define-public (authenticate-manufacturer (manufacturer principal))
  (let
    (
      (manufacturer-data (map-get? manufacturers manufacturer))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some manufacturer-data) err-manufacturer-not-found)
    (map-set manufacturers manufacturer
      (merge (unwrap-panic manufacturer-data) {authenticated: true})
    )
    (ok true)
  )
)

;; Register a consumer
(define-public (register-consumer 
  (consumer principal)
  (full-name (string-ascii 100))
  (consumer-id (string-ascii 50))
)
  (let
    (
      (is-authenticated (is-authenticated-manufacturer tx-sender))
    )
    (asserts! is-authenticated err-not-manufacturer)
    (map-set consumers consumer
      {
        full-name: full-name,
        consumer-id: consumer-id,
        preferred-manufacturer: tx-sender,
        joined-at: stacks-block-height
      }
    )
    (var-set consumer-count (+ (var-get consumer-count) u1))
    (ok true)
  )
)

;; Register a product
(define-public (register-product
  (consumer principal)
  (product-category (string-ascii 50))
  (product-name (string-ascii 100))
  (specifications (string-ascii 100))
  (expiry-date uint)
  (quality-rating (string-ascii 10))
  (ipfs-hash (string-ascii 100))
)
  (let
    (
      (is-authenticated (is-authenticated-manufacturer tx-sender))
      (consumer-data (map-get? consumers consumer))
      (new-product-id (+ (var-get product-count) u1))
      (current-consumer-products (default-to (list) (map-get? consumer-products consumer)))
      (current-manufacturer-products (default-to (list) (map-get? manufacturer-products tx-sender)))
    )
    (asserts! is-authenticated err-not-manufacturer)
    (asserts! (is-some consumer-data) err-consumer-not-found)
    (map-set products new-product-id
      {
        consumer: consumer,
        manufacturer: tx-sender,
        product-category: product-category,
        product-name: product-name,
        specifications: specifications,
        manufacture-date: stacks-block-height,
        expiry-date: expiry-date,
        quality-rating: quality-rating,
        authenticated: true,
        ipfs-hash: ipfs-hash
      }
    )
    (map-set consumer-products consumer
      (unwrap-panic (as-max-len? (append current-consumer-products new-product-id) u100))
    )
    (map-set manufacturer-products tx-sender
      (unwrap-panic (as-max-len? (append current-manufacturer-products new-product-id) u1000))
    )
    (var-set product-count new-product-id)
    (ok new-product-id)
  )
)

;; Read-only Functions

;; Get manufacturer details
(define-read-only (get-manufacturer (manufacturer principal))
  (ok (map-get? manufacturers manufacturer))
)

;; Get consumer details
(define-read-only (get-consumer (consumer principal))
  (ok (map-get? consumers consumer))
)

;; Get product details
(define-read-only (get-product (product-id uint))
  (ok (map-get? products product-id))
)

;; Get all products for a consumer
(define-read-only (get-consumer-products (consumer principal))
  (ok (map-get? consumer-products consumer))
)

;; Get all products manufactured by a manufacturer
(define-read-only (get-manufacturer-products (manufacturer principal))
  (ok (map-get? manufacturer-products manufacturer))
)

;; Get total counts
(define-read-only (get-manufacturer-count)
  (ok (var-get manufacturer-count))
)

(define-read-only (get-product-count)
  (ok (var-get product-count))
)

(define-read-only (get-consumer-count)
  (ok (var-get consumer-count))
)

;; Verify if an address is an authenticated manufacturer
(define-read-only (check-manufacturer-authenticated (manufacturer principal))
  (ok (is-authenticated-manufacturer manufacturer))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)