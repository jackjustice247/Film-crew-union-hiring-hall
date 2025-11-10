;; Film Crew Union Hiring Hall - Crew Hiring Coordinator
;; Match workers with productions, verify union status, track seniority, coordinate assignments, and ensure contract compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-available (err u105))
(define-constant err-insufficient-seniority (err u106))
(define-constant err-invalid-input (err u107))
(define-constant err-job-filled (err u108))
(define-constant err-already-assigned (err u109))

;; Worker status constants
(define-constant status-active u1)
(define-constant status-inactive u2)
(define-constant status-suspended u3)

;; Job status constants
(define-constant job-status-open u1)
(define-constant job-status-filled u2)
(define-constant job-status-cancelled u3)
(define-constant job-status-completed u4)

;; Assignment status constants
(define-constant assignment-status-pending u1)
(define-constant assignment-status-active u2)
(define-constant assignment-status-completed u3)
(define-constant assignment-status-cancelled u4)

;; Data Variables
(define-data-var next-worker-id uint u1)
(define-data-var next-job-id uint u1)
(define-data-var next-assignment-id uint u1)
(define-data-var platform-admin principal contract-owner)

;; Data Maps
;; Worker profiles with union credentials and skills
(define-map workers
    { worker-id: uint }
    {
        worker-address: principal,
        union-member-since: uint,
        status: uint,
        skill-level: uint,
        total-jobs-completed: uint,
        is-available: bool,
        union-verified: bool,
        created-at: uint
    }
)

;; Principal to worker ID mapping
(define-map worker-principals
    { worker-address: principal }
    { worker-id: uint }
)

;; Production job listings
(define-map jobs
    { job-id: uint }
    {
        production-company: principal,
        job-title: (string-ascii 100),
        required-skill-level: uint,
        minimum-seniority-days: uint,
        compensation: uint,
        duration-days: uint,
        status: uint,
        assigned-worker-id: (optional uint),
        posted-at: uint
    }
)

;; Assignment records linking workers to jobs
(define-map assignments
    { assignment-id: uint }
    {
        worker-id: uint,
        job-id: uint,
        status: uint,
        assigned-at: uint,
        started-at: (optional uint),
        completed-at: (optional uint),
        production-rating: (optional uint)
    }
)

;; Worker skills tracking
(define-map worker-skills
    { worker-id: uint, skill-category: (string-ascii 50) }
    { skill-rating: uint, certified: bool }
)

;; Compliance tracking
(define-map compliance-records
    { record-id: uint }
    {
        job-id: uint,
        worker-id: uint,
        compliance-check-date: uint,
        is-compliant: bool,
        notes: (string-ascii 200)
    }
)

;; Seniority calculations cache
(define-map seniority-rankings
    { worker-id: uint }
    { 
        seniority-points: uint,
        last-calculated: uint
    }
)

;; Read-Only Functions

;; Get worker profile information
(define-read-only (get-worker-profile (worker-id uint))
    (ok (map-get? workers { worker-id: worker-id }))
)

;; Get worker ID from principal
(define-read-only (get-worker-id (worker-address principal))
    (ok (map-get? worker-principals { worker-address: worker-address }))
)

;; Get job details
(define-read-only (get-job-details (job-id uint))
    (ok (map-get? jobs { job-id: job-id }))
)

;; Get assignment information
(define-read-only (get-assignment (assignment-id uint))
    (ok (map-get? assignments { assignment-id: assignment-id }))
)

;; Get worker skill rating
(define-read-only (get-worker-skill (worker-id uint) (skill-category (string-ascii 50)))
    (ok (map-get? worker-skills { worker-id: worker-id, skill-category: skill-category }))
)

;; Calculate worker seniority in days
(define-read-only (calculate-seniority-days (worker-id uint))
    (match (map-get? workers { worker-id: worker-id })
        worker-data 
        (let ((days-as-member (/ (- stacks-block-height (get union-member-since worker-data)) u144)))
            (ok days-as-member))
        (err err-not-found)
    )
)

;; Check if worker meets job requirements
(define-read-only (check-worker-eligibility (worker-id uint) (job-id uint))
    (match (map-get? workers { worker-id: worker-id })
        worker-data
        (match (map-get? jobs { job-id: job-id })
            job-data
            (let (
                (seniority-result (unwrap! (calculate-seniority-days worker-id) (err err-not-found)))
                (meets-skill (>= (get skill-level worker-data) (get required-skill-level job-data)))
                (meets-seniority (>= seniority-result (get minimum-seniority-days job-data)))
                (is-available (get is-available worker-data))
                (is-verified (get union-verified worker-data))
                (is-active (is-eq (get status worker-data) status-active))
            )
                (ok {
                    eligible: (and meets-skill (and meets-seniority (and is-available (and is-verified is-active)))),
                    meets-skill: meets-skill,
                    meets-seniority: meets-seniority,
                    is-available: is-available,
                    is-verified: is-verified,
                    is-active: is-active
                })
            )
            (err err-not-found)
        )
        (err err-not-found)
    )
)

;; Get seniority ranking for worker
(define-read-only (get-seniority-ranking (worker-id uint))
    (match (map-get? seniority-rankings { worker-id: worker-id })
        ranking (ok ranking)
        (err err-not-found)
    )
)

;; Check compliance status
(define-read-only (check-compliance (record-id uint))
    (ok (map-get? compliance-records { record-id: record-id }))
)

;; Public Functions

;; Register a new union worker
(define-public (register-worker (union-member-since uint) (skill-level uint))
    (let (
        (worker-id (var-get next-worker-id))
        (caller tx-sender)
    )
        (asserts! (is-none (map-get? worker-principals { worker-address: caller })) err-already-exists)
        (asserts! (> skill-level u0) err-invalid-input)
        
        (map-set workers
            { worker-id: worker-id }
            {
                worker-address: caller,
                union-member-since: union-member-since,
                status: status-active,
                skill-level: skill-level,
                total-jobs-completed: u0,
                is-available: true,
                union-verified: false,
                created-at: stacks-block-height
            }
        )
        
        (map-set worker-principals
            { worker-address: caller }
            { worker-id: worker-id }
        )
        
        (var-set next-worker-id (+ worker-id u1))
        (ok worker-id)
    )
)

;; Verify union status (admin only)
(define-public (verify-union-status (worker-id uint) (verified bool))
    (let ((worker-data (unwrap! (map-get? workers { worker-id: worker-id }) err-not-found)))
        (asserts! (is-eq tx-sender (var-get platform-admin)) err-owner-only)
        
        (map-set workers
            { worker-id: worker-id }
            (merge worker-data { union-verified: verified })
        )
        (ok true)
    )
)

;; Update worker availability
(define-public (update-availability (available bool))
    (let (
        (worker-lookup (unwrap! (map-get? worker-principals { worker-address: tx-sender }) err-not-found))
        (worker-id (get worker-id worker-lookup))
        (worker-data (unwrap! (map-get? workers { worker-id: worker-id }) err-not-found))
    )
        (asserts! (is-eq (get worker-address worker-data) tx-sender) err-unauthorized)
        
        (map-set workers
            { worker-id: worker-id }
            (merge worker-data { is-available: available })
        )
        (ok true)
    )
)

;; Post a new production job
(define-public (post-job 
    (job-title (string-ascii 100))
    (required-skill-level uint)
    (minimum-seniority-days uint)
    (compensation uint)
    (duration-days uint))
    (let ((job-id (var-get next-job-id)))
        (asserts! (> required-skill-level u0) err-invalid-input)
        (asserts! (> compensation u0) err-invalid-input)
        (asserts! (> duration-days u0) err-invalid-input)
        
        (map-set jobs
            { job-id: job-id }
            {
                production-company: tx-sender,
                job-title: job-title,
                required-skill-level: required-skill-level,
                minimum-seniority-days: minimum-seniority-days,
                compensation: compensation,
                duration-days: duration-days,
                status: job-status-open,
                assigned-worker-id: none,
                posted-at: stacks-block-height
            }
        )
        
        (var-set next-job-id (+ job-id u1))
        (ok job-id)
    )
)

;; Assign worker to a job
(define-public (assign-worker (worker-id uint) (job-id uint))
    (let (
        (worker-data (unwrap! (map-get? workers { worker-id: worker-id }) err-not-found))
        (job-data (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
        (eligibility (unwrap! (check-worker-eligibility worker-id job-id) err-not-found))
        (assignment-id (var-get next-assignment-id))
    )
        (asserts! (is-eq tx-sender (get production-company job-data)) err-unauthorized)
        (asserts! (is-eq (get status job-data) job-status-open) err-job-filled)
        (asserts! (get eligible eligibility) err-insufficient-seniority)
        
        ;; Create assignment record
        (map-set assignments
            { assignment-id: assignment-id }
            {
                worker-id: worker-id,
                job-id: job-id,
                status: assignment-status-active,
                assigned-at: stacks-block-height,
                started-at: (some stacks-block-height),
                completed-at: none,
                production-rating: none
            }
        )
        
        ;; Update job status
        (map-set jobs
            { job-id: job-id }
            (merge job-data {
                status: job-status-filled,
                assigned-worker-id: (some worker-id)
            })
        )
        
        ;; Update worker availability
        (map-set workers
            { worker-id: worker-id }
            (merge worker-data { is-available: false })
        )
        
        (var-set next-assignment-id (+ assignment-id u1))
        (ok assignment-id)
    )
)

;; Complete an assignment
(define-public (complete-assignment (assignment-id uint) (rating uint))
    (let (
        (assignment-data (unwrap! (map-get? assignments { assignment-id: assignment-id }) err-not-found))
        (worker-id (get worker-id assignment-data))
        (job-id (get job-id assignment-data))
        (job-data (unwrap! (map-get? jobs { job-id: job-id }) err-not-found))
        (worker-data (unwrap! (map-get? workers { worker-id: worker-id }) err-not-found))
    )
        (asserts! (is-eq tx-sender (get production-company job-data)) err-unauthorized)
        (asserts! (is-eq (get status assignment-data) assignment-status-active) err-invalid-status)
        (asserts! (<= rating u10) err-invalid-input)
        
        ;; Update assignment
        (map-set assignments
            { assignment-id: assignment-id }
            (merge assignment-data {
                status: assignment-status-completed,
                completed-at: (some stacks-block-height),
                production-rating: (some rating)
            })
        )
        
        ;; Update job status
        (map-set jobs
            { job-id: job-id }
            (merge job-data { status: job-status-completed })
        )
        
        ;; Update worker stats and availability
        (map-set workers
            { worker-id: worker-id }
            (merge worker-data {
                total-jobs-completed: (+ (get total-jobs-completed worker-data) u1),
                is-available: true
            })
        )
        
        (ok true)
    )
)

;; Add or update worker skill
(define-public (add-worker-skill (skill-category (string-ascii 50)) (skill-rating uint) (certified bool))
    (let (
        (worker-lookup (unwrap! (map-get? worker-principals { worker-address: tx-sender }) err-not-found))
        (worker-id (get worker-id worker-lookup))
    )
        (asserts! (<= skill-rating u10) err-invalid-input)
        
        (map-set worker-skills
            { worker-id: worker-id, skill-category: skill-category }
            { skill-rating: skill-rating, certified: certified }
        )
        (ok true)
    )
)

;; Update platform admin
(define-public (update-platform-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender (var-get platform-admin)) err-owner-only)
        (var-set platform-admin new-admin)
        (ok true)
    )
)

;; Cancel a job posting
(define-public (cancel-job (job-id uint))
    (let ((job-data (unwrap! (map-get? jobs { job-id: job-id }) err-not-found)))
        (asserts! (is-eq tx-sender (get production-company job-data)) err-unauthorized)
        (asserts! (is-eq (get status job-data) job-status-open) err-invalid-status)
        
        (map-set jobs
            { job-id: job-id }
            (merge job-data { status: job-status-cancelled })
        )
        (ok true)
    )
)

