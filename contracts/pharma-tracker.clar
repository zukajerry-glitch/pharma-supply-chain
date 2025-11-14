;; Pharmaceutical Supply Chain Tracking System
;; A comprehensive solution for tracking pharmaceutical drugs from origin to delivery

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-batch-exists (err u102))
(define-constant err-batch-not-found (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-participant-not-found (err u105))
(define-constant err-invalid-participant (err u106))
(define-constant err-expired-batch (err u107))
(define-constant err-quality-failed (err u108))
(define-constant err-already-recalled (err u109))
(define-constant err-invalid-transfer (err u110))
(define-constant err-temperature-violation (err u111))

;; Participant roles
(define-constant role-manufacturer u1)
(define-constant role-distributor u2)
(define-constant role-pharmacy u3)
(define-constant role-regulator u4)

;; Batch status codes
(define-constant status-manufactured u1)
(define-constant status-in-transit u2)
(define-constant status-at-distributor u3)
(define-constant status-at-pharmacy u4)
(define-constant status-dispensed u5)
(define-constant status-recalled u6)
(define-constant status-expired u7)

;; Data Variables
(define-data-var batch-counter uint u0)
(define-data-var transfer-counter uint u0)
(define-data-var quality-check-counter uint u0)

;; Data Maps

;; Participant registry with roles and authorization status
(define-map participants
  principal
  {
    role: uint,
    authorized: bool,
    company-name: (string-ascii 100),
    license-number: (string-ascii 50),
    registration-block: uint
  }
)

;; Drug batch information
(define-map drug-batches
  (string-ascii 50) ;; batch-id
  {
    drug-name: (string-ascii 100),
    active-ingredient: (string-ascii 100),
    manufacturer: principal,
    manufacture-date: uint,
    expiration-date: uint,
    quantity: uint,
    dosage-form: (string-ascii 50),
    strength: (string-ascii 30),
    current-holder: principal,
    current-status: uint,
    current-location: (string-ascii 100),
    min-temperature: int,
    max-temperature: int,
    registration-block: uint,
    is-recalled: bool
  }
)

;; Transfer history tracking
(define-map transfers
  uint ;; transfer-id
  {
    batch-id: (string-ascii 50),
    from-party: principal,
    to-party: principal,
    transfer-timestamp: uint,
    from-location: (string-ascii 100),
    to-location: (string-ascii 100),
    transfer-block: uint,
    verified: bool
  }
)

;; Quality check records
(define-map quality-checks
  uint ;; check-id
  {
    batch-id: (string-ascii 50),
    inspector: principal,
    check-timestamp: uint,
    temperature-recorded: int,
    passed: bool,
    notes: (string-ascii 200),
    check-block: uint
  }
)

;; Batch transfer history indices
(define-map batch-transfer-history
  (string-ascii 50) ;; batch-id
  (list 50 uint) ;; list of transfer-ids
)

;; Batch quality check history indices
(define-map batch-quality-history
  (string-ascii 50) ;; batch-id
  (list 50 uint) ;; list of quality-check-ids
)

;; Read-only functions

(define-read-only (get-participant (address principal))
  (map-get? participants address)
)

(define-read-only (get-batch (batch-id (string-ascii 50)))
  (map-get? drug-batches batch-id)
)

(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfers transfer-id)
)

(define-read-only (get-quality-check (check-id uint))
  (map-get? quality-checks check-id)
)

(define-read-only (get-batch-transfers (batch-id (string-ascii 50)))
  (default-to (list) (map-get? batch-transfer-history batch-id))
)

(define-read-only (get-batch-quality-checks (batch-id (string-ascii 50)))
  (default-to (list) (map-get? batch-quality-history batch-id))
)

(define-read-only (is-participant-authorized (address principal))
  (match (map-get? participants address)
    participant (get authorized participant)
    false
  )
)

(define-read-only (verify-batch-authenticity (batch-id (string-ascii 50)))
  (match (map-get? drug-batches batch-id)
    batch (ok {
      exists: true,
      manufacturer: (get manufacturer batch),
      status: (get current-status batch),
      is-recalled: (get is-recalled batch),
      current-holder: (get current-holder batch)
    })
    (ok { exists: false, manufacturer: contract-owner, status: u0, is-recalled: false, current-holder: contract-owner })
  )
)

(define-read-only (check-batch-expired (batch-id (string-ascii 50)) (current-time uint))
  (match (map-get? drug-batches batch-id)
    batch (ok (> current-time (get expiration-date batch)))
    err-batch-not-found
  )
)

(define-read-only (get-batch-status (batch-id (string-ascii 50)))
  (match (map-get? drug-batches batch-id)
    batch (ok {
      status: (get current-status batch),
      location: (get current-location batch),
      holder: (get current-holder batch),
      recalled: (get is-recalled batch)
    })
    err-batch-not-found
  )
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

(define-read-only (get-batch-counter)
  (ok (var-get batch-counter))
)

(define-read-only (get-transfer-counter)
  (ok (var-get transfer-counter))
)

;; Private functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (add-transfer-to-history (batch-id (string-ascii 50)) (transfer-id uint))
  (let
    (
      (current-history (default-to (list) (map-get? batch-transfer-history batch-id)))
    )
    (map-set batch-transfer-history batch-id (unwrap-panic (as-max-len? (append current-history transfer-id) u50)))
  )
)

(define-private (add-quality-check-to-history (batch-id (string-ascii 50)) (check-id uint))
  (let
    (
      (current-history (default-to (list) (map-get? batch-quality-history batch-id)))
    )
    (map-set batch-quality-history batch-id (unwrap-panic (as-max-len? (append current-history check-id) u50)))
  )
)

;; Public functions

;; Initialize a participant in the supply chain
(define-public (initialize-participant 
    (address principal)
    (role uint)
    (company-name (string-ascii 100))
    (license-number (string-ascii 50))
  )
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (and (>= role u1) (<= role u4)) err-invalid-participant)
    (ok (map-set participants address {
      role: role,
      authorized: true,
      company-name: company-name,
      license-number: license-number,
      registration-block: stacks-block-height
    }))
  )
)

;; Remove or deauthorize a participant
(define-public (remove-participant (address principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? participants address)
      participant (ok (map-set participants address (merge participant { authorized: false })))
      err-participant-not-found
    )
  )
)

;; Update participant authorization status
(define-public (update-participant-status (address principal) (authorized bool))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (match (map-get? participants address)
      participant (ok (map-set participants address (merge participant { authorized: authorized })))
      err-participant-not-found
    )
  )
)

;; Register a new drug batch
(define-public (register-drug-batch
    (batch-id (string-ascii 50))
    (drug-name (string-ascii 100))
    (active-ingredient (string-ascii 100))
    (manufacture-date uint)
    (expiration-date uint)
    (quantity uint)
    (dosage-form (string-ascii 50))
    (strength (string-ascii 30))
    (location (string-ascii 100))
    (min-temp int)
    (max-temp int)
  )
  (let
    (
      (participant-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized participant-info) err-not-authorized)
    (asserts! (is-eq (get role participant-info) role-manufacturer) err-not-authorized)
    (asserts! (is-none (map-get? drug-batches batch-id)) err-batch-exists)
    (map-set drug-batches batch-id {
      drug-name: drug-name,
      active-ingredient: active-ingredient,
      manufacturer: tx-sender,
      manufacture-date: manufacture-date,
      expiration-date: expiration-date,
      quantity: quantity,
      dosage-form: dosage-form,
      strength: strength,
      current-holder: tx-sender,
      current-status: status-manufactured,
      current-location: location,
      min-temperature: min-temp,
      max-temperature: max-temp,
      registration-block: stacks-block-height,
      is-recalled: false
    })
    (var-set batch-counter (+ (var-get batch-counter) u1))
    (ok batch-id)
  )
)

;; Transfer custody of a drug batch
(define-public (transfer-custody
    (batch-id (string-ascii 50))
    (to-party principal)
    (to-location (string-ascii 100))
    (transfer-timestamp uint)
  )
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (sender-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
      (receiver-info (unwrap! (map-get? participants to-party) err-invalid-participant))
      (transfer-id (var-get transfer-counter))
    )
    (asserts! (get authorized sender-info) err-not-authorized)
    (asserts! (get authorized receiver-info) err-not-authorized)
    (asserts! (is-eq (get current-holder batch) tx-sender) err-invalid-transfer)
    (asserts! (not (get is-recalled batch)) err-already-recalled)
    (asserts! (not (is-eq (get current-status batch) status-dispensed)) err-invalid-status)
    
    ;; Create transfer record
    (map-set transfers transfer-id {
      batch-id: batch-id,
      from-party: tx-sender,
      to-party: to-party,
      transfer-timestamp: transfer-timestamp,
      from-location: (get current-location batch),
      to-location: to-location,
      transfer-block: stacks-block-height,
      verified: false
    })
    
    ;; Update batch information
    (map-set drug-batches batch-id (merge batch {
      current-holder: to-party,
      current-location: to-location,
      current-status: status-in-transit
    }))
    
    ;; Add to history
    (add-transfer-to-history batch-id transfer-id)
    (var-set transfer-counter (+ transfer-id u1))
    (ok transfer-id)
  )
)

;; Confirm receipt and update status
(define-public (confirm-receipt
    (batch-id (string-ascii 50))
    (new-status uint)
  )
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (recipient-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized recipient-info) err-not-authorized)
    (asserts! (is-eq (get current-holder batch) tx-sender) err-not-authorized)
    (asserts! (and (>= new-status u1) (<= new-status u7)) err-invalid-status)
    
    (ok (map-set drug-batches batch-id (merge batch { current-status: new-status })))
  )
)

;; Record quality check
(define-public (record-quality-check
    (batch-id (string-ascii 50))
    (temperature int)
    (passed bool)
    (notes (string-ascii 200))
    (check-timestamp uint)
  )
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (inspector-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
      (check-id (var-get quality-check-counter))
    )
    (asserts! (get authorized inspector-info) err-not-authorized)
    (asserts! (not (get is-recalled batch)) err-already-recalled)
    
    ;; Verify temperature within acceptable range
    (asserts! 
      (and 
        (>= temperature (get min-temperature batch))
        (<= temperature (get max-temperature batch))
      )
      err-temperature-violation
    )
    
    ;; Create quality check record
    (map-set quality-checks check-id {
      batch-id: batch-id,
      inspector: tx-sender,
      check-timestamp: check-timestamp,
      temperature-recorded: temperature,
      passed: passed,
      notes: notes,
      check-block: stacks-block-height
    })
    
    ;; Add to history
    (add-quality-check-to-history batch-id check-id)
    (var-set quality-check-counter (+ check-id u1))
    
    (if passed
      (ok check-id)
      err-quality-failed
    )
  )
)

;; Update storage conditions
(define-public (update-storage-conditions
    (batch-id (string-ascii 50))
    (min-temp int)
    (max-temp int)
  )
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (updater-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized updater-info) err-not-authorized)
    (asserts! (is-eq (get manufacturer batch) tx-sender) err-not-authorized)
    
    (ok (map-set drug-batches batch-id (merge batch {
      min-temperature: min-temp,
      max-temperature: max-temp
    })))
  )
)

;; Update batch status
(define-public (update-batch-status
    (batch-id (string-ascii 50))
    (new-status uint)
  )
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (updater-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized updater-info) err-not-authorized)
    (asserts! (is-eq (get current-holder batch) tx-sender) err-not-authorized)
    (asserts! (and (>= new-status u1) (<= new-status u7)) err-invalid-status)
    (asserts! (not (get is-recalled batch)) err-already-recalled)
    
    (ok (map-set drug-batches batch-id (merge batch { current-status: new-status })))
  )
)

;; Initiate recall for a batch
(define-public (initiate-recall (batch-id (string-ascii 50)))
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (caller-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized caller-info) err-not-authorized)
    (asserts! 
      (or 
        (is-eq (get manufacturer batch) tx-sender)
        (is-eq (get role caller-info) role-regulator)
        (is-contract-owner)
      )
      err-not-authorized
    )
    (asserts! (not (get is-recalled batch)) err-already-recalled)
    
    (ok (map-set drug-batches batch-id (merge batch {
      is-recalled: true,
      current-status: status-recalled
    })))
  )
)

;; Mark batch as expired
(define-public (mark-expired (batch-id (string-ascii 50)) (current-time uint))
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (caller-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized caller-info) err-not-authorized)
    (asserts! (> current-time (get expiration-date batch)) err-invalid-status)
    
    (ok (map-set drug-batches batch-id (merge batch { current-status: status-expired })))
  )
)

;; Verify transfer record
(define-public (verify-transfer (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? transfers transfer-id) err-batch-not-found))
      (verifier-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized verifier-info) err-not-authorized)
    (asserts! 
      (or
        (is-eq (get to-party transfer) tx-sender)
        (is-eq (get role verifier-info) role-regulator)
      )
      err-not-authorized
    )
    
    (ok (map-set transfers transfer-id (merge transfer { verified: true })))
  )
)

;; Update batch location
(define-public (update-location
    (batch-id (string-ascii 50))
    (new-location (string-ascii 100))
  )
  (let
    (
      (batch (unwrap! (map-get? drug-batches batch-id) err-batch-not-found))
      (updater-info (unwrap! (map-get? participants tx-sender) err-not-authorized))
    )
    (asserts! (get authorized updater-info) err-not-authorized)
    (asserts! (is-eq (get current-holder batch) tx-sender) err-not-authorized)
    
    (ok (map-set drug-batches batch-id (merge batch { current-location: new-location })))
  )
)


