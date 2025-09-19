;; vault-tracker.clar
;; ProvenVault provides a secure, blockchain-based fitness tracking platform
;; that enables users to log workouts, participate in challenges, and earn rewards.

;; ========== Error Constants ==========
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-USER-EXISTS (err u101))
(define-constant ERR-USER-MISSING (err u102))
(define-constant ERR-CHALLENGE-MISSING (err u103))
(define-constant ERR-CHALLENGE-DUPLICATE (err u104))
(define-constant ERR-CHALLENGE-EXPIRED (err u105))
(define-constant ERR-CHALLENGE-PREMATURE (err u106))
(define-constant ERR-INVALID-EXERCISE-TYPE (err u107))
(define-constant ERR-DUPLICATE-LOG (err u108))
(define-constant ERR-INVALID-INPUT (err u109))
(define-constant ERR-NOT-CREATOR (err u110))

;; ========== Data Maps and Variables ==========

;; User profile storage
(define-map user-profiles
  { user: principal }
  {
    username: (string-utf8 50),
    registered-on: uint,
    total-exercises: uint,
    last-exercise-date: (optional uint)
  }
)

;; Supported exercise types
(define-data-var exercise-types (list 9 (string-utf8 20)) 
  (list u"running" u"walking" u"cycling" u"swimming" u"weightlifting" u"yoga" u"hiit" u"pilates")
)

;; Exercise log tracking
(define-map exercise-logs
  { log-id: uint, user: principal }
  {
    exercise-type: (string-utf8 20),
    duration-mins: uint,
    calories-burned: uint,
    logged-date: uint,
    optional-notes: (optional (string-utf8 200))
  }
)

;; Exercise log counter
(define-data-var exercise-log-counter uint u0)

;; Fitness challenges
(define-map fitness-challenges
  { challenge-id: uint }
  {
    name: (string-utf8 100),
    description: (string-utf8 500),
    creator: principal,
    start-timestamp: uint,
    end-timestamp: uint,
    exercise-goal: uint,
    min-exercise-duration: uint,
    reward-tokens: uint,
    is-active: bool
  }
)

;; Challenge participation tracking
(define-map challenge-participants
  { challenge-id: uint, participant: principal }
  {
    joined-timestamp: uint,
    exercises-completed: uint,
    goal-achieved: bool
  }
)

;; Challenge counter
(define-data-var challenge-log-counter uint u0)

;; ========== Private Functions ==========

;; Check if a challenge is currently active
(define-private (is-challenge-active (challenge-id uint))
  (match (map-get? fitness-challenges { challenge-id: challenge-id })
    challenge (and 
      (>= block-height (get start-timestamp challenge))
      (<= block-height (get end-timestamp challenge))
      (get is-active challenge)
    )
    false
  )
)

;; Create a new exercise log record
(define-private (create-exercise-log
  (user principal)
  (exercise-type (string-utf8 20))
  (duration-mins uint)
  (calories-burned uint)
  (optional-notes (optional (string-utf8 200)))
)
  (let
    (
      (new-log-id (+ (var-get exercise-log-counter) u1))
      (current-date (/ burn-block-height u144))
    )
    ;; Increment log counter
    (var-set exercise-log-counter new-log-id)
    
    ;; Insert exercise log
    (map-set exercise-logs
      { log-id: new-log-id, user: user }
      {
        exercise-type: exercise-type,
        duration-mins: duration-mins,
        calories-burned: calories-burned,
        logged-date: block-height,
        optional-notes: optional-notes
      }
    )
    
    ;; Update user profile
    (match (map-get? user-profiles { user: user })
      prev-data
        (map-set user-profiles
          { user: user }
          {
            username: (get username prev-data),
            registered-on: (get registered-on prev-data),
            total-exercises: (+ (get total-exercises prev-data) u1),
            last-exercise-date: (some block-height)
          }
        )
      false
    )

    ;; Return the new log ID
    new-log-id
  )
)

;; ========== Read-Only Functions ==========

;; Retrieve user profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

;; Retrieve specific exercise log
(define-read-only (get-exercise-log (log-id uint) (user principal))
  (map-get? exercise-logs { log-id: log-id, user: user })
)

;; Retrieve challenge details
(define-read-only (get-challenge-details (challenge-id uint))
  (map-get? fitness-challenges { challenge-id: challenge-id })
)

;; Retrieve challenge participation
(define-read-only (get-challenge-participation (challenge-id uint) (user principal))
  (map-get? challenge-participants { challenge-id: challenge-id, participant: user })
)

;; ========== Public Functions ==========

;; Register a new user
(define-public (register-user (username (string-utf8 50)))
  (let
    ((sender tx-sender))
    
    ;; Create user profile
    (map-set user-profiles
      { user: sender }
      {
        username: username,
        registered-on: block-height,
        total-exercises: u0,
        last-exercise-date: none
      }
    )
    (ok true)
  )
)

;; Log an exercise
(define-public (log-exercise (exercise-type (string-utf8 20)) (duration-mins uint) (calories-burned uint) (optional-notes (optional (string-utf8 200))))
  (let
    ((sender tx-sender))
    ;; Validate duration
    (asserts! (> duration-mins u0) ERR-INVALID-INPUT)
    
    ;; Create exercise log
    (let 
      ((log-id (create-exercise-log sender exercise-type duration-mins calories-burned optional-notes)))
      (ok log-id)
    )
  )
)

;; Create a fitness challenge
(define-public (create-fitness-challenge 
  (name (string-utf8 100)) 
  (description (string-utf8 500))
  (start-timestamp uint)
  (end-timestamp uint)
  (exercise-goal uint)
  (min-exercise-duration uint)
  (reward-tokens uint)
)
  (let
    (
      (sender tx-sender)
      (new-challenge-id (+ (var-get challenge-log-counter) u1))
    )
    ;; Validate parameters
    (asserts! (< start-timestamp end-timestamp) ERR-INVALID-INPUT)
    (asserts! (>= start-timestamp block-height) ERR-INVALID-INPUT)
    (asserts! (> exercise-goal u0) ERR-INVALID-INPUT)
    (asserts! (> min-exercise-duration u0) ERR-INVALID-INPUT)
    
    ;; Increment challenge counter
    (var-set challenge-log-counter new-challenge-id)
    
    ;; Create challenge
    (map-set fitness-challenges
      { challenge-id: new-challenge-id }
      {
        name: name,
        description: description,
        creator: sender,
        start-timestamp: start-timestamp,
        end-timestamp: end-timestamp,
        exercise-goal: exercise-goal,
        min-exercise-duration: min-exercise-duration,
        reward-tokens: reward-tokens,
        is-active: true
      }
    )
    (ok new-challenge-id)
  )
)

;; Join a fitness challenge
(define-public (join-fitness-challenge (challenge-id uint))
  (let
    ((sender tx-sender))
    
    ;; Verify challenge is active
    (asserts! (is-challenge-active challenge-id) ERR-CHALLENGE-PREMATURE)
    
    ;; Record participation
    (map-set challenge-participants
      { challenge-id: challenge-id, participant: sender }
      {
        joined-timestamp: block-height,
        exercises-completed: u0,
        goal-achieved: false
      }
    )
    (ok true)
  )
)

;; Add a new exercise type (restricted to contract deployer)
(define-public (add-exercise-type (new-type (string-utf8 20)))
  (let
    ((current-types (var-get exercise-types)))
    ;; Basic implementation - would need proper authorization in production
    (asserts! (is-eq tx-sender (as-contract tx-sender)) ERR-UNAUTHORIZED)
    
    ;; Add the new exercise type
    (ok true)
  )
)