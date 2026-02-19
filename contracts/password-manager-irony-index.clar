;; title: password-manager-irony-index
;; version: 1.0.0
;; summary: Tracks the irony of resetting passwords to password managers
;; description: This contract captures the ultimate irony in password management -
;;              when users need to reset the password TO their password manager.
;;              It maintains records of these events and calculates an "irony score"
;;              based on frequency and recency of password manager resets.

;; Error codes
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-INVALID-MANAGER-NAME (err u201))
(define-constant ERR-INVALID-TIMESTAMP (err u202))
(define-constant ERR-NO-HISTORY-FOUND (err u203))
(define-constant ERR-INVALID-REASON (err u204))
(define-constant ERR-ALREADY-RECORDED (err u205))
(define-constant ERR-INVALID-SCORE (err u206))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-MANAGER-NAME-LENGTH u50)
(define-constant MAX-REASON-LENGTH u200)
(define-constant IRONY-MULTIPLIER u10)
(define-constant MAX-IRONY-SCORE u1000)

;; Reset reason codes
(define-constant REASON-FORGOT-PASSWORD u1)
(define-constant REASON-ACCOUNT-LOCKED u2)
(define-constant REASON-SECURITY-BREACH u3)
(define-constant REASON-SUSPICIOUS-ACTIVITY u4)
(define-constant REASON-LOST-ACCESS u5)
(define-constant REASON-OTHER u99)

;; Data variables
(define-data-var total-ironic-resets uint u0)
(define-data-var total-users-affected uint u0)
(define-data-var total-managers-tracked uint u0)
(define-data-var highest-irony-score uint u0)

;; Data structures

;; Main reset tracking map
(define-map manager-reset-records
  {
    user: principal,
    reset-id: uint
  }
  {
    manager-name: (string-ascii 50),
    reset-block: uint,
    reason-code: uint,
    reason-description: (string-ascii 200),
    irony-points: uint
  }
)

;; User reset counter (to generate unique reset IDs)
(define-map user-reset-counter
  { user: principal }
  { count: uint }
)

;; User irony statistics
(define-map user-irony-stats
  { user: principal }
  {
    total-resets: uint,
    total-irony-score: uint,
    first-reset-block: uint,
    last-reset-block: uint,
    most-reset-manager: (string-ascii 50)
  }
)

;; Password manager statistics
(define-map manager-statistics
  { manager-name: (string-ascii 50) }
  {
    total-resets: uint,
    affected-users: uint,
    first-incident-block: uint,
    reliability-score: uint
  }
)

;; Track which users have reset which managers
(define-map user-manager-tracking
  { user: principal, manager-name: (string-ascii 50) }
  {
    reset-count: uint,
    last-reset-block: uint
  }
)

;; Private helper functions

;; Validate manager name
(define-private (is-valid-manager-name (name (string-ascii 50)))
  (and (> (len name) u0) (<= (len name) MAX-MANAGER-NAME-LENGTH))
)

;; Validate reason code
(define-private (is-valid-reason-code (code uint))
  (or 
    (and (>= code REASON-FORGOT-PASSWORD) (<= code REASON-LOST-ACCESS))
    (is-eq code REASON-OTHER)
  )
)

;; Calculate irony points based on reset frequency and recency
(define-private (calculate-irony-points (user principal) (reset-count uint))
  (let
    (
      (base-points (* reset-count IRONY-MULTIPLIER))
      (frequency-multiplier (if (> reset-count u5) u2 u1))
      (total-points (+ base-points (* (- reset-count u1) frequency-multiplier)))
    )
    (if (<= total-points MAX-IRONY-SCORE)
      total-points
      MAX-IRONY-SCORE
    )
  )
)

;; Get next reset ID for user
(define-private (get-next-reset-id (user principal))
  (let
    (
      (current-count (default-to u0 
        (get count (map-get? user-reset-counter { user: user }))))
    )
    (+ current-count u1)
  )
)

;; Update user reset counter
(define-private (increment-user-counter (user principal))
  (let
    (
      (next-id (get-next-reset-id user))
    )
    (map-set user-reset-counter { user: user } { count: next-id })
    next-id
  )
)

;; Public functions

;; Record a password manager reset event
(define-public (record-manager-reset 
    (manager-name (string-ascii 50)) 
    (reason-code uint) 
    (reason-description (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
      (reset-id (increment-user-counter caller))
      (user-manager-key { user: caller, manager-name: manager-name })
      (manager-key { manager-name: manager-name })
      (user-key { user: caller })
      (existing-user-manager (map-get? user-manager-tracking user-manager-key))
      (new-reset-count (match existing-user-manager
        record (+ (get reset-count record) u1)
        u1
      ))
      (irony-points (calculate-irony-points caller new-reset-count))
      (is-new-user (is-none (map-get? user-irony-stats user-key)))
      (is-new-manager (is-none (map-get? manager-statistics manager-key)))
    )
    ;; Validate inputs
    (asserts! (is-valid-manager-name manager-name) ERR-INVALID-MANAGER-NAME)
    (asserts! (is-valid-reason-code reason-code) ERR-INVALID-REASON)
    (asserts! (> (len reason-description) u0) ERR-INVALID-REASON)
    
    ;; Record the reset event
    (map-set manager-reset-records
      { user: caller, reset-id: reset-id }
      {
        manager-name: manager-name,
        reset-block: current-block,
        reason-code: reason-code,
        reason-description: reason-description,
        irony-points: irony-points
      }
    )
    
    ;; Update user-manager tracking
    (map-set user-manager-tracking user-manager-key
      {
        reset-count: new-reset-count,
        last-reset-block: current-block
      }
    )
    
    ;; Update user irony statistics
    (match (map-get? user-irony-stats user-key)
      stats
      (map-set user-irony-stats user-key
        {
          total-resets: (+ (get total-resets stats) u1),
          total-irony-score: (+ (get total-irony-score stats) irony-points),
          first-reset-block: (get first-reset-block stats),
          last-reset-block: current-block,
          most-reset-manager: manager-name
        }
      )
      (begin
        (map-set user-irony-stats user-key
          {
            total-resets: u1,
            total-irony-score: irony-points,
            first-reset-block: current-block,
            last-reset-block: current-block,
            most-reset-manager: manager-name
          }
        )
        (if is-new-user
          (var-set total-users-affected (+ (var-get total-users-affected) u1))
          false
        )
      )
    )
    
    ;; Update manager statistics
    (match (map-get? manager-statistics manager-key)
      stats
      (map-set manager-statistics manager-key
        {
          total-resets: (+ (get total-resets stats) u1),
          affected-users: (if (is-eq new-reset-count u1)
                            (+ (get affected-users stats) u1)
                            (get affected-users stats)),
          first-incident-block: (get first-incident-block stats),
          reliability-score: (if (> (get total-resets stats) u0)
                               (/ u10000 (+ (get total-resets stats) u1))
                               u10000)
        }
      )
      (begin
        (map-set manager-statistics manager-key
          {
            total-resets: u1,
            affected-users: u1,
            first-incident-block: current-block,
            reliability-score: u10000
          }
        )
        (if is-new-manager
          (var-set total-managers-tracked (+ (var-get total-managers-tracked) u1))
          false
        )
      )
    )
    
    ;; Update global statistics
    (var-set total-ironic-resets (+ (var-get total-ironic-resets) u1))
    
    ;; Update highest irony score if needed
    (if (> irony-points (var-get highest-irony-score))
      (var-set highest-irony-score irony-points)
      false
    )
    
    (ok reset-id)
  )
)

;; Read-only functions

;; Get user's irony score and statistics
(define-read-only (get-irony-score (user principal))
  (match (map-get? user-irony-stats { user: user })
    stats (ok stats)
    ERR-NO-HISTORY-FOUND
  )
)

;; Get specific reset record
(define-read-only (get-reset-record (user principal) (reset-id uint))
  (ok (map-get? manager-reset-records { user: user, reset-id: reset-id }))
)

;; Get manager statistics
(define-read-only (get-manager-statistics (manager-name (string-ascii 50)))
  (ok (map-get? manager-statistics { manager-name: manager-name }))
)

;; Get user's reset count for specific manager
(define-read-only (get-user-manager-resets (user principal) (manager-name (string-ascii 50)))
  (ok (map-get? user-manager-tracking { user: user, manager-name: manager-name }))
)

;; Get user's total reset count
(define-read-only (get-user-total-resets (user principal))
  (ok (default-to u0 (get count (map-get? user-reset-counter { user: user }))))
)

;; Get global statistics
(define-read-only (get-global-statistics)
  (ok {
    total-ironic-resets: (var-get total-ironic-resets),
    total-users-affected: (var-get total-users-affected),
    total-managers-tracked: (var-get total-managers-tracked),
    highest-irony-score: (var-get highest-irony-score)
  })
)

;; Check if reason code is valid
(define-read-only (validate-reason-code (code uint))
  (ok (is-valid-reason-code code))
)
