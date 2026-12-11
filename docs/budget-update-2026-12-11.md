# Professor's updated budgets — 11 December 2026

Source: lecturer's Microsoft Teams announcement, verified against upstream `sham100768/cloud-computing-srh/project/shippers.md`.

## Keep the two stages separate

| | Existing SHP01 platform (V1) | 25-shipper evolution redesign (V2) |
|---|---|---|
| Alpine cost target | **USD 40/month** (was USD 20) | **USD 15/shipper/month**, averaged across 25 |
| Entire platform | USD 40/month (standalone) | **USD 375/month** across 25 shippers |
| Alpine freshness | **15 minutes** | **60 minutes** |
| Lane reliability | **55%** per ocean lane | **55%** per ocean lane |
| Transport | Ocean (four assigned lanes) | Shared all-shipper platform, plus Alpine rail CSV ingestion |
| Monthly operating cost estimate | Legacy GKE + Dataflow **USD 348.75 subtotal**; newer low-cost plan is **USD 16.30 hypothetical envelope** | **USD 275 hypothetical allocation**, leaving USD 100 planned headroom |

The lecturer explicitly said an already-fitting design **does not need to be changed** just because the budget increased. The previous five-minute serverless V1 candidate can remain. Price, throughput, freshness and actual billing still need validation; published budget changes do not mean Google Cloud's configured budget was changed.

## Updated V1 comparison

- Old legacy subtotal: USD 348.75/month, excluding other services.
- Revised V1 maximum: USD 40/month.
- Legacy subtotal above current budget: **USD 308.75/month** (8.72× the cap).
- Proposed serverless spending **allocation**: USD 16.30/month.
- **Hypothetical headroom** under new V1 cap: **USD 23.70/month**.
- This is not a guaranteed USD 16.30 bill; monitor all production resources and exclude promotional credits when comparing.

## Updated V2 comparison

- Shared 25-shipper cap: **USD 375/month**.
- Target average per shipper: **USD 15/month**.
- Earlier preliminary allocations: **USD 275 total / USD 11 per shipper**.
- Hypothetical buffer: **USD 100 total / USD 4 per shipper**.
- These costs remain unverified. Shared fixed costs must be counted once, not multiplied by 25.

## What must be changed in Google Cloud (not done by this Git commit)

In the Session 10 Terraform module `sessions/10-production-readiness-and-project-lab/starter`, budget resources read `monthly_budget` from local `terraform.tfvars`.

1. In Cloud Shell, confirm billing account currency and the existing applied monthly budget under **Billing > Budgets & alerts**. The project limit is in the billing account's currency, which may be EUR rather than USD.
2. Update the local *untracked* `terraform.tfvars` variable `monthly_budget` to an appropriate **billing-currency** amount corresponding to USD 40 **only after checking the FX and budget intent**. Don't blindly enter 40 if the billing account is in EUR.
3. Run `terraform plan` in the Session 10 folder and review the budget-only diff. Do not apply a plan containing unexpected resources or destructive actions.
4. Following review, deploy the revised budget and verify notifications (50%, 90%, forecast 100%). Budget alerts warn but **do not enforce a hard limit**.
5. The existing Session 10 air backlog alert does **not** verify the Alpine ocean freshness target. Add ocean-specific alerting during acceptance tests.
6. Don't overwrite the V2 shared USD 375 estimate or treat USD 40 as the per-tenant V2 allowance.

## Completed by this Git change

- Copied the professor's revised seven-shipper budget table into the fork's `project/shippers.md` from upstream.
- Updated the individual Alpine project's V1 budget references across report, architecture, metrics, and ADRs.
- Clarified V2 shared cost and relaxed freshness targets.
- Preserved historical expenditure and the original architecture's cost estimate for comparison.

**Not completed:** cloud deployment, cloud billing-budget update, cost validation, ocean freshness measurement, and actual improvement of two underperforming lanes.
