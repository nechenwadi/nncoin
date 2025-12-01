;; title: nncoin
;; version: 1.0.0
;; summary: Simple fungible token for the nncoin project.
;; description: Example fungible token with configurable owner, minting, and transfer logic.

;; --------------------------------------------
;; token metadata
;; --------------------------------------------

(define-constant TOKEN-NAME "nncoin")
(define-constant TOKEN-SYMBOL "NNC")
(define-constant TOKEN-DECIMALS u6)

;; --------------------------------------------
;; error codes
;; --------------------------------------------

(define-constant ERR-OWNER-ALREADY-SET (err u100))
(define-constant ERR-NOT-OWNER (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-NOT-ALLOWED (err u104))

;; --------------------------------------------
;; storage
;; --------------------------------------------

;; Optional contract owner. Can only be set once.
(define-data-var contract-owner (optional principal) none)

;; Total supply of nncoin tokens.
(define-data-var total-supply uint u0)

;; Balances of each principal.
(define-map balances
  { owner: principal }
  { balance: uint })

;; --------------------------------------------
;; read-only helpers
;; --------------------------------------------

(define-read-only (get-name)
  TOKEN-NAME)

(define-read-only (get-symbol)
  TOKEN-SYMBOL)

(define-read-only (get-decimals)
  TOKEN-DECIMALS)

(define-read-only (get-total-supply)
  (var-get total-supply))

(define-read-only (get-owner)
  (var-get contract-owner))

(define-read-only (get-balance (who principal))
  (match (map-get? balances { owner: who })
    entry (get balance entry)
    u0))

;; --------------------------------------------
;; internal helpers
;; --------------------------------------------

(define-private (is-owner (who principal))
  (match (var-get contract-owner)
    owner (is-eq owner who)
    false))

(define-private (internal-mint (recipient principal) (amount uint))
  (let
    (
      (current-balance (match (map-get? balances { owner: recipient })
                          entry (get balance entry)
                          u0))
    )
    (map-set balances { owner: recipient } { balance: (+ current-balance amount) })
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok true)))

;; --------------------------------------------
;; public functions
;; --------------------------------------------

;; Set the contract owner. This can only be done once.
;; Typically you call this once after deployment with the deployer's principal.
(define-public (set-owner (owner principal))
  (match (var-get contract-owner)
    existing-owner
      ERR-OWNER-ALREADY-SET
    (begin
      (var-set contract-owner (some owner))
      (ok owner))))

;; Mint new nncoin tokens to a recipient.
;; Only the configured owner can mint.
(define-public (mint (recipient principal) (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-owner tx-sender) ERR-NOT-OWNER)
    (internal-mint recipient amount)))

;; Transfer tokens from `sender` to `recipient`.
;; The call must be initiated by the sender or the contract owner.
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts!
      (or (is-eq tx-sender sender)
          (is-owner tx-sender))
      ERR-NOT-ALLOWED)
    (let
      (
        (sender-balance (match (map-get? balances { owner: sender })
                          entry (get balance entry)
                          u0))
      )
      (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
      (map-set balances { owner: sender } { balance: (- sender-balance amount) })
      (let
        (
          (recipient-balance (match (map-get? balances { owner: recipient })
                                entry (get balance entry)
                                u0))
        )
        (map-set balances { owner: recipient } { balance: (+ recipient-balance amount) })
        (ok true)))))
