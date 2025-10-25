;; Unity Pods - Decentralized Collective Support System
;; Community pods for shared financial resilience

(define-constant architect tx-sender)
(define-constant err-architect-privilege (err u100))
(define-constant err-ecosystem-live (err u101))
(define-constant err-ecosystem-dormant (err u102))
(define-constant err-pod-void (err u103))
(define-constant err-reserves-empty (err u104))
(define-constant err-outsider-status (err u105))
(define-constant err-ticket-void (err u106))
(define-constant err-designation-blank (err u107))
(define-constant err-pledge-zero (err u108))
(define-constant err-limit-insufficient (err u109))
(define-constant err-reference-bad (err u110))
(define-constant err-disbursement-bad (err u111))
(define-constant err-not-coordinator (err u112))
(define-constant err-coordinator-mismatch (err u113))
(define-constant err-audit-void (err u114))
(define-constant err-period-elapsed (err u115))
(define-constant err-period-invalid (err u116))

(define-data-var ecosystem-online bool false)
(define-data-var pod-registry uint u0)
(define-data-var audit-registry uint u0)

(define-map support-pods
  { pod-ref: uint }
  {
    designation: (string-ascii 50),
    collective-reserves: uint,
    pledge-amount: uint,
    relief-limit: uint,
    collective-members: (list 200 principal),
    coordinator: principal,
    validity-period: uint,
    formation-time: uint
  }
)

(define-map relief-tickets
  { ticket-ref: uint }
  {
    pod-ref: uint,
    requester: principal,
    disbursement-sum: uint,
    outcome: (string-ascii 20),
    submission-time: uint
  }
)

(define-map audit-trail
  { audit-ref: uint }
  {
    operation-tag: (string-ascii 20),
    pod-ref: (optional uint),
    ticket-ref: (optional uint),
    entity: (optional principal),
    monetary-value: (optional uint)
  }
)

(define-private (register-audit (operation-tag (string-ascii 20)) (pod-ref (optional uint)) (ticket-ref (optional uint)) (entity (optional principal)) (monetary-value (optional uint)))
  (let ((audit-ref (+ (var-get audit-registry) u1)))
    (var-set audit-registry audit-ref)
    (map-set audit-trail { audit-ref: audit-ref } { operation-tag: operation-tag, pod-ref: pod-ref, ticket-ref: ticket-ref, entity: entity, monetary-value: monetary-value })
    audit-ref
  )
)

(define-public (ignite-ecosystem)
  (begin
    (asserts! (is-eq tx-sender architect) err-architect-privilege)
    (asserts! (not (var-get ecosystem-online)) err-ecosystem-live)
    (var-set ecosystem-online true)
    (register-audit "ignite" none none none none)
    (ok true)
  )
)

(define-public (spawn-pod (designation (string-ascii 50)) (pledge-amount uint) (relief-limit uint) (coordinator principal) (validity-period uint))
  (begin
    (asserts! (var-get ecosystem-online) err-ecosystem-dormant)
    (asserts! (> (len designation) u0) err-designation-blank)
    (asserts! (> pledge-amount u0) err-pledge-zero)
    (asserts! (> relief-limit pledge-amount) err-limit-insufficient)
    (asserts! (not (is-eq coordinator tx-sender)) err-coordinator-mismatch)
    (asserts! (> validity-period u0) err-period-invalid)
    (let ((pod-ref (+ (var-get pod-registry) u1)) (formation-time (unwrap-panic (get-block-info? time u0))))
      (map-set support-pods { pod-ref: pod-ref } { designation: designation, collective-reserves: u0, pledge-amount: pledge-amount, relief-limit: relief-limit, collective-members: (list), coordinator: coordinator, validity-period: validity-period, formation-time: formation-time })
      (var-set pod-registry pod-ref)
      (register-audit "spawn-pod" (some pod-ref) none (some coordinator) none)
      (ok pod-ref)
    )
  )
)

(define-public (signal-interest (pod-ref uint))
  (begin
    (asserts! (var-get ecosystem-online) err-ecosystem-dormant)
    (asserts! (> pod-ref u0) err-reference-bad)
    (asserts! (<= pod-ref (var-get pod-registry)) err-pod-void)
    (let ((pod (unwrap! (map-get? support-pods { pod-ref: pod-ref }) err-pod-void)))
      (asserts! (is-eq (stx-transfer? (get pledge-amount pod) tx-sender (as-contract tx-sender)) (ok true)) err-reserves-empty)
      (register-audit "interest-signal" (some pod-ref) none (some tx-sender) none)
      (ok true)
    )
  )
)

(define-public (induct-member (pod-ref uint) (candidate principal))
  (begin
    (asserts! (var-get ecosystem-online) err-ecosystem-dormant)
    (asserts! (> pod-ref u0) err-reference-bad)
    (asserts! (<= pod-ref (var-get pod-registry)) err-pod-void)
    (let ((pod (unwrap! (map-get? support-pods { pod-ref: pod-ref }) err-pod-void)))
      (asserts! (is-eq tx-sender (get coordinator pod)) err-not-coordinator)
      (asserts! (not (is-eq candidate tx-sender)) err-coordinator-mismatch)
      (map-set support-pods { pod-ref: pod-ref } (merge pod { collective-reserves: (+ (get collective-reserves pod) (get pledge-amount pod)), collective-members: (unwrap! (as-max-len? (append (get collective-members pod) candidate) u200) err-pod-void) }))
      (register-audit "induct-member" (some pod-ref) none (some candidate) none)
      (ok true)
    )
  )
)

(define-public (lodge-ticket (pod-ref uint) (disbursement-sum uint))
  (begin
    (asserts! (var-get ecosystem-online) err-ecosystem-dormant)
    (asserts! (> pod-ref u0) err-reference-bad)
    (asserts! (<= pod-ref (var-get pod-registry)) err-pod-void)
    (asserts! (> disbursement-sum u0) err-disbursement-bad)
    (let ((pod (unwrap! (map-get? support-pods { pod-ref: pod-ref }) err-pod-void)) (ticket-ref (+ (var-get pod-registry) u1)) (submission-time (unwrap-panic (get-block-info? time u0))))
      (asserts! (is-some (index-of (get collective-members pod) tx-sender)) err-outsider-status)
      (asserts! (<= disbursement-sum (get relief-limit pod)) err-reserves-empty)
      (asserts! (<= submission-time (+ (get formation-time pod) (get validity-period pod))) err-period-elapsed)
      (map-set relief-tickets { ticket-ref: ticket-ref } { pod-ref: pod-ref, requester: tx-sender, disbursement-sum: disbursement-sum, outcome: "assessing", submission-time: submission-time })
      (var-set pod-registry ticket-ref)
      (register-audit "lodge-ticket" (some pod-ref) (some ticket-ref) (some tx-sender) (some disbursement-sum))
      (ok ticket-ref)
    )
  )
)

(define-public (adjudicate-ticket (ticket-ref uint) (authorize bool))
  (begin
    (asserts! (var-get ecosystem-online) err-ecosystem-dormant)
    (asserts! (> ticket-ref u0) err-reference-bad)
    (asserts! (<= ticket-ref (var-get pod-registry)) err-ticket-void)
    (let ((ticket (unwrap! (map-get? relief-tickets { ticket-ref: ticket-ref }) err-ticket-void)) (pod (unwrap! (map-get? support-pods { pod-ref: (get pod-ref ticket) }) err-pod-void)) (submission-time (unwrap-panic (get-block-info? time u0))))
      (asserts! (is-eq tx-sender (get coordinator pod)) err-not-coordinator)
      (asserts! (<= submission-time (+ (get submission-time ticket) (get validity-period pod))) err-period-elapsed)
      (if authorize
        (begin
          (asserts! (>= (get collective-reserves pod) (get disbursement-sum ticket)) err-reserves-empty)
          (map-set support-pods { pod-ref: (get pod-ref ticket) } (merge pod { collective-reserves: (- (get collective-reserves pod) (get disbursement-sum ticket)) }))
          (unwrap! (as-contract (stx-transfer? (get disbursement-sum ticket) tx-sender (get requester ticket))) err-reserves-empty)
          (map-set relief-tickets { ticket-ref: ticket-ref } (merge ticket { outcome: "authorized" }))
          (register-audit "adjudicate" (some (get pod-ref ticket)) (some ticket-ref) (some (get requester ticket)) (some (get disbursement-sum ticket)))
        )
        (begin
          (map-set relief-tickets { ticket-ref: ticket-ref } (merge ticket { outcome: "declined" }))
          (register-audit "adjudicate" (some (get pod-ref ticket)) (some ticket-ref) (some (get requester ticket)) none)
        )
      )
      (ok true)
    )
  )
)

(define-public (rotate-coordinator (pod-ref uint) (successor principal))
  (begin
    (asserts! (var-get ecosystem-online) err-ecosystem-dormant)
    (asserts! (> pod-ref u0) err-reference-bad)
    (asserts! (<= pod-ref (var-get pod-registry)) err-pod-void)
    (asserts! (not (is-eq successor tx-sender)) err-coordinator-mismatch)
    (let ((pod (unwrap! (map-get? support-pods { pod-ref: pod-ref }) err-pod-void)))
      (asserts! (is-eq tx-sender (get coordinator pod)) err-not-coordinator)
      (map-set support-pods { pod-ref: pod-ref } (merge pod { coordinator: successor }))
      (register-audit "rotate-coord" (some pod-ref) none (some successor) none)
      (ok true)
    )
  )
)

(define-read-only (inspect-pod (pod-ref uint))
  (begin
    (asserts! (> pod-ref u0) err-reference-bad)
    (asserts! (<= pod-ref (var-get pod-registry)) err-pod-void)
    (ok (unwrap! (map-get? support-pods { pod-ref: pod-ref }) err-pod-void))
  )
)

(define-read-only (inspect-ticket (ticket-ref uint))
  (begin
    (asserts! (> ticket-ref u0) err-reference-bad)
    (asserts! (<= ticket-ref (var-get pod-registry)) err-ticket-void)
    (ok (unwrap! (map-get? relief-tickets { ticket-ref: ticket-ref }) err-ticket-void))
  )
)

(define-read-only (inspect-audit (audit-ref uint))
  (begin
    (asserts! (> audit-ref u0) err-reference-bad)
    (asserts! (<= audit-ref (var-get audit-registry)) err-audit-void)
    (ok (unwrap! (map-get? audit-trail { audit-ref: audit-ref }) err-audit-void))
  )
)

(define-read-only (audit-total)
  (ok (var-get audit-registry))
)