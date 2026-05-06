# Setup Guide – MBS Customer Rewards Dataset

## Prerequisites

- Microsoft Dynamics 365 Business Central 28.0 or later
- **Contoso Coffee Demo Dataset** (Microsoft) installed
- **MBS Customer Rewards Extended** (MBS) installed
- **MBS Customer Rewards Dataset** (this app) installed

> The Contoso tool runs modules in dependency order. Run **Common Module** first
> (or let the tool do it automatically via the declared dependency).

---

## Steps

1. Search for **Contoso Demo Tool** in Business Central and open it.
2. Select **MBS Customer Rewards** from the module dropdown.
3. Click **Generate** to run all data layers in sequence.

The tool automatically runs: Setup → Master → Transactional.

---

## Verification Checklist

### Setup Layer – Activation & Reward Levels

- Open the **Customer List** and click **Reward Levels** action → page opens without error.
- The Reward Levels list should contain three rows:

| Level | Minimum Reward Points |
|-------|-----------------------|
| BRONZE | 1 |
| SILVER | 5 |
| GOLD | 10 |

### Master Layer – Demo Customers

Open the **Customer Card** for each demo customer and verify the reward fields:

| Customer No. | Name | Reward Points | Reward Level |
|---|---|---|---|
| DEMOC-001 | Contoso Demo – Starter | 0 | NONE |
| DEMOC-002 | Contoso Demo – Bronze | 3 | BRONZE |
| DEMOC-003 | Contoso Demo – Silver | 7 | SILVER |
| DEMOC-004 | Contoso Demo – Gold | 12 | GOLD |

### Transactional Layer – Points Awarded via Released Orders

After the transactional layer runs, two sales orders are released (+1 point each):

| Customer No. | Points Before | Points After |
|---|---|---|
| DEMOC-001 | 0 | 1 |
| DEMOC-002 | 3 | 4 |

> **Note:** DEMOC-001 moves from level `NONE` to `BRONZE` after the additional point.
> DEMOC-002 remains `BRONZE` because 4 points is still below the `SILVER` threshold of 5.

---

## Troubleshooting

| Symptom | Likely Cause | Solution |
|---------|-------------|---------|
| "Customer Rewards is not activated" when opening Reward Levels | Setup layer not run or activation record missing | Re-run Setup layer |
| Demo customers created but have no posting groups | Common Module not run first | Run Common Module, then re-run Master layer |
| Sales orders not created / transactional layer skipped | No non-blocked inventory item found | Ensure at least one active inventory item exists; run Contoso Item data first |
| Running the module twice changes customer points again | Transactional layer creates new released orders on each run | Use a clean sandbox or reset the demo company before re-running if you need predictable totals |

---

## FAQ

**Q: Can I run the dataset on a live company?**  
A: Not recommended. The dataset is designed for clean demo/sandbox environments.

**Q: What happens if DEMOC-001 already exists?**  
A: Only `Name` and `RewardPoints` are updated. The customer is not deleted or recreated.

**Q: Is the whole dataset idempotent?**  
A: Setup and master data are mostly repeatable. The transactional layer is not idempotent because it creates new orders and awards more points each time it runs.

**Q: Does the dataset depend on specific Contoso data?**  
A: It depends on Common Module having run (for posting group setup). It does not depend on
specific Contoso customer numbers.
