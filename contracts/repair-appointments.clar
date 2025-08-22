;; Cell Phone Repair Appointments Contract
;; Manages repair appointments, scheduling, and status tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-APPOINTMENT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STATUS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))

;; Data Variables
(define-data-var next-appointment-id uint u1)
(define-data-var total-appointments uint u0)

;; Data Maps
(define-map appointments
  { appointment-id: uint }
  {
    customer-name: (string-ascii 100),
    customer-phone: (string-ascii 20),
    customer-email: (string-ascii 100),
    device-brand: (string-ascii 50),
    device-model: (string-ascii 50),
    issue-description: (string-ascii 500),
    technician: (optional principal),
    priority: uint,
    status: uint,
    created-at: uint,
    scheduled-date: uint,
    estimated-completion: uint,
    actual-completion: (optional uint),
    total-cost: (optional uint),
    notes: (string-ascii 1000)
  }
)

(define-map customer-appointments
  { customer-phone: (string-ascii 20) }
  { appointment-ids: (list 50 uint) }
)

(define-map technician-assignments
  { technician: principal }
  { appointment-ids: (list 100 uint) }
)

;; Status codes: 1=scheduled, 2=in-progress, 3=waiting-parts, 4=completed, 5=cancelled
;; Priority codes: 1=low, 2=normal, 3=high, 4=urgent

;; Public Functions

;; Create new repair appointment
(define-public (create-appointment
  (customer-name (string-ascii 100))
  (customer-phone (string-ascii 20))
  (customer-email (string-ascii 100))
  (device-brand (string-ascii 50))
  (device-model (string-ascii 50))
  (issue-description (string-ascii 500))
  (priority uint)
  (scheduled-date uint))
  (let
    (
      (appointment-id (var-get next-appointment-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Fixed HTML entities to use native Clarity operators
    (asserts! (and (> priority u0) (<= priority u4)) ERR-INVALID-INPUT)
    (asserts! (> scheduled-date current-time) ERR-INVALID-INPUT)
    (asserts! (> (len customer-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len customer-phone) u0) ERR-INVALID-INPUT)

    ;; Create appointment record
    (map-set appointments
      { appointment-id: appointment-id }
      {
        customer-name: customer-name,
        customer-phone: customer-phone,
        customer-email: customer-email,
        device-brand: device-brand,
        device-model: device-model,
        issue-description: issue-description,
        technician: none,
        priority: priority,
        status: u1,
        created-at: current-time,
        scheduled-date: scheduled-date,
        estimated-completion: (+ scheduled-date u86400),
        actual-completion: none,
        total-cost: none,
        notes: ""
      }
    )

    ;; Update customer appointments list
    (let
      (
        (existing-appointments (default-to { appointment-ids: (list) }
          (map-get? customer-appointments { customer-phone: customer-phone })))
        (updated-list (unwrap-panic (as-max-len?
          (append (get appointment-ids existing-appointments) appointment-id) u50)))
      )
      (map-set customer-appointments
        { customer-phone: customer-phone }
        { appointment-ids: updated-list }
      )
    )

    ;; Update counters
    (var-set next-appointment-id (+ appointment-id u1))
    (var-set total-appointments (+ (var-get total-appointments) u1))

    (ok appointment-id)
  )
)

;; Assign technician to appointment
(define-public (assign-technician (appointment-id uint) (technician principal))
  (let
    (
      (appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-APPOINTMENT-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-eq tx-sender technician)) ERR-NOT-AUTHORIZED)

    ;; Update appointment with technician
    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment { technician: (some technician) })
    )

    ;; Update technician assignments
    (let
      (
        (existing-assignments (default-to { appointment-ids: (list) }
          (map-get? technician-assignments { technician: technician })))
        (updated-list (unwrap-panic (as-max-len?
          (append (get appointment-ids existing-assignments) appointment-id) u100)))
      )
      (map-set technician-assignments
        { technician: technician }
        { appointment-ids: updated-list }
      )
    )

    (ok true)
  )
)

;; Update appointment status
(define-public (update-status (appointment-id uint) (new-status uint) (notes (string-ascii 1000)))
  (let
    (
      (appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-APPOINTMENT-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Fixed HTML entities to use native Clarity operators
    (asserts! (and (> new-status u0) (<= new-status u5)) ERR-INVALID-STATUS)
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (is-eq (some tx-sender) (get technician appointment))) ERR-NOT-AUTHORIZED)

    ;; Update appointment status and completion time if completed
    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment {
        status: new-status,
        notes: notes,
        actual-completion: (if (is-eq new-status u4) (some current-time) (get actual-completion appointment))
      })
    )

    (ok true)
  )
)

;; Set final cost for completed repair
(define-public (set-final-cost (appointment-id uint) (total-cost uint))
  (let
    (
      (appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-APPOINTMENT-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                  (is-eq (some tx-sender) (get technician appointment))) ERR-NOT-AUTHORIZED)
    ;; Fixed HTML entities to use native Clarity operators
    (asserts! (> total-cost u0) ERR-INVALID-INPUT)

    (map-set appointments
      { appointment-id: appointment-id }
      (merge appointment { total-cost: (some total-cost) })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get appointment details
(define-read-only (get-appointment (appointment-id uint))
  (map-get? appointments { appointment-id: appointment-id })
)

;; Get customer appointments
(define-read-only (get-customer-appointments (customer-phone (string-ascii 20)))
  (map-get? customer-appointments { customer-phone: customer-phone })
)

;; Get technician assignments
(define-read-only (get-technician-assignments (technician principal))
  (map-get? technician-assignments { technician: technician })
)

;; Get total appointments count
(define-read-only (get-total-appointments)
  (var-get total-appointments)
)

;; Get next appointment ID
(define-read-only (get-next-appointment-id)
  (var-get next-appointment-id)
)
