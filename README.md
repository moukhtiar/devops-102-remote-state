# Remote state and a plan on every pull request

A practice DevOps exercise (`DEVOPS-102`) using OpenTofu, Azure Storage, GitHub and Azure Pipelines. It follows `DEVOPS-101`, which covered branch protection in Azure Repos.

## Problem
OpenTofu state on one laptop can't be safely shared, and reviewers couldn't see what a change would do before approving it.

## How it works
```mermaid
flowchart LR
  PR[Pull request on GitHub] --> P[Azure Pipelines]
  P --> F[Format check]
  F --> V[Init and validate]
  V --> L[Plan]
  P -. workload identity federation .-> E[Microsoft Entra ID]
  L -. state and lock .-> S[(Azure Storage)]
```

| Area | Setup |
|---|---|
| State | Azure Storage, container `tfstate`, Entra ID authentication only |
| Recovery | Blob versioning, 14-day soft delete for blobs and containers |
| Sign-in | Workload identity federation, no client secret |
| Pipeline | OpenTofu 1.9.0: `fmt -check`, `init`, `validate`, `plan`. No apply |
| `main` | Pull request and pipeline check required, no force pushes or deletions |
| Forks | Pull requests from forks are not built |
| Tracking | Azure Boards, linked with `AB#<id>` |

**Current scope:** `main.tf` configures the backend only and manages no resources, so a plan on `main` reports no changes. The plan diff below came from a temporary test PR that was closed without merging.

## Permissions
| Role | Scope |
|---|---|
| Storage Blob Data Contributor | `tfstate` container |
| Reader | State resource group |

Locking needs write access to the state container, so a PR run is not read-only with respect to state. Reader should move to a workload resource group once one exists.

## State storage bootstrap
The storage account is created with Azure CLI before `tofu init`, outside this configuration. The commands were run interactively and are not yet a script in this repo. To reuse this code, create your own storage, change the backend values in `main.tf`, and give your identity Storage Blob Data Contributor on the container.

## Work tracking with Azure Boards
The work was planned as one User Story with acceptance criteria and five child tasks:

1. Migrate the DEVOPS-101 repo to GitHub and protect `main`
2. Provision the Azure Storage state backend
3. Configure the GitHub connection and workload identity federation
4. Implement the PR pipeline (plan only, no apply)
5. Link PRs and commits to the Story and capture evidence

The Azure Boards GitHub app links PRs and commits to the Story through `AB#1`.

![Closed User Story with linked PR and child tasks](evidence/102-boards-story.png)

## Test results
| Test | Outcome |
|---|---|
| Badly formatted file (PR #3) | Format check failed (exit code `3`), merge blocked |
| Plan on a PR (PR #4) | Reviewer could read `1 to add, 0 to change, 0 to destroy` |
| Direct push to `main` | Rejected with `GH013` |
| Plan while the state blob was leased | `Error acquiring the state lock` |

The lock test used a manually held lease, not two competing runs.

## Evidence
### Format check blocks the merge
![Merge blocked](evidence/102-fmt-merge-blocked.png)
![Format check log](evidence/102-fmt-check-log.png)
![Required status check](evidence/102-required-check.png)

### Plan on a pull request
![Plan diff](evidence/102-pr-plan-diff.png)

### Direct push rejected
![Rejected push](evidence/102-push-rejected.png)

### State lock
![State lock error](evidence/102-state-lock.png)

### Storage and permissions
![Storage settings](evidence/102-storage-settings.png)
![Role assignments with IDs masked](evidence/102-role-assignments.png)

## Key takeaways
- A failing check doesn't block a merge until it is set as required.
- Owner doesn't by itself give access to blob data.
- Even a plan takes a lock, which needs write access to state.

## Known limitations
- The Publish Plan Output step also runs, and fails, when the plan is skipped.
- The OpenTofu install script is downloaded without verification.
- "Require branches to be up to date" is off.
- Required approvals are 0 because this is a solo lab.
