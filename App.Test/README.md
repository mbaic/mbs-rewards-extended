# Customer Rewards Extended Test

An automated Business Central test app for the Customer Rewards demo. It validates the activation flow, reward level logic, page behavior, and install setup without calling a real external activation service.

## Problem

In Business Central, small demo extensions are easy to understand but easy to break. Without automated tests, changes to setup flow, event subscribers, or page extensions can quietly regress core behavior.

This app exists to prove that the main extension still behaves as expected when:
- activation records are missing, valid, or expired
- activation input is invalid
- reward thresholds change
- the wizard and customer pages are opened through standard BC test pages

## Why this matters

From a Business Central architecture perspective, the test app shows that the demo is more than UI scaffolding. It demonstrates:
- isolated testing of business logic
- page testing with `TestPage`
- controlled substitution of the activation handler
- verification of install-time setup and validation rules

That makes the repository more credible as a reference implementation and safer to extend.

## Architecture

The test app stays inside the Business Central test framework. No Azure services or external systems are required.

### Test design

- **Main dependency**
    - `Customer Rewards Extended`
- **Microsoft test dependencies**
    - `Library Assert`
    - `Any`
    - `System Application Test Library`
    - `Tests-TestLibraries`
    - `Test Runner`
    - `Library Variable Storage`
- **Key objects**
    - `MBS Mock Rewards Mgt.` (`src/Mocks/`) acts as a test double for activation handling.
    - `MBS Customer Rewards Tests` (`tests/`) contains the automated scenarios.

## Repository structure

- `src/Mocks/` — mock codeunit for controlling activation behavior in tests (`MBS.RewardsExtended.Test`)
- `tests/` — automated test scenarios (`MBS.RewardsExtended.Test`)

### Test seam

- The main app exposes internals to this app through `internalsVisibleTo`.
- The mock codeunit uses `EventSubscriberInstance = Manual` and is bound during test setup.
- The setup table is switched to the mock handler, so tests can control activation success or failure without leaving Business Central.

### Coverage focus

- **Read-only checks:** reward level and reward points visibility on the customer card
- **Suggested-action checks:** `Reward Levels` action visibility on the customer list
- **Write-back checks:** activation records and reward level data created or validated by the tested logic
- **Approval-based checks:** not relevant for this app

```mermaid
flowchart LR
        A[BC Test Runner] --> B[MBS Customer Rewards Tests]
        B --> C[TestPage objects<br/>Wizard, Customer Card, Customer List]
        B --> D[MBS Mock Rewards Ext. Mgt.]
        D --> E[MBS Customer Rewards Setup]
        B --> F[Main app codeunits, tables, and pages]
```

## Demo steps

1. Publish the main app and the required Microsoft test apps into a Business Central 28 or later sandbox.
2. Publish and install `Customer Rewards Extended Test`.
3. Run codeunit `MBS Customer Rewards Tests` through the standard Business Central test runner.
4. Verify passing scenarios for:
     - activation state validation
     - wizard input validation
     - reward level calculation
     - duplicate minimum point validation
     - customer card and customer list behavior
     - reward level page access
     - install setup initialization

![Test results — all scenarios passing in the BC test runner](.assets/TestResults.png)

## What is intentionally simple

- Test coverage is concentrated in a single test codeunit.
- The mock seam focuses only on activation behavior.
- The app uses sandbox write-back to test real BC object behavior.
- There are no performance, load, or upgrade tests in the current scope.
- The dataset app is not exercised here.

## Risks/limits

- This app requires Microsoft test libraries to be available in the target environment.
- It does not validate a real HTTP activation service.
- It does not cover concurrency, telemetry, or performance behavior.
- It does not yet prove that released sales orders award points end to end.
- Test data is created inside the sandbox company used by the runner.

## Next iteration

- Add explicit tests for reward point increases after releasing sales orders.
- Add dataset integration coverage.
- Add permission and security boundary tests.
- Add upgrade and reinstallation scenarios.
- Hook the test app into automated CI validation.

## Repository structure

- `src/Mocks/MockRewardsMgt.Codeunit.al` — activation test double
- `tests/CustomerRewardsTest.Codeunit.al` — automated test scenarios

## Notes

- Minimum version: Business Central 28 or later, runtime 17, cloud
- `TestPermissions = Disabled` keeps the focus on behavior, not permission simulation
- The mock handler is a test seam, not a production extensibility model