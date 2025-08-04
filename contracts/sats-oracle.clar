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