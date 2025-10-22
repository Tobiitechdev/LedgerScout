;; Ledger Scout - Blockchain Explorer Contract
;; Indexes and tracks on-chain activities for easy querying

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-indexed (err u103))
(define-constant err-limit-exceeded (err u104))

;; Data Variables
(define-data-var total-transactions uint u0)
(define-data-var total-contracts uint u0)
(define-data-var indexing-enabled bool true)

;; Data Maps
(define-map transaction-index
    uint
    {
        tx-sender: principal,
        block-height: uint,
        tx-type: (string-ascii 32),
        amount: uint,
        recipient: (optional principal),
        timestamp: uint
    }
)

(define-map contract-registry
    principal
    {
        deployer: principal,
        deployed-at: uint,
        contract-type: (string-ascii 64),
        is-verified: bool,
        interaction-count: uint
    }
)

(define-map address-transactions
    principal
    (list 100 uint)
)

(define-map address-stats
    {address: principal}
    {
        total-sent: uint,
        total-received: uint,
        transaction-count: uint,
        first-seen: uint,
        last-active: uint
    }
)

(define-map block-summary
    uint
    {
        tx-count: uint,
        total-volume: uint,
        unique-addresses: uint
    }
)

(define-map contract-interactions
    {contract: principal, interactor: principal}
    uint
)

;; Read-Only Functions
(define-read-only (get-transaction (tx-id uint))
    (map-get? transaction-index tx-id)
)

(define-read-only (get-contract-info (contract-principal principal))
    (map-get? contract-registry contract-principal)
)

(define-read-only (get-address-transactions (address principal))
    (default-to (list) (map-get? address-transactions address))
)

(define-read-only (get-address-stats (address principal))
    (map-get? address-stats {address: address})
)

(define-read-only (get-block-summary (block uint))
    (map-get? block-summary block)
)

(define-read-only (get-total-transactions)
    (var-get total-transactions)
)

(define-read-only (get-total-contracts)
    (var-get total-contracts)
)

(define-read-only (get-interaction-count (contract-principal principal) (interactor principal))
    (default-to u0 (map-get? contract-interactions {contract: contract-principal, interactor: interactor}))
)

;; Private Functions
(define-private (add-to-address-txs (address principal) (tx-id uint))
    (let ((current-list (default-to (list) (map-get? address-transactions address))))
        (ok (map-set address-transactions address 
            (unwrap-panic (as-max-len? (append current-list tx-id) u100))
        ))
    )
)

(define-private (update-address-stats (address principal) (amount uint) (is-sender bool))
    (let (
        (current-stats (default-to 
            {total-sent: u0, total-received: u0, transaction-count: u0, 
             first-seen: stacks-block-height, last-active: stacks-block-height}
            (map-get? address-stats {address: address})
        ))
    )
        (map-set address-stats {address: address}
            (merge current-stats {
                total-sent: (if is-sender (+ (get total-sent current-stats) amount) (get total-sent current-stats)),
                total-received: (if is-sender (get total-received current-stats) (+ (get total-received current-stats) amount)),
                transaction-count: (+ (get transaction-count current-stats) u1),
                last-active: stacks-block-height
            })
        )
    )
)

;; Public Functions
(define-public (index-transaction
    (tx-type (string-ascii 32))
    (amount uint)
    (recipient (optional principal))
)
    (let (
        (tx-id (+ (var-get total-transactions) u1))
        (current-block stacks-block-height)
    )
        (asserts! (var-get indexing-enabled) err-owner-only)
        (asserts! (> (len tx-type) u0) err-invalid-input)
        
        ;; Store transaction
        (map-set transaction-index tx-id {
            tx-sender: tx-sender,
            block-height: current-block,
            tx-type: tx-type,
            amount: amount,
            recipient: recipient,
            timestamp: stacks-block-height
        })
        
        ;; Update sender stats
        (update-address-stats tx-sender amount true)
        (unwrap-panic (add-to-address-txs tx-sender tx-id))
        
        ;; Update recipient stats if present
        (match recipient
            recip (begin
                (update-address-stats recip amount false)
                (unwrap-panic (add-to-address-txs recip tx-id))
            )
            true
        )
        
        ;; Update block summary
        (let (
            (current-summary (default-to 
                {tx-count: u0, total-volume: u0, unique-addresses: u0}
                (map-get? block-summary current-block)
            ))
        )
            (map-set block-summary current-block
                (merge current-summary {
                    tx-count: (+ (get tx-count current-summary) u1),
                    total-volume: (+ (get total-volume current-summary) amount)
                })
            )
        )
        
        ;; Increment counter
        (var-set total-transactions tx-id)
        
        (ok tx-id)
    )
)

(define-public (register-contract
    (contract-principal principal)
    (contract-type (string-ascii 64))
)
    (begin
        (asserts! (var-get indexing-enabled) err-owner-only)
        (asserts! (is-none (map-get? contract-registry contract-principal)) err-already-indexed)
        
        (map-set contract-registry contract-principal {
            deployer: tx-sender,
            deployed-at: stacks-block-height,
            contract-type: contract-type,
            is-verified: false,
            interaction-count: u0
        })
        
        (var-set total-contracts (+ (var-get total-contracts) u1))
        
        (ok true)
    )
)

(define-public (record-interaction (contract-principal principal))
    (let (
        (contract-info (unwrap! (map-get? contract-registry contract-principal) err-not-found))
        (current-count (get-interaction-count contract-principal tx-sender))
    )
        (map-set contract-interactions 
            {contract: contract-principal, interactor: tx-sender}
            (+ current-count u1)
        )
        
        (map-set contract-registry contract-principal
            (merge contract-info {
                interaction-count: (+ (get interaction-count contract-info) u1)
            })
        )
        
        (ok true)
    )
)

(define-public (verify-contract (contract-principal principal))
    (let ((contract-info (unwrap! (map-get? contract-registry contract-principal) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set contract-registry contract-principal
            (merge contract-info {is-verified: true})
        )
        
        (ok true)
    )
)

(define-public (toggle-indexing)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set indexing-enabled (not (var-get indexing-enabled)))
        (ok true)
    )
)
