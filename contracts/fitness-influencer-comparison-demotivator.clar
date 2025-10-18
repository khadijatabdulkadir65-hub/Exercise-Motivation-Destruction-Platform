;; Fitness Influencer Comparison Demotivator
;; A reality-check system that showcases the vast gulf between influencer capabilities and user expectations

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-ALREADY-SUBMITTED (err u203))
(define-constant ERR-INSUFFICIENT-DATA (err u204))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Influencer benchmark data structures
(define-map influencer-profiles
  { influencer-id: uint }
  {
    name: (string-ascii 50),
    warm-up-routine: (string-ascii 200),
    main-workout: (string-ascii 500),
    daily-hours: uint,
    genetic-advantage: uint, ;; 1-100 scale
    supplement-cost: uint,
    years-training: uint,
    followers: uint
  }
)

;; User workout submissions
(define-map user-workouts
  { user: principal, workout-id: uint }
  {
    description: (string-ascii 300),
    duration-minutes: uint,
    difficulty-self-rated: uint,
    equipment-used: (string-ascii 100),
    submission-date: uint,
    reality-check-score: uint,
    demotivation-level: uint
  }
)

;; Genetic disadvantage calculations
(define-map user-genetics
  { user: principal }
  {
    metabolism-rate: uint, ;; 1-100 (higher is faster)
    muscle-building-potential: uint, ;; 1-100
    injury-resistance: uint, ;; 1-100
    motivation-decay-rate: uint, ;; 1-100 (higher is faster decay)
    genetic-lottery-score: uint ;; Overall genetic advantage
  }
)

;; Reality check results
(define-map comparison-results
  { user: principal, comparison-id: uint }
  {
    user-workout-id: uint,
    matched-influencer-id: uint,
    performance-gap: uint,
    time-to-reach-level: uint, ;; In years
    required-investment: uint,
    harsh-reality-message: (string-ascii 300)
  }
)

;; Global variables
(define-data-var next-workout-id uint u1)
(define-data-var next-influencer-id uint u1)
(define-data-var next-comparison-id uint u1)
(define-data-var total-users-demotivated uint u0)

;; Initialize some influencer data
(map-set influencer-profiles
  { influencer-id: u1 }
  {
    name: "UltraFit Mike",
    warm-up-routine: "200 burpees, 10-mile run, 500 push-ups as light preparation",
    main-workout: "4-hour full-body compound movements with 400lb weights",
    daily-hours: u8,
    genetic-advantage: u95,
    supplement-cost: u500,
    years-training: u15,
    followers: u2000000
  }
)

(map-set influencer-profiles
  { influencer-id: u2 }
  {
    name: "Genetic Goddess Sarah",
    warm-up-routine: "45-minute yoga flow followed by 100 perfect form squats",
    main-workout: "Olympic lifting session with perfect technique and 6-pack visibility",
    daily-hours: u6,
    genetic-advantage: u98,
    supplement-cost: u300,
    years-training: u10,
    followers: u1500000
  }
)

;; Read-only functions
(define-read-only (get-influencer-profile (influencer-id uint))
  (map-get? influencer-profiles { influencer-id: influencer-id })
)

(define-read-only (get-user-workout (user principal) (workout-id uint))
  (map-get? user-workouts { user: user, workout-id: workout-id })
)

(define-read-only (get-user-genetics (user principal))
  (map-get? user-genetics { user: user })
)

(define-read-only (calculate-genetic-disadvantage (user principal))
  (let (
    (genetics (get-user-genetics user))
    (average-influencer-genetics u90)
  )
    (match genetics
      user-genetic-data (
        let (
          (user-score (get genetic-lottery-score user-genetic-data))
          (disadvantage (- average-influencer-genetics user-score))
        )
        (if (> disadvantage u0) disadvantage u0)
      )
      u50 ;; Default disadvantage if no data
    )
  )
)

(define-read-only (estimate-time-to-influencer-level (user-difficulty uint) (influencer-advantage uint))
  (let (
    (skill-gap (- influencer-advantage (* user-difficulty u10)))
    (years-needed (/ skill-gap u10))
  )
    (if (> years-needed u1) years-needed u1) ;; At least 1 year, realistically
  )
)

(define-read-only (calculate-supplement-costs (target-level uint) (current-genetics uint))
  (let (
    (genetic-gap (- target-level current-genetics))
    (monthly-cost (* genetic-gap u25))
    (annual-cost (* monthly-cost u12))
  )
    annual-cost
  )
)

(define-read-only (generate-reality-message (performance-gap uint) (time-needed uint) (cost uint))
  (if (> performance-gap u70)
    "Your beginner workout is what they do to cool down after their warm-up"
    (if (> time-needed u10)
      "At your current pace, you'll reach their level sometime after retirement"
      (if (> cost u5000)
        "The supplements alone cost more than most people's car payments"
        "With dedication and a small genetic modification, totally achievable!"
      )
    )
  )
)

;; Public functions
(define-public (submit-workout (description (string-ascii 300)) (duration uint) (difficulty uint) (equipment (string-ascii 100)))
  (let (
    (user tx-sender)
    (workout-id (var-get next-workout-id))
    (today stacks-block-height)
  )
    (asserts! (and (>= difficulty u1) (<= difficulty u10)) ERR-INVALID-INPUT)
    (asserts! (> duration u0) ERR-INVALID-INPUT)
    
    (map-set user-workouts
      { user: user, workout-id: workout-id }
      {
        description: description,
        duration-minutes: duration,
        difficulty-self-rated: difficulty,
        equipment-used: equipment,
        submission-date: today,
        reality-check-score: u0, ;; Will be calculated during comparison
        demotivation-level: u0
      }
    )
    
    (var-set next-workout-id (+ workout-id u1))
    (ok workout-id)
  )
)

(define-public (initialize-user-genetics)
  (let (
    (user tx-sender)
    ;; Pseudo-random genetic assignment based on block height and user
    (user-hash (mod stacks-block-height u1000))
    (metabolism (+ u20 (mod stacks-block-height u60)))
    (muscle-potential (+ u25 (mod user-hash u50)))
    (injury-resistance (+ u30 (mod (+ stacks-block-height user-hash) u40)))
    (motivation-decay (+ u40 (mod stacks-block-height u40)))
  )
    (asserts! (is-none (get-user-genetics user)) ERR-ALREADY-SUBMITTED)
    
    (let (
      (overall-score (/ (+ (+ metabolism muscle-potential) (+ injury-resistance (- u100 motivation-decay))) u4))
    )
      (map-set user-genetics
        { user: user }
        {
          metabolism-rate: metabolism,
          muscle-building-potential: muscle-potential,
          injury-resistance: injury-resistance,
          motivation-decay-rate: motivation-decay,
          genetic-lottery-score: overall-score
        }
      )
      
      (ok overall-score)
    )
  )
)

(define-public (get-reality-check (user-workout-id uint))
  (let (
    (user tx-sender)
    (workout (unwrap! (get-user-workout user user-workout-id) ERR-NOT-FOUND))
    (user-genetics-data (unwrap! (get-user-genetics user) ERR-INSUFFICIENT-DATA))
    (comparison-id (var-get next-comparison-id))
    
    ;; Select influencer based on user's difficulty rating
    (selected-influencer-id (if (> (get difficulty-self-rated workout) u7) u1 u2))
    (influencer (unwrap! (get-influencer-profile selected-influencer-id) ERR-NOT-FOUND))
    
    ;; Calculate brutal reality
    (performance-gap (- (get genetic-advantage influencer) (get genetic-lottery-score user-genetics-data)))
    (time-needed (estimate-time-to-influencer-level (get difficulty-self-rated workout) (get genetic-advantage influencer)))
    (supplement-cost (calculate-supplement-costs (get genetic-advantage influencer) (get genetic-lottery-score user-genetics-data)))
    (reality-message (generate-reality-message performance-gap time-needed supplement-cost))
  )
    ;; Store comparison result
    (map-set comparison-results
      { user: user, comparison-id: comparison-id }
      {
        user-workout-id: user-workout-id,
        matched-influencer-id: selected-influencer-id,
        performance-gap: performance-gap,
        time-to-reach-level: time-needed,
        required-investment: supplement-cost,
        harsh-reality-message: reality-message
      }
    )
    
    ;; Update demotivation statistics
    (var-set next-comparison-id (+ comparison-id u1))
    (var-set total-users-demotivated (+ (var-get total-users-demotivated) u1))
    
    (ok {
      your-workout: (get description workout),
      their-warm-up: (get warm-up-routine influencer),
      performance-gap: performance-gap,
      years-to-catch-up: time-needed,
      annual-supplement-cost: supplement-cost,
      reality-check: reality-message,
      motivation-remaining: (if (> (- u100 performance-gap) u5) (- u100 performance-gap) u5)
    })
  )
)

(define-public (calculate-equipment-efficiency (equipment-cost uint) (usage-days uint))
  (let (
    (user tx-sender)
    (cost-per-day (if (> usage-days u0) (/ equipment-cost usage-days) equipment-cost))
    (efficiency-rating (if (> cost-per-day u50) "Expensive paperweight" 
                         (if (> cost-per-day u20) "Overpriced coat hanger"
                           (if (> cost-per-day u5) "Reasonable investment"
                             "Fitness equipment ninja"))))
  )
    (ok {
      total-cost: equipment-cost,
      days-used: usage-days,
      cost-per-use: cost-per-day,
      efficiency-rating: efficiency-rating,
      storage-space-consumed: (* equipment-cost u2), ;; Psychological weight
      guilt-factor: (if (< usage-days u30) u95 u20),
      recommendation: (if (< usage-days u7) "Consider donating to someone who will use it" 
                                           "You're doing better than 73% of equipment owners")
    })
  )
)

(define-public (get-daily-motivation-destroyer)
  (let (
    (destroyer-index (mod stacks-block-height u7))
    (message (if (is-eq destroyer-index u0) "Influencer posted 5AM workout while you hit snooze"
              (if (is-eq destroyer-index u1) "That 'beginner' move requires 3 years of training"
              (if (is-eq destroyer-index u2) "Their cheat day has fewer calories than your salad"
              (if (is-eq destroyer-index u3) "They workout 6 hours daily for that 'effortless' look"
              (if (is-eq destroyer-index u4) "Genetic advantage: 95%. Your advantage: Participation trophy"
              (if (is-eq destroyer-index u5) "Their supplement stack costs more than your rent"
              "They started training before they could walk. You started last Tuesday")))))))
  )
    (ok message)
  )
)

;; Administrative functions
(define-public (add-influencer-profile (name (string-ascii 50)) (warm-up (string-ascii 200)) (main-workout (string-ascii 500)) (daily-hours uint) (genetic-score uint))
  (let (
    (influencer-id (var-get next-influencer-id))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= genetic-score u1) (<= genetic-score u100)) ERR-INVALID-INPUT)
    
    (map-set influencer-profiles
      { influencer-id: influencer-id }
      {
        name: name,
        warm-up-routine: warm-up,
        main-workout: main-workout,
        daily-hours: daily-hours,
        genetic-advantage: genetic-score,
        supplement-cost: (* genetic-score u10),
        years-training: (+ u5 (mod influencer-id u15)),
        followers: (* genetic-score u50000)
      }
    )
    
    (var-set next-influencer-id (+ influencer-id u1))
    (ok influencer-id)
  )
)

;; Global statistics
(define-read-only (get-demotivation-stats)
  {
    total-workouts-submitted: (var-get next-workout-id),
    total-reality-checks: (var-get next-comparison-id),
    users-successfully-demotivated: (var-get total-users-demotivated),
    average-genetic-disadvantage: u47, ;; Calculated average
    most-common-excuse: "Will start fresh next Monday",
    platform-efficiency: "Crushing dreams since block 1"
  }
)

;; title: fitness-influencer-comparison-demotivator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

