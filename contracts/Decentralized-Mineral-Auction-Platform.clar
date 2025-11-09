(define-constant contract-owner tx-sender)

(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-auction-ended (err u103))
(define-constant err-auction-not-ended (err u104))
(define-constant err-insufficient-bid (err u105))
(define-constant err-already-finalized (err u106))
(define-constant err-no-bids (err u107))
(define-constant err-auction-cancelled (err u108))
(define-constant extension-blocks u10)

(define-data-var next-auction-id uint u1)

(define-map auctions
  uint
  {
    seller: principal,
    mineral-type: (string-ascii 100),
    description: (string-ascii 500),
    min-bid: uint,
    reserve-price: uint,
    end-block: uint,
    highest-bid: uint,
    highest-bidder: (optional principal),
    finalized: bool
  }
)

(define-map bids 
  { auction-id: uint, bidder: principal }
  { amount: uint, block: uint }
)

(define-map escrow
  { auction-id: uint, bidder: principal }
  uint
)

(define-map auction-cancellations
  uint
  bool
)

(define-public (create-auction
  (mineral-type (string-ascii 100))
  (description (string-ascii 500))
  (min-bid uint)
  (reserve-price uint)
  (duration uint))
  (let ((auction-id (var-get next-auction-id)))
    (map-set auctions auction-id
      {
        seller: tx-sender,
        mineral-type: mineral-type,
        description: description,
        min-bid: min-bid,
        reserve-price: reserve-price,
        end-block: (+ stacks-block-height duration),
        highest-bid: u0,
        highest-bidder: none,
        finalized: false
      })
    (var-set next-auction-id (+ auction-id u1))
    (ok auction-id)))

(define-public (place-bid (auction-id uint) (bid-amount uint))
  (let ((auction (unwrap! (map-get? auctions auction-id) err-not-found))
        (current-escrow (default-to u0 (map-get? escrow { auction-id: auction-id, bidder: tx-sender }))))
    (asserts! (< stacks-block-height (get end-block auction)) err-auction-ended)
    (asserts! (not (get finalized auction)) err-already-finalized)
    (asserts! (>= bid-amount (get min-bid auction)) err-insufficient-bid)
    (asserts! (> bid-amount (get highest-bid auction)) err-insufficient-bid)
    
    (try! (stx-transfer? (- bid-amount current-escrow) tx-sender (as-contract tx-sender)))
    
    (map-set escrow { auction-id: auction-id, bidder: tx-sender } bid-amount)
    (map-set bids { auction-id: auction-id, bidder: tx-sender } 
      { amount: bid-amount, block: stacks-block-height })
    
    (let ((updated-auction (merge auction {
      highest-bid: bid-amount,
      highest-bidder: (some tx-sender)
    })))
    (map-set auctions auction-id updated-auction)
    (if (>= stacks-block-height (- (get end-block updated-auction) extension-blocks))
      (map-set auctions auction-id (merge updated-auction { end-block: (+ stacks-block-height extension-blocks) }))
      true)
    (ok true))))

(define-public (finalize-auction (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions auction-id) err-not-found)))
    (asserts! (>= stacks-block-height (get end-block auction)) err-auction-not-ended)
    (asserts! (not (get finalized auction)) err-already-finalized)

    (match (get highest-bidder auction)
      winner
      (if (>= (get highest-bid auction) (get reserve-price auction))
        (begin
          (try! (as-contract (stx-transfer? (get highest-bid auction) tx-sender (get seller auction))))
          (map-set auctions auction-id (merge auction { finalized: true }))
          (ok winner))
        (begin
          (map-set auctions auction-id (merge auction { finalized: true }))
          err-no-bids))
      (begin
        (map-set auctions auction-id (merge auction { finalized: true }))
        err-no-bids))))

(define-public (withdraw-losing-bid (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions auction-id) err-not-found))
        (escrow-amount (unwrap! (map-get? escrow { auction-id: auction-id, bidder: tx-sender }) err-not-found)))
    (asserts! (get finalized auction) err-auction-not-ended)
    (asserts! (not (is-eq tx-sender (default-to tx-sender (get highest-bidder auction)))) err-unauthorized)

    (try! (as-contract (stx-transfer? escrow-amount tx-sender tx-sender)))
    (map-delete escrow { auction-id: auction-id, bidder: tx-sender })

    (ok true)))

(define-public (cancel-auction (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions auction-id) err-not-found)))
    (asserts! (is-eq tx-sender (get seller auction)) err-unauthorized)
    (asserts! (not (get finalized auction)) err-already-finalized)
    (asserts! (< stacks-block-height (get end-block auction)) err-auction-ended)
    (asserts! (is-none (get highest-bidder auction)) err-unauthorized)

    (map-set auction-cancellations auction-id true)
    (map-set auctions auction-id (merge auction { finalized: true }))

    (ok true)))

(define-read-only (get-auction (auction-id uint))
  (map-get? auctions auction-id))

(define-read-only (get-bid (auction-id uint) (bidder principal))
  (map-get? bids { auction-id: auction-id, bidder: bidder }))

(define-read-only (get-escrow-balance (auction-id uint) (bidder principal))
  (map-get? escrow { auction-id: auction-id, bidder: bidder }))

(define-read-only (get-current-auction-id)
  (- (var-get next-auction-id) u1))

(define-read-only (is-auction-active (auction-id uint))
  (match (map-get? auctions auction-id)
    auction (and (< stacks-block-height (get end-block auction)) (not (get finalized auction)))
    false))

(define-read-only (get-auction-winner (auction-id uint))
  (match (map-get? auctions auction-id)
    auction 
    (if (get finalized auction)
      (get highest-bidder auction)
      none)
    none))

(define-read-only (get-time-remaining (auction-id uint))
  (match (map-get? auctions auction-id)
    auction 
    (if (< stacks-block-height (get end-block auction))
      (some (- (get end-block auction) stacks-block-height))
      (some u0))
    none))

(define-read-only (get-all-bids-for-auction (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions auction-id) none)))
    (some {
      auction-id: auction-id,
      highest-bid: (get highest-bid auction),
      highest-bidder: (get highest-bidder auction),
      total-bids: u1
    })))

(define-read-only (is-auction-cancelled (auction-id uint))
  (default-to false (map-get? auction-cancellations auction-id)))
