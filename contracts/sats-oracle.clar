;; SatsOracle: Professional Bitcoin Price Prediction Platform
;;
;; Summary:
;; A sophisticated decentralized prediction market built on Stacks that enables
;; users to stake STX tokens on Bitcoin price movements. Features oracle-based
;; price resolution, proportional reward distribution, and automated fee collection.
;;
;; Description:
;; SatsOracle transforms Bitcoin price speculation into a transparent, trustless
;; prediction market. Users can create time-bound markets with specific price points
;; and stake STX on whether Bitcoin will move up or down. Winners receive proportional
;; rewards based on their stake percentage, while the platform collects a small fee
;; for maintenance. Perfect for traders, analysts, and Bitcoin enthusiasts who want
;; to monetize their market insights through decentralized prediction mechanics.
;;
;; Features:
;; - Decentralized market creation with customizable time windows
;; - Oracle-verified Bitcoin price settlements
;; - Proportional reward distribution system
;; - Built-in fee mechanism for platform sustainability
;; - Comprehensive admin controls for market parameters
;; - Full transparency through on-chain data storage
;;
;; Version: 1.0.0
;; Network: Stacks Blockchain (Bitcoin Layer 2)

;; CONSTANTS & ERROR CODES

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_PREDICTION (err u102))
(define-constant ERR_MARKET_CLOSED (err u103))
(define-constant ERR_ALREADY_CLAIMED (err u104))
(define-constant ERR_INSUFFICIENT_BALANCE (err u105))
(define-constant ERR_INVALID_PARAMETER (err u106))

;; DATA VARIABLES

(define-data-var oracle-address principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
(define-data-var minimum-stake uint u1000000) ;; 1 STX minimum stake
(define-data-var fee-percentage uint u2) ;; 2% platform fee
(define-data-var market-counter uint u0)

;; DATA MAPS

(define-map markets
  uint
  {
    start-price: uint,
    end-price: uint,
    total-up-stake: uint,
    total-down-stake: uint,
    start-block: uint,
    end-block: uint,
    resolved: bool
  }
)

(define-map user-predictions
  { market-id: uint, user: principal }
  { prediction: (string-ascii 4), stake: uint, claimed: bool }
)

;; CORE PUBLIC FUNCTIONS

;; Create a new prediction market
(define-public (create-market (start-price uint) (start-block uint) (end-block uint))
  (let
    ((market-id (var-get market-counter)))
    
    ;; Validation checks
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (asserts! (> end-block start-block) ERR_INVALID_PARAMETER)
    (asserts! (> start-price u0) ERR_INVALID_PARAMETER)
    
    ;; Create new market
    (map-set markets market-id
      {
        start-price: start-price,
        end-price: u0,
        total-up-stake: u0,
        total-down-stake: u0,
        start-block: start-block,
        end-block: end-block,
        resolved: false
      }
    )
    
    ;; Increment counter and return market ID
    (var-set market-counter (+ market-id u1))
    (ok market-id)
  )
)

;; Place a prediction on market direction
(define-public (make-prediction (market-id uint) (prediction (string-ascii 4)) (stake uint))
  (let
    (
      (market (unwrap! (map-get? markets market-id) ERR_NOT_FOUND))
      (current-block block-height)
    )
    
    ;; Validation checks
    (asserts! (and (>= current-block (get start-block market)) 
                   (< current-block (get end-block market))) ERR_MARKET_CLOSED)
    (asserts! (or (is-eq prediction "up") (is-eq prediction "down")) ERR_INVALID_PREDICTION)
    (asserts! (>= stake (var-get minimum-stake)) ERR_INVALID_PREDICTION)
    (asserts! (<= stake (stx-get-balance tx-sender)) ERR_INSUFFICIENT_BALANCE)
    
    ;; Transfer stake to contract
    (try! (stx-transfer? stake tx-sender (as-contract tx-sender)))
    
    ;; Record user prediction
    (map-set user-predictions { market-id: market-id, user: tx-sender }
      { prediction: prediction, stake: stake, claimed: false }
    )
    
    ;; Update market totals
    (map-set markets market-id
      (merge market
        {
          total-up-stake: (if (is-eq prediction "up")
                            (+ (get total-up-stake market) stake)
                            (get total-up-stake market)),
          total-down-stake: (if (is-eq prediction "down")
                              (+ (get total-down-stake market) stake)
                              (get total-down-stake market))
        }
      )
    )
    
    (ok true)
  )
)