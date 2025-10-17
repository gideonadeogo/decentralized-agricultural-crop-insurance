;; Parametric Coverage Calculator Contract
;; Calculates insurance premiums and manages policies for agricultural crop insurance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1001))
(define-constant ERR-INVALID-PARAMETERS (err u1002))

;; Policy storage
(define-map policies { policy-id: uint } { farmer: principal, amount: uint, active: bool })

;; Data variables
(define-data-var next-policy-id uint u1)
(define-data-var total-policies uint u0)

;; Create new insurance policy
(define-public (create-policy (amount uint))
  (let ((policy-id (var-get next-policy-id))
        (caller tx-sender))
    (asserts! (> amount u0) ERR-INVALID-PARAMETERS)
    (map-set policies { policy-id: policy-id } { farmer: caller, amount: amount, active: true })
    (var-set next-policy-id (+ policy-id u1))
    (var-set total-policies (+ (var-get total-policies) u1))
    (ok policy-id)))

;; Calculate premium
(define-public (calculate-premium (coverage uint))
  (let ((premium (/ (* coverage u5) u100)))
    (ok premium)))

;; Submit weather data
(define-public (submit-weather-data (location (string-ascii 50)) (rainfall uint))
  (begin
    (asserts! (> (len location) u0) ERR-INVALID-PARAMETERS)
    (ok true)))

;; File insurance claim
(define-public (file-claim (policy-id uint) (amount uint))
  (let ((policy (unwrap! (map-get? policies { policy-id: policy-id }) ERR-INVALID-PARAMETERS)))
    (asserts! (is-eq tx-sender (get farmer policy)) ERR-NOT-AUTHORIZED)
    (asserts! (get active policy) ERR-INVALID-PARAMETERS)
    (ok amount)))

;; Initialize system
(define-public (init-system)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok true)))

;; Read-only functions
(define-read-only (get-policy (policy-id uint))
  (map-get? policies { policy-id: policy-id }))

(define-read-only (get-stats)
  { total-policies: (var-get total-policies), next-id: (var-get next-policy-id) })

(define-read-only (get-owner)
  CONTRACT-OWNER)