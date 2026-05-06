# MBS Customer Rewards Dataset

A Business Central dataset app that plugs into the Contoso Demo Tool and prepares a repeatable sandbox demo for the Customer Rewards extension.

## Problem

In Business Central demos, the feature story often gets lost in setup work. If reward levels, customers, and sales orders have to be created by hand every time, the demo becomes slow and inconsistent.

This app solves that by seeding the main extension with:
- an activation record
- three reward levels
- four demo customers across different reward tiers
- sample released sales orders to show point accrual in action

## Why this matters

From a Business Central solution architecture perspective, the dataset app makes the repository easier to evaluate and demonstrate:
- workshops start from a known state
- the demo is easier to repeat across sandboxes
- the main app can be shown with realistic customer and transaction data
- setup, master, and transactional data are clearly separated

## Architecture

The dataset stays inside Business Central and depends on the Contoso demo data framework plus the main rewards app.

### AL object model

All objects share the `MBS.RewardsExtended.Dataset` namespace.

- **Enum extension**
    - `MBS Rewards Demo Module` (`src/RewardsDemoModule.EnumExt.al`) registers `MBS Customer Rewards` in the `Contoso Demo Data Module` enum.
- **Module codeunit**
    - `MBS Rewards Demo Data Module` (`src/RewardsDemoDataModule.Codeunit.al`) implements the Contoso demo data interface and orchestrates the data layers.
- **Helper codeunit**
    - `MBS Rewards Demo Data Helper` (`src/RewardsDemoDataHelper.Codeunit.al`) performs the actual writes to the main app tables, `Customer`, and `Sales Header` / `Sales Line`.

## Repository structure

- `src/` — all dataset objects in a single folder (`MBS.RewardsExtended.Dataset`)

### Data flow

- **Setup layer:** seeds activation and reward levels.
- **Master layer:** creates or updates four demo customers.
- **Transactional layer:** creates and releases sample sales orders so the main app subscriber awards points.

### Boundary and behavior

- **Read-only pattern:** not the focus of this app.
- **Suggested-action pattern:** the module is exposed through the standard Contoso Demo Tool.
- **Write-back pattern:** this app writes directly into the current company and creates released orders.
- **Approval-based pattern:** not implemented.

```mermaid
flowchart LR
        A[Contoso Demo Tool] --> B[MBS Rewards Demo Data Module]
        B --> C[Setup layer]
        B --> D[Master layer]
        B --> E[Transactional layer]

        C --> F[Activation Code Info + Reward Level]
        D --> G[Demo Customers]
        E --> H[Sample Sales Orders]
        H --> I[Main app subscriber awards points]
```

## Demo steps

1. Install these apps into a Business Central 28 or later sandbox:
     - `Customer Rewards Extended`
     - `Contoso Coffee Demo Dataset`
     - `Customer Rewards Dataset`
2. Ensure the standard **Common Module** has run, either directly or through the Contoso dependency chain.
3. Ensure the company has at least one non-blocked inventory item for the transactional layer.
4. Open **Contoso Demo Tool** and select **MBS Customer Rewards**.
5. Click **Generate**.
6. Verify the result:
     - reward levels exist: `BRONZE` = 1, `SILVER` = 5, `GOLD` = 10
     - demo customers exist: `DEMOC-001` to `DEMOC-004`
     - after the transactional layer, `DEMOC-001` moves from `0` to `1` point and becomes `BRONZE`
     - after the transactional layer, `DEMOC-002` moves from `3` to `4` points and remains `BRONZE`

![Generate demo data — Contoso Demo Tool after running MBS Customer Rewards](.assets/GenerateDemoData.png)

## What is intentionally simple

- Activation goes through the standard `ActivateCustomerRewards()` flow with a fixed demo code rather than requiring the user to run the wizard.
- Customer numbers, names, reward points, and activation code are fixed.
- The first available non-blocked inventory item is used for sample orders.
- There is no configuration page for choosing what to seed.
- Setup and master data are predictable; transactional data is intentionally small.

## Risks/limits

- This dataset is for sandbox and demo use, not for a live company.
- It depends on the Contoso demo framework and a usable item setup.
- Re-running the transactional layer creates additional sales orders and awards more points again.
- There is no cleanup or reset routine for previously created demo orders.
- Activation is wired through the standard flow, so it picks up the 1-year expiry from the real subscriber rather than a longer demo-specific value.

## Next iteration

- Make the transactional layer idempotent or add a reset routine.
- Add a configuration page for selective seeding.
- Let the user choose the sample item instead of using the first available one.
- Add automated tests for the dataset flow.
- Add richer verification output after generation.

## Repository structure

- `src/RewardsDemoModule.EnumExt.al` - registers the module in the Contoso demo framework
- `src/RewardsDemoDataModule.Codeunit.al` - orchestrates setup, master, and transactional layers
- `src/RewardsDemoDataHelper.Codeunit.al` - creates demo records and sample orders
- `SETUP-GUIDE.md` - longer sandbox walkthrough and troubleshooting

## Notes

- Minimum version: Business Central 28 or later, runtime 17, cloud
- Dependencies: `Customer Rewards Extended` and `Contoso Coffee Demo Dataset`
- For reproducible totals, run the module in a clean sandbox company or reset demo data before re-running the transactional layer