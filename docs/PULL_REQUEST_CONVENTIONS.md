# Pull Request conventions

Every PULSE pull request must use this title format:

`TYPE - Descriptive title - NUMBER`

## Allowed types

- `MAJOR` — breaking or incompatible changes that require consumers/users to adapt.
- `MINOR` — new features and backward-compatible enhancements.
- `PATCH` — bug fixes and small corrections that do not add a feature or break compatibility.

Choose the type based on the impact of the change, not the size of the diff.

## Sequential number

The final number must be the GitHub pull request number, padded to at least two digits:

- PR #1 → `01`
- PR #2 → `02`
- PR #9 → `09`
- PR #10 → `10`
- PR #100 → `100`

The number is not manually allocated: GitHub assigns the PR number, and the validation workflow checks that the title suffix matches it.

## Examples

- `MAJOR - Replace the playback engine and public interfaces - 04`
- `MINOR - Add beat-reactive spectrum visualization - 05`
- `PATCH - Fix playback progress after seeking - 06`

The descriptive title must contain at least eight characters. Use English for consistency across the repository.

## Enforcement

The `.github/workflows/pr-title.yml` workflow validates the title whenever a PR is opened, edited, synchronized, or reopened. A failed check blocks merging **only after** the repository is configured to require the `Validate PR title` status check in its branch protection rules or ruleset for `main`.

GitHub repository settings are required for that final protection step; a workflow by itself reports failures but does not prevent a merge when status checks are not required.
