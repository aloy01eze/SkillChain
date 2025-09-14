;; SkillChain - Professional Certification System
;; Decentralized skill verification and certification platform

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_CERT_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_CERTIFIED (err u102))
(define-constant ERR_INVALID_ISSUER (err u103))
(define-constant ERR_CERT_EXPIRED (err u104))
(define-constant ERR_INSUFFICIENT_ENDORSEMENTS (err u105))
;; Added new error constants for input validation
(define-constant ERR_INVALID_INPUT (err u106))
(define-constant ERR_INVALID_LEVEL (err u107))
(define-constant ERR_INVALID_STRING (err u108))
(define-constant ERR_LIST_FULL (err u109))
(define-constant ERR_INVALID_CERT_ID (err u110))
;; Added error constant for invalid principal validation
(define-constant ERR_INVALID_PRINCIPAL (err u111))

;; Certification Levels
(define-constant LEVEL_BEGINNER u1)
(define-constant LEVEL_INTERMEDIATE u2)
(define-constant LEVEL_ADVANCED u3)
(define-constant LEVEL_EXPERT u4)

;; Added validation constants
(define-constant MAX_STRING_LENGTH u500)
(define-constant MIN_STRING_LENGTH u1)
(define-constant MAX_CERT_ID u999999)

;; Data Variables
(define-data-var next-cert-id uint u1)
(define-data-var min-endorsements uint u3)
(define-data-var cert-validity-period uint u52560) ;; ~1 year in blocks

;; Data Maps
(define-map certifications
  { cert-id: uint }
  {
    holder: principal,
    issuer: principal,
    skill-name: (string-ascii 100),
    skill-category: (string-ascii 50),
    level: uint,
    description: (string-ascii 500),
    evidence-hash: (string-ascii 64),
    issued-at: uint,
    expires-at: uint,
    is-verified: bool,
    endorsement-count: uint
  }
)

(define-map authorized-issuers
  { issuer: principal }
  {
    name: (string-ascii 100),
    specialization: (string-ascii 100),
    authorized-at: uint,
    is-active: bool
  }
)

(define-map user-certifications
  { user: principal }
  { cert-ids: (list 50 uint) }
)

(define-map skill-endorsements
  { cert-id: uint, endorser: principal }
  { endorsed-at: uint, comment: (string-ascii 200) }
)

(define-map skill-categories
  { category: (string-ascii 50) }
  { total-certs: uint, active-certs: uint }
)

;; Private Functions
;; Completely rewritten add-cert-to-user function with proper error handling
(define-private (add-cert-to-user (user principal) (cert-id uint))
  (let (
    (current-certs 
      (default-to 
        (list) 
        (get cert-ids (map-get? user-certifications { user: user }))
      )
    )
    (new-cert-list (unwrap! (as-max-len? (append current-certs cert-id) u50) ERR_LIST_FULL))
  )
    (map-set user-certifications
      { user: user }
      { cert-ids: new-cert-list }
    )
    (ok true)
  )
)

;; Enhanced is-authorized-issuer with better validation
(define-private (is-authorized-issuer (issuer principal))
  (match (map-get? authorized-issuers { issuer: issuer })
    issuer-data (get is-active issuer-data)
    false
  )
)

;; Updated to use stacks-block-height instead of block-height
(define-private (is-cert-valid (cert-data (tuple (holder principal) (issuer principal) (skill-name (string-ascii 100)) (skill-category (string-ascii 50)) (level uint) (description (string-ascii 500)) (evidence-hash (string-ascii 64)) (issued-at uint) (expires-at uint) (is-verified bool) (endorsement-count uint))))
  (and 
    (get is-verified cert-data)
    (> (get expires-at cert-data) stacks-block-height)
  )
)

;; Input validation helper functions
(define-private (validate-string (str (string-ascii 500)))
  (and 
    (>= (len str) MIN_STRING_LENGTH)
    (<= (len str) MAX_STRING_LENGTH)
  )
)

(define-private (validate-cert-id (cert-id uint))
  (and 
    (> cert-id u0)
    (<= cert-id MAX_CERT_ID)
    (< cert-id (var-get next-cert-id))
  )
)

(define-private (validate-level (level uint))
  (and 
    (>= level LEVEL_BEGINNER)
    (<= level LEVEL_EXPERT)
  )
)

;; Added principal validation helper function
(define-private (validate-principal (principal-to-check principal))
  (not (is-eq principal-to-check 'SP000000000000000000002Q6VF78))
)

;; Public Functions

;; Added principal validation to authorize-issuer
(define-public (authorize-issuer 
  (issuer principal)
  (name (string-ascii 100))
  (specialization (string-ascii 100))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (validate-principal issuer) ERR_INVALID_PRINCIPAL)
    (asserts! (validate-string name) ERR_INVALID_STRING)
    (asserts! (validate-string specialization) ERR_INVALID_STRING)
    
    (map-set authorized-issuers
      { issuer: issuer }
      {
        name: name,
        specialization: specialization,
        authorized-at: stacks-block-height,
        is-active: true
      }
    )
    
    (ok true)
  )
)

;; Added principal validation and updated to use stacks-block-height
(define-public (issue-certification
  (holder principal)
  (skill-name (string-ascii 100))
  (skill-category (string-ascii 50))
  (level uint)
  (description (string-ascii 500))
  (evidence-hash (string-ascii 64))
)
  (let ((cert-id (var-get next-cert-id)))
    ;; Input validation
    (asserts! (is-authorized-issuer tx-sender) ERR_INVALID_ISSUER)
    (asserts! (validate-principal holder) ERR_INVALID_PRINCIPAL)
    (asserts! (validate-level level) ERR_INVALID_LEVEL)
    (asserts! (validate-string skill-name) ERR_INVALID_STRING)
    (asserts! (validate-string skill-category) ERR_INVALID_STRING)
    (asserts! (validate-string description) ERR_INVALID_STRING)
    (asserts! (validate-string evidence-hash) ERR_INVALID_STRING)
    
    ;; Store certification
    (map-set certifications
      { cert-id: cert-id }
      {
        holder: holder,
        issuer: tx-sender,
        skill-name: skill-name,
        skill-category: skill-category,
        level: level,
        description: description,
        evidence-hash: evidence-hash,
        issued-at: stacks-block-height,
        expires-at: (+ stacks-block-height (var-get cert-validity-period)),
        is-verified: true,
        endorsement-count: u0
      }
    )
    
    ;; Added principal validation before calling add-cert-to-user
    (asserts! (validate-principal holder) ERR_INVALID_PRINCIPAL)
    (unwrap! (add-cert-to-user holder cert-id) ERR_LIST_FULL)
    
    ;; Update category stats
    (match (map-get? skill-categories { category: skill-category })
      category-data 
      (map-set skill-categories
        { category: skill-category }
        {
          total-certs: (+ (get total-certs category-data) u1),
          active-certs: (+ (get active-certs category-data) u1)
        }
      )
      (map-set skill-categories
        { category: skill-category }
        { total-certs: u1, active-certs: u1 }
      )
    )
    
    ;; Increment cert ID
    (var-set next-cert-id (+ cert-id u1))
    
    (ok cert-id)
  )
)

;; Updated to use stacks-block-height
(define-public (endorse-skill 
  (cert-id uint)
  (comment (string-ascii 200))
)
  (let ((cert-data (unwrap! (map-get? certifications { cert-id: cert-id }) ERR_CERT_NOT_FOUND)))
    ;; Input validation
    (asserts! (validate-cert-id cert-id) ERR_INVALID_CERT_ID)
    (asserts! (validate-string comment) ERR_INVALID_STRING)
    (asserts! (not (is-eq tx-sender (get holder cert-data))) ERR_NOT_AUTHORIZED)
    (asserts! (is-cert-valid cert-data) ERR_CERT_EXPIRED)
    
    ;; Record endorsement
    (map-set skill-endorsements
      { cert-id: cert-id, endorser: tx-sender }
      { endorsed-at: stacks-block-height, comment: comment }
    )
    
    ;; Update endorsement count
    (map-set certifications
      { cert-id: cert-id }
      (merge cert-data { endorsement-count: (+ (get endorsement-count cert-data) u1) })
    )
    
    (ok true)
  )
)

;; Updated to use stacks-block-height
(define-public (renew-certification 
  (cert-id uint)
  (new-evidence-hash (string-ascii 64))
)
  (let ((cert-data (unwrap! (map-get? certifications { cert-id: cert-id }) ERR_CERT_NOT_FOUND)))
    ;; Input validation
    (asserts! (validate-cert-id cert-id) ERR_INVALID_CERT_ID)
    (asserts! (validate-string new-evidence-hash) ERR_INVALID_STRING)
    (asserts! (is-eq tx-sender (get issuer cert-data)) ERR_NOT_AUTHORIZED)
    (asserts! (>= (get endorsement-count cert-data) (var-get min-endorsements)) ERR_INSUFFICIENT_ENDORSEMENTS)
    
    ;; Extend expiration
    (map-set certifications
      { cert-id: cert-id }
      (merge cert-data { 
        expires-at: (+ stacks-block-height (var-get cert-validity-period)),
        evidence-hash: new-evidence-hash
      })
    )
    
    (ok true)
  )
)

;; Enhanced revoke-certification with proper validation
(define-public (revoke-certification (cert-id uint))
  (let ((cert-data (unwrap! (map-get? certifications { cert-id: cert-id }) ERR_CERT_NOT_FOUND)))
    ;; Input validation
    (asserts! (validate-cert-id cert-id) ERR_INVALID_CERT_ID)
    (asserts! (is-eq tx-sender (get issuer cert-data)) ERR_NOT_AUTHORIZED)
    
    ;; Mark as not verified
    (map-set certifications
      { cert-id: cert-id }
      (merge cert-data { is-verified: false })
    )
    
    ;; Update category stats with safe subtraction
    (match (map-get? skill-categories { category: (get skill-category cert-data) })
      category-data 
      (let ((current-active (get active-certs category-data)))
        (map-set skill-categories
          { category: (get skill-category cert-data) }
          (merge category-data { 
            active-certs: (if (> current-active u0) (- current-active u1) u0) 
          })
        )
      )
      false
    )
    
    (ok true)
  )
)

;; Read-only Functions
;; Enhanced verify-skill with proper validation
(define-read-only (verify-skill 
  (holder principal)
  (skill-name (string-ascii 100))
  (min-level uint)
)
  (begin
    (asserts! (validate-principal holder) ERR_INVALID_PRINCIPAL)
    (asserts! (validate-string skill-name) ERR_INVALID_STRING)
    (asserts! (validate-level min-level) ERR_INVALID_LEVEL)
    
    (let ((user-certs (get-user-certifications holder)))
      (ok (fold check-cert-match user-certs { skill: skill-name, level: min-level, found: false }))
    )
  )
)

;; Improved check-cert-match with better error handling
(define-private (check-cert-match 
  (cert-id uint) 
  (search (tuple (skill (string-ascii 100)) (level uint) (found bool)))
)
  (if (get found search)
    search
    (match (get-certification cert-id)
      cert-data 
      (if (and 
            (is-eq (get skill-name cert-data) (get skill search))
            (>= (get level cert-data) (get level search))
            (is-cert-valid cert-data)
          )
        (merge search { found: true })
        search
      )
      search
    )
  )
)

(define-read-only (get-certification (cert-id uint))
  (map-get? certifications { cert-id: cert-id })
)

(define-read-only (get-user-certifications (user principal))
  (default-to (list) (get cert-ids (map-get? user-certifications { user: user })))
)

(define-read-only (get-platform-stats)
  (ok {
    total-certifications: (- (var-get next-cert-id) u1),
    min-endorsements: (var-get min-endorsements),
    validity-period: (var-get cert-validity-period)
  })
)
