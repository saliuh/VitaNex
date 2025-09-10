;; VitaNex - Decentralized Medical Research Station Succession Protocol
;; A sophisticated smart contract system for managing succession protocols 
;; and resource allocation in medical research station operations on the Stacks blockchain

;; Error codes
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-FACILITY-ALREADY-OPERATIONAL (err u101))
(define-constant ERR-FACILITY-NOT-FOUND (err u102))
(define-constant ERR-INVALID-RESEARCHER (err u103))
(define-constant ERR-PROTOCOL-ACTIVATED (err u104))
(define-constant ERR-INSUFFICIENT-SUPPLIES (err u105))
(define-constant ERR-INVALID-SHIFT-DURATION (err u106))
(define-constant ERR-ZERO-DISTRIBUTION (err u107))
(define-constant ERR-INVALID-ASSISTANT (err u108))
(define-constant ERR-INVALID-SUPPLY-TYPE (err u109))
(define-constant ERR-INVALID-RESEARCH-LOG (err u110))
(define-constant ERR-INVALID-DISTRIBUTION-RATIO (err u111))

;; Constants for validation
(define-constant VALID-SUPPLY-TYPES (list 
    "PHARMACEUTICALS"
    "EQUIPMENT"
    "SPECIMENS"
    "DATA-STORAGE"
    "LAB-MODULES"
    "RESEARCH-FILES"
))

(define-constant MAX-DISTRIBUTION-RATIO u100)
(define-constant MIN-DISTRIBUTION-RATIO u1)
(define-constant MAX-SHIFT-DURATION u31536000) ;; 365 days in seconds
(define-constant MIN-SHIFT-DURATION u2592000) ;; 30 days in seconds

;; Data Maps - Core storage structures for VitaNex operations
(define-map vitanex-facilities
    principal
    {
        active: bool,
        assistant-director: principal,
        last-protocol-revision: uint,
        protocol-activated: bool,
        total-distributions: uint
    }
)

(define-map vitanex-inheritors
    { facility-director: principal, inheritor: principal }
    {
        supply-distribution: uint,
        supply-type: (string-ascii 14),
        research-log: (optional (string-utf8 256))
    }
)

(define-map vitanex-director-status
    principal
    {
        last-health-check: uint,
        research-shift: uint
    }
)

;; Define data variables
(define-data-var chief-medical-officer principal tx-sender)
(define-data-var minimum-research-shift uint MIN-SHIFT-DURATION)
(define-data-var maximum-research-shift uint MAX-SHIFT-DURATION)

;; Private validation functions
(define-private (validate-research-log (log (optional (string-utf8 256))))
    (match log
        research-entry (and 
            (is-some log)
            (< (len research-entry) u256)
            (> (len research-entry) u0)
            (not (is-eq research-entry u""))
        )
        true
    )
)

(define-private (validate-supply-type (supply (string-ascii 14)))
    (and
        (not (is-eq supply ""))
        (is-some (index-of VALID-SUPPLY-TYPES supply))
    )
)

(define-private (validate-distribution-ratio (distribution uint))
    (and 
        (>= distribution MIN-DISTRIBUTION-RATIO)
        (<= distribution MAX-DISTRIBUTION-RATIO)
    )
)

(define-private (validate-shift-duration (shift uint))
    (and 
        (>= shift MIN-SHIFT-DURATION)
        (<= shift MAX-SHIFT-DURATION)
        (> shift u0)
    )
)

(define-private (sanitize-log (input (string-utf8 256)))
    (let 
        (
            (default-log u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-log
        )
    )
)

(define-private (sanitize-shift (shift uint))
    (if (and (>= shift MIN-SHIFT-DURATION) (<= shift MAX-SHIFT-DURATION))
        shift
        MIN-SHIFT-DURATION
    )
)

(define-private (sanitize-distribution (distribution uint))
    (if (and (>= distribution MIN-DISTRIBUTION-RATIO) (<= distribution MAX-DISTRIBUTION-RATIO))
        distribution
        MIN-DISTRIBUTION-RATIO
    )
)

;; Public functions - Core VitaNex functionality

;; Establish new medical research facility with VitaNex protocol
(define-public (establish-facility (assistant-director principal))
    (let
        (
            (director tx-sender)
        )
        (asserts! (not (is-eq assistant-director director)) ERR-INVALID-ASSISTANT)
        (asserts! (is-none (map-get? vitanex-facilities director)) ERR-FACILITY-ALREADY-OPERATIONAL)
        (ok (map-set vitanex-facilities
            director
            {
                active: true,
                assistant-director: assistant-director,
                last-protocol-revision: stacks-block-height,
                protocol-activated: false,
                total-distributions: u0
            }
        ))
    )
)

;; Assign facility inheritor with comprehensive input validation
(define-public (assign-inheritor (inheritor principal) (distribution uint) (supply (string-ascii 14)) (log (optional (string-utf8 256))))
    (let
        (
            (director tx-sender)
            (facility-data (unwrap! (map-get? vitanex-facilities director) ERR-FACILITY-NOT-FOUND))
            (current-inheritor-data (map-get? vitanex-inheritors { facility-director: director, inheritor: inheritor }))
            (current-distribution (default-to u0 (get supply-distribution current-inheritor-data)))
            (sanitized-distribution (sanitize-distribution distribution))
            (is-valid-distribution (validate-distribution-ratio sanitized-distribution))
        )
        (asserts! (not (is-eq inheritor director)) ERR-INVALID-RESEARCHER)
        (asserts! (not (get protocol-activated facility-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! is-valid-distribution ERR-ZERO-DISTRIBUTION)
        (asserts! (validate-supply-type supply) ERR-INVALID-SUPPLY-TYPE)
        (asserts! (validate-research-log log) ERR-INVALID-RESEARCH-LOG)
        (asserts! (<= (- (+ (get total-distributions facility-data) sanitized-distribution) current-distribution) MAX-DISTRIBUTION-RATIO) ERR-INVALID-DISTRIBUTION-RATIO)
        
        ;; Update total distributions in facility
        (map-set vitanex-facilities
            director
            (merge facility-data { 
                total-distributions: (- (+ (get total-distributions facility-data) sanitized-distribution) current-distribution), 
                last-protocol-revision: stacks-block-height
            })
        )
        
        ;; Set inheritor data
        (ok (map-set vitanex-inheritors
            { facility-director: director, inheritor: inheritor }
            {
                supply-distribution: sanitized-distribution,
                supply-type: supply,
                research-log: log
            }
        ))
    )
)

;; Submit health check report with enhanced shift validation
(define-public (submit-health-report (optional-shift (optional uint)))
    (let
        (
            (director tx-sender)
            (current-time stacks-block-height)
            (raw-shift (match optional-shift
                shift shift
                (var-get minimum-research-shift)
            ))
            (sanitized-shift (sanitize-shift raw-shift))
        )
        (asserts! (validate-shift-duration sanitized-shift) ERR-INVALID-SHIFT-DURATION)
        
        (ok (map-set vitanex-director-status
            director
            {
                last-health-check: current-time,
                research-shift: sanitized-shift
            }
        ))
    )
)

;; Execute VitaNex succession protocol
(define-public (execute-succession-protocol (facility-director principal))
    (let
        (
            (assistant tx-sender)
            (facility-data (unwrap! (map-get? vitanex-facilities facility-director) ERR-FACILITY-NOT-FOUND))
            (status-data (unwrap! (map-get? vitanex-director-status facility-director) ERR-FACILITY-NOT-FOUND))
        )
        (asserts! (is-eq assistant (get assistant-director facility-data)) ERR-ACCESS-DENIED)
        (asserts! (get active facility-data) ERR-ACCESS-DENIED)
        (asserts! (not (get protocol-activated facility-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! (> stacks-block-height (+ (get last-health-check status-data) (get research-shift status-data))) ERR-ACCESS-DENIED)
        (asserts! (> (get total-distributions facility-data) u0) ERR-INVALID-RESEARCHER)
        
        (ok (map-set vitanex-facilities
            facility-director
            (merge facility-data { 
                protocol-activated: true,
                active: false,
                last-protocol-revision: stacks-block-height
            })
        ))
    )
)

;; Deactivate facility from VitaNex network
(define-public (deactivate-facility)
    (let
        (
            (director tx-sender)
            (facility-data (unwrap! (map-get? vitanex-facilities director) ERR-FACILITY-NOT-FOUND))
        )
        (asserts! (not (get protocol-activated facility-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set vitanex-facilities
            director
            (merge facility-data { 
                active: false,
                last-protocol-revision: stacks-block-height
            })
        ))
    )
)

;; Update assistant director in VitaNex system
(define-public (update-assistant-director (new-assistant principal))
    (let
        (
            (director tx-sender)
            (facility-data (unwrap! (map-get? vitanex-facilities director) ERR-FACILITY-NOT-FOUND))
        )
        (asserts! (not (is-eq new-assistant director)) ERR-INVALID-ASSISTANT)
        (asserts! (not (get protocol-activated facility-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set vitanex-facilities
            director
            (merge facility-data { 
                assistant-director: new-assistant,
                last-protocol-revision: stacks-block-height
            })
        ))
    )
)

;; Read-only functions - VitaNex data access

;; Get facility details from VitaNex registry
(define-read-only (get-facility (director principal))
    (map-get? vitanex-facilities director)
)

;; Get inheritor details from VitaNex system
(define-read-only (get-inheritor (facility-director principal) (inheritor principal))
    (map-get? vitanex-inheritors { facility-director: facility-director, inheritor: inheritor })
)

;; Check if facility is operational in VitaNex network
(define-read-only (is-facility-active (director principal))
    (match (map-get? vitanex-facilities director)
        facility-data (and (get active facility-data) (not (get protocol-activated facility-data)))
        false
    )
)

;; Get director status from VitaNex monitoring
(define-read-only (get-director-status (director principal))
    (map-get? vitanex-director-status director)
)

;; Get valid supply types supported by VitaNex
(define-read-only (get-valid-supply-types)
    VALID-SUPPLY-TYPES
)

;; Calculate time since last health check
(define-private (time-since-last-check (director principal))
    (match (map-get? vitanex-director-status director)
        status-data (- stacks-block-height  (get last-health-check status-data))
        u0
    )
)