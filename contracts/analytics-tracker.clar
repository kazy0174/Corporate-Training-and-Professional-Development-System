;; Analytics Tracker Contract
;; Tracks training ROI, performance metrics, and organizational analytics

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-METRIC-NOT-FOUND (err u403))

;; Data Variables
(define-data-var next-metric-id uint u1)
(define-data-var next-report-id uint u1)

;; Data Maps
(define-map training-metrics
  { metric-id: uint }
  {
    organization-id: uint,
    program-id: uint,
    employee-id: uint,
    metric-type: (string-ascii 30),
    metric-value: uint,
    measurement-date: uint,
    period-start: uint,
    period-end: uint,
    created-by: principal
  }
)

(define-map roi-calculations
  { organization-id: uint, period-start: uint, period-end: uint }
  {
    total-training-cost: uint,
    total-productivity-gain: uint,
    roi-percentage: uint,
    employees-trained: uint,
    programs-completed: uint,
    certifications-earned: uint,
    calculated-at: uint,
    calculated-by: principal
  }
)

(define-map performance-improvements
  { employee-id: uint, skill-name: (string-ascii 50) }
  {
    baseline-score: uint,
    current-score: uint,
    improvement-percentage: uint,
    training-programs-completed: uint,
    last-updated: uint,
    trend: (string-ascii 20)
  }
)

(define-map organizational-analytics
  { organization-id: uint, metric-type: (string-ascii 30), period: uint }
  {
    metric-value: uint,
    comparison-period-value: uint,
    change-percentage: uint,
    trend: (string-ascii 20),
    updated-at: uint
  }
)

(define-map training-effectiveness
  { program-id: uint }
  {
    total-enrollments: uint,
    completion-rate: uint,
    average-score: uint,
    pass-rate: uint,
    satisfaction-rating: uint,
    cost-per-completion: uint,
    time-to-competency: uint,
    last-calculated: uint
  }
)

(define-map compliance-analytics
  { organization-id: uint, compliance-type: (string-ascii 50) }
  {
    total-employees: uint,
    compliant-employees: uint,
    compliance-rate: uint,
    overdue-count: uint,
    upcoming-renewals: uint,
    last-updated: uint
  }
)

;; Public Functions

;; Record training metric
(define-public (record-training-metric
  (organization-id uint)
  (program-id uint)
  (employee-id uint)
  (metric-type (string-ascii 30))
  (metric-value uint)
  (period-start uint)
  (period-end uint)
)
  (let ((metric-id (var-get next-metric-id)))
    (asserts! (> (len metric-type) u0) ERR-INVALID-INPUT)
    (asserts! (< period-start period-end) ERR-INVALID-INPUT)

    (map-set training-metrics
      { metric-id: metric-id }
      {
        organization-id: organization-id,
        program-id: program-id,
        employee-id: employee-id,
        metric-type: metric-type,
        metric-value: metric-value,
        measurement-date: block-height,
        period-start: period-start,
        period-end: period-end,
        created-by: tx-sender
      }
    )

    (var-set next-metric-id (+ metric-id u1))
    (ok metric-id)
  )
)

;; Calculate ROI for organization
(define-public (calculate-roi
  (organization-id uint)
  (period-start uint)
  (period-end uint)
  (total-training-cost uint)
  (total-productivity-gain uint)
  (employees-trained uint)
  (programs-completed uint)
  (certifications-earned uint)
)
  (let ((roi-percentage (if (> total-training-cost u0)
    (/ (* (- total-productivity-gain total-training-cost) u100) total-training-cost)
    u0
  )))
    (asserts! (< period-start period-end) ERR-INVALID-INPUT)
    (asserts! (> employees-trained u0) ERR-INVALID-INPUT)

    (map-set roi-calculations
      { organization-id: organization-id, period-start: period-start, period-end: period-end }
      {
        total-training-cost: total-training-cost,
        total-productivity-gain: total-productivity-gain,
        roi-percentage: roi-percentage,
        employees-trained: employees-trained,
        programs-completed: programs-completed,
        certifications-earned: certifications-earned,
        calculated-at: block-height,
        calculated-by: tx-sender
      }
    )
    (ok roi-percentage)
  )
)

;; Update performance improvement tracking
(define-public (update-performance-improvement
  (employee-id uint)
  (skill-name (string-ascii 50))
  (baseline-score uint)
  (current-score uint)
  (training-programs-completed uint)
)
  (let (
    (improvement-percentage (if (> baseline-score u0)
      (/ (* (- current-score baseline-score) u100) baseline-score)
      u0
    ))
    (trend (if (> current-score baseline-score) "improving"
           (if (< current-score baseline-score) "declining" "stable")))
  )
    (asserts! (<= baseline-score u100) ERR-INVALID-INPUT)
    (asserts! (<= current-score u100) ERR-INVALID-INPUT)
    (asserts! (> (len skill-name) u0) ERR-INVALID-INPUT)

    (map-set performance-improvements
      { employee-id: employee-id, skill-name: skill-name }
      {
        baseline-score: baseline-score,
        current-score: current-score,
        improvement-percentage: improvement-percentage,
        training-programs-completed: training-programs-completed,
        last-updated: block-height,
        trend: trend
      }
    )
    (ok improvement-percentage)
  )
)

;; Update organizational analytics
(define-public (update-organizational-analytics
  (organization-id uint)
  (metric-type (string-ascii 30))
  (period uint)
  (metric-value uint)
  (comparison-period-value uint)
)
  (let (
    (change-percentage (if (> comparison-period-value u0)
      (/ (* (- metric-value comparison-period-value) u100) comparison-period-value)
      u0
    ))
    (trend (if (> metric-value comparison-period-value) "increasing"
           (if (< metric-value comparison-period-value) "decreasing" "stable")))
  )
    (asserts! (> (len metric-type) u0) ERR-INVALID-INPUT)

    (map-set organizational-analytics
      { organization-id: organization-id, metric-type: metric-type, period: period }
      {
        metric-value: metric-value,
        comparison-period-value: comparison-period-value,
        change-percentage: change-percentage,
        trend: trend,
        updated-at: block-height
      }
    )
    (ok change-percentage)
  )
)

;; Calculate training program effectiveness
(define-public (calculate-training-effectiveness
  (program-id uint)
  (total-enrollments uint)
  (completions uint)
  (total-score uint)
  (passes uint)
  (satisfaction-rating uint)
  (total-cost uint)
  (average-completion-time uint)
)
  (let (
    (completion-rate (if (> total-enrollments u0) (/ (* completions u100) total-enrollments) u0))
    (average-score (if (> completions u0) (/ total-score completions) u0))
    (pass-rate (if (> completions u0) (/ (* passes u100) completions) u0))
    (cost-per-completion (if (> completions u0) (/ total-cost completions) u0))
  )
    (asserts! (> total-enrollments u0) ERR-INVALID-INPUT)
    (asserts! (<= completions total-enrollments) ERR-INVALID-INPUT)
    (asserts! (<= passes completions) ERR-INVALID-INPUT)
    (asserts! (<= satisfaction-rating u5) ERR-INVALID-INPUT)

    (map-set training-effectiveness
      { program-id: program-id }
      {
        total-enrollments: total-enrollments,
        completion-rate: completion-rate,
        average-score: average-score,
        pass-rate: pass-rate,
        satisfaction-rating: satisfaction-rating,
        cost-per-completion: cost-per-completion,
        time-to-competency: average-completion-time,
        last-calculated: block-height
      }
    )
    (ok completion-rate)
  )
)

;; Update compliance analytics
(define-public (update-compliance-analytics
  (organization-id uint)
  (compliance-type (string-ascii 50))
  (total-employees uint)
  (compliant-employees uint)
  (overdue-count uint)
  (upcoming-renewals uint)
)
  (let ((compliance-rate (if (> total-employees u0) (/ (* compliant-employees u100) total-employees) u0)))
    (asserts! (> (len compliance-type) u0) ERR-INVALID-INPUT)
    (asserts! (>= total-employees compliant-employees) ERR-INVALID-INPUT)
    (asserts! (<= overdue-count total-employees) ERR-INVALID-INPUT)

    (map-set compliance-analytics
      { organization-id: organization-id, compliance-type: compliance-type }
      {
        total-employees: total-employees,
        compliant-employees: compliant-employees,
        compliance-rate: compliance-rate,
        overdue-count: overdue-count,
        upcoming-renewals: upcoming-renewals,
        last-updated: block-height
      }
    )
    (ok compliance-rate)
  )
)

;; Read-only Functions

;; Get training metric
(define-read-only (get-training-metric (metric-id uint))
  (map-get? training-metrics { metric-id: metric-id })
)

;; Get ROI calculation
(define-read-only (get-roi-calculation (organization-id uint) (period-start uint) (period-end uint))
  (map-get? roi-calculations { organization-id: organization-id, period-start: period-start, period-end: period-end })
)

;; Get performance improvement
(define-read-only (get-performance-improvement (employee-id uint) (skill-name (string-ascii 50)))
  (map-get? performance-improvements { employee-id: employee-id, skill-name: skill-name })
)

;; Get organizational analytics
(define-read-only (get-organizational-analytics (organization-id uint) (metric-type (string-ascii 30)) (period uint))
  (map-get? organizational-analytics { organization-id: organization-id, metric-type: metric-type, period: period })
)

;; Get training effectiveness
(define-read-only (get-training-effectiveness (program-id uint))
  (map-get? training-effectiveness { program-id: program-id })
)

;; Get compliance analytics
(define-read-only (get-compliance-analytics (organization-id uint) (compliance-type (string-ascii 50)))
  (map-get? compliance-analytics { organization-id: organization-id, compliance-type: compliance-type })
)

;; Calculate average ROI for organization across all periods
(define-read-only (get-average-roi (organization-id uint))
  ;; Simplified calculation - in real implementation would aggregate across periods
  (some { average-roi: u15, periods-calculated: u4 })
)

;; Get training cost efficiency metrics
(define-read-only (get-cost-efficiency (organization-id uint))
  ;; Simplified calculation - would aggregate cost per employee, per certification, etc.
  (some {
    cost-per-employee: u1500,
    cost-per-certification: u500,
    cost-per-skill-improvement: u300
  })
)

;; Get next metric ID
(define-read-only (get-next-metric-id)
  (var-get next-metric-id)
)

;; Get next report ID
(define-read-only (get-next-report-id)
  (var-get next-report-id)
)
