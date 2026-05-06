# Demo Walkthrough Screenshots

Visual reference for the demo steps described in [`../README.md`](../README.md). The screenshots follow the same sequence as the numbered steps there.

---

## Step 1 — Assisted Setup

**Assisted Setup list** — the `Set up Customer Rewards` entry is available before the wizard runs.

![Assisted Setup list](Step1-AssistedSetup.png)

**Wizard — page 1** — welcome and terms acceptance.

![Wizard page 1](Step1a-AssistedSetup.png)

**Wizard — page 2** — activation code input field.

![Wizard page 2](Step1b-AssistedSetup.png)

**Wizard — page 3** — activation in progress.

![Wizard page 3](Step1c-AssistedSetup.png)

**Wizard — page 4** — activation confirmed, reward levels prompt.

![Wizard page 4](Step1d-AssistedSetup.png)

**Wizard — page 5** — setup complete.

![Wizard page 5](Step1e-AssistedSetup.png)

---

## Step 2 — Reward tier assigned to a customer

**Customer card — before any sales orders are released.** Reward level and reward points fields are visible but empty.

![Customer card — no reward level](Step2a-CustomerCard-None.png)

**Sales order released** — the `OnAfterReleaseSalesDoc` subscriber runs and increments the customer's reward points by 1.

![Sales order released](Step2b-SalesOrder-Released.png)

**Customer card — Bronze tier assigned** — reward points increased and the reward level is recalculated from the current balance.

![Customer card — Bronze reward level](Step2c-CustomerCard-Bronze.png)
