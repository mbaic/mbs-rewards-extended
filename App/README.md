# Customer Rewards Extended

A Business Central per-tenant extension that demonstrates a compact end-to-end rewards scenario: activate the feature, define reward tiers, award points from released sales orders, and surface the result on customer pages.

## Problem

In Business Central, it is common to extend standard sales processes with customer-specific loyalty logic. The gap this sample addresses is simple but real: the base application does not track reward points or reward tiers, and many demos show isolated AL objects rather than a full feature slice.

This app shows how to:
- extend the standard `Customer` experience without changing the base application
- guide setup through Assisted Setup
- gate feature usage until activation exists
- react to a standard Business Central event when a sales order is released

## Why this matters

From a Business Central solution architecture perspective, this app is a useful small-scale reference for:
- table and page extension boundaries
- guided setup via `Guided Experience`
- event-driven write-back from a standard release process
- separation of UI, setup state, and business logic
- documenting what is demo scope versus what would need production hardening

## Architecture

The full flow stays inside Business Central. There are no Azure, Power Platform, Copilot, Teams, Dataverse, or external API dependencies in the current demo implementation.

### AL object model

Objects are grouped into functional namespaces matching their folder location under `src/`.

- **Activation** (`MBS.RewardsExtended.Activation`)
    - `MBS Activation Code Info` stores the activation code and its validity period.
- **Setup** (`MBS.RewardsExtended.Setup`)
    - `MBS Customer Rewards Setup` stores which codeunit handles activation events.
- **RewardLevels** (`MBS.RewardsExtended.RewardLevels`)
    - `MBS Reward Level` stores reward tiers and minimum reward points.
    - `MBS Rewards Level List` maintains reward tiers and blocks access when not activated.
- **Customer** (`MBS.RewardsExtended.Customer`)
    - `MBS Customer Rewards TableExt` adds `MBS Reward Points` to `Customer`.
    - `MBS Customer Card Rewards Ext` shows read-only reward level and reward points on the customer card.
    - `MBS Customer List Rewards Ext` adds a `Reward Levels` action on the customer list.
- **Management** (`MBS.RewardsExtended.Management`)
    - `MBS Customer Rewards Mgt.` centralizes activation checks, reward level lookup, navigation helpers, and the sales release subscriber.
- **Wizard** (`MBS.RewardsExtended.Wizard`)
    - `MBS Customer Rewards Wizard` collects terms acceptance and activation input, then marks the assisted setup as complete.
- **Install** (`MBS.RewardsExtended.Install`)
    - `MBS Customer Rewards Install` initializes the setup record on install.
    - `MBS Rewards Assisted Setup` registers the wizard in the Assisted Setup list.
- **Permissions** (`MBS.RewardsExtended`)
    - `MBS All Users` grants access to the demo objects.

### Runtime flow

- **Read-only pattern:** reward level and reward points are displayed on the customer card.
- **Suggested-action pattern:** the customer list exposes a `Reward Levels` action.
- **Write-back pattern:** the subscriber on `Release Sales Document`.`OnAfterReleaseSalesDoc` increments `Customer."MBS Reward Points"` by 1.
- **Approval-based pattern:** not implemented in this sample.

```mermaid
flowchart LR
        A[Business Central user] --> B[Assisted Setup<br/>MBS Customer Rewards Wizard]
        B --> C[MBS Activation Code Info]
        B --> D[MBS Reward Level]

        E[Release Sales Document<br/>standard codeunit] --> F[OnAfterReleaseSalesDoc subscriber<br/>MBS Customer Rewards Mgt.]
        F --> G[Customer.MBS Reward Points]
        G --> H[Customer Card extension<br/>Reward Level + Reward Points]

        I[Customer List extension<br/>Reward Levels action] --> J[Reward Levels page]
        J --> D
```

### Extension boundary

- The solution extends standard Business Central objects instead of replacing them.
- Reward awarding is attached to a standard release event, so the base sales process remains the publisher.
- The activation response is simulated in AL and exposed through an integration event, mainly so the test app can substitute the default handler.

## Demo steps

1. Publish and install the app in a Business Central 28 or later sandbox.
2. Open **Assisted Setup** and run **Set up Customer Rewards**.
3. Accept the terms and enter any 14-character activation code.
4. Finish the wizard and create reward levels, for example:
     - `BRONZE` = 1
     - `SILVER` = 5
     - `GOLD` = 10
5. Open a customer, release a sales order for that customer, and reopen the customer card.
6. Verify that:
     - reward points increase by 1
     - reward level is calculated from the current point balance
     - the `Reward Levels` page cannot be opened before activation

> **Visual reference:** See [Demo Walkthrough Screenshots](.assets/demo-walkthrough.md) for a screenshot at each stage of the wizard and the customer card result after a sales order is released. Useful for confirming the UI looks as expected or for preparing a live demo without running the steps in advance.

## What is intentionally simple

- The activation response is simulated inside the extension.
- Any 14-character code is accepted in the sample flow.
- Reward logic is fixed at **1 point per released sales order**.
- Reward levels are simple threshold records, not a rules engine.
- The UI is limited to Assisted Setup, a list page, and customer page extensions.
- The permission model is a single demo permission set.

## Risks/limits

- This is **not** a production-ready loyalty implementation.
- The subscriber runs synchronously in the release flow.
- There is no tier history, points ledger, or audit trail.
- There is no renewal process, approval flow, or admin setup page beyond the wizard.
- The demo does not include telemetry, monitoring, or external service resilience.
- Security and permissions are simplified for clarity, not hardened for AppSource or enterprise rollout.

## Next iteration

- Replace the simulated activation with a real integration boundary and explicit error handling.
- Add a setup page for policies, thresholds, and handler selection.
- Store point movements in a ledger instead of only a running total.
- Separate admin and end-user permissions.
- Add telemetry and operational diagnostics around activation and reward awarding.
- Support richer earning rules such as amount-based or campaign-based accrual.

## Repository structure

Files are organized by functional domain rather than object type. Each folder maps to an AL namespace.

- `src/Activation/` — activation code data model (`MBS.RewardsExtended.Activation`)
- `src/Setup/` — management setup singleton (`MBS.RewardsExtended.Setup`)
- `src/RewardLevels/` — reward tier table and maintenance list page (`MBS.RewardsExtended.RewardLevels`)
- `src/Customer/` — customer table extension and customer page extensions (`MBS.RewardsExtended.Customer`)
- `src/Management/` — core business logic codeunit (`MBS.RewardsExtended.Management`)
- `src/Wizard/` — assisted setup wizard page (`MBS.RewardsExtended.Wizard`)
- `src/Install/` — install codeunit and assisted setup registration (`MBS.RewardsExtended.Install`)
- `src/Permissions/` — demo permission set (`MBS.RewardsExtended`)

> Legacy type-based folders (`src/Tables/`, `src/Pages/`, etc.) remain in the repository with their content commented out. They can be removed once the new structure is confirmed stable.

## Notes

- Minimum version: Business Central 28 or later, runtime 17, cloud
- App type: Per-tenant extension
- Test and dataset apps are documented separately in sibling folders