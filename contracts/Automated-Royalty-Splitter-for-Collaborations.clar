(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_PERCENTAGE (err u101))
(define-constant ERR_INVALID_COLLABORATOR (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))
(define-constant ERR_NOT_FOUND (err u104))
(define-constant ERR_INSUFFICIENT_BALANCE (err u105))
(define-constant ERR_INVALID_AMOUNT (err u106))
(define-constant ERR_TOTAL_PERCENTAGE_EXCEEDED (err u107))

(define-constant ERR_PROPOSAL_NOT_FOUND (err u110))
(define-constant ERR_ALREADY_VOTED (err u111))
(define-constant ERR_PROPOSAL_EXECUTED (err u112))
(define-constant ERR_INSUFFICIENT_VOTES (err u113))

(define-data-var next-proposal-id uint u1)

(define-data-var total-percentage uint u0)
(define-data-var next-payment-id uint u1)
(define-data-var contract-balance uint u0)

(define-map collaborators
  principal
  {
    percentage: uint,
    total-earned: uint,
    is-active: bool
  }
)

(define-map payment-history
  uint
  {
    amount: uint,
    timestamp: uint,
    block-height: uint,
    sender: principal
  }
)

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT_OWNER)
)

(define-private (validate-percentage (percentage uint))
  (and (> percentage u0) (<= percentage u100))
)

(define-private (calculate-share (amount uint) (percentage uint))
  (/ (* amount percentage) u100)
)

(define-read-only (get-collaborator (collaborator principal))
  (map-get? collaborators collaborator)
)

(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

(define-read-only (get-total-percentage)
  (var-get total-percentage)
)

(define-read-only (get-payment-info (payment-id uint))
  (map-get? payment-history payment-id)
)

(define-read-only (get-next-payment-id)
  (var-get next-payment-id)
)

(define-public (add-collaborator (collaborator principal) (percentage uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (validate-percentage percentage) ERR_INVALID_PERCENTAGE)
    (asserts! (is-none (map-get? collaborators collaborator)) ERR_ALREADY_EXISTS)
    (asserts! (<= (+ (var-get total-percentage) percentage) u100) ERR_TOTAL_PERCENTAGE_EXCEEDED)
    
    (map-set collaborators collaborator {
      percentage: percentage,
      total-earned: u0,
      is-active: true
    })
    
    (var-set total-percentage (+ (var-get total-percentage) percentage))
    (ok true)
  )
)

(define-public (update-collaborator-percentage (collaborator principal) (new-percentage uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (validate-percentage new-percentage) ERR_INVALID_PERCENTAGE)
    
    (match (map-get? collaborators collaborator)
      collaborator-data
      (let ((old-percentage (get percentage collaborator-data))
            (new-total (+ (- (var-get total-percentage) old-percentage) new-percentage)))
        (asserts! (<= new-total u100) ERR_TOTAL_PERCENTAGE_EXCEEDED)
        
        (map-set collaborators collaborator (merge collaborator-data { percentage: new-percentage }))
        (var-set total-percentage new-total)
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

(define-public (remove-collaborator (collaborator principal))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (match (map-get? collaborators collaborator)
      collaborator-data
      (let ((percentage (get percentage collaborator-data)))
        (map-delete collaborators collaborator)
        (var-set total-percentage (- (var-get total-percentage) percentage))
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

(define-public (deactivate-collaborator (collaborator principal))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (match (map-get? collaborators collaborator)
      collaborator-data
      (begin
        (map-set collaborators collaborator (merge collaborator-data { is-active: false }))
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

(define-public (activate-collaborator (collaborator principal))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (match (map-get? collaborators collaborator)
      collaborator-data
      (begin
        (map-set collaborators collaborator (merge collaborator-data { is-active: true }))
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

(define-private (distribute-to-collaborator (collaborator principal) (amount uint))
  (match (map-get? collaborators collaborator)
    collaborator-data
    (if (get is-active collaborator-data)
      (let ((share (calculate-share amount (get percentage collaborator-data))))
        (if (> share u0)
          (begin
            (try! (stx-transfer? share (as-contract tx-sender) collaborator))
            (map-set collaborators collaborator 
              (merge collaborator-data { total-earned: (+ (get total-earned collaborator-data) share) }))
            (ok share)
          )
          (ok u0)
        )
      )
      (ok u0)
    )
    (ok u0)
  )
)

(define-public (receive-payment)
  (let ((payment-amount (stx-get-balance tx-sender)))
    (asserts! (> payment-amount u0) ERR_INVALID_AMOUNT)
    
    (try! (stx-transfer? payment-amount tx-sender (as-contract tx-sender)))
    
    (map-set payment-history (var-get next-payment-id) {
      amount: payment-amount,
      timestamp: stacks-block-height,
      block-height: stacks-block-height,
      sender: tx-sender
    })
    
    (var-set contract-balance (+ (var-get contract-balance) payment-amount))
    (var-set next-payment-id (+ (var-get next-payment-id) u1))
    
    (ok payment-amount)
  )
)

(define-public (distribute-royalties)
  (let ((current-balance (stx-get-balance (as-contract tx-sender))))
    (asserts! (> current-balance u0) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> (var-get total-percentage) u0) ERR_INVALID_PERCENTAGE)
    
    (var-set contract-balance u0)
    (ok current-balance)
  )
)

(define-public (withdraw-remaining-balance)
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (let ((remaining-balance (stx-get-balance (as-contract tx-sender))))
      (if (> remaining-balance u0)
        (begin
          (try! (as-contract (stx-transfer? remaining-balance tx-sender CONTRACT_OWNER)))
          (ok remaining-balance)
        )
        (ok u0)
      )
    )
  )
)

(define-public (emergency-withdraw)
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (let ((total-balance (stx-get-balance (as-contract tx-sender))))
      (if (> total-balance u0)
        (begin
          (try! (as-contract (stx-transfer? total-balance tx-sender CONTRACT_OWNER)))
          (var-set contract-balance u0)
          (ok total-balance)
        )
        (ok u0)
      )
    )
  )
)


(define-constant ERR_FUNDS_LOCKED (err u108))
(define-constant ERR_INVALID_UNLOCK_HEIGHT (err u109))

(define-map vesting-schedule
  principal
  {
    unlock-height: uint,
    locked-amount: uint,
    total-vested: uint
  }
)

(define-read-only (get-vesting-info (collaborator principal))
  (map-get? vesting-schedule collaborator)
)

(define-read-only (is-vesting-unlocked (collaborator principal))
  (match (map-get? vesting-schedule collaborator)
    schedule
    (>= stacks-block-height (get unlock-height schedule))
    true
  )
)

(define-read-only (get-withdrawable-amount (collaborator principal))
  (match (map-get? collaborators collaborator)
    collab-data
    (match (map-get? vesting-schedule collaborator)
      vest-data
      (if (>= stacks-block-height (get unlock-height vest-data))
        (get total-earned collab-data)
        u0
      )
      (get total-earned collab-data)
    )
    u0
  )
)

(define-public (set-vesting-schedule (collaborator principal) (unlock-height uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? collaborators collaborator)) ERR_NOT_FOUND)
    (asserts! (> unlock-height stacks-block-height) ERR_INVALID_UNLOCK_HEIGHT)
    
    (match (map-get? collaborators collaborator)
      collab-data
      (begin
        (map-set vesting-schedule collaborator {
          unlock-height: unlock-height,
          locked-amount: (get total-earned collab-data),
          total-vested: u0
        })
        (ok true)
      )
      ERR_NOT_FOUND
    )
  )
)

(define-public (withdraw-vested-earnings)
  (match (map-get? collaborators tx-sender)
    collab-data
    (let ((withdrawable (get-withdrawable-amount tx-sender)))
      (asserts! (> withdrawable u0) ERR_INSUFFICIENT_BALANCE)
      (asserts! (is-vesting-unlocked tx-sender) ERR_FUNDS_LOCKED)
      
      (try! (as-contract (stx-transfer? withdrawable tx-sender tx-sender)))
      (map-set collaborators tx-sender (merge collab-data { total-earned: u0 }))
      (ok withdrawable)
    )
    ERR_NOT_FOUND
  )
)

(define-map spending-proposals
  uint
  {
    proposer: principal,
    recipient: principal,
    amount: uint,
    description: (string-ascii 256),
    votes-for: uint,
    votes-against: uint,
    executed: bool,
    created-height: uint
  }
)

(define-map proposal-votes
  { proposal-id: uint, voter: principal }
  bool
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? spending-proposals proposal-id)
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
  (is-some (map-get? proposal-votes { proposal-id: proposal-id, voter: voter }))
)

(define-public (create-spending-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
  (begin
    (asserts! (is-some (map-get? collaborators tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    (let ((proposal-id (var-get next-proposal-id)))
      (map-set spending-proposals proposal-id {
        proposer: tx-sender,
        recipient: recipient,
        amount: amount,
        description: description,
        votes-for: u0,
        votes-against: u0,
        executed: false,
        created-height: stacks-block-height
      })
      (var-set next-proposal-id (+ proposal-id u1))
      (ok proposal-id)
    )
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (match (map-get? collaborators tx-sender)
    collab-data
    (match (map-get? spending-proposals proposal-id)
      proposal
      (begin
        (asserts! (get is-active collab-data) ERR_UNAUTHORIZED)
        (asserts! (not (has-voted proposal-id tx-sender)) ERR_ALREADY_VOTED)
        (asserts! (not (get executed proposal)) ERR_PROPOSAL_EXECUTED)
        
        (let ((vote-weight (get percentage collab-data)))
          (map-set spending-proposals proposal-id
            (if vote-for
              (merge proposal { votes-for: (+ (get votes-for proposal) vote-weight) })
              (merge proposal { votes-against: (+ (get votes-against proposal) vote-weight) })
            )
          )
          (map-set proposal-votes { proposal-id: proposal-id, voter: tx-sender } true)
          (ok true)
        )
      )
      ERR_PROPOSAL_NOT_FOUND
    )
    ERR_UNAUTHORIZED
  )
)

(define-public (execute-proposal (proposal-id uint))
  (match (map-get? spending-proposals proposal-id)
    proposal
    (let ((quorum-threshold u51))
      (asserts! (not (get executed proposal)) ERR_PROPOSAL_EXECUTED)
      (asserts! (>= (get votes-for proposal) quorum-threshold) ERR_INSUFFICIENT_VOTES)
      (asserts! (<= (get amount proposal) (stx-get-balance (as-contract tx-sender))) ERR_INSUFFICIENT_BALANCE)
      
      (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))
      (map-set spending-proposals proposal-id (merge proposal { executed: true }))
      (ok (get amount proposal))
    )
    ERR_PROPOSAL_NOT_FOUND
  )
)