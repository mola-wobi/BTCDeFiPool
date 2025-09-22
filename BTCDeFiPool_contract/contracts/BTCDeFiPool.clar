
;; title: BTCDeFiPool
;; version: 1.0.0
;; summary: Cross-chain AMM liquidity pool enabling Bitcoin DeFi through Stacks protocols
;; description: A decentralized automated market maker (AMM) that enables Bitcoin-based DeFi operations
;;              through cross-chain liquidity pools, allowing users to provide liquidity, swap tokens,
;;              and earn fees on the Stacks blockchain.

;; traits
;; (use-trait sip-010-trait .sip-010-trait-ft-standard.sip-010-trait)

;; token definitions
(define-fungible-token pool-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INSUFFICIENT-LIQUIDITY (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-SLIPPAGE-TOO-HIGH (err u104))
(define-constant ERR-POOL-NOT-FOUND (err u105))
(define-constant ERR-ALREADY-INITIALIZED (err u106))
(define-constant ERR-NOT-INITIALIZED (err u107))
(define-constant ERR-ZERO-AMOUNT (err u108))

(define-constant FEE-RATE u30) ;; 0.3% fee
(define-constant FEE-DENOMINATOR u10000)
(define-constant MINIMUM-LIQUIDITY u1000)

;; data vars
(define-data-var pool-initialized bool false)
(define-data-var total-pool-tokens uint u0)
(define-data-var reserve-x uint u0) ;; Reserve for token X (e.g., STX)
(define-data-var reserve-y uint u0) ;; Reserve for token Y (e.g., wrapped BTC)
(define-data-var last-update-block uint u0)

;; data maps
(define-map liquidity-providers principal uint)
(define-map user-balances { user: principal, token: principal } uint)

;; public functions

;; Initialize the pool with initial liquidity
(define-public (initialize-pool (token-x-amount uint) (token-y-amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (not (var-get pool-initialized)) ERR-ALREADY-INITIALIZED)
    (asserts! (> token-x-amount u0) ERR-ZERO-AMOUNT)
    (asserts! (> token-y-amount u0) ERR-ZERO-AMOUNT)

    (var-set pool-initialized true)
    (var-set reserve-x token-x-amount)
    (var-set reserve-y token-y-amount)
    (var-set last-update-block block-height)

    (let ((initial-liquidity (+ token-x-amount token-y-amount)))
      (var-set total-pool-tokens initial-liquidity)
      (map-set liquidity-providers CONTRACT-OWNER initial-liquidity)
      (try! (ft-mint? pool-token initial-liquidity CONTRACT-OWNER))
      (ok initial-liquidity)
    )
  )
)

;; Add liquidity to the pool
(define-public (add-liquidity (token-x-amount uint) (token-y-amount uint) (min-liquidity uint))
  (begin
    (asserts! (var-get pool-initialized) ERR-NOT-INITIALIZED)
    (asserts! (> token-x-amount u0) ERR-ZERO-AMOUNT)
    (asserts! (> token-y-amount u0) ERR-ZERO-AMOUNT)

    (let (
      (current-reserve-x (var-get reserve-x))
      (current-reserve-y (var-get reserve-y))
      (total-supply (var-get total-pool-tokens))
      (liquidity-minted (min
        (/ (* token-x-amount total-supply) current-reserve-x)
        (/ (* token-y-amount total-supply) current-reserve-y)
      ))
    )
      (asserts! (>= liquidity-minted min-liquidity) ERR-SLIPPAGE-TOO-HIGH)

      (var-set reserve-x (+ current-reserve-x token-x-amount))
      (var-set reserve-y (+ current-reserve-y token-y-amount))
      (var-set total-pool-tokens (+ total-supply liquidity-minted))
      (var-set last-update-block block-height)

      (map-set liquidity-providers tx-sender
        (+ (default-to u0 (map-get? liquidity-providers tx-sender)) liquidity-minted))

      (try! (ft-mint? pool-token liquidity-minted tx-sender))
      (ok liquidity-minted)
    )
  )
)

;; Remove liquidity from the pool
(define-public (remove-liquidity (liquidity-amount uint) (min-token-x uint) (min-token-y uint))
  (begin
    (asserts! (var-get pool-initialized) ERR-NOT-INITIALIZED)
    (asserts! (> liquidity-amount u0) ERR-ZERO-AMOUNT)

    (let (
      (user-liquidity (default-to u0 (map-get? liquidity-providers tx-sender)))
      (total-supply (var-get total-pool-tokens))
      (current-reserve-x (var-get reserve-x))
      (current-reserve-y (var-get reserve-y))
      (token-x-amount (/ (* liquidity-amount current-reserve-x) total-supply))
      (token-y-amount (/ (* liquidity-amount current-reserve-y) total-supply))
    )
      (asserts! (>= user-liquidity liquidity-amount) ERR-INSUFFICIENT-BALANCE)
      (asserts! (>= token-x-amount min-token-x) ERR-SLIPPAGE-TOO-HIGH)
      (asserts! (>= token-y-amount min-token-y) ERR-SLIPPAGE-TOO-HIGH)

      (var-set reserve-x (- current-reserve-x token-x-amount))
      (var-set reserve-y (- current-reserve-y token-y-amount))
      (var-set total-pool-tokens (- total-supply liquidity-amount))
      (var-set last-update-block block-height)

      (map-set liquidity-providers tx-sender (- user-liquidity liquidity-amount))

      (try! (ft-burn? pool-token liquidity-amount tx-sender))
      (ok { token-x: token-x-amount, token-y: token-y-amount })
    )
  )
)

;; Swap token X for token Y
(define-public (swap-x-for-y (token-x-in uint) (min-token-y-out uint))
  (begin
    (asserts! (var-get pool-initialized) ERR-NOT-INITIALIZED)
    (asserts! (> token-x-in u0) ERR-ZERO-AMOUNT)

    (let (
      (current-reserve-x (var-get reserve-x))
      (current-reserve-y (var-get reserve-y))
      (token-x-in-with-fee (- token-x-in (/ (* token-x-in FEE-RATE) FEE-DENOMINATOR)))
      (token-y-out (get-amount-out token-x-in-with-fee current-reserve-x current-reserve-y))
    )
      (asserts! (>= token-y-out min-token-y-out) ERR-SLIPPAGE-TOO-HIGH)
      (asserts! (< token-y-out current-reserve-y) ERR-INSUFFICIENT-LIQUIDITY)

      (var-set reserve-x (+ current-reserve-x token-x-in))
      (var-set reserve-y (- current-reserve-y token-y-out))
      (var-set last-update-block block-height)

      (ok token-y-out)
    )
  )
)

;; Swap token Y for token X
(define-public (swap-y-for-x (token-y-in uint) (min-token-x-out uint))
  (begin
    (asserts! (var-get pool-initialized) ERR-NOT-INITIALIZED)
    (asserts! (> token-y-in u0) ERR-ZERO-AMOUNT)

    (let (
      (current-reserve-x (var-get reserve-x))
      (current-reserve-y (var-get reserve-y))
      (token-y-in-with-fee (- token-y-in (/ (* token-y-in FEE-RATE) FEE-DENOMINATOR)))
      (token-x-out (get-amount-out token-y-in-with-fee current-reserve-y current-reserve-x))
    )
      (asserts! (>= token-x-out min-token-x-out) ERR-SLIPPAGE-TOO-HIGH)
      (asserts! (< token-x-out current-reserve-x) ERR-INSUFFICIENT-LIQUIDITY)

      (var-set reserve-y (+ current-reserve-y token-y-in))
      (var-set reserve-x (- current-reserve-x token-x-out))
      (var-set last-update-block block-height)

      (ok token-x-out)
    )
  )
)

;; read only functions

;; Get pool reserves
(define-read-only (get-reserves)
  {
    reserve-x: (var-get reserve-x),
    reserve-y: (var-get reserve-y),
    total-supply: (var-get total-pool-tokens)
  }
)

;; Get user liquidity balance
(define-read-only (get-user-liquidity (user principal))
  (default-to u0 (map-get? liquidity-providers user))
)

;; Calculate output amount for a given input (AMM formula)
(define-read-only (get-amount-out (amount-in uint) (reserve-in uint) (reserve-out uint))
  (if (or (is-eq amount-in u0) (is-eq reserve-in u0) (is-eq reserve-out u0))
    u0
    (let (
      (numerator (* amount-in reserve-out))
      (denominator (+ reserve-in amount-in))
    )
      (/ numerator denominator)
    )
  )
)

;; Get quote for swapping token X to Y
(define-read-only (get-quote-x-to-y (token-x-amount uint))
  (let (
    (current-reserve-x (var-get reserve-x))
    (current-reserve-y (var-get reserve-y))
    (amount-with-fee (- token-x-amount (/ (* token-x-amount FEE-RATE) FEE-DENOMINATOR)))
  )
    (get-amount-out amount-with-fee current-reserve-x current-reserve-y)
  )
)

;; Get quote for swapping token Y to X
(define-read-only (get-quote-y-to-x (token-y-amount uint))
  (let (
    (current-reserve-x (var-get reserve-x))
    (current-reserve-y (var-get reserve-y))
    (amount-with-fee (- token-y-amount (/ (* token-y-amount FEE-RATE) FEE-DENOMINATOR)))
  )
    (get-amount-out amount-with-fee current-reserve-y current-reserve-x)
  )
)

;; Check if pool is initialized
(define-read-only (is-pool-initialized)
  (var-get pool-initialized)
)

;; Get pool statistics
(define-read-only (get-pool-stats)
  {
    initialized: (var-get pool-initialized),
    reserve-x: (var-get reserve-x),
    reserve-y: (var-get reserve-y),
    total-supply: (var-get total-pool-tokens),
    last-update: (var-get last-update-block),
    fee-rate: FEE-RATE,
    fee-denominator: FEE-DENOMINATOR
  }
)

;; private functions

;; Helper function to get minimum of two values
(define-private (min (a uint) (b uint))
  (if (<= a b) a b)
)

;; Helper function to calculate absolute difference
(define-private (abs-diff (a uint) (b uint))
  (if (>= a b) (- a b) (- b a))
)
