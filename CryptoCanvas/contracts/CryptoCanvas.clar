;; CryptoCanvas - Generative Digital Art Creation Platform Smart Contract
;; A decentralized platform for creating and minting generative digital art NFTs on Stacks

;; Note: This contract implements SIP-009 NFT standard functions
;; For production, you would typically use: (use-trait nft-trait .nft-trait)

;; Constants
(define-constant GALLERY_ADMIN tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_ALREADY_EXISTS (err u402))
(define-constant ERR_NOT_FOUND (err u403))
(define-constant ERR_INSUFFICIENT_FUNDS (err u404))
(define-constant ERR_TEMPLATE_UNAVAILABLE (err u405))
(define-constant ERR_MAX_SUPPLY_REACHED (err u406))

;; Data Variables
(define-data-var next-canvas-id uint u1)
(define-data-var gallery-fee-percentage uint u500) ;; 5% in basis points
(define-data-var max-canvas-supply uint u10000)

;; Data Maps
(define-map artist-canvas-count principal uint)
(define-map canvas-token-uri uint (string-ascii 256))
(define-map canvas-template-id uint (string-ascii 64))
(define-map canvas-generation-params uint uint)
(define-map canvas-artist uint principal)
(define-map artist-commission-rate uint uint) ;; Royalty percentage in basis points

;; Art Template registry
(define-map art-templates (string-ascii 64) {
    creator: principal,
    template-title: (string-ascii 64),
    template-details: (string-ascii 256),
    usage-cost: uint,
    is-active: bool
})

(define-map template-deployment-count (string-ascii 64) uint)

;; NFT Implementation
(define-non-fungible-token cryptocanvas-nft uint)

;; Get last token ID
(define-read-only (get-latest-canvas-id)
    (ok (- (var-get next-canvas-id) u1))
)

;; Get token URI
(define-read-only (get-canvas-token-uri (canvas-id uint))
    (ok (map-get? canvas-token-uri canvas-id))
)

;; Get NFT owner
(define-read-only (get-canvas-owner (canvas-id uint))
    (ok (nft-get-owner? cryptocanvas-nft canvas-id))
)

;; Transfer NFT
(define-public (transfer-canvas (canvas-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
        (asserts! (is-some (nft-get-owner? cryptocanvas-nft canvas-id)) ERR_NOT_FOUND)
        (nft-transfer? cryptocanvas-nft canvas-id sender recipient)
    )
)

;; Register a new digital art generation template
(define-public (register-art-template 
    (template-id (string-ascii 64))
    (template-title (string-ascii 64))
    (template-details (string-ascii 256))
    (usage-cost uint))
    (let ((existing-template (map-get? art-templates template-id)))
        (asserts! (is-none existing-template) ERR_ALREADY_EXISTS)
        (ok (map-set art-templates template-id {
            creator: tx-sender,
            template-title: template-title,
            template-details: template-details,
            usage-cost: usage-cost,
            is-active: true
        }))
    )
)

;; Get art template details
(define-read-only (get-art-template (template-id (string-ascii 64)))
    (map-get? art-templates template-id)
)

;; Mint a new generative digital art NFT
(define-public (create-canvas 
    (template-id (string-ascii 64))
    (generation-params uint)
    (token-uri (string-ascii 256))
    (artist-commission-percentage uint))
    (let (
        (canvas-id (var-get next-canvas-id))
        (template-data (unwrap! (map-get? art-templates template-id) ERR_TEMPLATE_UNAVAILABLE))
        (template-fee (get usage-cost template-data))
        (template-creator (get creator template-data))
        (gallery-cut (/ (* template-fee (var-get gallery-fee-percentage)) u10000))
        (creator-cut (- template-fee gallery-cut))
    )
        ;; Check if max supply reached
        (asserts! (< canvas-id (var-get max-canvas-supply)) ERR_MAX_SUPPLY_REACHED)
        
        ;; Check if template is active
        (asserts! (get is-active template-data) ERR_TEMPLATE_UNAVAILABLE)
        
        ;; Check if commission rate is valid (max 10%)
        (asserts! (<= artist-commission-percentage u1000) ERR_UNAUTHORIZED)
        
        ;; Process payment to template creator and gallery
        (if (> template-fee u0)
            (begin
                (try! (stx-transfer? creator-cut tx-sender template-creator))
                (try! (stx-transfer? gallery-cut tx-sender GALLERY_ADMIN))
            )
            true
        )
        
        ;; Mint the NFT canvas
        (try! (nft-mint? cryptocanvas-nft canvas-id tx-sender))
        
        ;; Store canvas metadata
        (map-set canvas-token-uri canvas-id token-uri)
        (map-set canvas-template-id canvas-id template-id)
        (map-set canvas-generation-params canvas-id generation-params)
        (map-set canvas-artist canvas-id tx-sender)
        (map-set artist-commission-rate canvas-id artist-commission-percentage)
        
        ;; Update tracking counters
        (var-set next-canvas-id (+ canvas-id u1))
        (map-set template-deployment-count template-id 
            (+ (default-to u0 (map-get? template-deployment-count template-id)) u1))
        (map-set artist-canvas-count tx-sender 
            (+ (default-to u0 (map-get? artist-canvas-count tx-sender)) u1))
        
        (ok canvas-id)
    )
)

;; Get canvas metadata and details
(define-read-only (get-canvas-info (canvas-id uint))
    (let (
        (template-id (map-get? canvas-template-id canvas-id))
        (generation-params (map-get? canvas-generation-params canvas-id))
        (artwork-creator (map-get? canvas-artist canvas-id))
        (commission-rate (map-get? artist-commission-rate canvas-id))
    )
        (ok {
            template: template-id,
            params: generation-params,
            artist: artwork-creator,
            commission: commission-rate
        })
    )
)

;; Get artist's canvas count
(define-read-only (get-artist-canvas-count (artist principal))
    (default-to u0 (map-get? artist-canvas-count artist))
)

;; Get template deployment statistics
(define-read-only (get-template-deployment-stats (template-id (string-ascii 64)))
    (default-to u0 (map-get? template-deployment-count template-id))
)

;; Admin function to update gallery fee percentage
(define-public (update-gallery-fee (new-percentage uint))
    (begin
        (asserts! (is-eq tx-sender GALLERY_ADMIN) ERR_UNAUTHORIZED)
        (asserts! (<= new-percentage u2000) ERR_UNAUTHORIZED) ;; Max 20%
        (ok (var-set gallery-fee-percentage new-percentage))
    )
)

;; Admin function to toggle template availability
(define-public (toggle-template-status (template-id (string-ascii 64)))
    (let ((template-data (unwrap! (map-get? art-templates template-id) ERR_TEMPLATE_UNAVAILABLE)))
        (asserts! (or 
            (is-eq tx-sender GALLERY_ADMIN) 
            (is-eq tx-sender (get creator template-data))
        ) ERR_UNAUTHORIZED)
        (ok (map-set art-templates template-id 
            (merge template-data { is-active: (not (get is-active template-data)) })
        ))
    )
)

;; Get gallery statistics
(define-read-only (get-gallery-metrics)
    (ok {
        total-canvases-created: (- (var-get next-canvas-id) u1),
        max-canvas-supply: (var-get max-canvas-supply),
        current-gallery-fee: (var-get gallery-fee-percentage)
    })
)