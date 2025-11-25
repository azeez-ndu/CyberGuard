;; title: CyberGuard
;; version: 1.0.0
;; summary: IP registry for tokenizing cybersecurity techniques and threat detection algorithms
;; description: This contract enables the registration, tokenization, and management of cybersecurity
;; intellectual property including techniques, algorithms, and threat detection methods.

;; traits
;; This contract implements the SIP-009 NFT standard interface

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-invalid-license (err u104))
(define-constant err-license-expired (err u105))
(define-constant err-insufficient-payment (err u106))

;; token definitions
(define-non-fungible-token cyberguard-ip uint)

;; data vars
(define-data-var last-token-id uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points (250/10000)

;; data maps
;; Store IP metadata
(define-map ip-registry
    uint
    {
        name: (string-ascii 100),
        description: (string-utf8 500),
        category: (string-ascii 50), ;; e.g., "threat-detection", "encryption", "vulnerability-scan"
        creator: principal,
        created-at: uint,
        uri: (string-ascii 256), ;; IPFS or other URI for detailed documentation
        version: (string-ascii 20)
    }
)

;; Store licensing information
(define-map ip-licenses
    uint
    {
        license-type: (string-ascii 50), ;; "exclusive", "non-exclusive", "open-source"
        royalty-percentage: uint, ;; in basis points (100 = 1%)
        price: uint, ;; in micro-STX
        is-transferable: bool,
        active: bool
    }
)

;; Track licensed users
(define-map license-grants
    {token-id: uint, licensee: principal}
    {
        granted-at: uint,
        expires-at: (optional uint),
        price-paid: uint
    }
)

;; Track total earnings per IP
(define-map ip-earnings
    uint
    uint
)

;; Track creator verification status
(define-map verified-creators
    principal
    bool
)

;; public functions

;; Register a new cybersecurity IP
(define-public (register-ip
    (name (string-ascii 100))
    (description (string-utf8 500))
    (category (string-ascii 50))
    (uri (string-ascii 256))
    (version (string-ascii 20))
    (license-type (string-ascii 50))
    (royalty-percentage uint)
    (price uint))
    (let
        (
            (new-token-id (+ (var-get last-token-id) u1))
        )
        ;; Validate royalty percentage (max 50%)
        (asserts! (<= royalty-percentage u5000) err-invalid-license)

        ;; Mint NFT to creator
        (try! (nft-mint? cyberguard-ip new-token-id tx-sender))

        ;; Store IP metadata
        (map-set ip-registry new-token-id {
            name: name,
            description: description,
            category: category,
            creator: tx-sender,
            created-at: stacks-block-height,
            uri: uri,
            version: version
        })

        ;; Store license information
        (map-set ip-licenses new-token-id {
            license-type: license-type,
            royalty-percentage: royalty-percentage,
            price: price,
            is-transferable: true,
            active: true
        })

        ;; Initialize earnings
        (map-set ip-earnings new-token-id u0)

        ;; Update last token ID
        (var-set last-token-id new-token-id)

        (ok new-token-id)
    )
)

;; Purchase a license for an IP
(define-public (purchase-license (token-id uint))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry token-id) err-not-found))
            (license-data (unwrap! (map-get? ip-licenses token-id) err-not-found))
            (price (get price license-data))
            (creator (get creator ip-data))
            (royalty-pct (get royalty-percentage license-data))
            (platform-fee-pct (var-get platform-fee-percentage))
            (platform-fee (/ (* price platform-fee-pct) u10000))
            (royalty-amount (/ (* price royalty-pct) u10000))
            (creator-payment (- price platform-fee))
        )
        ;; Check license is active
        (asserts! (get active license-data) err-invalid-license)

        ;; Transfer payment to creator (minus platform fee)
        (try! (stx-transfer? creator-payment tx-sender creator))

        ;; Transfer platform fee to contract owner
        (try! (stx-transfer? platform-fee tx-sender contract-owner))

        ;; Record license grant
        (map-set license-grants
            {token-id: token-id, licensee: tx-sender}
            {
                granted-at: stacks-block-height,
                expires-at: none,
                price-paid: price
            }
        )

        ;; Update earnings
        (map-set ip-earnings token-id
            (+ (default-to u0 (map-get? ip-earnings token-id)) creator-payment))

        (ok true)
    )
)

;; Update IP metadata (only owner)
(define-public (update-ip-metadata
    (token-id uint)
    (name (string-ascii 100))
    (description (string-utf8 500))
    (uri (string-ascii 256))
    (version (string-ascii 20)))
    (let
        (
            (ip-data (unwrap! (map-get? ip-registry token-id) err-not-found))
            (owner (unwrap! (nft-get-owner? cyberguard-ip token-id) err-not-found))
        )
        ;; Check caller is owner
        (asserts! (is-eq tx-sender owner) err-not-authorized)

        ;; Update metadata
        (map-set ip-registry token-id (merge ip-data {
            name: name,
            description: description,
            uri: uri,
            version: version
        }))

        (ok true)
    )
)

;; Update license terms (only owner)
(define-public (update-license-terms
    (token-id uint)
    (license-type (string-ascii 50))
    (royalty-percentage uint)
    (price uint)
    (active bool))
    (let
        (
            (license-data (unwrap! (map-get? ip-licenses token-id) err-not-found))
            (owner (unwrap! (nft-get-owner? cyberguard-ip token-id) err-not-found))
        )
        ;; Check caller is owner
        (asserts! (is-eq tx-sender owner) err-not-authorized)

        ;; Validate royalty percentage (max 50%)
        (asserts! (<= royalty-percentage u5000) err-invalid-license)

        ;; Update license terms
        (map-set ip-licenses token-id (merge license-data {
            license-type: license-type,
            royalty-percentage: royalty-percentage,
            price: price,
            active: active
        }))

        (ok true)
    )
)

;; Transfer IP ownership
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        ;; Check caller is owner
        (asserts! (is-eq tx-sender sender) err-not-authorized)

        ;; Transfer NFT
        (try! (nft-transfer? cyberguard-ip token-id sender recipient))

        (ok true)
    )
)

;; Verify a creator (only contract owner)
(define-public (verify-creator (creator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set verified-creators creator true)
        (ok true)
    )
)

;; Update platform fee (only contract owner)
(define-public (set-platform-fee (new-fee-percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee-percentage u1000) err-invalid-license) ;; Max 10%
        (var-set platform-fee-percentage new-fee-percentage)
        (ok true)
    )
)

;; read only functions

;; Get IP metadata
(define-read-only (get-ip-data (token-id uint))
    (map-get? ip-registry token-id)
)

;; Get license information
(define-read-only (get-license-data (token-id uint))
    (map-get? ip-licenses token-id)
)

;; Check if user has license
(define-read-only (has-license (token-id uint) (user principal))
    (is-some (map-get? license-grants {token-id: token-id, licensee: user}))
)

;; Get license grant details
(define-read-only (get-license-grant (token-id uint) (user principal))
    (map-get? license-grants {token-id: token-id, licensee: user})
)

;; Get IP earnings
(define-read-only (get-ip-earnings (token-id uint))
    (default-to u0 (map-get? ip-earnings token-id))
)

;; Check if creator is verified
(define-read-only (is-verified-creator (creator principal))
    (default-to false (map-get? verified-creators creator))
)

;; Get last token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? cyberguard-ip token-id))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
    (ok (some (get uri (unwrap! (map-get? ip-registry token-id) err-not-found))))
)

