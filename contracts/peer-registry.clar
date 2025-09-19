;; peer-registry
;; 
;; A decentralized registry for tracking and managing peer identities and relationships
;; on the Stacks blockchain. This contract enables secure, granular peer management
;; with configurable permissions and metadata.
;; 
;; The system allows users to:
;; 1. Create and manage peer identities
;; 2. Establish and track peer relationships
;; 3. Set granular access and interaction permissions
;; 4. Maintain an immutable history of peer interactions

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PEER-NOT-FOUND (err u101))
(define-constant ERR-RELATIONSHIP-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-PARAMS (err u104))
(define-constant ERR-UNKNOWN-PERMISSION (err u105))

;; Permission levels
(define-constant PERMISSION-NONE u0)
(define-constant PERMISSION-VIEW u1)
(define-constant PERMISSION-INTERACT u2)
(define-constant PERMISSION-ADMIN u3)

;; Data maps for tracking peer identities and relationships
(define-map peer-identities
  { peer-id: (string-ascii 36) }
  {
    name: (string-utf8 64),
    description: (optional (string-utf8 256)),
    owner: principal,
    created-at: uint,
    metadata-uri: (optional (string-utf8 256))
  }
)

(define-map peer-relationships
  { peer-id-1: (string-ascii 36), peer-id-2: (string-ascii 36) }
  {
    relationship-type: (string-ascii 32),
    established-at: uint,
    metadata: (optional (string-utf8 256))
  }
)

(define-map peer-permissions
  { peer-id: (string-ascii 36), user: principal }
  { permission-level: uint }
)

;; Private helper functions
(define-private (is-valid-permission (permission-level uint))
  (and (>= permission-level PERMISSION-NONE) (<= permission-level PERMISSION-ADMIN))
)

(define-private (has-peer-permission (peer-id (string-ascii 36)) (user principal) (required-level uint))
  (let (
    (peer-info (map-get? peer-identities { peer-id: peer-id }))
    (permission-info (map-get? peer-permissions { peer-id: peer-id, user: user }))
  )
    (if (is-none peer-info)
      false
      (if (is-eq (get owner (unwrap-panic peer-info)) user) 
        true  ;; Owner always has full permissions
        (if (is-none permission-info)
          false
          (>= (get permission-level (unwrap-panic permission-info)) required-level)
        )
      )
    )
  )
)

;; Read-only functions for retrieving information
(define-read-only (get-peer (peer-id (string-ascii 36)))
  (map-get? peer-identities { peer-id: peer-id })
)

(define-read-only (get-relationship (peer-id-1 (string-ascii 36)) (peer-id-2 (string-ascii 36)))
  (map-get? peer-relationships { peer-id-1: peer-id-1, peer-id-2: peer-id-2 })
)

(define-read-only (can-view-peer (peer-id (string-ascii 36)) (user principal))
  (has-peer-permission peer-id user PERMISSION-VIEW)
)

(define-read-only (can-interact-with-peer (peer-id (string-ascii 36)) (user principal))
  (has-peer-permission peer-id user PERMISSION-INTERACT)
)

;; Public functions for peer management
(define-public (create-peer 
    (peer-id (string-ascii 36)) 
    (name (string-utf8 64))
    (description (optional (string-utf8 256)))
    (metadata-uri (optional (string-utf8 256)))
  )
  (let (
    (caller tx-sender)
    (existing-peer (map-get? peer-identities { peer-id: peer-id }))
  )
    (asserts! (is-none existing-peer) ERR-ALREADY-EXISTS)
    
    (map-set peer-identities
      { peer-id: peer-id }
      {
        name: name,
        description: description,
        owner: caller,
        created-at: block-height,
        metadata-uri: metadata-uri
      }
    )
    
    (ok true)
  )
)

(define-public (update-peer 
    (peer-id (string-ascii 36))
    (name (string-utf8 64))
    (description (optional (string-utf8 256)))
    (metadata-uri (optional (string-utf8 256)))
  )
  (let (
    (caller tx-sender)
    (peer-info (unwrap! (map-get? peer-identities { peer-id: peer-id }) ERR-PEER-NOT-FOUND))
  )
    (asserts! (is-eq (get owner peer-info) caller) ERR-NOT-AUTHORIZED)
    
    (map-set peer-identities
      { peer-id: peer-id }
      (merge peer-info {
        name: name,
        description: description,
        metadata-uri: metadata-uri
      })
    )
    
    (ok true)
  )
)

(define-public (establish-relationship
    (peer-id-1 (string-ascii 36))
    (peer-id-2 (string-ascii 36))
    (relationship-type (string-ascii 32))
    (metadata (optional (string-utf8 256)))
  )
  (let (
    (caller tx-sender)
    (peer-1-info (map-get? peer-identities { peer-id: peer-id-1 }))
    (peer-2-info (map-get? peer-identities { peer-id: peer-id-2 }))
    (existing-relationship-1 (map-get? peer-relationships { peer-id-1: peer-id-1, peer-id-2: peer-id-2 }))
    (existing-relationship-2 (map-get? peer-relationships { peer-id-1: peer-id-2, peer-id-2: peer-id-1 }))
  )
    (asserts! (is-some peer-1-info) ERR-PEER-NOT-FOUND)
    (asserts! (is-some peer-2-info) ERR-PEER-NOT-FOUND)
    (asserts! (is-none existing-relationship-1) ERR-ALREADY-EXISTS)
    (asserts! (is-none existing-relationship-2) ERR-ALREADY-EXISTS)
    (asserts! (or 
                (is-eq (get owner (unwrap-panic peer-1-info)) caller)
                (can-interact-with-peer peer-id-1 caller)
              ) ERR-NOT-AUTHORIZED)
    
    (map-set peer-relationships
      { peer-id-1: peer-id-1, peer-id-2: peer-id-2 }
      {
        relationship-type: relationship-type,
        established-at: block-height,
        metadata: metadata
      }
    )
    
    (ok true)
  )
)

(define-public (update-relationship
    (peer-id-1 (string-ascii 36))
    (peer-id-2 (string-ascii 36))
    (relationship-type (string-ascii 32))
    (metadata (optional (string-utf8 256)))
  )
  (let (
    (caller tx-sender)
    (relationship-info (unwrap! 
      (map-get? peer-relationships { peer-id-1: peer-id-1, peer-id-2: peer-id-2 }) 
      ;; Try reverse order if not found
      (unwrap! 
        (map-get? peer-relationships { peer-id-1: peer-id-2, peer-id-2: peer-id-1 }) 
        ERR-RELATIONSHIP-NOT-FOUND
      )
    ))
    (peer-1-info (map-get? peer-identities { peer-id: peer-id-1 }))
    (peer-2-info (map-get? peer-identities { peer-id: peer-id-2 }))
  )
    (asserts! (is-some peer-1-info) ERR-PEER-NOT-FOUND)
    (asserts! (is-some peer-2-info) ERR-PEER-NOT-FOUND)
    (asserts! (or 
                (is-eq (get owner (unwrap-panic peer-1-info)) caller)
                (is-eq (get owner (unwrap-panic peer-2-info)) caller)
              ) ERR-NOT-AUTHORIZED)
    
    (map-set peer-relationships
      { peer-id-1: peer-id-1, peer-id-2: peer-id-2 }
      (merge relationship-info {
        relationship-type: relationship-type,
        metadata: metadata
      })
    )
    
    (ok true)
  )
)

(define-public (grant-peer-permission 
    (peer-id (string-ascii 36)) 
    (user principal) 
    (permission-level uint)
  )
  (let (
    (caller tx-sender)
    (peer-info (map-get? peer-identities { peer-id: peer-id }))
  )
    (asserts! (is-some peer-info) ERR-PEER-NOT-FOUND)
    (asserts! (is-eq (get owner (unwrap-panic peer-info)) caller) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-permission permission-level) ERR-UNKNOWN-PERMISSION)
    
    (map-set peer-permissions
      { peer-id: peer-id, user: user }
      { permission-level: permission-level }
    )
    
    (ok true)
  )
)

(define-public (remove-peer-permission 
    (peer-id (string-ascii 36)) 
    (user principal)
  )
  (let (
    (caller tx-sender)
    (peer-info (map-get? peer-identities { peer-id: peer-id }))
  )
    (asserts! (is-some peer-info) ERR-PEER-NOT-FOUND)
    (asserts! (is-eq (get owner (unwrap-panic peer-info)) caller) ERR-NOT-AUTHORIZED)
    
    (map-delete peer-permissions
      { peer-id: peer-id, user: user }
    )
    
    (ok true)
  )
)