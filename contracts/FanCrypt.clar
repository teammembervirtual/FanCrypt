;; FanCrypt - Cryptocurrency Price Movement Betting Contract
;; Users can bet on whether crypto prices will go up or down within specified time periods

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_BET (err u101))
(define-constant ERR_BET_CLOSED (err u102))
(define-constant ERR_BET_NOT_FOUND (err u103))
(define-constant ERR_ALREADY_RESOLVED (err u104))
(define-constant ERR_NOT_EXPIRED (err u105))
(define-constant ERR_INSUFFICIENT_FUNDS (err u106))

;; Data Variables
(define-data-var next-bet-id uint u1)
(define-data-var contract-balance uint u0)

;; Data Maps
(define-map bets
  { bet-id: uint }
  {
    creator: principal,
    asset-symbol: (string-ascii 10),
    prediction: bool, ;; true = price up, false = price down
    amount: uint,
    start-price: uint,
    end-price: (optional uint),
    start-block: uint,
    end-block: uint,
    resolved: bool,
    winner: (optional principal)
  }
)

(define-map user-bets
  { user: principal, bet-id: uint }
  {
    prediction: bool,
    amount: uint,
    claimed: bool
  }
)

(define-map bet-participants
  { bet-id: uint }
  {
    up-bets: uint,
    down-bets: uint,
    total-amount: uint
  }
)

;; Read-only functions
(define-read-only (get-bet (bet-id uint))
  (map-get? bets { bet-id: bet-id })
)

(define-read-only (get-user-bet (user principal) (bet-id uint))
  (map-get? user-bets { user: user, bet-id: bet-id })
)

(define-read-only (get-bet-stats (bet-id uint))
  (map-get? bet-participants { bet-id: bet-id })
)

(define-read-only (get-next-bet-id)
  (var-get next-bet-id)
)

(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

;; Public functions
(define-public (create-bet (asset-symbol (string-ascii 10)) (start-price uint) (duration uint))
  (let
    (
      (bet-id (var-get next-bet-id))
      (end-block (+ block-height duration))
    )
    (asserts! (> duration u0) ERR_INVALID_BET)
    (asserts! (> start-price u0) ERR_INVALID_BET)

    (map-set bets
      { bet-id: bet-id }
      {
        creator: tx-sender,
        asset-symbol: asset-symbol,
        prediction: true,
        amount: u0,
        start-price: start-price,
        end-price: none,
        start-block: block-height,
        end-block: end-block,
        resolved: false,
        winner: none
      }
    )

    (map-set bet-participants
      { bet-id: bet-id }
      {
        up-bets: u0,
        down-bets: u0,
        total-amount: u0
      }
    )

    (var-set next-bet-id (+ bet-id u1))
    (ok bet-id)
  )
)

(define-public (place-bet (bet-id uint) (prediction bool) (amount uint))
  (let
    (
      (bet-info (unwrap! (get-bet bet-id) ERR_BET_NOT_FOUND))
      (current-stats (default-to 
        { up-bets: u0, down-bets: u0, total-amount: u0 }
        (get-bet-stats bet-id)
      ))
    )
    (asserts! (< block-height (get end-block bet-info)) ERR_BET_CLOSED)
    (asserts! (not (get resolved bet-info)) ERR_ALREADY_RESOLVED)
    (asserts! (> amount u0) ERR_INVALID_BET)

    ;; Transfer STX from user to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    ;; Update user bet
    (map-set user-bets
      { user: tx-sender, bet-id: bet-id }
      {
        prediction: prediction,
        amount: amount,
        claimed: false
      }
    )

    ;; Update bet statistics
    (map-set bet-participants
      { bet-id: bet-id }
      {
        up-bets: (if prediction (+ (get up-bets current-stats) amount) (get up-bets current-stats)),
        down-bets: (if prediction (get down-bets current-stats) (+ (get down-bets current-stats) amount)),
        total-amount: (+ (get total-amount current-stats) amount)
      }
    )

    (var-set contract-balance (+ (var-get contract-balance) amount))
    (ok true)
  )
)

(define-public (resolve-bet (bet-id uint) (end-price uint))
  (let
    (
      (bet-info (unwrap! (get-bet bet-id) ERR_BET_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (>= block-height (get end-block bet-info)) ERR_NOT_EXPIRED)
    (asserts! (not (get resolved bet-info)) ERR_ALREADY_RESOLVED)
    (asserts! (> end-price u0) ERR_INVALID_BET)

    (let
      (
        (price-went-up (> end-price (get start-price bet-info)))
      )
      (map-set bets
        { bet-id: bet-id }
        (merge bet-info {
          end-price: (some end-price),
          resolved: true,
          winner: (some (if price-went-up tx-sender tx-sender))
        })
      )
      (ok price-went-up)
    )
  )
)

(define-public (claim-winnings (bet-id uint))
  (let
    (
      (bet-info (unwrap! (get-bet bet-id) ERR_BET_NOT_FOUND))
      (user-bet-info (unwrap! (get-user-bet tx-sender bet-id) ERR_BET_NOT_FOUND))
      (bet-stats (unwrap! (get-bet-stats bet-id) ERR_BET_NOT_FOUND))
    )
    (asserts! (get resolved bet-info) ERR_NOT_EXPIRED)
    (asserts! (not (get claimed user-bet-info)) ERR_ALREADY_RESOLVED)

    (let
      (
        (end-price (unwrap! (get end-price bet-info) ERR_NOT_EXPIRED))
        (price-went-up (> end-price (get start-price bet-info)))
        (user-won (is-eq price-went-up (get prediction user-bet-info)))
      )
      (if user-won
        (let
          (
            (winning-pool (if price-went-up (get up-bets bet-stats) (get down-bets bet-stats)))
            (total-pool (get total-amount bet-stats))
            (user-share (get amount user-bet-info))
            (winnings (/ (* total-pool user-share) winning-pool))
          )
          (try! (as-contract (stx-transfer? winnings tx-sender tx-sender)))
          (map-set user-bets
            { user: tx-sender, bet-id: bet-id }
            (merge user-bet-info { claimed: true })
          )
          (var-set contract-balance (- (var-get contract-balance) winnings))
          (ok winnings)
        )
        (ok u0)
      )
    )
  )
)

;; Admin functions
(define-public (emergency-withdraw)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (let
      (
        (balance (var-get contract-balance))
      )
      (try! (as-contract (stx-transfer? balance tx-sender CONTRACT_OWNER)))
      (var-set contract-balance u0)
      (ok balance)
    )
  )
)
