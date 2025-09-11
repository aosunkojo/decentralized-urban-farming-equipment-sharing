;; Simple Urban Farming Equipment Sharing Contract

;; Error codes
(define-constant ERR-NOT-OWNER (err u100))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u101))
(define-constant ERR-UNAUTHORIZED (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Equipment status constants
(define-constant STATUS-AVAILABLE u0)
(define-constant STATUS-RENTED u1)
(define-constant STATUS-MAINTENANCE u2)

;; Data structures
(define-map equipment
  { equipment-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    daily-rate: uint,
    deposit-required: uint,
    status: uint,
    location: (string-ascii 200),
    total-rentals: uint,
    average-rating: uint,
    total-earnings: uint
  })

(define-map user-profiles
  { user: principal }
  {
    reputation-score: uint,
    total-rentals: uint,
    successful-rentals: uint,
    total-ratings: uint,
    average-rating: uint,
    total-spent: uint,
    total-earned: uint,
    join-date: uint
  })

(define-map rental-requests
  { request-id: uint }
  {
    equipment-id: uint,
    borrower: principal,
    owner: principal,
    start-date: uint,
    end-date: uint,
    daily-rate: uint,
    total-cost: uint,
    deposit-amount: uint,
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  })

;; Data variables
(define-data-var next-equipment-id uint u1)
(define-data-var next-request-id uint u1)
(define-data-var platform-earnings uint u0)
(define-data-var total-equipment-registered uint u0)
(define-data-var total-successful-rentals uint u0)

;; Read-only functions
(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment { equipment-id: equipment-id }))

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user }))

(define-read-only (get-rental-request (request-id uint))
  (map-get? rental-requests { request-id: request-id }))

(define-read-only (get-platform-stats)
  {
    total-equipment: (var-get total-equipment-registered),
    total-rentals: (var-get total-successful-rentals),
    platform-earnings: (var-get platform-earnings)
  })

;; Private functions
(define-private (create-user-profile (user principal))
  (map-set user-profiles
    { user: user }
    {
      reputation-score: u100,
      total-rentals: u0,
      successful-rentals: u0,
      total-ratings: u0,
      average-rating: u0,
      total-spent: u0,
      total-earned: u0,
      join-date: block-height
    }))

;; Public functions
(define-public (register-equipment 
  (name (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))
  (daily-rate uint)
  (deposit-required uint)
  (location (string-ascii 200)))
  (let ((equipment-id (var-get next-equipment-id)))
    (asserts! (> daily-rate u0) (err u400))
    (asserts! (> deposit-required u0) (err u401))
    
    (if (is-none (get-user-profile tx-sender))
      (create-user-profile tx-sender)
      true)
    
    (map-set equipment
      { equipment-id: equipment-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        category: category,
        daily-rate: daily-rate,
        deposit-required: deposit-required,
        status: STATUS-AVAILABLE,
        location: location,
        total-rentals: u0,
        average-rating: u0,
        total-earnings: u0
      })
    
    (var-set next-equipment-id (+ equipment-id u1))
    (var-set total-equipment-registered (+ (var-get total-equipment-registered) u1))
    (ok equipment-id)))

(define-public (request-rental 
  (equipment-id uint)
  (start-date uint)
  (end-date uint))
  (let ((equipment-data (unwrap! (get-equipment equipment-id) ERR-EQUIPMENT-NOT-FOUND))
        (request-id (var-get next-request-id))
        (rental-days (- end-date start-date))
        (daily-rate (get daily-rate equipment-data))
        (total-cost (* daily-rate rental-days))
        (deposit (get deposit-required equipment-data)))
    
    (asserts! (not (is-eq tx-sender (get owner equipment-data))) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status equipment-data) STATUS-AVAILABLE) ERR-EQUIPMENT-NOT-FOUND)
    (asserts! (> end-date start-date) (err u104))
    
    (map-set rental-requests
      { request-id: request-id }
      {
        equipment-id: equipment-id,
        borrower: tx-sender,
        owner: (get owner equipment-data),
        start-date: start-date,
        end-date: end-date,
        daily-rate: daily-rate,
        total-cost: total-cost,
        deposit-amount: deposit,
        status: "pending",
        created-at: block-height,
        completed-at: none
      })
    
    (var-set next-request-id (+ request-id u1))
    (ok request-id)))

(define-public (approve-rental (request-id uint))
  (let ((rental-data (unwrap! (get-rental-request request-id) (err u106))))
    (asserts! (is-eq tx-sender (get owner rental-data)) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status rental-data) "pending") (err u104))
    
    (let ((equipment-data (unwrap! (get-equipment (get equipment-id rental-data)) ERR-EQUIPMENT-NOT-FOUND)))
      (map-set equipment
        { equipment-id: (get equipment-id rental-data) }
        (merge equipment-data { status: STATUS-RENTED })))
    
    (map-set rental-requests
      { request-id: request-id }
      (merge rental-data { status: "approved" }))
    
    (ok true)))

(define-public (complete-rental (request-id uint))
  (let ((rental-data (unwrap! (get-rental-request request-id) (err u106))))
    (asserts! (or (is-eq tx-sender (get owner rental-data))
                  (is-eq tx-sender (get borrower rental-data))) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status rental-data) "approved") (err u107))
    
    ;; Update equipment status
    (let ((equipment-data (unwrap! (get-equipment (get equipment-id rental-data)) ERR-EQUIPMENT-NOT-FOUND)))
      (map-set equipment
        { equipment-id: (get equipment-id rental-data) }
        (merge equipment-data { 
          status: STATUS-AVAILABLE,
          total-rentals: (+ (get total-rentals equipment-data) u1),
          total-earnings: (+ (get total-earnings equipment-data) (get total-cost rental-data))
        })))
    
    ;; Update rental status
    (map-set rental-requests
      { request-id: request-id }
      (merge rental-data { 
        status: "completed",
        completed-at: (some block-height)
      }))
    
    (var-set total-successful-rentals (+ (var-get total-successful-rentals) u1))
    (ok true)))

(define-public (update-equipment-status (equipment-id uint) (new-status uint))
  (let ((equipment-data (unwrap! (get-equipment equipment-id) ERR-EQUIPMENT-NOT-FOUND)))
    (asserts! (is-eq (get owner equipment-data) tx-sender) ERR-NOT-OWNER)
    (asserts! (or (is-eq new-status STATUS-AVAILABLE) 
                  (is-eq new-status STATUS-MAINTENANCE)) 
              (err u402))
    
    (map-set equipment
      { equipment-id: equipment-id }
      (merge equipment-data { status: new-status }))
    (ok true)))

(define-public (get-equipment-count)
  (ok (var-get total-equipment-registered)))

(define-public (get-rental-count)
  (ok (var-get total-successful-rentals)))

