
(define-fungible-token pausable-token)


(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-contract-paused (err u104))


(define-data-var contract-owner principal tx-sender)


(define-data-var token-name (string-ascii 32) "Pausable Token")
(define-data-var token-symbol (string-ascii 10) "PAUSE")
(define-data-var token-decimals uint u6)
(define-data-var total-supply uint u1000000)


(define-data-var contract-paused bool false)


(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
    (try! (ft-mint? pausable-token u1000000 (var-get contract-owner)))
    (ok true)))


(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))))


(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) err-not-token-owner)
    
    (asserts! (> amount u0) err-invalid-amount)
    
    (asserts! (>= (ft-get-balance pausable-token sender) amount) err-insufficient-balance)
    
    (try! (ft-transfer? pausable-token amount sender recipient))
    
    (match memo to-print (print to-print) 0x)
    (ok true)))


(define-read-only (get-balance (account principal))
  (ok (ft-get-balance pausable-token account)))

(define-read-only (get-name)
  (ok (var-get token-name)))

(define-read-only (get-symbol)
  (ok (var-get token-symbol)))

(define-read-only (get-decimals)
  (ok (var-get token-decimals)))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (is-paused)
  (ok (var-get contract-paused)))

(define-read-only (get-contract-owner)
  (ok (var-get contract-owner)))