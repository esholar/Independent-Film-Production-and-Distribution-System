;; Distribution Rights Contract
;; Manages licensing agreements and festival submissions

;; Constants
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-LICENSE-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-LICENSE-EXPIRED (err u503))
(define-constant ERR-TERRITORY-OCCUPIED (err u504))

;; Data Variables
(define-data-var next-license-id uint u1)
(define-data-var next-festival-id uint u1)

;; Data Maps
(define-map distribution-licenses
  { license-id: uint }
  {
    film-id: uint,
    licensee: principal,
    territory: (string-ascii 100),
    platform: (string-ascii 100),
    start-date: uint,
    end-date: uint,
    revenue-share: uint,
    status: (string-ascii 20),
    created-by: principal,
    created-at: uint
  }
)

(define-map territory-licenses
  { film-id: uint, territory: (string-ascii 100) }
  {
    active-license-id: (optional uint),
    license-count: uint
  }
)

(define-map festival-submissions
  { festival-id: uint }
  {
    film-id: uint,
    festival-name: (string-ascii 100),
    submission-date: uint,
    status: (string-ascii 20),
    award: (optional (string-ascii 100)),
    submitted-by: principal
  }
)

(define-map film-festivals
  { film-id: uint }
  {
    submission-count: uint,
    awards-count: uint
  }
)

;; Public Functions

;; Create distribution license
(define-public (create-license
  (film-id uint)
  (licensee principal)
  (territory (string-ascii 100))
  (platform (string-ascii 100))
  (start-date uint)
  (end-date uint)
  (revenue-share uint))
  (let ((license-id (var-get next-license-id))
        (territory-data (default-to
          { active-license-id: none, license-count: u0 }
          (map-get? territory-licenses { film-id: film-id, territory: territory }))))

    (asserts! (> (len territory) u0) ERR-INVALID-INPUT)
    (asserts! (> (len platform) u0) ERR-INVALID-INPUT)
    (asserts! (> end-date start-date) ERR-INVALID-INPUT)
    (asserts! (<= revenue-share u100) ERR-INVALID-INPUT)
    (asserts! (is-none (get active-license-id territory-data)) ERR-TERRITORY-OCCUPIED)

    (map-set distribution-licenses
      { license-id: license-id }
      {
        film-id: film-id,
        licensee: licensee,
        territory: territory,
        platform: platform,
        start-date: start-date,
        end-date: end-date,
        revenue-share: revenue-share,
        status: "active",
        created-by: tx-sender,
        created-at: block-height
      }
    )

    (map-set territory-licenses
      { film-id: film-id, territory: territory }
      {
        active-license-id: (some license-id),
        license-count: (+ (get license-count territory-data) u1)
      }
    )

    (var-set next-license-id (+ license-id u1))
    (ok license-id)
  )
)

;; Terminate license
(define-public (terminate-license (license-id uint))
  (let ((license-data (unwrap! (map-get? distribution-licenses { license-id: license-id }) ERR-LICENSE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get created-by license-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status license-data) "active") ERR-INVALID-INPUT)

    (map-set distribution-licenses
      { license-id: license-id }
      (merge license-data { status: "terminated" })
    )

    ;; Clear territory occupation
    (map-set territory-licenses
      { film-id: (get film-id license-data), territory: (get territory license-data) }
      { active-license-id: none, license-count: u1 }
    )

    (ok true)
  )
)

;; Submit to festival
(define-public (submit-to-festival
  (film-id uint)
  (festival-name (string-ascii 100)))
  (let ((festival-id (var-get next-festival-id))
        (festival-data (default-to
          { submission-count: u0, awards-count: u0 }
          (map-get? film-festivals { film-id: film-id }))))

    (asserts! (> (len festival-name) u0) ERR-INVALID-INPUT)

    (map-set festival-submissions
      { festival-id: festival-id }
      {
        film-id: film-id,
        festival-name: festival-name,
        submission-date: block-height,
        status: "submitted",
        award: none,
        submitted-by: tx-sender
      }
    )

    (map-set film-festivals
      { film-id: film-id }
      (merge festival-data {
        submission-count: (+ (get submission-count festival-data) u1)
      })
    )

    (var-set next-festival-id (+ festival-id u1))
    (ok festival-id)
  )
)

;; Update festival status
(define-public (update-festival-status
  (festival-id uint)
  (new-status (string-ascii 20))
  (award (optional (string-ascii 100))))
  (let ((festival-data (unwrap! (map-get? festival-submissions { festival-id: festival-id }) ERR-LICENSE-NOT-FOUND))
        (film-festival-data (default-to
          { submission-count: u0, awards-count: u0 }
          (map-get? film-festivals { film-id: (get film-id festival-data) }))))

    (asserts! (is-eq tx-sender (get submitted-by festival-data)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)

    (map-set festival-submissions
      { festival-id: festival-id }
      (merge festival-data {
        status: new-status,
        award: award
      })
    )

    ;; Update awards count if award given
    (match award
      award-name
      (map-set film-festivals
        { film-id: (get film-id festival-data) }
        (merge film-festival-data {
          awards-count: (+ (get awards-count film-festival-data) u1)
        })
      )
      true
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get license information
(define-read-only (get-license (license-id uint))
  (map-get? distribution-licenses { license-id: license-id })
)

;; Get territory license status
(define-read-only (get-territory-status (film-id uint) (territory (string-ascii 100)))
  (map-get? territory-licenses { film-id: film-id, territory: territory })
)

;; Get festival submission
(define-read-only (get-festival-submission (festival-id uint))
  (map-get? festival-submissions { festival-id: festival-id })
)

;; Get film festival summary
(define-read-only (get-film-festival-summary (film-id uint))
  (map-get? film-festivals { film-id: film-id })
)

;; Check if territory is available
(define-read-only (is-territory-available (film-id uint) (territory (string-ascii 100)))
  (match (map-get? territory-licenses { film-id: film-id, territory: territory })
    territory-data (is-none (get active-license-id territory-data))
    true
  )
)
