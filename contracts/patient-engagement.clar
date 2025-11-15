(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PATIENT_NOT_FOUND (err u101))

(define-data-var admin principal tx-sender)

(define-map patients
  principal
  {
    name: (string-ascii 64),
    phone: (string-ascii 32),
    preferred-channel: (string-ascii 16)
  })

(define-data-var next-reminder-id uint u1)

(define-map reminders
  uint
  {
    patient: principal,
    kind: (string-ascii 32),
    scheduled-at: uint,
    sent: bool
  })

(define-map adherence-logs
  {
    patient: principal,
    medication-code: (string-ascii 32)
  }
  uint)

(define-map education-events
  uint
  {
    patient: principal,
    topic: (string-ascii 64),
    delivered-at: uint
  })

(define-map satisfaction-surveys
  uint
  {
    patient: principal,
    score: uint,
    comment: (string-utf8 256)
  })

(define-data-var next-education-id uint u1)
(define-data-var next-survey-id uint u1)

(define-read-only (get-admin)
  (ok (var-get admin)))

(define-private (only-admin)
  (if (is-eq tx-sender (var-get admin))
      (ok true)
      ERR_UNAUTHORIZED))

(define-public (set-admin (new-admin principal))
  (begin
    (try! (only-admin))
    (var-set admin new-admin)
    (ok true)))

(define-public (register-patient
    (who principal)
    (name (string-ascii 64))
    (phone (string-ascii 32))
    (preferred-channel (string-ascii 16)))
  (begin
    (try! (only-admin))
    (map-set patients
      who
      {
        name: name,
        phone: phone,
        preferred-channel: preferred-channel
      })
    (ok true)))

(define-read-only (get-patient (who principal))
  (map-get? patients who))

(define-public (schedule-reminder
    (who principal)
    (kind (string-ascii 32))
    (scheduled-at uint))
  (begin
    (try! (only-admin))
    (match (map-get? patients who)
      patient
        (let ((id (var-get next-reminder-id)))
          (begin
            (map-set reminders
              id
              {
                patient: who,
                kind: kind,
                scheduled-at: scheduled-at,
                sent: false
              })
            (var-set next-reminder-id (+ id u1))
            (ok id)))
      ERR_PATIENT_NOT_FOUND)))

(define-public (mark-reminder-sent (id uint))
  (begin
    (try! (only-admin))
    (match (map-get? reminders id)
      reminder
        (begin
          (map-set reminders
            id
            {
              patient: (get patient reminder),
              kind: (get kind reminder),
              scheduled-at: (get scheduled-at reminder),
              sent: true
            })
          (ok true))
      ERR_PATIENT_NOT_FOUND)))

(define-public (log-medication-adherence
    (who principal)
    (medication-code (string-ascii 32))
    (doses-taken uint))
  (begin
    (try! (only-admin))
    (match (map-get? patients who)
      patient
        (begin
          (map-set adherence-logs
            { patient: who, medication-code: medication-code }
            doses-taken)
          (ok true))
      ERR_PATIENT_NOT_FOUND)))

(define-public (record-education
    (who principal)
    (topic (string-ascii 64))
    (delivered-at uint))
  (begin
    (try! (only-admin))
    (match (map-get? patients who)
      patient
        (let ((id (var-get next-education-id)))
          (begin
            (map-set education-events
              id
              {
                patient: who,
                topic: topic,
                delivered-at: delivered-at
              })
            (var-set next-education-id (+ id u1))
            (ok id)))
      ERR_PATIENT_NOT_FOUND)))

(define-public (record-satisfaction
    (who principal)
    (score uint)
    (comment (string-utf8 256)))
  (begin
    (try! (only-admin))
    (match (map-get? patients who)
      patient
        (let ((id (var-get next-survey-id)))
          (begin
            (map-set satisfaction-surveys
              id
              {
                patient: who,
                score: score,
                comment: comment
              })
            (var-set next-survey-id (+ id u1))
            (ok id)))
      ERR_PATIENT_NOT_FOUND)))

(define-read-only (get-reminder (id uint))
  (map-get? reminders id))

(define-read-only (get-education (id uint))
  (map-get? education-events id))

(define-read-only (get-satisfaction (id uint))
  (map-get? satisfaction-surveys id))

(define-read-only (get-adherence
    (who principal)
    (medication-code (string-ascii 32)))
  (map-get? adherence-logs { patient: who, medication-code: medication-code }))

