;; VoltexProtocol - Decentralized Energy Credit Exchange with Adaptive Market Mechanics

;; Define constants
(define-constant protocol-administrator tx-sender)
(define-constant err-unauthorized-access (err u100))
(define-constant err-insufficient-reserves (err u101))
(define-constant err-invalid-quantity (err u102))
(define-constant err-transaction-failure (err u103))
(define-constant err-participant-not-verified (err u104))
(define-constant err-invalid-rate (err u105))
(define-constant err-duplicate-verification (err u106))
(define-constant err-verification-not-found (err u107))

;; Define data variables
(define-data-var kilowatt-credit-rate uint u100)
(define-data-var cumulative-exchange-volume uint u0)
(define-data-var volatility-trigger-threshold uint u1000)
(define-data-var adaptive-rate-modifier uint u5)

;; Define data maps
(define-map participant-stx-reserves principal uint)
(define-map participant-kilowatt-credits principal uint)
(define-map verified-participants principal bool)

;; Private function to verify participant status
(define-private (validate-participant-status (participant principal))
  (default-to false (map-get? verified-participants participant)))

;; Private function to recalibrate market rate based on exchange velocity
(define-private (recalibrate-market-rate)
  (let (
    (active-rate (var-get kilowatt-credit-rate))
    (volume-processed (var-get cumulative-exchange-volume))
    (trigger-point (var-get volatility-trigger-threshold))
    (rate-modifier (var-get adaptive-rate-modifier))
  )
    (if (>= volume-processed trigger-point)
      (let (
        (rate-increment (/ (* active-rate rate-modifier) u100))
        (recalibrated-rate (+ active-rate rate-increment))
      )
        (var-set kilowatt-credit-rate recalibrated-rate)
        (var-set cumulative-exchange-volume u0)
        recalibrated-rate
      )
      active-rate
    )
  )
)

;; Public function to acquire kilowatt credits
(define-public (acquire-kilowatt-credits (quantity uint))
  (let (
    (transaction-cost (* quantity (var-get kilowatt-credit-rate)))
  )
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (validate-participant-status tx-sender) err-participant-not-verified)
    (asserts! (>= (stx-get-balance tx-sender) transaction-cost) err-insufficient-reserves)
    (try! (stx-transfer? transaction-cost tx-sender protocol-administrator))
    (map-set participant-kilowatt-credits tx-sender 
      (+ (default-to u0 (map-get? participant-kilowatt-credits tx-sender)) quantity))
    (var-set cumulative-exchange-volume (+ (var-get cumulative-exchange-volume) quantity))
    (var-set kilowatt-credit-rate (recalibrate-market-rate))
    (ok true)))

;; Public function to liquidate kilowatt credits
(define-public (liquidate-kilowatt-credits (quantity uint))
  (let (
    (participant-holdings (default-to u0 (map-get? participant-kilowatt-credits tx-sender)))
    (settlement-amount (* quantity (var-get kilowatt-credit-rate)))
  )
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (validate-participant-status tx-sender) err-participant-not-verified)
    (asserts! (>= participant-holdings quantity) err-insufficient-reserves)
    (map-set participant-kilowatt-credits tx-sender (- participant-holdings quantity))
    (try! (as-contract (stx-transfer? settlement-amount protocol-administrator tx-sender)))
    (var-set cumulative-exchange-volume (+ (var-get cumulative-exchange-volume) quantity))
    (var-set kilowatt-credit-rate (recalibrate-market-rate))
    (ok true)))

;; Admin function to override kilowatt credit rate
(define-public (override-credit-rate (updated-rate uint))
  (begin
    (asserts! (is-eq tx-sender protocol-administrator) err-unauthorized-access)
    (asserts! (> updated-rate u0) err-invalid-rate)
    (ok (var-set kilowatt-credit-rate updated-rate))))

;; Admin function to configure adaptive pricing parameters
(define-public (configure-adaptive-parameters (updated-threshold uint) (updated-modifier uint))
  (begin
    (asserts! (is-eq tx-sender protocol-administrator) err-unauthorized-access)
    (asserts! (> updated-threshold u0) err-invalid-quantity)
    (asserts! (and (> updated-modifier u0) (<= updated-modifier u100)) err-invalid-quantity)
    (var-set volatility-trigger-threshold updated-threshold)
    (var-set adaptive-rate-modifier updated-modifier)
    (ok true)))

;; Admin function to verify new participant
(define-public (verify-participant (participant principal))
  (begin
    (asserts! (is-eq tx-sender protocol-administrator) err-unauthorized-access)
    (asserts! (not (validate-participant-status participant)) err-duplicate-verification)
    (ok (map-set verified-participants participant true))))

;; Admin function to revoke participant verification
(define-public (revoke-participant-verification (participant principal))
  (begin
    (asserts! (is-eq tx-sender protocol-administrator) err-unauthorized-access)
    (asserts! (validate-participant-status participant) err-verification-not-found)
    (ok (map-delete verified-participants participant))))

;; Read-only function to query current credit rate
(define-read-only (query-kilowatt-credit-rate)
  (ok (var-get kilowatt-credit-rate)))

;; Read-only function to query participant credit holdings
(define-read-only (query-participant-holdings (participant principal))
  (ok (default-to u0 (map-get? participant-kilowatt-credits participant))))

;; Read-only function to query participant verification status
(define-read-only (query-verification-status (participant principal))
  (ok (validate-participant-status participant)))

;; Read-only function to query cumulative exchange volume
(define-read-only (query-cumulative-volume)
  (ok (var-get cumulative-exchange-volume)))

;; Read-only function to query adaptive pricing configuration
(define-read-only (query-adaptive-configuration)
  (ok {
    threshold: (var-get volatility-trigger-threshold),
    modifier: (var-get adaptive-rate-modifier)
  }))