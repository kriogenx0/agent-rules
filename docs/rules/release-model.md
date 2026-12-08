## Release Model

Every repo picks one release model in `docs/project/settings.md` (see [project-settings.md](project-settings.md)): how changes reach main, when CI runs, and how a release is cut and deployed. If the setting is missing, use `trunk`. Change the setting only when the user asks.

| | 1. `trunk` (default) | 2. `pull-requests` |
| --- | --- | --- |
| Where work lands | Commits go straight to main | Feature branches, merged through pull requests |
| CI runs on | Release branches and release tags | Pull requests that are ready for review, and release tags |
| CI on main pushes | No | No |
| Release | Cut a release branch, CI passes, bump, tag, deploy | Merge, bump, tag, deploy |

Both models version releases with semver (`vX.Y.Z` tags; see [versioning.md](versioning.md)), and only the flow around a release differs. Both share the rules in [conventions.md](conventions.md) (rebase merges, deleting merged branches, when to commit), [versioning.md](versioning.md) (which part to bump; the version is bumped and tagged only by `make release`), and [deployment.md](deployment.md) (deploy only a commit whose checks passed). Backlog tasks keep the branch workflow in [backlog-mode.md](backlog-mode.md) in either model. With [prototyping mode](prototyping-mode.md) on, ordinary changes go straight to main in either model, and native apps keep the CI rules in [native.md](native.md) (CI on release tags only, tests only), which take precedence over the CI triggers below.

### 1. Trunk-based with tagged releases (`trunk`)

- **No feature branches, no pull requests.** Each commit goes to main. Run the tests locally (`make test`) before every push, and never push a commit whose tests fail, since main has no CI to catch it.
- **Main doesn't run CI.** Workflows don't trigger on pushes to main or on pull requests. They trigger on release branches and release tags:

  ```yaml
  on:
    push:
      branches: ['release/**']
      tags: ['v*']
  ```

- **Cutting a release.** When the user says to release:
  1. Create `release/<next semver>` (e.g. `release/1.4.0`) from up-to-date `origin/main` and push it. CI runs on it.
  2. If CI fails, commit fixes to the release branch until it passes.
  3. Once CI passes, run `make release` (or the project's release command) on the release branch: it bumps the version, commits it, and pushes the `v*` tag.
  4. The tag runs the tests again and then deploys that exact commit.
  5. Wait for the deploy to finish and verify it (see [deployment.md](deployment.md)). If it fails, or production shows a problem, fix it on the release branch and release again as a patch.
- **Bringing the release back to main.** When the release is done, fast-forward main to the release branch if main hasn't moved; otherwise cherry-pick the release branch's commits (fixes and the release commit) onto main in order. Never merge-commit or force-push main. Then delete the release branch on `origin` and locally; the tag keeps the release.

### 2. Pull requests for features (`pull-requests`)

- **Feature branches.** Each feature or fix gets its own branch from up-to-date `origin/main`, pushed and opened as a pull request.
- **CI runs only when a pull request is ready.** Open work-in-progress as a **draft** pull request; drafts don't run CI. Marking it "Ready for review" runs CI, and every later push to a ready pull request runs it again. Converting it back to draft stops new runs. Don't trigger on pushes to feature branches or on pushes to main:

  ```yaml
  on:
    pull_request:
      types: [opened, synchronize, reopened, ready_for_review]
    push:
      tags: ['v*']

  jobs:
    test:
      if: github.event_name == 'push' || github.event.pull_request.draft == false
  ```

  `ready_for_review` isn't one of the default `pull_request` types, so list it. GitHub won't merge a draft pull request, so a skipped draft run never lets unchecked code in.
- **Merge when CI passes.** Rebase onto the latest `origin/main`, let CI pass, then rebase merge and delete the branch (see [conventions.md](conventions.md)).
- **Release after merging.** When the user says to release, run `make release` (or the project's release command) on up-to-date main: it bumps the version, commits it, and pushes the `v*` tag. The tag runs the tests and then deploys that exact commit. Wait for the deploy to finish and verify it. If it fails, or production shows a problem, fix it in a new pull request and release again as a patch.

### Applying a model to a repo

When a repo's workflows don't match its release model (including a repo that has just adopted the `trunk` default), list the differences and ask before changing the CI triggers. Once agreed, update the workflows and the project's deployment doc together.
