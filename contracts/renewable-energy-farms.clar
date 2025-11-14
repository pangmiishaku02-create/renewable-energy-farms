;; Renewable Energy Farms - Community Ownership Platform
;; This contract manages tokenized shares in solar and wind energy projects
;; allowing community members to own stakes and receive dividends

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-farm-inactive (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-insufficient-shares (err u107))
(define-constant err-listing-not-found (err u108))
(define-constant err-insufficient-payment (err u109))
(define-constant err-transfer-failed (err u110))
(define-constant err-no-dividends (err u111))
(define-constant err-invalid-price (err u112))
(define-constant err-cannot-buy-own-listing (err u113))

;; Minimum share purchase amount
(define-constant min-share-purchase u10)

;; Data Variables
(define-data-var farm-counter uint u0)
(define-data-var listing-counter uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% represented as 250/10000

;; Data Maps

;; Farm registry storing all renewable energy farm details
(define-map farms
  { farm-id: uint }
  {
    name: (string-ascii 100),
    capacity-watts: uint,
    total-shares: uint,
    available-shares: uint,
    share-price: uint,
    total-revenue: uint,
    total-production-kwh: uint,
    is-active: bool,
    operator: principal,
    created-at: uint,
    farm-type: (string-ascii 20)
  }
)

;; Shareholding records per user per farm
(define-map shareholdings
  { owner: principal, farm-id: uint }
  {
    shares: uint,
    total-invested: uint,
    last-dividend-claim: uint,
    purchase-timestamp: uint
  }
)

;; Revenue pool tracking for dividend distribution
(define-map revenue-pools
  { farm-id: uint }
  {
    total-revenue-collected: uint,
    total-dividends-distributed: uint,
    last-distribution-timestamp: uint,
    revenue-per-share: uint
  }
)

;; Marketplace listings for share trading
(define-map marketplace-listings
  { listing-id: uint }
  {
    seller: principal,
    farm-id: uint,
    shares-amount: uint,
    price-per-share: uint,
    total-price: uint,
    is-active: bool,
    created-at: uint
  }
)

;; Track dividend claims per user per farm
(define-map dividend-claims
  { owner: principal, farm-id: uint }
  {
    total-claimed: uint,
    last-claim-amount: uint,
    claim-count: uint
  }
)

;; User listing index for quick lookups
(define-map user-listings
  { seller: principal, farm-id: uint }
  { listing-ids: (list 50 uint) }
)

;; Farm statistics
(define-map farm-statistics
  { farm-id: uint }
  {
    total-shareholders: uint,
    total-transactions: uint,
    average-share-price: uint,
    last-transaction-timestamp: uint
  }
)

;; Read-only functions

(define-read-only (get-farm-details (farm-id uint))
  (map-get? farms { farm-id: farm-id })
)

(define-read-only (get-share-balance (owner principal) (farm-id uint))
  (default-to 
    { shares: u0, total-invested: u0, last-dividend-claim: u0, purchase-timestamp: u0 }
    (map-get? shareholdings { owner: owner, farm-id: farm-id })
  )
)

(define-read-only (get-revenue-pool (farm-id uint))
  (map-get? revenue-pools { farm-id: farm-id })
)

(define-read-only (get-marketplace-listing (listing-id uint))
  (map-get? marketplace-listings { listing-id: listing-id })
)

(define-read-only (get-total-farms)
  (var-get farm-counter)
)

(define-read-only (get-pending-dividends (owner principal) (farm-id uint))
  (let (
    (shareholding (get-share-balance owner farm-id))
    (shares (get shares shareholding))
    (revenue-pool (default-to 
      { total-revenue-collected: u0, total-dividends-distributed: u0, last-distribution-timestamp: u0, revenue-per-share: u0 }
      (get-revenue-pool farm-id)
    ))
    (revenue-per-share (get revenue-per-share revenue-pool))
    (last-claim (get last-dividend-claim shareholding))
  )
    (if (> shares u0)
      (ok (* shares (- revenue-per-share last-claim)))
      (ok u0)
    )
  )
)

(define-read-only (get-farm-statistics (farm-id uint))
  (map-get? farm-statistics { farm-id: farm-id })
)

(define-read-only (get-dividend-claim-history (owner principal) (farm-id uint))
  (map-get? dividend-claims { owner: owner, farm-id: farm-id })
)

(define-read-only (calculate-ownership-percentage (owner principal) (farm-id uint))
  (let (
    (farm (unwrap! (get-farm-details farm-id) (err err-not-found)))
    (shareholding (get-share-balance owner farm-id))
    (shares (get shares shareholding))
    (total-shares (get total-shares farm))
  )
    (if (> total-shares u0)
      (ok (/ (* shares u10000) total-shares))
      (err err-invalid-amount)
    )
  )
)

;; Public functions

;; Register a new renewable energy farm
(define-public (register-farm 
    (name (string-ascii 100))
    (capacity-watts uint)
    (total-shares uint)
    (share-price uint)
    (farm-type (string-ascii 20))
  )
  (let (
    (new-farm-id (+ (var-get farm-counter) u1))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> total-shares u0) err-invalid-amount)
    (asserts! (> share-price u0) err-invalid-price)
    (asserts! (> capacity-watts u0) err-invalid-amount)
    
    (map-set farms
      { farm-id: new-farm-id }
      {
        name: name,
        capacity-watts: capacity-watts,
        total-shares: total-shares,
        available-shares: total-shares,
        share-price: share-price,
        total-revenue: u0,
        total-production-kwh: u0,
        is-active: true,
        operator: tx-sender,
        created-at: stacks-block-height,
        farm-type: farm-type
      }
    )
    
    (map-set revenue-pools
      { farm-id: new-farm-id }
      {
        total-revenue-collected: u0,
        total-dividends-distributed: u0,
        last-distribution-timestamp: stacks-block-height,
        revenue-per-share: u0
      }
    )
    
    (map-set farm-statistics
      { farm-id: new-farm-id }
      {
        total-shareholders: u0,
        total-transactions: u0,
        average-share-price: share-price,
        last-transaction-timestamp: stacks-block-height
      }
    )
    
    (var-set farm-counter new-farm-id)
    (ok new-farm-id)
  )
)

;; Purchase shares directly from the farm
(define-public (purchase-shares (farm-id uint) (share-amount uint))
  (let (
    (farm (unwrap! (get-farm-details farm-id) err-not-found))
    (available (get available-shares farm))
    (price-per-share (get share-price farm))
    (total-cost (* share-amount price-per-share))
    (current-shareholding (get-share-balance tx-sender farm-id))
    (current-shares (get shares current-shareholding))
    (current-invested (get total-invested current-shareholding))
    (stats (unwrap! (get-farm-statistics farm-id) err-not-found))
  )
    (asserts! (get is-active farm) err-farm-inactive)
    (asserts! (>= share-amount min-share-purchase) err-invalid-amount)
    (asserts! (>= available share-amount) err-insufficient-shares)
    
    (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
    
    (map-set farms
      { farm-id: farm-id }
      (merge farm { available-shares: (- available share-amount) })
    )
    
    (map-set shareholdings
      { owner: tx-sender, farm-id: farm-id }
      {
        shares: (+ current-shares share-amount),
        total-invested: (+ current-invested total-cost),
        last-dividend-claim: u0,
        purchase-timestamp: stacks-block-height
      }
    )
    
    (map-set farm-statistics
      { farm-id: farm-id }
      (merge stats {
        total-shareholders: (if (is-eq current-shares u0) (+ (get total-shareholders stats) u1) (get total-shareholders stats)),
        total-transactions: (+ (get total-transactions stats) u1),
        last-transaction-timestamp: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Transfer shares between users
(define-public (transfer-shares (farm-id uint) (amount uint) (recipient principal))
  (let (
    (sender-balance (get-share-balance tx-sender farm-id))
    (sender-shares (get shares sender-balance))
    (recipient-balance (get-share-balance recipient farm-id))
    (recipient-shares (get shares recipient-balance))
    (farm (unwrap! (get-farm-details farm-id) err-not-found))
  )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= sender-shares amount) err-insufficient-balance)
    (asserts! (not (is-eq tx-sender recipient)) err-unauthorized)
    
    (map-set shareholdings
      { owner: tx-sender, farm-id: farm-id }
      (merge sender-balance { shares: (- sender-shares amount) })
    )
    
    (map-set shareholdings
      { owner: recipient, farm-id: farm-id }
      (merge recipient-balance { 
        shares: (+ recipient-shares amount),
        purchase-timestamp: (if (is-eq recipient-shares u0) stacks-block-height (get purchase-timestamp recipient-balance))
      })
    )
    
    (ok true)
  )
)

;; Update energy production and add revenue
(define-public (update-production (farm-id uint) (production-kwh uint) (revenue-amount uint))
  (let (
    (farm (unwrap! (get-farm-details farm-id) err-not-found))
    (revenue-pool (unwrap! (get-revenue-pool farm-id) err-not-found))
    (total-shares (get total-shares farm))
    (sold-shares (- total-shares (get available-shares farm)))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get is-active farm) err-farm-inactive)
    
    (map-set farms
      { farm-id: farm-id }
      (merge farm {
        total-production-kwh: (+ (get total-production-kwh farm) production-kwh),
        total-revenue: (+ (get total-revenue farm) revenue-amount)
      })
    )
    
    (if (> sold-shares u0)
      (map-set revenue-pools
        { farm-id: farm-id }
        (merge revenue-pool {
          total-revenue-collected: (+ (get total-revenue-collected revenue-pool) revenue-amount),
          revenue-per-share: (+ (get revenue-per-share revenue-pool) (/ revenue-amount sold-shares))
        })
      )
      true
    )
    
    (ok true)
  )
)

;; Claim accumulated dividends
(define-public (claim-dividends (farm-id uint))
  (let (
    (pending (unwrap! (get-pending-dividends tx-sender farm-id) err-no-dividends))
    (shareholding (get-share-balance tx-sender farm-id))
    (revenue-pool (unwrap! (get-revenue-pool farm-id) err-not-found))
    (claim-history (default-to 
      { total-claimed: u0, last-claim-amount: u0, claim-count: u0 }
      (get-dividend-claim-history tx-sender farm-id)
    ))
  )
    (asserts! (> pending u0) err-no-dividends)
    (asserts! (> (get shares shareholding) u0) err-insufficient-balance)
    
    (try! (as-contract (stx-transfer? pending tx-sender tx-sender)))
    
    (map-set shareholdings
      { owner: tx-sender, farm-id: farm-id }
      (merge shareholding {
        last-dividend-claim: (get revenue-per-share revenue-pool)
      })
    )
    
    (map-set dividend-claims
      { owner: tx-sender, farm-id: farm-id }
      {
        total-claimed: (+ (get total-claimed claim-history) pending),
        last-claim-amount: pending,
        claim-count: (+ (get claim-count claim-history) u1)
      }
    )
    
    (map-set revenue-pools
      { farm-id: farm-id }
      (merge revenue-pool {
        total-dividends-distributed: (+ (get total-dividends-distributed revenue-pool) pending)
      })
    )
    
    (ok pending)
  )
)

;; List shares for sale on marketplace
(define-public (list-shares-for-sale (farm-id uint) (share-amount uint) (price-per-share uint))
  (let (
    (new-listing-id (+ (var-get listing-counter) u1))
    (shareholding (get-share-balance tx-sender farm-id))
    (shares (get shares shareholding))
    (total-price (* share-amount price-per-share))
  )
    (asserts! (> share-amount u0) err-invalid-amount)
    (asserts! (> price-per-share u0) err-invalid-price)
    (asserts! (>= shares share-amount) err-insufficient-balance)
    
    (map-set marketplace-listings
      { listing-id: new-listing-id }
      {
        seller: tx-sender,
        farm-id: farm-id,
        shares-amount: share-amount,
        price-per-share: price-per-share,
        total-price: total-price,
        is-active: true,
        created-at: stacks-block-height
      }
    )
    
    (var-set listing-counter new-listing-id)
    (ok new-listing-id)
  )
)

;; Buy shares from marketplace listing
(define-public (buy-listed-shares (listing-id uint))
  (let (
    (listing (unwrap! (get-marketplace-listing listing-id) err-listing-not-found))
    (seller (get seller listing))
    (farm-id (get farm-id listing))
    (share-amount (get shares-amount listing))
    (total-price (get total-price listing))
    (seller-balance (get-share-balance seller farm-id))
    (buyer-balance (get-share-balance tx-sender farm-id))
    (platform-fee (/ (* total-price (var-get platform-fee-percentage)) u10000))
    (seller-payment (- total-price platform-fee))
  )
    (asserts! (get is-active listing) err-listing-not-found)
    (asserts! (not (is-eq tx-sender seller)) err-cannot-buy-own-listing)
    (asserts! (>= (get shares seller-balance) share-amount) err-insufficient-shares)
    
    (try! (stx-transfer? total-price tx-sender seller))
    (try! (stx-transfer? platform-fee tx-sender (as-contract tx-sender)))
    
    (map-set shareholdings
      { owner: seller, farm-id: farm-id }
      (merge seller-balance {
        shares: (- (get shares seller-balance) share-amount)
      })
    )
    
    (map-set shareholdings
      { owner: tx-sender, farm-id: farm-id }
      (merge buyer-balance {
        shares: (+ (get shares buyer-balance) share-amount),
        total-invested: (+ (get total-invested buyer-balance) total-price),
        purchase-timestamp: (if (is-eq (get shares buyer-balance) u0) stacks-block-height (get purchase-timestamp buyer-balance))
      })
    )
    
    (map-set marketplace-listings
      { listing-id: listing-id }
      (merge listing { is-active: false })
    )
    
    (ok true)
  )
)

;; Cancel active marketplace listing
(define-public (cancel-listing (listing-id uint))
  (let (
    (listing (unwrap! (get-marketplace-listing listing-id) err-listing-not-found))
  )
    (asserts! (is-eq tx-sender (get seller listing)) err-unauthorized)
    (asserts! (get is-active listing) err-listing-not-found)
    
    (map-set marketplace-listings
      { listing-id: listing-id }
      (merge listing { is-active: false })
    )
    
    (ok true)
  )
)

;; Set farm operational status
(define-public (set-farm-status (farm-id uint) (is-active bool))
  (let (
    (farm (unwrap! (get-farm-details farm-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set farms
      { farm-id: farm-id }
      (merge farm { is-active: is-active })
    )
    
    (ok true)
  )
)

;; Update platform fee percentage
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
  (var-get platform-fee-percentage)
)

;; title: renewable-energy-farms
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

