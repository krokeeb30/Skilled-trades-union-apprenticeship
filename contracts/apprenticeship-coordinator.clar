;; apprenticeship-coordinator
;; Enroll apprentices, track training hours, coordinate classroom instruction,
;; verify competencies, and certify journeyman completion

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-data (err u105))
(define-constant err-requirements-not-met (err u106))

;; Apprentice status
(define-constant status-enrolled u0)
(define-constant status-active u1)
(define-constant status-suspended u2)
(define-constant status-completed u3)
(define-constant status-withdrawn u4)

;; Minimum requirements for journeyman certification
(define-constant min-training-hours u8000)
(define-constant min-classroom-hours u144)
(define-constant min-competencies u10)

;; Data Variables
(define-data-var apprentice-counter uint u0)
(define-data-var training-record-counter uint u0)
(define-data-var classroom-record-counter uint u0)
(define-data-var competency-counter uint u0)
(define-data-var certification-counter uint u0)

;; Data Maps
(define-map apprentices
    uint
    {
        apprentice-address: principal,
        name: (string-ascii 100),
        trade: (string-ascii 100),
        enrollment-date: uint,
        status: uint,
        total-training-hours: uint,
        total-classroom-hours: uint,
        total-competencies: uint,
        is-certified: bool
    }
)

(define-map training-records
    uint
    {
        apprentice-id: uint,
        employer: principal,
        hours: uint,
        date: uint,
        description: (string-ascii 300),
        verified: bool,
        verifier: (optional principal)
    }
)

(define-map classroom-records
    uint
    {
        apprentice-id: uint,
        course-name: (string-ascii 200),
        hours: uint,
        completion-date: uint,
        instructor: principal,
        grade: (string-ascii 10)
    }
)

(define-map competencies
    uint
    {
        apprentice-id: uint,
        skill-name: (string-ascii 200),
        assessment-date: uint,
        assessor: principal,
        passed: bool,
        notes: (string-ascii 300)
    }
)

(define-map certifications
    uint
    {
        apprentice-id: uint,
        certification-date: uint,
        total-hours: uint,
        total-classroom: uint,
        total-competencies: uint,
        certifying-official: principal
    }
)

(define-map coordinators
    principal
    bool
)

(define-map employers
    principal
    bool
)

(define-map instructors
    principal
    bool
)

;; Authorization Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-coordinator)
    (default-to false (map-get? coordinators tx-sender))
)

(define-private (is-employer)
    (default-to false (map-get? employers tx-sender))
)

(define-private (is-instructor)
    (default-to false (map-get? instructors tx-sender))
)

;; Public Functions

;; Add coordinator
(define-public (add-coordinator (coordinator principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set coordinators coordinator true)
        (ok true)
    )
)

;; Add employer
(define-public (add-employer (employer principal))
    (begin
        (asserts! (or (is-contract-owner) (is-coordinator)) err-unauthorized)
        (map-set employers employer true)
        (ok true)
    )
)

;; Add instructor
(define-public (add-instructor (instructor principal))
    (begin
        (asserts! (or (is-contract-owner) (is-coordinator)) err-unauthorized)
        (map-set instructors instructor true)
        (ok true)
    )
)

;; Enroll apprentice
(define-public (enroll-apprentice (apprentice-address principal)
                                 (name (string-ascii 100))
                                 (trade (string-ascii 100)))
    (let
        (
            (apprentice-id (+ (var-get apprentice-counter) u1))
        )
        (asserts! (or (is-contract-owner) (is-coordinator)) err-unauthorized)
        (asserts! (> (len name) u0) err-invalid-data)
        (asserts! (> (len trade) u0) err-invalid-data)
        (map-set apprentices apprentice-id
            {
                apprentice-address: apprentice-address,
                name: name,
                trade: trade,
                enrollment-date: stacks-block-height,
                status: status-enrolled,
                total-training-hours: u0,
                total-classroom-hours: u0,
                total-competencies: u0,
                is-certified: false
            }
        )
        (var-set apprentice-counter apprentice-id)
        (ok apprentice-id)
    )
)

;; Record training hours
(define-public (record-training-hours (apprentice-id uint)
                                     (hours uint)
                                     (description (string-ascii 300)))
    (let
        (
            (record-id (+ (var-get training-record-counter) u1))
            (apprentice (unwrap! (map-get? apprentices apprentice-id) err-not-found))
        )
        (asserts! (is-employer) err-unauthorized)
        (asserts! (> hours u0) err-invalid-data)
        (map-set training-records record-id
            {
                apprentice-id: apprentice-id,
                employer: tx-sender,
                hours: hours,
                date: stacks-block-height,
                description: description,
                verified: false,
                verifier: none
            }
        )
        (var-set training-record-counter record-id)
        (ok record-id)
    )
)

;; Verify training hours
(define-public (verify-training-hours (record-id uint))
    (let
        (
            (record (unwrap! (map-get? training-records record-id) err-not-found))
            (apprentice-id (get apprentice-id record))
            (apprentice (unwrap! (map-get? apprentices apprentice-id) err-not-found))
            (hours (get hours record))
        )
        (asserts! (or (is-contract-owner) (is-coordinator)) err-unauthorized)
        (map-set training-records record-id
            (merge record {
                verified: true,
                verifier: (some tx-sender)
            })
        )
        (map-set apprentices apprentice-id
            (merge apprentice {
                total-training-hours: (+ (get total-training-hours apprentice) hours)
            })
        )
        (ok true)
    )
)

;; Record classroom instruction
(define-public (record-classroom-instruction (apprentice-id uint)
                                            (course-name (string-ascii 200))
                                            (hours uint)
                                            (grade (string-ascii 10)))
    (let
        (
            (record-id (+ (var-get classroom-record-counter) u1))
            (apprentice (unwrap! (map-get? apprentices apprentice-id) err-not-found))
        )
        (asserts! (is-instructor) err-unauthorized)
        (asserts! (> (len course-name) u0) err-invalid-data)
        (asserts! (> hours u0) err-invalid-data)
        (map-set classroom-records record-id
            {
                apprentice-id: apprentice-id,
                course-name: course-name,
                hours: hours,
                completion-date: stacks-block-height,
                instructor: tx-sender,
                grade: grade
            }
        )
        (map-set apprentices apprentice-id
            (merge apprentice {
                total-classroom-hours: (+ (get total-classroom-hours apprentice) hours)
            })
        )
        (var-set classroom-record-counter record-id)
        (ok record-id)
    )
)

;; Verify competency
(define-public (verify-competency (apprentice-id uint)
                                 (skill-name (string-ascii 200))
                                 (passed bool)
                                 (notes (string-ascii 300)))
    (let
        (
            (competency-id (+ (var-get competency-counter) u1))
            (apprentice (unwrap! (map-get? apprentices apprentice-id) err-not-found))
        )
        (asserts! (or (is-coordinator) (is-instructor)) err-unauthorized)
        (asserts! (> (len skill-name) u0) err-invalid-data)
        (map-set competencies competency-id
            {
                apprentice-id: apprentice-id,
                skill-name: skill-name,
                assessment-date: stacks-block-height,
                assessor: tx-sender,
                passed: passed,
                notes: notes
            }
        )
        (if passed
            (map-set apprentices apprentice-id
                (merge apprentice {
                    total-competencies: (+ (get total-competencies apprentice) u1)
                })
            )
            true
        )
        (var-set competency-counter competency-id)
        (ok competency-id)
    )
)

;; Update apprentice status
(define-public (update-apprentice-status (apprentice-id uint) (new-status uint))
    (let
        (
            (apprentice (unwrap! (map-get? apprentices apprentice-id) err-not-found))
        )
        (asserts! (or (is-contract-owner) (is-coordinator)) err-unauthorized)
        (asserts! (<= new-status status-withdrawn) err-invalid-status)
        (map-set apprentices apprentice-id
            (merge apprentice { status: new-status })
        )
        (ok true)
    )
)

;; Certify journeyman
(define-public (certify-journeyman (apprentice-id uint))
    (let
        (
            (certification-id (+ (var-get certification-counter) u1))
            (apprentice (unwrap! (map-get? apprentices apprentice-id) err-not-found))
            (training-hours (get total-training-hours apprentice))
            (classroom-hours (get total-classroom-hours apprentice))
            (verified-competencies (get total-competencies apprentice))
        )
        (asserts! (or (is-contract-owner) (is-coordinator)) err-unauthorized)
        (asserts! (>= training-hours min-training-hours) err-requirements-not-met)
        (asserts! (>= classroom-hours min-classroom-hours) err-requirements-not-met)
        (asserts! (>= verified-competencies min-competencies) err-requirements-not-met)
        (map-set certifications certification-id
            {
                apprentice-id: apprentice-id,
                certification-date: stacks-block-height,
                total-hours: training-hours,
                total-classroom: classroom-hours,
                total-competencies: verified-competencies,
                certifying-official: tx-sender
            }
        )
        (map-set apprentices apprentice-id
            (merge apprentice {
                is-certified: true,
                status: status-completed
            })
        )
        (var-set certification-counter certification-id)
        (ok certification-id)
    )
)

;; Read-only Functions

(define-read-only (get-apprentice (apprentice-id uint))
    (ok (map-get? apprentices apprentice-id))
)

(define-read-only (get-training-record (record-id uint))
    (ok (map-get? training-records record-id))
)

(define-read-only (get-classroom-record (record-id uint))
    (ok (map-get? classroom-records record-id))
)

(define-read-only (get-competency (competency-id uint))
    (ok (map-get? competencies competency-id))
)

(define-read-only (get-certification (certification-id uint))
    (ok (map-get? certifications certification-id))
)

(define-read-only (get-apprentice-counter)
    (ok (var-get apprentice-counter))
)

(define-read-only (get-training-record-counter)
    (ok (var-get training-record-counter))
)

(define-read-only (get-classroom-record-counter)
    (ok (var-get classroom-record-counter))
)

(define-read-only (get-competency-counter)
    (ok (var-get competency-counter))
)

(define-read-only (get-certification-counter)
    (ok (var-get certification-counter))
)

(define-read-only (is-coordinator-authorized (user principal))
    (ok (default-to false (map-get? coordinators user)))
)

(define-read-only (is-employer-authorized (user principal))
    (ok (default-to false (map-get? employers user)))
)

(define-read-only (is-instructor-authorized (user principal))
    (ok (default-to false (map-get? instructors user)))
)

(define-read-only (get-contract-owner)
    (ok contract-owner)
)

(define-read-only (check-certification-eligibility (apprentice-id uint))
    (match (map-get? apprentices apprentice-id)
        apprentice
        (ok {
            eligible: (and
                (>= (get total-training-hours apprentice) min-training-hours)
                (>= (get total-classroom-hours apprentice) min-classroom-hours)
                (>= (get total-competencies apprentice) min-competencies)
            ),
            training-hours: (get total-training-hours apprentice),
            classroom-hours: (get total-classroom-hours apprentice),
            competencies: (get total-competencies apprentice)
        })
        err-not-found
    )
)

