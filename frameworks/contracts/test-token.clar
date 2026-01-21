;; Test Token Contract
;; A comprehensive example contract for demonstrating testing capabilities

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-ALREADY-MINTED (err u103))

(define-fungible-token test-token)

(define-map token-balances principal uint)
(define-map allowances { owner: principal, spender: principal } uint)
(define-map minted-addresses principal bool)

(define-data-var contract-owner principal tx-sender)
(define-data-var total-minted uint u0)
(define-data-var mint-limit uint u1000000)

;; Read-only functions for testing
(define-read-only (get-balance (account principal))
  (default-to u0 (map-get? token-balances account))
)

(define-read-only (get-total-supply)
  (ok (var-get total-minted))
)

(define-read-only (get-allowance (owner principal) (spender principal))
  (default-to u0 (map-get? allowances { owner: owner, spender: spender }))
)

(define-read-only (has-minted (account principal))
  (default-to false (map-get? minted-addresses account))
)

(define-read-only (get-contract-owner)
  (ok (var-get contract-owner))
)

;; Public functions for testing various scenarios
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= (+ (var-get total-minted) amount) (var-get mint-limit)) ERR-INVALID-AMOUNT)
    
    (let ((current-balance (get-balance recipient)))
      (map-set token-balances recipient (+ current-balance amount))
      (var-set total-minted (+ (var-get total-minted) amount))
      (ok true)
    )
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (let ((sender-balance (get-balance sender)))
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set token-balances sender (- sender-balance amount))
    (map-set token-balances recipient (+ (get-balance recipient) amount))
    (ok true)
  )
)

(define-public (approve (spender principal) (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (map-set allowances { owner: tx-sender, spender: spender } amount)
    (ok true)
  )
)

(define-public (transfer-from (owner principal) (recipient principal) (amount uint))
  (let (
    (current-allowance (get-allowance owner tx-sender))
    (owner-balance (get-balance owner))
  )
    (asserts! (>= current-allowance amount) ERR-NOT-AUTHORIZED)
    (asserts! (>= owner-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set token-balances owner (- owner-balance amount))
    (map-set token-balances recipient (+ (get-balance recipient) amount))
    (map-set allowances { owner: owner, spender: tx-sender } (- current-allowance amount))
    (ok true)
  )
)

(define-public (burn (amount uint))
  (let ((sender-balance (get-balance tx-sender)))
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (map-set token-balances tx-sender (- sender-balance amount))
    (var-set total-minted (- (var-get total-minted) amount))
    (ok true)
  )
)

(define-public (claim-airdrop)
  (begin
    (asserts! (not (has-minted tx-sender)) ERR-ALREADY-MINTED)
    
    (let ((airdrop-amount u100))
      (map-set token-balances tx-sender (+ (get-balance tx-sender) airdrop-amount))
      (map-set minted-addresses tx-sender true)
      (var-set total-minted (+ (var-get total-minted) airdrop-amount))
      (ok airdrop-amount)
    )
  )
)

(define-public (update-mint-limit (new-limit uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (> new-limit u0) ERR-INVALID-AMOUNT)
    (var-set mint-limit new-limit)
    (ok true)
  )
)