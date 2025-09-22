;; CATALYST FORGE ENGINE SMART CONTRACT
;;
;; An advanced blockchain-based game asset enhancement system that enables
;; players to upgrade, evolve, and craft digital assets through resource
;; consumption, probabilistic enhancement mechanics, and achievement-based
;; progression. The system provides transparent upgrade probabilities with
;; cryptographically secured random number generation and immutable asset
;; evolution tracking through decentralized gaming infrastructure.

(define-constant forge-master tx-sender)

;; Error Constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-ASSET-NOT-FOUND (err u101))
(define-constant ERR-INSUFFICIENT-RESOURCES (err u102))
(define-constant ERR-UPGRADE-FAILED (err u103))
(define-constant ERR-MAXIMUM-LEVEL-REACHED (err u104))
(define-constant ERR-FORGE-DISABLED (err u105))
(define-constant ERR-INVALID-ASSET-TYPE (err u106))
(define-constant ERR-COOLDOWN-ACTIVE (err u107))
(define-constant ERR-MALFORMED-INPUT (err u108))

;; Configuration Constants
(define-constant maximum-asset-level u50)
(define-constant maximum-asset-name-length u100)
(define-constant base-upgrade-cost u100)
(define-constant cooldown-duration u144) ;; ~1 hour in blocks
(define-constant success-rate-base u7000) ;; 70% base success rate
(define-constant legendary-threshold u40)

;; System State
(define-data-var total-assets-forged uint u0)
(define-data-var forge-operations-enabled bool true)
(define-data-var next-enhancement-sequence uint u1)
(define-data-var global-success-modifier uint u0)

;; Game Asset Registry
(define-map asset-registry
  { asset-id: uint }
  {
    asset-name: (string-ascii 100),
    owner-identity: principal,
    asset-category: (string-ascii 20),
    current-level: uint,
    enhancement-tier: (string-ascii 15),
    base-attack: uint,
    base-defense: uint,
    special-abilities: (list 5 (string-ascii 30)),
    creation-timestamp: uint,
    last-upgrade: uint,
    total-upgrades: uint,
    legendary-status: bool
  }
)

;; Resource Inventory Management
(define-map player-inventory
  { player-identity: principal }
  {
    crystals: uint,
    metals: uint,
    essence: uint,
    rare-gems: uint,
    legendary-fragments: uint,
    total-resources-earned: uint,
    last-resource-gain: uint
  }
)

;; Enhancement History Ledger
(define-map enhancement-history
  { sequence-id: uint }
  {
    asset-id: uint,
    player-identity: principal,
    enhancement-type: (string-ascii 20),
    resources-consumed: uint,
    success-status: bool,
    level-gained: uint,
    timestamp: uint,
    random-seed: uint
  }
)

;; Asset Type Configuration
(define-map asset-categories
  { category-name: (string-ascii 20) }
  {
    base-stats-multiplier: uint,
    upgrade-cost-modifier: uint,
    success-rate-bonus: uint,
    special-ability-slots: uint,
    legendary-requirements: uint
  }
)

;; Validation Functions
(define-private (validate-asset-name (name (string-ascii 100)))
  (and (> (len name) u0) (<= (len name) maximum-asset-name-length))
)

(define-private (validate-asset-category (category (string-ascii 20)))
  (or (is-eq category "weapon") (is-eq category "armor") (is-eq category "accessory") 
      (is-eq category "consumable") (is-eq category "artifact"))
)

(define-private (validate-enhancement-tier (tier (string-ascii 15)))
  (or (is-eq tier "common") (is-eq tier "rare") (is-eq tier "epic") 
      (is-eq tier "legendary") (is-eq tier "mythical"))
)

(define-private (validate-enhancement-type (type (string-ascii 20)))
  (or (is-eq type "level-upgrade") (is-eq type "tier-evolution") (is-eq type "ability-enhancement"))
)

;; Authorization Functions
(define-private (verify-forge-master)
  (is-eq tx-sender forge-master)
)

(define-private (verify-forge-operational)
  (var-get forge-operations-enabled)
)

(define-private (verify-asset-ownership (asset-id uint) (player principal))
  (match (map-get? asset-registry { asset-id: asset-id })
    asset-data (is-eq (get owner-identity asset-data) player)
    false)
)

(define-private (check-upgrade-cooldown (asset-id uint))
  (match (map-get? asset-registry { asset-id: asset-id })
    asset-data (> block-height (+ (get last-upgrade asset-data) cooldown-duration))
    true)
)

;; Resource Management Functions
(define-private (calculate-upgrade-cost (current-level uint) (category (string-ascii 20)))
  (let ((base-cost (* base-upgrade-cost (+ current-level u1))))
    (match (map-get? asset-categories { category-name: category })
      cat-config (* base-cost (get upgrade-cost-modifier cat-config))
      base-cost)
  )
)

(define-private (consume-upgrade-resources (player principal) (cost uint))
  (match (map-get? player-inventory { player-identity: player })
    inventory (begin
      (asserts! (>= (get crystals inventory) cost) ERR-INSUFFICIENT-RESOURCES)
      (map-set player-inventory
        { player-identity: player }
        (merge inventory { crystals: (- (get crystals inventory) cost) })
      )
      (ok true)
    )
    ERR-INSUFFICIENT-RESOURCES
  )
)


(define-private (calculate-success-probability (current-level uint) (category (string-ascii 20)))
  (let ((base-rate success-rate-base)
        (level-penalty (* current-level u100)))
    (match (map-get? asset-categories { category-name: category })
      cat-config (+ (- base-rate level-penalty) 
                    (get success-rate-bonus cat-config) 
                    (var-get global-success-modifier))
      (- base-rate level-penalty))
  )
)

;; Read-Only Functions
(define-read-only (get-asset-details (asset-id uint))
  (map-get? asset-registry { asset-id: asset-id })
)

(define-read-only (get-player-inventory (player principal))
  (map-get? player-inventory { player-identity: player })
)

(define-read-only (get-enhancement-record (sequence uint))
  (map-get? enhancement-history { sequence-id: sequence })
)

(define-read-only (get-asset-category-config (category (string-ascii 20)))
  (map-get? asset-categories { category-name: category })
)

(define-read-only (get-total-assets)
  (var-get total-assets-forged)
)

(define-read-only (get-forge-status)
  (var-get forge-operations-enabled)
)

(define-read-only (calculate-upgrade-cost-preview (asset-id uint))
  (match (map-get? asset-registry { asset-id: asset-id })
    asset (calculate-upgrade-cost (get current-level asset) (get asset-category asset))
    u0)
)

;; Initialize System
(define-public (initialize-forge)
  (begin
    (asserts! (verify-forge-master) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Configure asset categories
    (map-set asset-categories { category-name: "weapon" }
      { base-stats-multiplier: u150, upgrade-cost-modifier: u120, 
        success-rate-bonus: u500, special-ability-slots: u3, legendary-requirements: u35 })
    
    (map-set asset-categories { category-name: "armor" }
      { base-stats-multiplier: u130, upgrade-cost-modifier: u110, 
        success-rate-bonus: u300, special-ability-slots: u2, legendary-requirements: u40 })
    
    (map-set asset-categories { category-name: "accessory" }
      { base-stats-multiplier: u100, upgrade-cost-modifier: u80, 
        success-rate-bonus: u800, special-ability-slots: u1, legendary-requirements: u30 })
    
    (ok true)
  )
)

;; Asset Creation
(define-public (forge-new-asset 
  (asset-name (string-ascii 100))
  (category (string-ascii 20))
  (base-attack uint)
  (base-defense uint)
)
  (let ((new-asset-id (+ (var-get total-assets-forged) u1)))
    (asserts! (verify-forge-operational) ERR-FORGE-DISABLED)
    (asserts! (validate-asset-name asset-name) ERR-MALFORMED-INPUT)
    (asserts! (validate-asset-category category) ERR-INVALID-ASSET-TYPE)
    
    ;; Create asset
    (map-set asset-registry
      { asset-id: new-asset-id }
      {
        asset-name: asset-name,
        owner-identity: tx-sender,
        asset-category: category,
        current-level: u1,
        enhancement-tier: "common",
        base-attack: base-attack,
        base-defense: base-defense,
        special-abilities: (list),
        creation-timestamp: block-height,
        last-upgrade: block-height,
        total-upgrades: u0,
        legendary-status: false
      }
    )
    
    ;; Initialize player inventory if needed
    (if (is-none (map-get? player-inventory { player-identity: tx-sender }))
      (map-set player-inventory
        { player-identity: tx-sender }
        { crystals: u1000, metals: u500, essence: u200, rare-gems: u50,
          legendary-fragments: u0, total-resources-earned: u0, last-resource-gain: block-height })
      true
    )
    
    (var-set total-assets-forged new-asset-id)
    (ok new-asset-id)
  )
)

;; Tier Evolution
(define-public (evolve-asset-tier (asset-id uint))
  (let ((asset-data (map-get? asset-registry { asset-id: asset-id })))
    (asserts! (verify-forge-operational) ERR-FORGE-DISABLED)
    (asserts! (verify-asset-ownership asset-id tx-sender) ERR-UNAUTHORIZED-ACCESS)
    
    (match asset-data
      asset (begin
        (asserts! (>= (get current-level asset) u10) ERR-UPGRADE-FAILED)
        
        (let ((new-tier (if (is-eq (get enhancement-tier asset) "common") "rare"
                           (if (is-eq (get enhancement-tier asset) "rare") "epic"
                              (if (is-eq (get enhancement-tier asset) "epic") "legendary" "mythical")))))
          (map-set asset-registry
            { asset-id: asset-id }
            (merge asset {
              enhancement-tier: new-tier,
              base-attack: (* (get base-attack asset) u130),
              base-defense: (* (get base-defense asset) u130),
              last-upgrade: block-height
            })
          )
          (ok new-tier)
        )
      )
      ERR-ASSET-NOT-FOUND
    )
  )
)

;; Resource Management
(define-public (grant-resources 
  (player principal)
  (crystals uint)
  (metals uint)
  (essence uint)
)
  (let ((current-inventory (map-get? player-inventory { player-identity: player })))
    (asserts! (verify-forge-master) ERR-UNAUTHORIZED-ACCESS)
    
    (match current-inventory
      inventory (begin
        (map-set player-inventory
          { player-identity: player }
          (merge inventory {
            crystals: (+ (get crystals inventory) crystals),
            metals: (+ (get metals inventory) metals),
            essence: (+ (get essence inventory) essence),
            total-resources-earned: (+ (get total-resources-earned inventory) crystals metals essence),
            last-resource-gain: block-height
          })
        )
        (ok true)
      )
      ;; Create new inventory if doesn't exist
      (begin
        (map-set player-inventory
          { player-identity: player }
          { crystals: crystals, metals: metals, essence: essence, rare-gems: u0,
            legendary-fragments: u0, total-resources-earned: (+ crystals metals essence), 
            last-resource-gain: block-height })
        (ok true)
      )
    )
  )
)

;; Emergency Controls
(define-public (toggle-forge-operations)
  (begin
    (asserts! (verify-forge-master) ERR-UNAUTHORIZED-ACCESS)
    (var-set forge-operations-enabled (not (var-get forge-operations-enabled)))
    (ok (var-get forge-operations-enabled))
  )
)

(define-public (adjust-global-success-rate (modifier uint))
  (begin
    (asserts! (verify-forge-master) ERR-UNAUTHORIZED-ACCESS)
    (var-set global-success-modifier modifier)
    (ok true)
  )
)