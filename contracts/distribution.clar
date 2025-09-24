;; Treasure Chest Distribution Contract
;; This contract manages the distribution of digital treasure to worthy pirates

;; Define SIP-010 Fungible Token trait
(define-trait treasure-trait
    (
        (transfer (uint principal principal (optional (buff 34))) (response bool uint))
        (get-name () (response (string-ascii 32) uint))
        (get-symbol () (response (string-ascii 32) uint))
        (get-decimals () (response uint uint))
        (get-balance (principal) (response uint uint))
        (get-total-supply () (response uint uint))
        (get-token-uri () (response (optional (string-utf8 256)) uint))
    )
)

;; Pirate Error Codes
(define-constant ERR-NOT-CAPTAIN (err u200))
(define-constant ERR-TREASURE-TAKEN (err u201))
(define-constant ERR-NOT-WORTHY-PIRATE (err u202))
(define-constant ERR-INSUFFICIENT-TREASURE (err u203))
(define-constant ERR-EMPTY-CHEST (err u204))
(define-constant ERR-CHEST-LOCKED (err u205))
(define-constant ERR-NO-TREASURE-MAP (err u206))
(define-constant ERR-CURSED-TREASURE (err u207))
(define-constant ERR-INVALID-BOUNTY (err u208))
(define-constant ERR-VOYAGE-EXPIRED (err u209))
(define-constant ERR-FORBIDDEN-WATERS (err u210))

;; Treasure Constants
(define-constant MAX-TREASURE-HOARD u1000000000)
(define-constant MIN-TREASURE-PIECE u1)
(define-constant MAX-VOYAGE-LENGTH u10000)
(define-constant PIRATE-SHIP (as-contract tx-sender))

;; Captain's Variables
(define-data-var ship-captain principal tx-sender)
(define-data-var total-treasure-hoard uint u0)
(define-data-var chest-unlocked bool true)
(define-data-var voyage-end-time uint u0)
(define-data-var treasure-per-raid uint u0)
(define-data-var treasure-map (optional principal) none)

;; Pirate Records
(define-map worthy-pirates principal uint)
(define-map treasure-claimed principal uint)
(define-map crew-roster principal bool)
(define-map blessed-treasures principal bool)

;; Private treasure validation
(define-private (validate-bounty (bounty uint))
    (and 
        (>= bounty MIN-TREASURE-PIECE)
        (<= bounty MAX-TREASURE-HOARD)
    )
)

(define-private (validate-voyage-duration (duration uint))
    (<= duration MAX-VOYAGE-LENGTH)
)

(define-private (validate-pirate (pirate principal))
    (and
        (not (is-eq pirate PIRATE-SHIP))
        (not (is-eq pirate (var-get ship-captain)))
    )
)

(define-private (is-blessed-treasure (treasure principal))
    (default-to false (map-get? blessed-treasures treasure))
)

(define-private (validate-treasure-type (treasure <treasure-trait>))
    (let ((treasure-location (contract-of treasure)))
        (and 
            (is-blessed-treasure treasure-location)
            (match (contract-call? treasure get-name)
                success true
                error false)
        )
    )
)

;; Read-only treasure functions
(define-read-only (get-treasure-status (pirate principal))
    (default-to u0 (map-get? treasure-claimed pirate))
)

(define-read-only (get-treasure-map)
    (var-get treasure-map)
)

(define-read-only (is-worthy-pirate (pirate principal))
    (is-some (map-get? worthy-pirates pirate))
)

(define-read-only (get-ship-captain)
    (var-get ship-captain)
)

(define-read-only (is-crew-member (pirate principal))
    (default-to false (map-get? crew-roster pirate))
)

(define-read-only (get-treasure-info)
    (ok {
        total-hoard: (var-get total-treasure-hoard),
        chest-status: (var-get chest-unlocked),
        voyage-ends: (var-get voyage-end-time),
        bounty-per-raid: (var-get treasure-per-raid)
    })
)

;; Private pirate eligibility check
(define-private (check-pirate-worthiness (pirate principal))
    (and 
        (is-worthy-pirate pirate)
        (< (get-treasure-status pirate) (default-to u0 (map-get? worthy-pirates pirate)))
        (var-get chest-unlocked)
        (<= block-height (var-get voyage-end-time))
    )
)

;; Captain's commands
(define-public (set-treasure-map (treasure <treasure-trait>))
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (match (contract-call? treasure get-name)
                    success true
                    error false) ERR-CURSED-TREASURE)
        (let ((treasure-location (contract-of treasure)))
            (map-set blessed-treasures treasure-location true)
            (var-set treasure-map (some treasure-location))
            (ok true)
        )
    )
)

(define-public (prepare-treasure-hunt (total-bounty uint) (bounty-per-raid uint) (voyage-duration uint))
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (validate-bounty total-bounty) ERR-INVALID-BOUNTY)
        (asserts! (validate-bounty bounty-per-raid) ERR-INVALID-BOUNTY)
        (asserts! (validate-voyage-duration voyage-duration) ERR-VOYAGE-EXPIRED)
        (asserts! (>= total-bounty bounty-per-raid) ERR-INVALID-BOUNTY)
        
        (var-set total-treasure-hoard total-bounty)
        (var-set treasure-per-raid bounty-per-raid)
        (var-set voyage-end-time (+ block-height voyage-duration))
        (var-set chest-unlocked true)
        (ok true)
    )
)

(define-public (recruit-to-crew (pirate principal))
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (validate-pirate pirate) ERR-FORBIDDEN-WATERS)
        (asserts! (not (is-crew-member pirate)) ERR-TREASURE-TAKEN)
        (map-set crew-roster pirate true)
        (ok true)
    )
)

(define-public (dismiss-from-crew (pirate principal))
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (validate-pirate pirate) ERR-FORBIDDEN-WATERS)
        (asserts! (is-crew-member pirate) ERR-NOT-WORTHY-PIRATE)
        (map-delete crew-roster pirate)
        (ok true)
    )
)

(define-public (grant-treasure-rights (pirate principal) (bounty uint))
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (validate-pirate pirate) ERR-FORBIDDEN-WATERS)
        (asserts! (validate-bounty bounty) ERR-INVALID-BOUNTY)
        (map-set worthy-pirates pirate bounty)
        (ok true)
    )
)

(define-public (raid-treasure-chest (treasure <treasure-trait>))
    (let (
        (raider tx-sender)
        (entitled-treasure (default-to u0 (map-get? worthy-pirates raider)))
        (already-claimed (get-treasure-status raider))
        (treasure-source (unwrap! (var-get treasure-map) ERR-NO-TREASURE-MAP))
    )
        (asserts! (validate-pirate raider) ERR-FORBIDDEN-WATERS)
        (asserts! (validate-treasure-type treasure) ERR-CURSED-TREASURE)
        (asserts! (is-eq treasure-source (contract-of treasure)) ERR-CURSED-TREASURE)
        (asserts! (check-pirate-worthiness raider) ERR-NOT-WORTHY-PIRATE)
        (asserts! (>= (- entitled-treasure already-claimed) (var-get treasure-per-raid)) ERR-EMPTY-CHEST)
        
        ;; Record the raid
        (map-set treasure-claimed raider (+ already-claimed (var-get treasure-per-raid)))
        
        ;; Transfer the treasure
        (as-contract
            (contract-call? treasure transfer
                (var-get treasure-per-raid)
                tx-sender
                raider
                none
            )
        )
    )
)

(define-public (lock-treasure-chest)
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (var-set chest-unlocked false)
        (ok true)
    )
)

;; Emergency captain powers
(define-public (extend-voyage (new-end-time uint))
    (begin
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (validate-voyage-duration (- new-end-time block-height)) ERR-VOYAGE-EXPIRED)
        (var-set voyage-end-time new-end-time)
        (ok true)
    )
)

(define-public (emergency-treasure-recovery (treasure <treasure-trait>) (recovery-amount uint))
    (let ((treasure-source (unwrap! (var-get treasure-map) ERR-NO-TREASURE-MAP)))
        (asserts! (is-eq tx-sender (var-get ship-captain)) ERR-NOT-CAPTAIN)
        (asserts! (validate-bounty recovery-amount) ERR-INVALID-BOUNTY)
        (asserts! (validate-treasure-type treasure) ERR-CURSED-TREASURE)
        (asserts! (is-eq (contract-of treasure) treasure-source) ERR-CURSED-TREASURE)
        (as-contract
            (contract-call? treasure transfer
                recovery-amount
                tx-sender
                (var-get ship-captain)
                none
            )
        )
    )
)