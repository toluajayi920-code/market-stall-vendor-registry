;; title: market_stall_vendor_registry
;; version: 1.0.0
;; summary: Smart contract for Market Stall Vendor Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-REGISTERED u409)
(define-constant ERR-INVALID-INPUT u400)

(define-map vendors
  { vendor-id: uint }
  { 
    name: (string-ascii 100),
    owner: principal,
    stall-location: (string-ascii 200),
    phone: (string-ascii 20),
    registration-date: uint,
    is-active: bool
  }
)

(define-map vendor-licenses
  { vendor-id: uint }
  {
    license-number: (string-ascii 50),
    expiry-date: uint,
    category: (string-ascii 50)
  }
)

(define-data-var next-vendor-id uint u1)
(define-data-var total-vendors uint u0)

(define-public (register-vendor (name (string-ascii 100)) (location (string-ascii 200)) (phone (string-ascii 20)))
  (let ((vendor-id (var-get next-vendor-id)))
    (map-set vendors 
      { vendor-id: vendor-id }
      {
        name: name,
        owner: tx-sender,
        stall-location: location,
        phone: phone,
        registration-date: burn-block-height,
        is-active: true
      }
    )
    (var-set next-vendor-id (+ vendor-id u1))
    (var-set total-vendors (+ (var-get total-vendors) u1))
    (ok vendor-id)
  )
)

(define-public (issue-license (vendor-id uint) (license-number (string-ascii 50)) (category (string-ascii 50)) (expiry-block uint))
  (let ((vendor (map-get? vendors { vendor-id: vendor-id })))
    (if (is-none vendor)
      (err ERR-NOT-FOUND)
      (if (not (is-eq tx-sender (get owner (unwrap! vendor (err ERR-NOT-FOUND)))))
        (err ERR-UNAUTHORIZED)
        (begin
          (map-set vendor-licenses
            { vendor-id: vendor-id }
            {
              license-number: license-number,
              expiry-date: expiry-block,
              category: category
            }
          )
          (ok true)
        )
      )
    )
  )
)

(define-public (deactivate-vendor (vendor-id uint))
  (let ((vendor (map-get? vendors { vendor-id: vendor-id })))
    (if (is-none vendor)
      (err ERR-NOT-FOUND)
      (if (not (is-eq tx-sender (get owner (unwrap! vendor (err ERR-NOT-FOUND)))))
        (err ERR-UNAUTHORIZED)
        (begin
          (map-set vendors
            { vendor-id: vendor-id }
            (merge (unwrap! vendor (err ERR-NOT-FOUND)) { is-active: false })
          )
          (ok true)
        )
      )
    )
  )
)

(define-public (update-phone (vendor-id uint) (new-phone (string-ascii 20)))
  (let ((vendor (map-get? vendors { vendor-id: vendor-id })))
    (if (is-none vendor)
      (err ERR-NOT-FOUND)
      (if (not (is-eq tx-sender (get owner (unwrap! vendor (err ERR-NOT-FOUND)))))
        (err ERR-UNAUTHORIZED)
        (begin
          (map-set vendors
            { vendor-id: vendor-id }
            (merge (unwrap! vendor (err ERR-NOT-FOUND)) { phone: new-phone })
          )
          (ok true)
        )
      )
    )
  )
)

(define-read-only (get-vendor (vendor-id uint))
  (map-get? vendors { vendor-id: vendor-id })
)

(define-read-only (get-license (vendor-id uint))
  (map-get? vendor-licenses { vendor-id: vendor-id })
)

(define-read-only (get-total-vendors)
  (var-get total-vendors)
)
