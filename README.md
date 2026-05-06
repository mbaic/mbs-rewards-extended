# MBS Customer Rewards Extended

A small but complete Microsoft Dynamics 365 Business Central sample that combines a main extension, automated tests, and demo data. It is designed to show a clear feature slice rather than a pile of disconnected AL objects.

- [Main app README](./App/README.md)
- [Test app README](./App.Test/README.md)
- [Dataset app README](./App.Dataset/README.md)

## Problem

In Business Central, it is easy to find examples of a table extension, a page extension, or a single event subscriber. It is harder to find a repository that shows how those pieces fit together into a coherent feature that can be installed, demonstrated, and tested.

This repository covers that gap with a rewards scenario:
- the **main app** adds reward points and reward tiers to customers
- the **test app** proves the feature behavior through automated AL tests
- the **dataset app** prepares a repeatable sandbox demo through the Contoso Demo Tool

## Why this matters

This repository is useful as Business Central portfolio evidence because it demonstrates:
- standard extension boundaries instead of base app modification
- event-driven behavior on top of a standard sales release process
- a realistic split between application logic, automated tests, and demo data
- a clear distinction between sample scope and production-ready design

For partners and developers, it is a practical reference for how to package a small feature so it is easier to explain, verify, and evolve.

## Architecture

The current repository is fully centered on Business Central AL. There are no Azure services, Copilot agents, MCP runtime dependencies, Dataverse, Power Platform flows, or external APIs in the demo flow itself.

### Repository roles

| App | Role | Business Central scope |
|---|---|---|
| [`App`](./App/README.md) | Main feature app | Tables, table extension, page extensions, assisted setup, reward logic, standard event subscriber, permissions |
| [`App.Test`](./App.Test/README.md) | Automated validation | Test codeunit, mock activation handler, BC test libraries, test pages |
| [`App.Dataset`](./App.Dataset/README.md) | Demo data app | Contoso demo module registration, setup/master/transactional seeding |

### Solution shape

- **Read-only pattern:** reward level and reward points are shown on the customer card.
- **Suggested-action pattern:** users can open `Reward Levels` from the customer list.
- **Write-back pattern:** released sales orders award reward points; the dataset app also writes setup, customer, and sample order data.
- **Approval-based pattern:** not part of the current scope.

```mermaid
flowchart LR
	A[Business Central user] --> B[App<br/>Assisted Setup + Reward Logic]
	B --> C[Reward tables + Customer extension]
	C --> D[Customer pages]

	E[Release Sales Document<br/>standard event] --> B

	F[App.Dataset<br/>Contoso Demo Tool module] --> C
	F --> G[Demo customers + sample orders]

	H[App.Test<br/>BC test framework] --> B
	H --> C
```

### Practical boundary notes

- The main app extends Business Central rather than replacing standard sales logic.
- The test app uses a mock activation handler as a test seam, not as a general production extensibility model.
- The dataset app is demo-oriented and writes directly into the active company.

## Demo steps

1. Publish the apps into a Business Central 28 or later sandbox.
2. Choose one of two demo paths:
   - **Manual feature path:** install `App`, run Assisted Setup, create reward levels, and release a sales order.
   - **Seeded demo path:** install `App`, `App.Dataset`, and `Contoso Coffee Demo Dataset`, then generate **MBS Customer Rewards** from the Contoso Demo Tool.
3. Open a customer card and verify reward points and reward level.
4. Open `Reward Levels` from the customer list and verify the tier setup.
5. Run the `App.Test` suite to validate the core behavior.

## What is intentionally simple

- Activation is simulated inside Business Central.
- Reward logic is fixed to one point per released sales order.
- The data model is deliberately small.
- Permissions are simplified into one demo permission set.
- The dataset app is optimized for sandbox storytelling, not production data management.
- The test app focuses on core behavior, not full platform coverage.

## Risks/limits

- This repository is a **demo and reference sample**, not a production-ready loyalty solution.
- The reward subscriber is synchronous and lightweight, with no telemetry or resilience layer.
- There is no points ledger, no tier history, and no operational monitoring.
- The dataset app creates additional demo orders if re-run, so totals drift unless the sandbox is reset.
- The repository does not yet model enterprise security, approval flows, or AppSource packaging hardening.

## Next iteration

- Add a proper setup and policy model for the main app.
- Move from a running total to a reward ledger.
- Make the dataset transactional layer idempotent or resettable.
- Expand automated coverage to include end-to-end order release behavior.
- Add telemetry, permissions hardening, and deployment guidance.

## Repository structure

- [`App/`](./App/README.md) — main Business Central extension
- [`App.Test/`](./App.Test/README.md) — automated AL tests and mock activation handler
- [`App.Dataset/`](./App.Dataset/README.md) — Contoso demo data integration

## Notes

- Minimum version: Business Central 28 or later
- Runtime: 17
- Cloud target
- Publisher shown in the apps: `MBS`

## Acknowledgements

This repository is inspired by the official Microsoft Business Central developer documentation example:
[Developing a customised item tracking code extension](https://docs.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-advanced-example)

The Microsoft guide provided the foundational scenario — activation flow, reward tiers, and the event/mock injection pattern. This repository extends that foundation with a test app, a Contoso demo dataset module, a three-app structure, and documentation intended as portfolio evidence.

## License

MIT — see [LICENSE](./LICENSE).
