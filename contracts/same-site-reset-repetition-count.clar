;; title: same-site-reset-repetition-count
;; version: 1.0.0
;; summary: Tracks password reset events per site per user with monthly granularity
;; description: This contract maintains a comprehensive log of password resets across
;;              different websites and services, allowing users and analysts to track
;;              reset patterns, identify problematic services, and analyze password
;;              management behavior over time.

;; Error codes
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-INVALID-SITE (err u101))
(define-constant ERR-INVALID-MONTH (err u102))
(define-constant ERR-INVALID-YEAR (err u103))
(define-constant ERR-SITE-NOT-FOUND (err u104))
(define-constant ERR-NO-RESETS-FOUND (err u105))
(define-constant ERR-ALREADY-EXISTS (err u106))
(define-constant ERR-INVALID-COUNT (err u107))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Maximum values for validation
(define-constant MAX-MONTH u12)
(define-constant MIN-MONTH u1)
(define-constant MIN-YEAR u2020)
(define-constant MAX-YEAR u2100)
(define-constant MAX-SITE-NAME-LENGTH u100)

;; Data variables
(define-data-var total-resets-tracked uint u0)
(define-data-var total-sites-tracked uint u0)
(define-data-var total-users-tracked uint u0)

;; Data structures
;; Tracks individual reset events: user -> site -> year-month -> count
(define-map reset-records
  {
    user: principal,
    site-name: (string-ascii 100),
    year: uint,
    month: uint
  }
  {
    reset-count: uint,
    first-reset-block: uint,
    last-reset-block: uint
  }
)

;; Tracks total resets per user across all sites
(define-map user-total-resets
  { user: principal }
  { total-count: uint }
)

;; Tracks total resets per site across all users
(define-map site-statistics
  { site-name: (string-ascii 100) }
  {
    total-resets: uint,
    unique-users: uint,
    first-recorded-block: uint
  }
)

;; Tracks which sites a user has reset passwords for
(define-map user-sites
  { user: principal, site-name: (string-ascii 100) }
  { exists: bool }
)

;; Private helper functions

;; Validate site name is not empty
(define-private (is-valid-site-name (site (string-ascii 100)))
  (> (len site) u0)
)

;; Validate month is between 1-12
(define-private (is-valid-month (month uint))
  (and (>= month MIN-MONTH) (<= month MAX-MONTH))
)

;; Validate year is reasonable
(define-private (is-valid-year (year uint))
  (and (>= year MIN-YEAR) (<= year MAX-YEAR))
)

;; Check if user has previously reset password for this site
(define-private (has-user-reset-site (user principal) (site (string-ascii 100)))
  (default-to false (get exists (map-get? user-sites { user: user, site-name: site })))
)

;; Public functions

;; Record a password reset event
(define-public (record-reset (site-name (string-ascii 100)) (year uint) (month uint))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
      (reset-key { user: caller, site-name: site-name, year: year, month: month })
      (existing-record (map-get? reset-records reset-key))
      (site-key { site-name: site-name })
      (user-key { user: caller })
      (is-new-user-site (not (has-user-reset-site caller site-name)))
    )
    ;; Validate inputs
    (asserts! (is-valid-site-name site-name) ERR-INVALID-SITE)
    (asserts! (is-valid-month month) ERR-INVALID-MONTH)
    (asserts! (is-valid-year year) ERR-INVALID-YEAR)
    
    ;; Update or create reset record
    (match existing-record
      record
      ;; Update existing record
      (map-set reset-records reset-key
        {
          reset-count: (+ (get reset-count record) u1),
          first-reset-block: (get first-reset-block record),
          last-reset-block: current-block
        }
      )
      ;; Create new record
      (map-set reset-records reset-key
        {
          reset-count: u1,
          first-reset-block: current-block,
          last-reset-block: current-block
        }
      )
    )
    
    ;; Update user total resets
    (match (map-get? user-total-resets user-key)
      user-record
      (map-set user-total-resets user-key
        { total-count: (+ (get total-count user-record) u1) }
      )
      (begin
        (map-set user-total-resets user-key { total-count: u1 })
        (var-set total-users-tracked (+ (var-get total-users-tracked) u1))
      )
    )
    
    ;; Update site statistics
    (match (map-get? site-statistics site-key)
      site-record
      (map-set site-statistics site-key
        {
          total-resets: (+ (get total-resets site-record) u1),
          unique-users: (if is-new-user-site 
                           (+ (get unique-users site-record) u1)
                           (get unique-users site-record)),
          first-recorded-block: (get first-recorded-block site-record)
        }
      )
      (begin
        (map-set site-statistics site-key
          {
            total-resets: u1,
            unique-users: u1,
            first-recorded-block: current-block
          }
        )
        (var-set total-sites-tracked (+ (var-get total-sites-tracked) u1))
      )
    )
    
    ;; Mark that user has reset password for this site
    (if is-new-user-site
      (map-set user-sites { user: caller, site-name: site-name } { exists: true })
      true
    )
    
    ;; Update global counter
    (var-set total-resets-tracked (+ (var-get total-resets-tracked) u1))
    
    (ok true)
  )
)

;; Read-only functions

;; Get reset count for a specific user, site, year, and month
(define-read-only (get-reset-count (user principal) (site-name (string-ascii 100)) (year uint) (month uint))
  (match (map-get? reset-records { user: user, site-name: site-name, year: year, month: month })
    record (ok (get reset-count record))
    ERR-NO-RESETS-FOUND
  )
)

;; Get detailed reset record for a specific user, site, year, and month
(define-read-only (get-reset-details (user principal) (site-name (string-ascii 100)) (year uint) (month uint))
  (ok (map-get? reset-records { user: user, site-name: site-name, year: year, month: month }))
)

;; Get total resets for a user across all sites
(define-read-only (get-user-total-resets (user principal))
  (match (map-get? user-total-resets { user: user })
    record (ok (get total-count record))
    (ok u0)
  )
)

;; Get statistics for a specific site
(define-read-only (get-site-statistics (site-name (string-ascii 100)))
  (match (map-get? site-statistics { site-name: site-name })
    record (ok record)
    ERR-SITE-NOT-FOUND
  )
)

;; Check if user has ever reset password for a site
(define-read-only (has-user-reset-for-site (user principal) (site-name (string-ascii 100)))
  (ok (has-user-reset-site user site-name))
)

;; Get global statistics
(define-read-only (get-global-statistics)
  (ok {
    total-resets: (var-get total-resets-tracked),
    total-sites: (var-get total-sites-tracked),
    total-users: (var-get total-users-tracked)
  })
)
