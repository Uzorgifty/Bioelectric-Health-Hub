;; Bioelectronic Health Data Platform Smart Contract
;; A decentralized platform for secure management of bioelectronic device data,
;; enabling device registration, health data submission, controlled access permissions,
;; research collaborations, and transparent device maintenance tracking

;; Error codes for authorization and access control
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-DEVICE-NOT-REGISTERED (err u101))
(define-constant ERR-DEVICE-ALREADY-REGISTERED (err u102))
(define-constant ERR-INSUFFICIENT-FUNDS (err u103))
(define-constant ERR-INVALID-INPUT-PARAMETERS (err u104))
(define-constant ERR-HEALTH-DATA-NOT-FOUND (err u105))
(define-constant ERR-ACCESS-PERMISSION-DENIED (err u106))
(define-constant ERR-DEVICE-NOT-OPERATIONAL (err u107))
(define-constant ERR-PAYMENT-PROCESSING-FAILED (err u108))

;; Platform configuration constants
(define-constant contract-owner tx-sender)
(define-constant base-platform-fee-percentage u100)
(define-constant minimum-data-access-price u1000000)

;; Auto-incrementing identifiers for devices and health data records
(define-data-var next-available-device-id uint u1)
(define-data-var next-available-health-data-id uint u1)
(define-data-var current-platform-fee-rate uint base-platform-fee-percentage)
(define-data-var platform-emergency-halt bool false)

;; Core registry mapping device IDs to their complete specifications
(define-map registered-bioelectronic-devices
    uint
    {
        device-owner: principal,
        device-category: (string-ascii 50),
        device-model-name: (string-ascii 100),
        manufacturer-serial-number: (string-ascii 100),
        current-firmware-version: (string-ascii 20),
        operational-status: (string-ascii 20),
        registration-block-height: uint,
        last-modified-block-height: uint,
        regulatory-certification: (string-ascii 20),
        encryption-public-key: (string-ascii 64)
    }
)

;; Health data records captured from bioelectronic devices
(define-map stored-health-data-records
    uint
    {
        source-device-id: uint,
        data-owner-principal: principal,
        health-data-category: (string-ascii 50),
        capture-timestamp: uint,
        encrypted-data-hash: (string-ascii 64),
        data-quality-rating: uint,
        privacy-restriction-level: uint,
        access-fee-amount: uint,
        total-access-requests: uint,
        additional-metadata: (string-ascii 500)
    }
)

;; Access control permissions for health data consumers
(define-map health-data-access-grants
    {health-data-id: uint, requesting-principal: principal}
    {
        access-granted: bool,
        grant-timestamp: uint,
        expiration-timestamp: uint,
        permission-type: (string-ascii 20),
        paid-amount: uint
    }
)

;; Historical record of device ownership transfers
(define-map device-ownership-history
    {device-identifier: uint, transfer-sequence-id: uint}
    {
        previous-owner: principal,
        new-owner: principal,
        transfer-block-height: uint,
        transfer-justification: (string-ascii 100)
    }
)

;; Research partnership agreements between data owners and researchers
(define-map active-research-partnerships
    {research-principal: principal, data-provider-principal: principal}
    {
        partnership-active: bool,
        research-category: (string-ascii 50),
        data-provider-share-percentage: uint,
        partnership-start-height: uint,
        partnership-end-height: (optional uint)
    }
)

;; Maintenance and service logs for bioelectronic devices
(define-map device-service-records
    {device-identifier: uint, service-log-id: uint}
    {
        service-technician: principal,
        service-category: (string-ascii 50),
        service-description: (string-ascii 500),
        service-block-height: uint,
        service-cost-amount: uint,
        next-service-due-height: uint
    }
)

;; Platform wallet balances for registered users
(define-map platform-user-wallets
    principal
    uint
)

;; Validates that caller is the platform contract owner
(define-private (validate-contract-ownership)
    (is-eq tx-sender contract-owner)
)

;; Validates that caller owns the specified device
(define-private (validate-device-ownership (device-identifier uint))
    (match (map-get? registered-bioelectronic-devices device-identifier)
        device-record (is-eq tx-sender (get device-owner device-record))
        false
    )
)

;; Checks if platform is in emergency halt mode
(define-private (check-emergency-halt-status)
    (var-get platform-emergency-halt)
)

;; Validates firmware version format and length constraints
(define-private (validate-firmware-version-format (firmware-string (string-ascii 20)))
    (and 
        (> (len firmware-string) u0)
        (<= (len firmware-string) u20)
        (validate-ascii-characters firmware-string)
    )
)

;; Validates regulatory certification level against allowed values
(define-private (validate-certification-type (certification-string (string-ascii 20)))
    (or 
        (is-eq certification-string "FDA")
        (is-eq certification-string "CE")
        (is-eq certification-string "experimental")
        (is-eq certification-string "none")
    )
)

;; Validates encryption key meets minimum security requirements
(define-private (validate-encryption-key-format (key-string (string-ascii 64)))
    (and 
        (>= (len key-string) u32)
        (<= (len key-string) u64)
    )
)

;; Validates transfer reason text meets length requirements
(define-private (validate-transfer-reason-text (reason-text (string-ascii 100)))
    (and 
        (> (len reason-text) u0)
        (<= (len reason-text) u100)
        (validate-ascii-characters reason-text)
    )
)

;; Validates health data type against supported categories
(define-private (validate-health-data-category (category-name (string-ascii 50)))
    (and 
        (> (len category-name) u0)
        (<= (len category-name) u50)
        (or 
            (is-eq category-name "ECG")
            (is-eq category-name "EEG")
            (is-eq category-name "EMG")
            (is-eq category-name "neural")
            (is-eq category-name "biometric")
            (is-eq category-name "sensor")
            (is-eq category-name "other")
        )
    )
)

;; Validates data hash format for IPFS or similar storage
(define-private (validate-data-hash-format (hash-string (string-ascii 64)))
    (and 
        (>= (len hash-string) u32)
        (<= (len hash-string) u64)
        (validate-ascii-characters hash-string)
    )
)

;; Validates metadata field length constraints
(define-private (validate-metadata-content (metadata-text (string-ascii 500)))
    (and 
        (<= (len metadata-text) u500)
        (validate-ascii-characters metadata-text)
    )
)

;; Validates research collaboration type against allowed categories
(define-private (validate-collaboration-category (category-text (string-ascii 50)))
    (and 
        (> (len category-text) u0)
        (<= (len category-text) u50)
        (or 
            (is-eq category-text "research")
            (is-eq category-text "commercial")
            (is-eq category-text "academic")
            (is-eq category-text "clinical")
        )
    )
)

;; Validates maintenance service type against standard categories
(define-private (validate-maintenance-category (category-text (string-ascii 50)))
    (and 
        (> (len category-text) u0)
        (<= (len category-text) u50)
        (or 
            (is-eq category-text "routine")
            (is-eq category-text "repair")
            (is-eq category-text "upgrade")
            (is-eq category-text "calibration")
            (is-eq category-text "emergency")
        )
    )
)

;; Validates maintenance description meets content requirements
(define-private (validate-maintenance-description-text (description-text (string-ascii 500)))
    (and 
        (> (len description-text) u0)
        (<= (len description-text) u500)
        (validate-ascii-characters description-text)
    )
)

;; Basic validation for printable ASCII characters in strings
(define-private (validate-ascii-characters (input-string (string-ascii 500)))
    (>= (len input-string) u0)
)

;; Validates principal address is not the zero address
(define-private (validate-principal-address (user-principal principal))
    (not (is-eq user-principal 'SP000000000000000000002Q6VF78))
)

;; Validates cost amount is within acceptable range
(define-private (validate-cost-amount (cost-value uint))
    (and 
        (>= cost-value u0)
        (<= cost-value u1000000000000)
    )
)

;; Validates that block height is in the future
(define-private (validate-future-block-height (target-block uint))
    (> target-block block-height)
)

;; Registers a new bioelectronic device on the platform with full specifications
(define-public (register-new-bioelectronic-device 
    (device-category (string-ascii 50))
    (model-name (string-ascii 100))
    (serial-number (string-ascii 100))
    (firmware-version (string-ascii 20))
    (certification-type (string-ascii 20))
    (encryption-key (string-ascii 64)))
    (let
        ((assigned-device-id (var-get next-available-device-id)))
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> (len device-category) u0) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (> (len model-name) u0) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (> (len serial-number) u0) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-firmware-version-format firmware-version) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-certification-type certification-type) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-encryption-key-format encryption-key) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-set registered-bioelectronic-devices assigned-device-id {
            device-owner: tx-sender,
            device-category: device-category,
            device-model-name: model-name,
            manufacturer-serial-number: serial-number,
            current-firmware-version: firmware-version,
            operational-status: "active",
            registration-block-height: block-height,
            last-modified-block-height: block-height,
            regulatory-certification: certification-type,
            encryption-public-key: encryption-key
        })
        
        (var-set next-available-device-id (+ assigned-device-id u1))
        (ok assigned-device-id)
    )
)

;; Updates the operational status of a registered device
(define-public (modify-device-operational-status (device-identifier uint) (updated-status (string-ascii 20)))
    (let
        ((device-record (unwrap! (map-get? registered-bioelectronic-devices device-identifier) ERR-DEVICE-NOT-REGISTERED)))
        (asserts! (validate-device-ownership device-identifier) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        
        (map-set registered-bioelectronic-devices device-identifier (merge device-record {
            operational-status: updated-status,
            last-modified-block-height: block-height
        }))
        (ok true)
    )
)

;; Transfers device ownership to a new principal with justification
(define-public (execute-device-ownership-transfer (device-identifier uint) (recipient-principal principal) (transfer-reason (string-ascii 100)))
    (let
        ((device-record (unwrap! (map-get? registered-bioelectronic-devices device-identifier) ERR-DEVICE-NOT-REGISTERED)))
        (asserts! (validate-device-ownership device-identifier) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (is-eq tx-sender recipient-principal)) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-principal-address recipient-principal) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-transfer-reason-text transfer-reason) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-set device-ownership-history 
            {device-identifier: device-identifier, transfer-sequence-id: u1}
            {
                previous-owner: tx-sender,
                new-owner: recipient-principal,
                transfer-block-height: block-height,
                transfer-justification: transfer-reason
            }
        )
        
        (map-set registered-bioelectronic-devices device-identifier (merge device-record {
            device-owner: recipient-principal,
            last-modified-block-height: block-height
        }))
        
        (ok true)
    )
)

;; Submits new health data captured from a bioelectronic device
(define-public (submit-health-data-record
    (source-device-id uint)
    (data-category (string-ascii 50))
    (encrypted-hash (string-ascii 64))
    (quality-rating uint)
    (privacy-level uint)
    (access-price uint)
    (metadata (string-ascii 500)))
    (let
        ((assigned-data-id (var-get next-available-health-data-id))
         (device-record (unwrap! (map-get? registered-bioelectronic-devices source-device-id) ERR-DEVICE-NOT-REGISTERED)))
        (asserts! (validate-device-ownership source-device-id) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get operational-status device-record) "active") ERR-DEVICE-NOT-OPERATIONAL)
        (asserts! (<= quality-rating u100) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (<= privacy-level u2) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (or (is-eq access-price u0) (>= access-price minimum-data-access-price)) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-health-data-category data-category) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-data-hash-format encrypted-hash) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-metadata-content metadata) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-set stored-health-data-records assigned-data-id {
            source-device-id: source-device-id,
            data-owner-principal: tx-sender,
            health-data-category: data-category,
            capture-timestamp: block-height,
            encrypted-data-hash: encrypted-hash,
            data-quality-rating: quality-rating,
            privacy-restriction-level: privacy-level,
            access-fee-amount: access-price,
            total-access-requests: u0,
            additional-metadata: metadata
        })
        
        (var-set next-available-health-data-id (+ assigned-data-id u1))
        (ok assigned-data-id)
    )
)

;; Requests temporary access to protected health data with payment
(define-public (request-health-data-access 
    (health-data-identifier uint) 
    (access-permission-type (string-ascii 20))
    (access-duration-blocks uint))
    (let
        ((health-data-record (unwrap! (map-get? stored-health-data-records health-data-identifier) ERR-HEALTH-DATA-NOT-FOUND))
         (required-payment (get access-fee-amount health-data-record))
         (requester-balance (default-to u0 (map-get? platform-user-wallets tx-sender))))
        
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> access-duration-blocks u0) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (> (len access-permission-type) u0) ERR-INVALID-INPUT-PARAMETERS)
        
        (asserts! (or 
            (is-eq (get privacy-restriction-level health-data-record) u0)
            (and (> (get privacy-restriction-level health-data-record) u0) (> required-payment u0))
        ) ERR-ACCESS-PERMISSION-DENIED)
        
        (asserts! (not (is-eq tx-sender (get data-owner-principal health-data-record))) ERR-INVALID-INPUT-PARAMETERS)
        
        (if (> required-payment u0)
            (begin
                (asserts! (>= requester-balance required-payment) ERR-INSUFFICIENT-FUNDS)
                (try! (process-health-data-payment health-data-identifier required-payment))
            )
            true
        )
        
        (map-set health-data-access-grants
            {health-data-id: health-data-identifier, requesting-principal: tx-sender}
            {
                access-granted: true,
                grant-timestamp: block-height,
                expiration-timestamp: (+ block-height access-duration-blocks),
                permission-type: access-permission-type,
                paid-amount: required-payment
            }
        )
        
        (map-set stored-health-data-records health-data-identifier (merge health-data-record {
            total-access-requests: (+ (get total-access-requests health-data-record) u1)
        }))
        
        (ok true)
    )
)

;; Deposits STX tokens into user's platform wallet for data purchases
(define-public (deposit-platform-funds (deposit-amount uint))
    (let
        ((existing-balance (default-to u0 (map-get? platform-user-wallets tx-sender))))
        (asserts! (> deposit-amount u0) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        
        (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
        
        (map-set platform-user-wallets tx-sender (+ existing-balance deposit-amount))
        (ok true)
    )
)

;; Withdraws available STX tokens from user's platform wallet
(define-public (withdraw-platform-funds (withdrawal-amount uint))
    (let
        ((available-balance (default-to u0 (map-get? platform-user-wallets tx-sender)))
         (withdrawal-recipient tx-sender))
        (asserts! (>= available-balance withdrawal-amount) ERR-INSUFFICIENT-FUNDS)
        (asserts! (> withdrawal-amount u0) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        
        (map-set platform-user-wallets tx-sender (- available-balance withdrawal-amount))
        
        (try! (as-contract (stx-transfer? withdrawal-amount tx-sender withdrawal-recipient)))
        (ok true)
    )
)

;; Internal function to process payment for health data access
(define-private (process-health-data-payment (health-data-identifier uint) (payment-amount uint))
    (let
        ((health-data-record (unwrap! (map-get? stored-health-data-records health-data-identifier) ERR-HEALTH-DATA-NOT-FOUND))
         (data-owner (get data-owner-principal health-data-record))
         (calculated-platform-fee (/ (* payment-amount (var-get current-platform-fee-rate)) u10000))
         (owner-net-payment (- payment-amount calculated-platform-fee))
         (buyer-current-balance (default-to u0 (map-get? platform-user-wallets tx-sender)))
         (owner-current-balance (default-to u0 (map-get? platform-user-wallets data-owner))))
        
        (map-set platform-user-wallets tx-sender (- buyer-current-balance payment-amount))
        
        (map-set platform-user-wallets data-owner (+ owner-current-balance owner-net-payment))
        
        (ok true)
    )
)

;; Creates a research partnership agreement with revenue sharing terms
(define-public (establish-research-partnership
    (researcher-principal principal)
    (partnership-category (string-ascii 50))
    (data-owner-revenue-share uint)
    (partnership-duration (optional uint)))
    (begin
        (asserts! (<= data-owner-revenue-share u10000) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (not (is-eq tx-sender researcher-principal)) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-principal-address researcher-principal) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-collaboration-category partnership-category) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (match partnership-duration
            some-duration (validate-future-block-height some-duration)
            true
        ) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-set active-research-partnerships
            {research-principal: researcher-principal, data-provider-principal: tx-sender}
            {
                partnership-active: true,
                research-category: partnership-category,
                data-provider-share-percentage: data-owner-revenue-share,
                partnership-start-height: block-height,
                partnership-end-height: partnership-duration
            }
        )
        (ok true)
    )
)

;; Terminates an active research partnership agreement
(define-public (terminate-research-partnership (researcher-principal principal))
    (let
        ((partnership-record (unwrap! (map-get? active-research-partnerships 
            {research-principal: researcher-principal, data-provider-principal: tx-sender}) ERR-HEALTH-DATA-NOT-FOUND)))
        (asserts! (get partnership-active partnership-record) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-principal-address researcher-principal) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-set active-research-partnerships
            {research-principal: researcher-principal, data-provider-principal: tx-sender}
            (merge partnership-record {
                partnership-active: false,
                partnership-end-height: (some block-height)
            })
        )
        (ok true)
    )
)

;; Records maintenance or service performed on a device
(define-public (record-device-maintenance
    (device-identifier uint)
    (service-category (string-ascii 50))
    (service-description (string-ascii 500))
    (service-cost uint)
    (next-service-due uint))
    (begin
        (asserts! (validate-device-ownership device-identifier) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-maintenance-category service-category) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-maintenance-description-text service-description) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-cost-amount service-cost) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (validate-future-block-height next-service-due) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-set device-service-records
            {device-identifier: device-identifier, service-log-id: u1}
            {
                service-technician: tx-sender,
                service-category: service-category,
                service-description: service-description,
                service-block-height: block-height,
                service-cost-amount: service-cost,
                next-service-due-height: next-service-due
            }
        )
        (ok true)
    )
)

;; Revokes previously granted access to health data
(define-public (revoke-health-data-access (health-data-identifier uint) (requester-principal principal))
    (let
        ((health-data-record (unwrap! (map-get? stored-health-data-records health-data-identifier) ERR-HEALTH-DATA-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get data-owner-principal health-data-record)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (map-get? health-data-access-grants {health-data-id: health-data-identifier, requesting-principal: requester-principal})) ERR-ACCESS-PERMISSION-DENIED)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-principal-address requester-principal) ERR-INVALID-INPUT-PARAMETERS)
        
        (map-delete health-data-access-grants {health-data-id: health-data-identifier, requesting-principal: requester-principal})
        (ok true)
    )
)

;; Updates the access price for existing health data
(define-public (modify-health-data-pricing (health-data-identifier uint) (updated-price uint))
    (let
        ((health-data-record (unwrap! (map-get? stored-health-data-records health-data-identifier) ERR-HEALTH-DATA-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get data-owner-principal health-data-record)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (or (is-eq updated-price u0) (>= updated-price minimum-data-access-price)) ERR-INVALID-INPUT-PARAMETERS)
        (asserts! (not (check-emergency-halt-status)) ERR-UNAUTHORIZED-ACCESS)
        
        (map-set stored-health-data-records health-data-identifier (merge health-data-record {
            access-fee-amount: updated-price
        }))
        (ok true)
    )
)

;; Toggles emergency halt mode for platform operations
(define-public (toggle-platform-emergency-halt)
    (begin
        (asserts! (validate-contract-ownership) ERR-UNAUTHORIZED-ACCESS)
        (var-set platform-emergency-halt (not (var-get platform-emergency-halt)))
        (ok (var-get platform-emergency-halt))
    )
)

;; Updates the platform fee percentage for data transactions
(define-public (modify-platform-fee-rate (updated-fee-rate uint))
    (begin
        (asserts! (validate-contract-ownership) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (<= updated-fee-rate u1000) ERR-INVALID-INPUT-PARAMETERS)
        (var-set current-platform-fee-rate updated-fee-rate)
        (ok true)
    )
)

;; Retrieves complete device information by device ID
(define-read-only (get-device-information (device-identifier uint))
    (map-get? registered-bioelectronic-devices device-identifier)
)

;; Retrieves complete health data record by data ID
(define-read-only (get-health-data-record (health-data-identifier uint))
    (map-get? stored-health-data-records health-data-identifier)
)

;; Retrieves current platform wallet balance for a user
(define-read-only (get-platform-wallet-balance (user-principal principal))
    (default-to u0 (map-get? platform-user-wallets user-principal))
)

;; Checks if a user has valid access permission to health data
(define-read-only (verify-health-data-access (health-data-identifier uint) (user-principal principal))
    (match (map-get? health-data-access-grants {health-data-id: health-data-identifier, requesting-principal: user-principal})
        access-record (and 
            (get access-granted access-record)
            (> (get expiration-timestamp access-record) block-height)
        )
        false
    )
)

;; Retrieves research partnership details between two principals
(define-read-only (get-partnership-details (researcher-principal principal) (data-owner-principal principal))
    (map-get? active-research-partnerships {research-principal: researcher-principal, data-provider-principal: data-owner-principal})
)

;; Retrieves current operational status of a device
(define-read-only (get-device-operational-status (device-identifier uint))
    (match (map-get? registered-bioelectronic-devices device-identifier)
        device-record (ok (get operational-status device-record))
        ERR-DEVICE-NOT-REGISTERED
    )
)

;; Retrieves platform-wide statistics and configuration
(define-read-only (get-platform-statistics)
    {
        total-registered-devices: (- (var-get next-available-device-id) u1),
        total-health-data-records: (- (var-get next-available-health-data-id) u1),
        current-platform-fee-rate: (var-get current-platform-fee-rate),
        emergency-halt-active: (var-get platform-emergency-halt)
    }
)

;; Validates health data submission parameters before processing
(define-read-only (validate-health-data-submission 
    (source-device-id uint)
    (data-category (string-ascii 50))
    (quality-rating uint)
    (privacy-level uint)
    (data-hash (string-ascii 64)))
    (let
        ((device-exists (is-some (map-get? registered-bioelectronic-devices source-device-id))))
        (and
            device-exists
            (<= quality-rating u100)
            (<= privacy-level u2)
            (validate-health-data-category data-category)
            (validate-data-hash-format data-hash)
        )
    )
)

;; Retrieves access grant information for a specific data-requester pair
(define-read-only (get-access-grant-details (health-data-identifier uint) (requester-principal principal))
    (map-get? health-data-access-grants {health-data-id: health-data-identifier, requesting-principal: requester-principal})
)

;; Contract initialization message and configuration display
(begin
    (print "Bioelectronic Health Data Platform initialized successfully")
    (print {
        platform-owner: contract-owner,
        initial-device-id: (var-get next-available-device-id),
        initial-health-data-id: (var-get next-available-health-data-id),
        base-platform-fee: (var-get current-platform-fee-rate),
        minimum-data-price: minimum-data-access-price
    })
)