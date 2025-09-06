;; Floral-Ledger-Authentication-System
;; Decentralized specimen authentication and collaborative research platform
;; Enables scientific institutions to maintain immutable botanical records
;; with cryptographic verification and distributed access governance

;; ===============================
;; SYSTEM CONFIGURATION CONSTANTS
;; ===============================

;; Administrative Authority Configuration
(define-constant SYSTEM_ADMINISTRATOR tx-sender)

;; Protocol Error Response Codes
(define-constant ERR_INVALID_PERMISSIONS (err u705))
(define-constant ERR_UNAUTHORIZED_ACCESS (err u700))
(define-constant ERR_SPECIMEN_NOT_FOUND (err u701))
(define-constant ERR_DUPLICATE_REGISTRATION (err u702))
(define-constant ERR_INVALID_NOMENCLATURE (err u703))
(define-constant ERR_MORPHOMETRY_OUT_BOUNDS (err u704))

;; Global Registry Counter
(define-data-var specimen-counter uint u0)

;; ===============================
;; PRIMARY DATA STORAGE STRUCTURES
;; ===============================

;; Comprehensive Botanical Specimen Registry
(define-map specimen-authentication-ledger
  { specimen-id: uint }
  {
    scientific-designation: (string-ascii 80),
    specimen-curator: principal,
    measurement-data: uint,
    registration-timestamp: uint,
    descriptive-metadata: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research Collaboration Access Control Matrix
(define-map collaborative-research-permissions
  { specimen-id: uint, researcher: principal }
  { access-granted: bool }
)

;; ===============================
;; CORE VALIDATION UTILITIES
;; ===============================

;; Verifies existence of specimen in authentication ledger
(define-private (specimen-record-exists (specimen-id uint))
  (is-some (map-get? specimen-authentication-ledger { specimen-id: specimen-id }))
)

;; Validates genetic identifier list according to scientific standards
(define-private (validate-genetic-markers (markers (list 8 (string-ascii 40))))
  (and
    (> (len markers) u0)
    (<= (len markers) u8)
    (is-eq (len (filter validate-single-marker markers)) (len markers))
  )
)

;; Confirms principal authority as specimen curator
(define-private (verify-curator-authority (specimen-id uint) (curator principal))
  (match (map-get? specimen-authentication-ledger { specimen-id: specimen-id })
    specimen-record (is-eq (get specimen-curator specimen-record) curator)
    false
  )
)

;; Extracts morphometric measurement from specimen record
(define-private (retrieve-measurement-value (specimen-id uint))
  (default-to u0 
    (get measurement-data 
      (map-get? specimen-authentication-ledger { specimen-id: specimen-id })
    )
  )
)

;; Validates individual genetic marker format compliance
(define-private (validate-single-marker (marker (string-ascii 40)))
  (and 
    (> (len marker) u0)
    (< (len marker) u41)
  )
)

;; ===============================
;; SPECIMEN MANAGEMENT FUNCTIONS
;; ===============================

;; Primary specimen registration with complete metadata validation
(define-public (register-botanical-specimen (designation (string-ascii 80)) (measurements uint) (metadata (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (new-specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Scientific designation validation protocol
    (asserts! (> (len designation) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len designation) u81) ERR_INVALID_NOMENCLATURE)

    ;; Morphometric data boundary verification
    (asserts! (> measurements u0) ERR_MORPHOMETRY_OUT_BOUNDS)
    (asserts! (< measurements u2000000000) ERR_MORPHOMETRY_OUT_BOUNDS)

    ;; Descriptive metadata validation checks
    (asserts! (> (len metadata) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len metadata) u257) ERR_INVALID_NOMENCLATURE)

    ;; Genetic marker format compliance verification
    (asserts! (validate-genetic-markers markers) ERR_INVALID_NOMENCLATURE)

    ;; Commit specimen data to distributed ledger
    (map-insert specimen-authentication-ledger
      { specimen-id: new-specimen-id }
      {
        scientific-designation: designation,
        specimen-curator: tx-sender,
        measurement-data: measurements,
        registration-timestamp: block-height,
        descriptive-metadata: metadata,
        genetic-identifiers: markers
      }
    )

    ;; Initialize curator access privileges
    (map-insert collaborative-research-permissions
      { specimen-id: new-specimen-id, researcher: tx-sender }
      { access-granted: true }
    )

    ;; Update global specimen counter
    (var-set specimen-counter new-specimen-id)
    (ok new-specimen-id)
  )
)

;; Alternative specimen registration implementation with reorganized validation
(define-public (catalog-plant-specimen (designation (string-ascii 80)) (measurements uint) (metadata (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (next-specimen-id (+ (var-get specimen-counter) u1))
    )
    ;; Botanical nomenclature compliance verification
    (asserts! (> (len designation) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len designation) u81) ERR_INVALID_NOMENCLATURE)

    ;; Measurement data range validation
    (asserts! (> measurements u0) ERR_MORPHOMETRY_OUT_BOUNDS)
    (asserts! (< measurements u2000000000) ERR_MORPHOMETRY_OUT_BOUNDS)

    ;; Metadata field validation protocol
    (asserts! (> (len metadata) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len metadata) u257) ERR_INVALID_NOMENCLATURE)

    ;; Genetic identifier validation sequence
    (asserts! (validate-genetic-markers markers) ERR_INVALID_NOMENCLATURE)

    ;; Insert specimen record into authentication system
    (map-insert specimen-authentication-ledger
      { specimen-id: next-specimen-id }
      {
        scientific-designation: designation,
        specimen-curator: tx-sender,
        measurement-data: measurements,
        registration-timestamp: block-height,
        descriptive-metadata: metadata,
        genetic-identifiers: markers
      }
    )

    ;; Establish initial research access permissions
    (map-insert collaborative-research-permissions
      { specimen-id: next-specimen-id, researcher: tx-sender }
      { access-granted: true }
    )

    ;; Increment specimen identification counter
    (var-set specimen-counter next-specimen-id)
    (ok next-specimen-id)
  )
)

;; Specimen record modification with curatorial authority verification
(define-public (modify-specimen-record (specimen-id uint) (updated-designation (string-ascii 80)) (updated-measurements uint) (updated-metadata (string-ascii 256)) (updated-markers (list 8 (string-ascii 40))))
  (let
    (
      (existing-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen existence and curatorial permissions
    (asserts! (specimen-record-exists specimen-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-curator existing-record) tx-sender) ERR_INVALID_PERMISSIONS)

    ;; Updated designation validation protocol
    (asserts! (> (len updated-designation) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len updated-designation) u81) ERR_INVALID_NOMENCLATURE)

    ;; Updated measurement boundary checks
    (asserts! (> updated-measurements u0) ERR_MORPHOMETRY_OUT_BOUNDS)
    (asserts! (< updated-measurements u2000000000) ERR_MORPHOMETRY_OUT_BOUNDS)

    ;; Updated metadata validation sequence
    (asserts! (> (len updated-metadata) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len updated-metadata) u257) ERR_INVALID_NOMENCLATURE)

    ;; Updated genetic marker compliance verification
    (asserts! (validate-genetic-markers updated-markers) ERR_INVALID_NOMENCLATURE)

    ;; Apply modifications to specimen record
    (map-set specimen-authentication-ledger
      { specimen-id: specimen-id }
      (merge existing-record { 
        scientific-designation: updated-designation, 
        measurement-data: updated-measurements, 
        descriptive-metadata: updated-metadata, 
        genetic-identifiers: updated-markers 
      })
    )
    (ok true)
  )
)

;; Specimen removal from authentication ledger
(define-public (remove-specimen-record (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Verify specimen exists and user has removal authority
    (asserts! (specimen-record-exists specimen-id) ERR_SPECIMEN_NOT_FOUND)
    (asserts! (is-eq (get specimen-curator specimen-record) tx-sender) ERR_INVALID_PERMISSIONS)

    ;; Execute specimen record deletion
    (map-delete specimen-authentication-ledger { specimen-id: specimen-id })
    (ok true)
  )
)

;; ===============================
;; DATA RETRIEVAL INTERFACE
;; ===============================

;; Comprehensive specimen record visualization generator
(define-public (generate-specimen-display (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Construct complete specimen visualization package
    (ok {
      display-section: "Botanical Specimen Authentication Display",
      scientific-designation: (get scientific-designation specimen-record),
      specimen-curator: (get specimen-curator specimen-record),
      descriptive-metadata: (get descriptive-metadata specimen-record),
      genetic-identifiers: (get genetic-identifiers specimen-record)
    })
  )
)

;; Optimized specimen data retrieval for minimal gas consumption
(define-public (fetch-specimen-essentials (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Return core specimen identification data
    (ok {
      scientific-designation: (get scientific-designation specimen-record),
      specimen-curator: (get specimen-curator specimen-record),
      measurement-data: (get measurement-data specimen-record)
    })
  )
)

;; High-efficiency specimen query for research applications
(define-public (retrieve-specimen-summary (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Generate comprehensive specimen summary package
    (ok {
      designation: (get scientific-designation specimen-record),
      curator: (get specimen-curator specimen-record),
      measurements: (get measurement-data specimen-record),
      metadata: (get descriptive-metadata specimen-record),
      markers: (get genetic-identifiers specimen-record)
    })
  )
)

;; Minimal specimen identification for citation purposes
(define-public (get-specimen-citation-data (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    ;; Return citation-ready minimal specimen information
    (ok {
      scientific-designation: (get scientific-designation specimen-record),
      specimen-curator: (get specimen-curator specimen-record)
    })
  )
)

;; Targeted metadata extraction utility
(define-public (extract-specimen-metadata (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-authentication-ledger { specimen-id: specimen-id }) ERR_SPECIMEN_NOT_FOUND))
    )
    (ok (get descriptive-metadata specimen-record))
  )
)

;; ===============================
;; VALIDATION AND UTILITY SERVICES
;; ===============================

;; Pre-registration parameter validation service
(define-public (verify-registration-parameters (designation (string-ascii 80)) (measurements uint) (metadata (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (begin
    ;; Scientific designation compliance verification
    (asserts! (> (len designation) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len designation) u81) ERR_INVALID_NOMENCLATURE)

    ;; Morphometric measurement range validation
    (asserts! (> measurements u0) ERR_MORPHOMETRY_OUT_BOUNDS)
    (asserts! (< measurements u2000000000) ERR_MORPHOMETRY_OUT_BOUNDS)

    ;; Descriptive metadata format verification
    (asserts! (> (len metadata) u0) ERR_INVALID_NOMENCLATURE)
    (asserts! (< (len metadata) u257) ERR_INVALID_NOMENCLATURE)

    ;; Genetic marker standard compliance check
    (asserts! (validate-genetic-markers markers) ERR_INVALID_NOMENCLATURE)
    (ok true)
  )
)

