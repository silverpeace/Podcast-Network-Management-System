;; Advertising Manager Contract
;; Handles advertising inventory management and sales

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-NOT-FOUND (err u202))
(define-constant ERR-INSUFFICIENT-FUNDS (err u203))
(define-constant ERR-SLOT-UNAVAILABLE (err u204))

;; Data Variables
(define-data-var next-ad-slot-id uint u1)
(define-data-var base-ad-rate uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map ad-slots
  { slot-id: uint }
  {
    podcast-id: uint,
    slot-type: (string-ascii 20),
    duration: uint,
    price: uint,
    available: bool,
    episode-number: uint,
    scheduled-date: uint
  }
)

(define-map ad-purchases
  { purchase-id: uint }
  {
    slot-id: uint,
    advertiser: principal,
    campaign-name: (string-ascii 100),
    purchase-date: uint,
    amount-paid: uint,
    status: (string-ascii 20)
  }
)

(define-map podcast-ad-inventory
  { podcast-id: uint }
  { slot-ids: (list 100 uint) }
)

(define-data-var next-purchase-id uint u1)

;; Public Functions

(define-public (create-ad-slot (podcast-id uint) (slot-type (string-ascii 20)) (duration uint) (episode-number uint) (scheduled-date uint))
  (let
    (
      (slot-id (var-get next-ad-slot-id))
      (price (calculate-ad-price duration slot-type))
    )
    (asserts! (> duration u0) ERR-INVALID-INPUT)
    (asserts! (> (len slot-type) u0) ERR-INVALID-INPUT)

    (map-set ad-slots
      { slot-id: slot-id }
      {
        podcast-id: podcast-id,
        slot-type: slot-type,
        duration: duration,
        price: price,
        available: true,
        episode-number: episode-number,
        scheduled-date: scheduled-date
      }
    )

    (let
      (
        (current-inventory (default-to { slot-ids: (list) } (map-get? podcast-ad-inventory { podcast-id: podcast-id })))
        (updated-inventory (unwrap! (as-max-len? (append (get slot-ids current-inventory) slot-id) u100) ERR-INVALID-INPUT))
      )
      (map-set podcast-ad-inventory
        { podcast-id: podcast-id }
        { slot-ids: updated-inventory }
      )
    )

    (var-set next-ad-slot-id (+ slot-id u1))
    (ok slot-id)
  )
)

(define-public (purchase-ad-slot (slot-id uint) (campaign-name (string-ascii 100)))
  (let
    (
      (slot (unwrap! (map-get? ad-slots { slot-id: slot-id }) ERR-NOT-FOUND))
      (purchase-id (var-get next-purchase-id))
      (price (get price slot))
    )
    (asserts! (get available slot) ERR-SLOT-UNAVAILABLE)
    (asserts! (> (len campaign-name) u0) ERR-INVALID-INPUT)

    ;; Mark slot as unavailable
    (map-set ad-slots
      { slot-id: slot-id }
      (merge slot { available: false })
    )

    ;; Record purchase
    (map-set ad-purchases
      { purchase-id: purchase-id }
      {
        slot-id: slot-id,
        advertiser: tx-sender,
        campaign-name: campaign-name,
        purchase-date: block-height,
        amount-paid: price,
        status: "active"
      }
    )

    (var-set next-purchase-id (+ purchase-id u1))
    (ok purchase-id)
  )
)

(define-public (update-ad-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-rate u0) ERR-INVALID-INPUT)
    (var-set base-ad-rate new-rate)
    (ok true)
  )
)

(define-public (cancel-ad-purchase (purchase-id uint))
  (let
    (
      (purchase (unwrap! (map-get? ad-purchases { purchase-id: purchase-id }) ERR-NOT-FOUND))
      (slot-id (get slot-id purchase))
      (slot (unwrap! (map-get? ad-slots { slot-id: slot-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get advertiser purchase)) ERR-NOT-AUTHORIZED)

    ;; Mark slot as available again
    (map-set ad-slots
      { slot-id: slot-id }
      (merge slot { available: true })
    )

    ;; Update purchase status
    (map-set ad-purchases
      { purchase-id: purchase-id }
      (merge purchase { status: "cancelled" })
    )

    (ok true)
  )
)

;; Private Functions

(define-private (calculate-ad-price (duration uint) (slot-type (string-ascii 20)))
  (let
    (
      (base-rate (var-get base-ad-rate))
      (duration-multiplier (if (> duration u30) u2 u1))
      (type-multiplier (if (is-eq slot-type "pre-roll") u3 (if (is-eq slot-type "mid-roll") u2 u1)))
    )
    (* base-rate (* duration-multiplier type-multiplier))
  )
)

;; Read-only Functions

(define-read-only (get-ad-slot (slot-id uint))
  (map-get? ad-slots { slot-id: slot-id })
)

(define-read-only (get-ad-purchase (purchase-id uint))
  (map-get? ad-purchases { purchase-id: purchase-id })
)

(define-read-only (get-podcast-inventory (podcast-id uint))
  (map-get? podcast-ad-inventory { podcast-id: podcast-id })
)

(define-read-only (get-current-ad-rate)
  (var-get base-ad-rate)
)
