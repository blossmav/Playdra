;; Playdra
;; A decentralized game development platform with level-based releases and gamer community approval

;; Constants (gaming industry themed)
(define-constant STUDIO_DIRECTOR tx-sender)
(define-constant MIN_GAMER_BACKING u400)
(define-constant PLAYTEST_PERIOD u1200) ;; ~12.5 days in blocks
(define-constant GAMER_APPROVAL u680) ;; 68.0% represented as 680/1000
(define-constant MAX_GAME_FUNDING u900000000)
(define-constant MIN_TITLE_LENGTH u8)
(define-constant MIN_CONCEPT_LENGTH u20)

;; Error codes (gaming industry semantics)
(define-constant ERR_DEVELOPER_ONLY (err u800))
(define-constant ERR_INVALID_PROJECT (err u801))
(define-constant ERR_DUPLICATE_BACKING (err u802))
(define-constant ERR_INSUFFICIENT_BACKING (err u803))
(define-constant ERR_PLAYTEST_CLOSED (err u804))
(define-constant ERR_LEVEL_INVALID (err u805))
(define-constant ERR_PROJECT_NOT_GREENLIT (err u806))
(define-constant ERR_INVALID_FUNDING (err u807))
(define-constant ERR_INVALID_LEVEL_COUNT (err u808))
(define-constant ERR_INVALID_TITLE (err u809))
(define-constant ERR_INVALID_CONCEPT (err u810))

;; Data Maps and Variables
(define-map GameProjects
    { project-id: uint }
    {
        developer: principal,
        game-title: (string-ascii 100),
        genre-concept: (string-ascii 500),
        total-funding: uint,
        level-count: uint,
        current-level: uint,
        playtest-burn-block: uint,
        playtest-deadline: uint,
        status: (string-ascii 20),
        total-upvoted: uint,
        total-downvoted: uint,
        total-gamer-weight: uint
    }
)

(define-map LevelDesigns
    { project-id: uint, level-id: uint }
    {
        level-budget: uint,
        level-blueprint: (string-ascii 200),
        status: (string-ascii 20),
        demo-link: (optional (string-ascii 200))
    }
)

(define-map GamerBacking
    { project-id: uint, gamer: principal }
    {
        backing-amount: uint,
        upvotes-project: bool,
        committed-amount: uint
    }
)

(define-map GamerProfiles
    { gamer: principal }
    { total-committed: uint }
)

(define-data-var project-counter uint u0)

;; Helper function to get current burn block height
(define-private (current-height)
    burn-block-height
)

;; Private functions
(define-private (is-studio-director)
    (is-eq tx-sender STUDIO_DIRECTOR)
)

(define-private (voting-power-from-backing (backing-amount uint))
    ;; Direct-proportional voting weight (can evolve later)
    backing-amount
)

(define-private (is-valid-project-id (project-id uint))
    (and (> project-id u0) (<= project-id (var-get project-counter)))
)

(define-private (is-valid-level-id (level-id uint) (level-count uint))
    (< level-id level-count)
)

(define-private (is-valid-funding (amount uint))
    (and (> amount u0) (<= amount MAX_GAME_FUNDING))
)

(define-private (valid-title (title (string-ascii 100)))
    (>= (len title) MIN_TITLE_LENGTH)
)

(define-private (valid-concept (concept (string-ascii 500)))
    (>= (len concept) MIN_CONCEPT_LENGTH)
)

(define-private (validate-vote (upvotes bool))
    (if upvotes true false)
)

(define-private (accumulate-gamers (upvotes bool) (weight uint) (project-snapshot (tuple (total-upvoted uint) (total-downvoted uint) (total-gamer-weight uint))))
    (let (
        (safe-vote (validate-vote upvotes))
        (upvoted (get total-upvoted project-snapshot))
        (downvoted (get total-downvoted project-snapshot))
        (total-weight (get total-gamer-weight project-snapshot))
    )
        {
            total-upvoted: (if safe-vote (+ upvoted weight) upvoted),
            total-downvoted: (if safe-vote downvoted (+ downvoted weight)),
            total-gamer-weight: (+ total-weight weight)
        }
    )
)

(define-private (merge-project-tallies (project {
        developer: principal,
        game-title: (string-ascii 100),
        genre-concept: (string-ascii 500),
        total-funding: uint,
        level-count: uint,
        current-level: uint,
        playtest-burn-block: uint,
        playtest-deadline: uint,
        status: (string-ascii 20),
        total-upvoted: uint,
        total-downvoted: uint,
        total-gamer-weight: uint
    })
    (updates {
        total-upvoted: uint,
        total-downvoted: uint,
        total-gamer-weight: uint
    }))
    (merge project
        {
            total-upvoted: (get total-upvoted updates),
            total-downvoted: (get total-downvoted updates),
            total-gamer-weight: (get total-gamer-weight updates)
        }
    )
)

;; Public entrypoints

(define-public (submit-game-pitch (game-title (string-ascii 100))
                                  (genre-concept (string-ascii 500))
                                  (total-funding uint)
                                  (level-count uint))
    (begin
        (asserts! (valid-title game-title) ERR_INVALID_TITLE)
        (asserts! (valid-concept genre-concept) ERR_INVALID_CONCEPT)
        (asserts! (is-valid-funding total-funding) ERR_INVALID_FUNDING)
        (asserts! (and (> level-count u0) (<= level-count u12)) ERR_INVALID_LEVEL_COUNT)

        (let (
              (new-id (+ (var-get project-counter) u1))
              (height (current-height))
        )
            (map-set GameProjects
                { project-id: new-id }
                {
                    developer: tx-sender,
                    game-title: game-title,
                    genre-concept: genre-concept,
                    total-funding: total-funding,
                    level-count: level-count,
                    current-level: u0,
                    playtest-burn-block: height,
                    playtest-deadline: (+ height PLAYTEST_PERIOD),
                    status: "PLAYTESTING",
                    total-upvoted: u0,
                    total-downvoted: u0,
                    total-gamer-weight: u0
                }
            )
            (var-set project-counter new-id)
            (ok new-id)
        )
    )
)

(define-public (design-level (project-id uint)
                             (level-id uint)
                             (level-budget uint)
                             (level-blueprint (string-ascii 200)))
    (begin
        (asserts! (>= (len level-blueprint) MIN_CONCEPT_LENGTH) ERR_INVALID_CONCEPT)
        (let ((project (unwrap! (map-get? GameProjects {project-id: project-id}) ERR_INVALID_PROJECT)))
            (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
            (asserts! (is-valid-funding level-budget) ERR_INVALID_FUNDING)
            (asserts! (is-valid-level-id level-id (get level-count project)) ERR_LEVEL_INVALID)
            (asserts! (is-eq (get developer project) tx-sender) ERR_DEVELOPER_ONLY)

            (map-set LevelDesigns
                { project-id: project-id, level-id: level-id }
                {
                    level-budget: level-budget,
                    level-blueprint: level-blueprint,
                    status: "DESIGNING",
                    demo-link: none
                }
            )
            (ok true)
        )
    )
)

(define-public (cast-gamer-vote (project-id uint) (upvote bool) (backing-amount uint))
    (let (
        (project (unwrap! (map-get? GameProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (height (current-height))
        (weight (voting-power-from-backing backing-amount))
        (vote (validate-vote upvote))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (>= backing-amount MIN_GAMER_BACKING) ERR_INSUFFICIENT_BACKING)
        (asserts! (<= height (get playtest-deadline project)) ERR_PLAYTEST_CLOSED)
        (asserts! (is-none (map-get? GamerBacking {project-id: project-id, gamer: tx-sender})) ERR_DUPLICATE_BACKING)

        (try! (stx-transfer? backing-amount tx-sender (as-contract tx-sender)))

        (map-set GamerBacking
            {project-id: project-id, gamer: tx-sender}
            {
                backing-amount: backing-amount,
                upvotes-project: vote,
                committed-amount: backing-amount
            }
        )

        (let (
            (tallies (accumulate-gamers
                vote
                weight
                {
                    total-upvoted: (get total-upvoted project),
                    total-downvoted: (get total-downvoted project),
                    total-gamer-weight: (get total-gamer-weight project)
                }
            ))
        )
            (map-set GameProjects
                {project-id: project-id}
                (merge-project-tallies project tallies)
            )
            (ok true)
        )
    )
)

(define-public (upload-level-demo (project-id uint) (level-id uint) (demo (string-ascii 200)))
    (let (
        (project (unwrap! (map-get? GameProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (level (unwrap! (map-get? LevelDesigns {project-id: project-id, level-id: level-id}) ERR_LEVEL_INVALID))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (is-valid-level-id level-id (get level-count project)) ERR_LEVEL_INVALID)
        (asserts! (is-eq (get developer project) tx-sender) ERR_DEVELOPER_ONLY)
        (asserts! (is-eq level-id (get current-level project)) ERR_LEVEL_INVALID)

        (map-set LevelDesigns
            {project-id: project-id, level-id: level-id}
            (merge level
                {
                    status: "TESTING",
                    demo-link: (some demo)
                }
            )
        )
        (ok true)
    )
)

(define-public (release-level-payment (project-id uint) (level-id uint))
    (let (
        (project (unwrap! (map-get? GameProjects {project-id: project-id}) ERR_INVALID_PROJECT))
        (level (unwrap! (map-get? LevelDesigns {project-id: project-id, level-id: level-id}) ERR_LEVEL_INVALID))
    )
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (asserts! (is-valid-level-id level-id (get level-count project)) ERR_LEVEL_INVALID)
        (asserts! (is-studio-director) ERR_DEVELOPER_ONLY)

        (try! (as-contract (stx-transfer? (get level-budget level) tx-sender (get developer project))))

        (map-set LevelDesigns
            {project-id: project-id, level-id: level-id}
            (merge level {status: "LAUNCHED"})
        )

        (map-set GameProjects
            {project-id: project-id}
            (merge project
                {
                    current-level: (+ level-id u1),
                    status: (if (>= (+ level-id u1) (get level-count project))
                        "LEGENDARY"
                        "DEVELOPING"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only view functions
(define-read-only (get-project (project-id uint))
    (map-get? GameProjects {project-id: project-id})
)

(define-read-only (get-level (project-id uint) (level-id uint))
    (map-get? LevelDesigns {project-id: project-id, level-id: level-id})
)

(define-read-only (get-gamer-backing (project-id uint) (gamer principal))
    (map-get? GamerBacking {project-id: project-id, gamer: gamer})
)

(define-read-only (get-greenlight-decision (project-id uint))
    (let ((project (unwrap! (map-get? GameProjects {project-id: project-id}) ERR_INVALID_PROJECT))
          (height (current-height)))
        (asserts! (is-valid-project-id project-id) ERR_INVALID_PROJECT)
        (if (>= height (get playtest-deadline project))
            (let (
                (total-weight (get total-gamer-weight project))
                (upvoted (get total-upvoted project))
            )
                (if (and
                    (> total-weight u0)
                    (>= (* upvoted u1000) (* total-weight GAMER_APPROVAL))
                )
                    (ok "GREENLIT")
                    (ok "CANCELLED")
                )
            )
            (ok "PLAYTEST_ACTIVE")
        )
    )
)

(define-read-only (get-project-counter)
    (var-get project-counter)
)

(define-read-only (get-gamer-profile (gamer principal))
    (default-to { total-committed: u0 } (map-get? GamerProfiles { gamer: gamer }))
)