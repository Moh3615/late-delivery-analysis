# Business Requirements: Late Delivery Analysis

*Portfolio scenario: the stakeholders are hypothetical; the data is real, public and anonymized.*

## 1. Business problem
Late deliveries frustrate customers because they do not receive their orders on time. In this dataset, 6,534 of 96,470 delivered orders (6.8%) arrived late. Those orders averaged 2.27 review stars, compared with 4.29 for on-time orders.

Late deliveries can also hurt the company in the long term. New customers may check reviews before they buy, so low scores could discourage them from ordering.

## 2. Objectives
1. Measure how often orders arrive late, and where.
2. Find the stage of the process that causes the most delay.
3. Measure the relationship between late delivery and review scores.

## 3. Stakeholders
| Stakeholder | Decision they need to make |
|---|---|
| Operations manager | Which delivery stage to fix first |
| Seller support lead | Which sellers with high late rates to contact first, and what help they need |
| Customer experience lead | When to contact customers whose orders are late, and what to offer them |

## 4. Scope
- **In:** delivered orders with a recorded delivery date.
- **Out:** cancelled and undelivered orders, delivery cost, and individual carrier performance (the data does not name the carriers).

## 5. KPI definitions
| KPI | Definition |
|---|---|
| Late rate | Orders delivered after the estimated day / all delivered orders |
| Delivery time | Days from purchase to delivery |
| Seller handling time | Days from payment approval to carrier handoff |
| Transit time | Days from carrier handoff to delivery |
| On-time rate | Orders delivered on or before the estimated day / all delivered orders |
| Average review score | Average of the review scores (1 to 5) for delivered orders with a review |

## 6. User stories
**Story 1:** As an operations manager, I want to see the late rate by state so that I can prioritize carrier reviews.
- *Acceptance criteria:* the dashboard shows the 10 states with the highest late rates (at least 100 orders), with the order count in the tooltip, and can be filtered by year.

**Story 2:** As a seller support lead, I want to see which sellers have the highest late rates so that I can decide who to contact first.
- *Acceptance criteria:* the dashboard ranks the 10 sellers with the highest late rates, includes only sellers with at least 50 orders, and shows the order count in the tooltip.

**Story 3:** As a customer experience lead, I want to see how review scores change as orders get later so that I can decide when to contact customers.
- *Acceptance criteria:* the notebook shows the average review score for early, on-the-day, 1-3, 4-7 and 8+ days late orders.

**Story 4:** As an operations manager, I want to see the late rate by month so that I can prepare for difficult periods.
- *Acceptance criteria:* the dashboard shows the late rate for each month from January 2017 to August 2018 and leaves out incomplete months.

## 7. Data quality findings
Source: `sql/02_quality_checks.sql`.

| Issue | Rows | How it was handled |
|---|---|---|
| Orders without a "delivered" status | 2,963 orders | Left out of the analysis |
| Delivered orders with no delivery date | 8 orders | Left out, because lateness cannot be measured |
| Incomplete months (2016, and September to October 2018) | 6 months | Left out of the dashboard, which covers January 2017 to August 2018 |
| Carrier received the order before payment approval | 1,359 orders | Kept; the bottleneck result is the same without them |
| Customer received the order before the carrier did | 23 orders | Kept; the bottleneck result is the same without them |
| Orders with more than one review | 547 orders | Review scores averaged, so each order counts once |
| Products with no category | 610 products | Shown as "unknown" |
| Products whose category has no English name | 13 products | The Portuguese name is kept |

## 8. Assumptions and limits
- The data covers one Brazilian marketplace and may not represent others.
- The results show relationships, not causes. Other problems, such as damaged products, could also lower review scores.
- "Late" depends on the estimated date, so a change in how dates are estimated would change the late rate.
- 646 delivered orders have no review and are left out of the review analysis.
- The minimums of 50 orders per seller and 100 per state or category are judgment calls, chosen to avoid rates based on very few orders.
