# Agent Rules

The purpose of this repo is to keep all shared agent rules in one place. This repo should never contain information about a specific codebase or repo.

Author: Alex Vaos

## How rules are split

- **Shared rules** live here in [docs/rules/](docs/rules/). They are project-agnostic: no stack, library, host or command specifics.
- **Project settings and facts** live in each repo's own `docs/project/`: `settings.md` (platforms, prototyping mode) and facts such as the stack, repo layout, commands, product terms and deployment targets. They never change a rule. If a project needs different behavior, change the shared rule here or add a setting.

Each repo copies the shared rules from `docs/rules/` here, plus the rules for its own platforms only, and keeps its own `docs/project/`. Its root `AGENTS.md` loads both, and `CLAUDE.md` just imports `AGENTS.md`.

## Installing into a repo

```sh
make install-repo REPO=~/Sites/name PLATFORMS="frontend, backend"   # set a repo up and sync its rules
make sync REPO=~/Sites/name                                         # later: pull rule updates (or `make rules` inside the repo)
make sync-all                                                       # update every installed repo under ~/Sites
```

Which rules a repo gets follows the `Platforms` line in its `docs/project/settings.md`. The shared rules (conventions, backlog, release model and the rest) always sync. These sync only for their platforms:

| Platform | Rules |
|---|---|
| `frontend` | frontend.md, design-principles.md |
| `backend` | backend.md |
| `mac`, `iOS` | native.md, app-releases.md, design-principles.md |
| `audio-plugin` | audio-plugins.md |
| `marketing-site` | marketing-sites.md, frontend.md |
| `game` | every rule in the [game-rules](https://github.com/kriogenx0/game-rules) release named in [game-rules.version](game-rules.version), starting with games.md (see [Game rules](#game-rules)) |

`PLATFORMS` is optional. Without it, a new repo gets the template's `frontend, backend` placeholder, and the agent corrects it on its first session. To switch a repo's platforms, edit that line (or rerun `install-repo` with `PLATFORMS`) and sync: the new platforms' rules are added and the dropped ones removed (a dropped rule that was edited locally is kept until `FORCE=1`). A repo whose settings have no `Platforms` line gets every rule. The mapping lives in `platform_rules` in [bin/agent-rules](bin/agent-rules); update it when adding a platform.

### Game rules

The `game` platform's rules live in the public [game-rules](https://github.com/kriogenx0/game-rules) repo, so any game can use them. agent-rules keeps no copy of them: [game-rules.version](game-rules.version) names one game-rules release (such as `v1.16.0`), and installing or syncing a repo that gets the game rules fetches that release from GitHub and copies every file in its `rules/` into the repo's `docs/rules/`, each with a header naming the game-rules version. Each release is fetched once into `~/.cache/agent-rules/game-rules/` and reused, so only the first game sync after a version change needs the internet; if it can't be fetched, the sync stops and changes nothing. Repos without the `game` platform never fetch it.

To move to a newer release, run `make game-rules` (the latest release, or `VERSION=v1.17.0`), which checks that the release can be fetched before changing game-rules.version, then add a CHANGELOG.md line, commit and release as usual. Change the rules themselves in game-rules. A rule name can't exist in both repos; sync refuses until one is renamed.

Every repo also keeps `docs/project/settings.md` (start from [templates/settings.md](templates/settings.md)), which records:

- **Platforms:** which of frontend, backend, mac, iOS, audio-plugin, marketing-site, game the repo is for. Only rules for those platforms apply, and only they are synced into the repo.
- **Release model:** `trunk` (default: commits go to main, which runs no CI; releasing fast-forwards a `release` branch, whose one run tests, deploys and tags), `pull-requests` (feature branches, CI on pull requests once they're ready for review), or `continuous` (every commit to main is tested, built and deployed; no releases).
- **Prototyping mode:** `on` means ordinary changes go directly to main; backlog tasks use branches, and completed ones merge to main automatically.

## Rules

- [project-settings.md](docs/rules/project-settings.md): the per-repo settings file (platforms, release model, prototyping mode), and the audit-and-fix required when rules are first added to a repo. Read first.
- [conventions.md](docs/rules/conventions.md): general code, test, and git conventions.
- [code-requirements.md](docs/rules/code-requirements.md): coding standards (DRY, data files, linting, folder structure, web app architecture).
- [frontend.md](docs/rules/frontend.md): styles (SCSS), class names, the volta component library, UI components, views, favicon, Apple touch icon and Open Graph on every website, API clients, accessibility.
- [backend.md](docs/rules/backend.md): health checks, databases, initializers, routes, API.
- [native.md](docs/rules/native.md): macOS and iOS apps, including their make targets and running CI only on release tags, and only to test, in prototyping mode.
- [app-releases.md](docs/rules/app-releases.md): how macOS apps are released (`make release`, signed and notarized builds attached to GitHub Releases) and the options for public downloads from private repos, with a copy in object storage (DigitalOcean Spaces) as the default.
- [audio-plugins.md](docs/rules/audio-plugins.md): audio plugins: knobs and other controls, parameters, and the realtime audio thread.
- [marketing-sites.md](docs/rules/marketing-sites.md): marketing sites: creative design exempt from the design principles, screenshots, video and large imagery, SEO, GEO, sitemap, favicon, Open Graph, performance, calls to action and analytics.
- [design-principles.md](docs/rules/design-principles.md): UI and interaction principles every app page must meet (marketing sites are exempt).
- [documentation.md](docs/rules/documentation.md): where docs live and what they must cover.
- [backlog.md](docs/rules/backlog.md): how backlog tasks (`docs/backlog/`) are written, picked up, and completed.
- [backlog-mode.md](docs/rules/backlog-mode.md): the autonomous branch-per-task mode used when told to "work on the backlog".
- [prototyping-mode.md](docs/rules/prototyping-mode.md): when the user says it's on, push ordinary changes to main and automatically merge completed backlog branches; keep incomplete tasks on branches.
- [feature-docs.md](docs/rules/feature-docs.md): what goes in a `docs/features/` doc.
- [deployment.md](docs/rules/deployment.md): hands off production and the general deployment standard.
- [make-files.md](docs/rules/make-files.md): standard make targets.
- [release-model.md](docs/rules/release-model.md): the three release models a repo can pick: trunk-based with a `release` branch that deploys (default), pull requests with CI only on ready (non-draft) pull requests, or continuous deployment of every commit to main, with the pros and cons of each.
- [versioning.md](docs/rules/versioning.md): the version lives in exactly one file (the project's manifest, such as `package.json`), never only in git tags; the release workflow makes the `vX.Y.Z` tag from it; only `make release` bumps it.

## Versioning

The rules use semantic versioning. [CHANGELOG.md](CHANGELOG.md) is the one version file: its newest `## vX.Y.Z` heading is the current version, and it says what changed in each release. Each release also gets a git tag (`v1.4.0`) and a GitHub Release, made by the release workflow. There is no `VERSION` file. Each synced file's header records the version and commit it came from (`agent-rules@1.4.0 (abc1234)`, or `1.4.0+2` when synced from two commits past the tag), and installing into a repo shows it. `make version` prints the current one. A repo can see which release it has from those headers, and what changed since from the changelog.

Which part to bump:

- **Major** (`2.0.0`): a rule changes or drops behavior that agents or repos already rely on, so following the new rules means doing something differently (a renamed make target, a different branch flow, changed priority levels).
- **Minor** (`1.5.0`): a new rule, or a new requirement added to an existing one, that doesn't break what agents already do.
- **Patch** (`1.4.1`): wording, clarifications and fixes that don't change what agents do.

When in doubt between two, pick the larger. The author can always make the call.

Every commit that changes these shared rules adds a line under **Unreleased** in CHANGELOG.md in the same commit, starting it with **Breaking:** for a major change or **New:** for a minor one (wording fixes stay unmarked), and must receive a version bump: after committing, run `make release` before considering the change finished. This requirement is specific to this repository.

`make release` is the only way to make a version, and it picks the bump automatically from those marks: any Breaking entry makes a major release, else any New entry a minor one, else a patch. `BUMP=patch|minor|major` overrides it. It runs the tests, renames the Unreleased section to the new version and date, commits that to main as `Release vX.Y.Z`, pushes main and fast-forwards the `release` branch to it. Pushing `release` runs [the release workflow](.github/workflows/release.yml), which tests that commit again, tags it `vX.Y.Z` with the release notes and creates the GitHub Release, using its own `GITHUB_TOKEN`. Nothing pushes a tag by hand, so this works from cloud sessions too. `make release` refuses uncommitted changes, an empty Unreleased section, running on `release`, and a version whose tag already exists. Once the workflow has tagged the release, run `make sync-all` on the Mac to send it to every repo.

## Sources

Pulled from `docs/rules/` in inertia, pocketproducer-web, ironyoung-web and paulandvaos (2026-10-30). pocketproducer-web's already-generalized rules are the base.
