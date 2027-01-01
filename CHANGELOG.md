# Changelog

What changed in each release of the shared rules, newest first. Versions are stamped here by `make release`, and the release workflow tags each one (`v1.2.0`) and creates its GitHub Release; see [Versioning](README.md#versioning) for when to bump which part.

Add a line under **Unreleased** in the same commit as the change. Start it with **Breaking:** when it changes behavior agents rely on, or **New:** for a new rule or requirement; leave wording fixes unmarked. `make release` reads those marks to pick the version: any Breaking line makes a major release, else any New line a minor one, else a patch. It refuses to run while Unreleased is empty, then renames it to the new version and date.

## Unreleased

- **New:** Design principles: buttons prefer a clear icon with a tooltip over text; buttons with no clear icon and form submit buttons keep their words, and icon buttons carry an accessible name (design-principles.md).
- **New:** Make files: every project has a quick suite for CI (`make test`) and a full one for nightly runs (`make test-all`) (make-files.md).

## v7.3.0 (2026-12-30)

- **New:** Frontend: never authenticate with a password alone. Sign-in forms pair the password with a username (or email) field, marked with `autocomplete` values, so browsers and password managers can save and fill the login (frontend.md).
- Design principles: the strict loader rule covers any action where people expect a reaction (click, tap, key press, drag, form, page), not only button presses (design-principles.md).

## v7.2.0 (2026-12-29)

- **New:** Design principles: loaders are strict. No press may go 1 second without a visible loader (still shown from 300ms where the wait can be longer), the loader stays until the result or an error appears, repeat presses are ignored meanwhile, and slow actions are tested with a throttled network and CPU (design-principles.md).

## v7.1.0 (2026-12-27)

- **New:** Games: agent-rules no longer names a game-rules version. Installing or syncing a repo with the `game` platform gets the latest game-rules release, so new game rules reach games on their next `make rules` without an agent-rules release. Offline, sync uses the newest cached release. `game-rules.version` and `make game-rules` are gone.
## v7.0.0 (2026-12-26)

- **Breaking:** Games: agent-rules no longer keeps a copy of the game rules. `game-rules.version` names a [game-rules](https://github.com/kriogenx0/game-rules) release, and installing or syncing a repo with the `game` platform fetches it from GitHub (cached in `~/.cache/agent-rules/game-rules/` after the first time), so setting up a game needs the internet. `make game-rules` moves to a newer release.
- **Breaking:** Games (game-rules v1.16.0, up from v1.8.1): a new Frame rate rule (game-frame-rate.md) requires staying above 60 fps on the slowest supported device, and the 30 fps exception for cinematic games is gone. Also: leaving a single-player game pauses it, every unit takes time to turn, loaders are a strict requirement, simpler distant models are allowed, and games also apply agent-rules.
- **New:** Design principles: a form field's control follows its number of options: two use a toggle or checkbox, three a segmented control, four or more a combobox by default (design-principles.md).

## v6.0.0 (2026-12-23)

- **Breaking:** Games (game-rules v1.8.1): every game must have an art style the person chose, recorded in its own docs; agents ask before any visual work and never assume one, then follow it strictly (games.md).
- **New:** Games (game-rules v1.8.1): the Realistic 3D rule names the required Realistic 3D in detail guide (`realistic-3d.md` in game-rules) and says to read it before any visual work (game-realistic-3d.md). The pause menu always lets the player quit and keeps the controls, for the player's device, behind a Controls button; touch controls prefer icons; buttons show a loader and stuck waits time out; messages to the player stay short (game-play.md, game-screen.md).

## v5.0.0 (2026-12-22)

- **New:** Games (game-rules v1.1.0): every game runs full screen inside the safe area, on-screen controls never overlap, browser zoom, gestures and text selection are off (game-screen.md), and every game has a pause menu that pauses single-player games and keeps multiplayer games running (game-play.md).
- **New:** Game rules moved to the public [game-rules](https://github.com/kriogenx0/game-rules) repo so any game can use them, and now include play and feel, safe spawning and realistic behavior. Repos with the `game` platform get them on the next `make rules`: games.md (which rules apply, art style), game-play.md, game-spawning.md, game-collision.md, game-realistic-3d.md, game-realistic-behavior.md and game-screen.md. agent-rules vendors a game-rules release in `vendor/game-rules/`; `make game-rules` updates it.
- **Breaking:** Games: the Realistic 3D rules no longer point to the Party Assets realistic 3D guide, whose low poly exemption contradicts the no low poly rule.

## v4.0.0 (2026-12-22)

- **New:** This repo releases the way its own trunk model says: `make release` stamps this changelog, commits to main and fast-forwards the `release` branch, and a GitHub Actions workflow on `release` tests it, tags `vX.Y.Z` and creates the GitHub Release. Releases no longer need a Mac or a tag push.
- **Breaking:** Release models: `trunk` and `pull-requests` deploy by fast-forwarding one long-lived `release` branch to main (`make release`), not by pushing a tag, because cloud sessions can push branches but not tags. Main pushes run no CI in `trunk`; the single `release` run tests, builds, deploys, then creates the `vX.Y.Z` tag and GitHub Release with `GITHUB_TOKEN`. Replaces the per-release `release/X.Y.Z` branches (release-model.md).
- **New:** Release models: a pros and cons table for `trunk`, `pull-requests` and `continuous` (release-model.md).
- **Breaking:** Versioning: the version lives in one committed file (the manifest, such as `package.json`, or a `VERSION` file), not only in git tags; `make release` bumps it on main and CI makes the tag from it. Native apps released from the Mac may keep tags only (versioning.md, make-files.md).
- **Breaking:** Games: every 3D game strictly follows the Realistic 3D section, stylized or photoreal; low poly is no longer allowed for 3D games, and only 2D games skip it (games.md).
- **New:** Games: every 3D game must follow the [Party Assets realistic 3D guide](https://partyassets.dancepartygames.com/guides/realistic-3d) (games.md), which spells the Realistic 3D rules out as checks, including a scene audit and screenshot review before shipping.
- **New:** App releases (app-releases.md, synced for `mac` and `iOS`): one release pipeline for every macOS app, public or private repo. `make release` tags and creates the GitHub Release; the build is signed, notarized and attached to it (on the Mac in prototyping mode, in CI otherwise), then the website is told. Lists six ways to offer public downloads (public repo, object storage mirror, website download proxy, public releases-only repo, website-hosted file, Mac App Store) with when to use each. Private repos default to copying each build and a `latest.json` to object storage, which the website reads. Covers release secrets and the steps for making a repo private without breaking downloads.
- **New:** Marketing sites: SEO, GEO and Sitemap rules are strict requirements for every marketing page, with no exceptions (including prototyping mode). `make test` fails on what it can check automatically: title and meta description, canonical URL, `lang`, JSON-LD, a single `<h1>`, sitemap coverage, `robots.txt` and `llms.txt`.
- **New:** Marketing sites: SEO, GEO and Sitemap rules are written as checklists to go through for each new or changed page, with the items `make test` checks marked **(auto)**.
- **New:** Every website, app or marketing page, has an SVG favicon with a `favicon.ico` fallback, a 180×180 Apple touch icon, and Open Graph tags (`og:title`, `og:description`, `og:image`, `og:url`, `og:type`, `og:site_name`, `twitter:card`) on every page (frontend.md). Marketing sites keep their extras: a web app manifest and their own `og:image` per key page.
- **New:** Versioning: a codebase keeps its version in exactly one place, git tags (`vX.Y.Z`) by default so GitHub releases are easy to make. Agents never hand-copy it into `package.json`, `Info.plist`, constants or other files; when a tool absolutely needs it in a file, they derive it from the tag at build or release time. Projects with an existing `VERSION` file can keep it as their one place; agents offer to consolidate duplicates. On the `continuous` model a version is optional, but if kept it also lives in one place. `make release` tags the next version (no bump commit when tags are the single place).
- **New:** Syncing copies only the shared rules plus the rules for the platforms in the repo's `Platforms` setting (e.g. a game no longer gets marketing-sites.md or native.md unless it lists `marketing-site` or `mac`/`iOS`). Changing the line and running `make rules` adds the new platforms' rules and removes the old ones; a repo with no `Platforms` line still gets every rule. `make install-repo` takes `PLATFORMS="..."`, and agents check the `Platforms` line first when agent-rules is added to a repo.
- **Breaking:** Release models: in `pull-requests`, agents no longer merge when CI passes; they ask the user to release, and releasing is what merges the branch (then bump, tag, deploy).
- **New:** Release models: in `trunk`, after each change is pushed to main, agents ask the user whether to release it.

## v3.1.0 (2026-12-08)

- **New:** When agent-rules is added to a repo, or its settings have no `Release model` line, agents ask the user which release model they prefer and record it (project-settings.md, release-model.md); `trunk` applies until they answer.
- **New:** Versioning: if the session can't push the release commit or tag (403, or blocked), run `make release` on the user's available Mac instead of handing the command back.

## v3.0.0 (2026-12-08)

- **Breaking:** Release models (release-model.md): each repo sets `Release model` in `docs/project/settings.md`. `trunk`, the default, commits straight to main with no CI on main, and releases by cutting a `release/*` branch that runs CI before `make release` tags and deploys it. `pull-requests` uses feature branches whose CI runs only once a pull request is marked ready for review (drafts skip it), then releases from main after merging. `continuous` tests, builds and deploys every push to main, with no releases or tags, and can hide unfinished work behind feature flags. The doc lists the models not offered (GitHub Flow, Git Flow, environment branches) and why. Releases keep semver. Agents ask before changing a repo's existing CI triggers to match.
- **New:** `game` platform and games.md: games that aren't going for realism can be low poly; 3D games have no clipping, no invisible barriers and no passing through objects unless intended; realistic 3D games aim to be indistinguishable from a photograph, with environment-driven lighting from motivated sources, refined geometry instead of blocky primitives, anatomically correct humans, detailed physically based textures at real-world scale with no visible tiling or repetition, subtle imperfections and variation, and a continuous environment with no empty void.

## v2.1.0 (2026-11-24)

- **New:** Native in prototyping mode: CI on release tags only tests the app and never builds it; build native apps locally.
- **New:** Marketing sites: screenshots can be cropped to one part of the app, logos prefer the bare mark over the rounded app icon tile, downloadable apps get a download link served from blob storage, and closed-source sites never expose how proprietary features work.
- Marketing sites: broken links are checked in `make test`, and the canonical host, `robots.txt` and sitemap are checked against production after each deploy.
- **New:** `marketing-site` platform and marketing-sites.md: creative design exempt from the design principles, server-side rendering, a focus on the app's value and top features, app screenshots and video or large free imagery, SEO, GEO (`llms.txt`, quotable facts, AI crawlers allowed), a generated sitemap, favicons, Open Graph, performance, calls to action, analytics and privacy, and forms.

## v2.0.0 (2026-11-20)

- **Breaking:** Design principle 14 is removed (principle 9 covers it). Principle 6 now has a hard cap of 300ms (was 500ms). Principles 1, 3, 5, 7, 8, 10, 11 and 12 now state exact sizes and tests (44px taps, 1920px displays, 12px edge margin), and drag is exempt from the box rule in principle 10.
- **New:** When agent-rules is added to a repo, immediately audit the repo against the rules for its platforms and fix every violation (project-settings.md).
- **New:** Design principle 13: the UI's own icons are never emojis; content people write or choose (text, messages, an emoji or image someone picks for their project) can use them.

## v1.5.0 (2026-11-20)

- **Breaking:** backlog priorities are p0 to p5; p5 is the icebox, skipped by work and groom and only counted by list.
- **New:** Design principle 9 now covers a minimal UI that never distracts from the task: every element earns its place, controls stay clear and familiar, wording and color stay simple, being minimal and organized comes first, and reducing interactions second.
- **New:** Design principle 13: prefer clear, familiar, monochrome icons over text; no emoji icons.
- **New:** Design principle 10: a control's whole visible boundary responds to every interaction (hover, click, tap, focus, cursor change) and nothing outside it does; focus rings and glows are drawn inside the box, and a frame around a native control forwards interactions to it.
- **New:** Frontend suggests the volta component library.
- Hover may resize an element if its hover/click mask stays the same.
- **New:** Native: `make install-open` closes the running app and reopens it; macOS app builds go in `build/`, not `.build/`.
- **New:** Native in prototyping mode: tests run locally after each commit and in CI; CI runs only on release tags and only tests; native apps (macOS, iOS, tvOS) aren't built in CI.
- **New:** Rebase merges are always preferred, including for pull requests and auto-merge, and merged branches are deleted on `origin` and locally.
- **New:** This repo keeps a changelog, and `make release` picks the version from it: major for Breaking entries, minor for New ones, patch otherwise.
- **New:** `audio-plugin` platform and audio-plugins.md: knobs (not sliders) for continuous parameters with exact value entry, controls through the plugin's parameter system, and realtime audio thread rules.

## v1.4.0 (2026-11-08)

- Backlog write and groom ask clickable multiple-choice questions.
- Backlog mode pushes every backlog branch from creation, finished or not.
- Prototyping mode rebase-merges finished backlog branches, then deletes them.

## v1.3.0 (2026-11-08)

- Ask the user one question at a time.
- Backlog special commands: write, groom, list, work.
- Design principle 12: buttons with icons.

## v1.2.0 (2026-11-05)

- Animation lengths.
- Rebase-merge branches; backlog branches in prototyping mode; MVCS.

## v1.1.0 (2026-10-30)

- The rules are versioned by git tags; `make release` and `make version`.

## v1.0.0 (2026-10-30)

- First release: shared rules and the agent-rules CLI, pulled from inertia, pocketproducer-web, ironyoung-web and paulandvaos.
