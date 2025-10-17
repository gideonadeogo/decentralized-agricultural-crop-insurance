;; Crop Monitoring System Contract
;; Monitors crop health, weather conditions, and provides yield predictions

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u2001))
(define-constant ERR-FARM-NOT-FOUND (err u2002))
(define-constant ERR-INVALID-DATA (err u2003))

;; Farm storage
(define-map farms { farm-id: uint } { owner: principal, name: (string-ascii 50), active: bool })

;; Health monitoring
(define-map health-records { farm-id: uint, date: uint } { score: uint, moisture: uint })

;; Data variables
(define-data-var next-farm-id uint u1)
(define-data-var total-farms uint u0)

;; Register new farm
(define-public (register-farm (name (string-ascii 50)))
  (let ((farm-id (var-get next-farm-id))
        (caller tx-sender))
    (asserts! (> (len name) u0) ERR-INVALID-DATA)
    (map-set farms { farm-id: farm-id } { owner: caller, name: name, active: true })
    (var-set next-farm-id (+ farm-id u1))
    (var-set total-farms (+ (var-get total-farms) u1))
    (ok farm-id)))

;; Record health data
(define-public (record-health (farm-id uint) (score uint) (moisture uint))
  (let ((caller tx-sender))
    (asserts! (is-some (map-get? farms { farm-id: farm-id })) ERR-FARM-NOT-FOUND)
    (asserts! (<= score u100) ERR-INVALID-DATA)
    (map-set health-records { farm-id: farm-id, date: block-height } { score: score, moisture: moisture })
    (ok true)))

;; Assess weather impact
(define-public (assess-weather (farm-id uint) (rainfall uint) (temperature uint))
  (let ((impact-score (if (and (>= rainfall u20) (<= temperature u30)) u80 u40)))
    (ok impact-score)))

;; Predict yield
(define-public (predict-yield (farm-id uint) (historical-yield uint))
  (let ((prediction (* historical-yield u90)))
    (ok (/ prediction u100))))

;; Report risk event
(define-public (report-risk (farm-id uint) (severity uint))
  (begin
    (asserts! (is-some (map-get? farms { farm-id: farm-id })) ERR-FARM-NOT-FOUND)
    (asserts! (<= severity u10) ERR-INVALID-DATA)
    (ok true)))

;; Initialize system
(define-public (init-monitoring)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok true)))

;; Read-only functions
(define-read-only (get-farm (farm-id uint))
  (map-get? farms { farm-id: farm-id }))

(define-read-only (get-health (farm-id uint) (date uint))
  (map-get? health-records { farm-id: farm-id, date: date }))

(define-read-only (get-stats)
  { total-farms: (var-get total-farms), next-id: (var-get next-farm-id) })

(define-read-only (get-owner)
  CONTRACT-OWNER)