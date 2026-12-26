# Order-to-delivery process map

Average days per stage for delivered orders, comparing on-time and late orders.

```mermaid
flowchart LR
  A[Customer places order] -->|Approval: 0.4 days on time, 0.5 late| B[Payment approved]
  B -->|Seller handling: 2.6 days on time, 5.5 late| C[Carrier receives package]
  C -->|Transit: 8.0 days on time, 27.9 late| D[Customer receives order]
  D --> E{After the estimated day?}
  E -->|No| F[On time: 4.29 avg stars]
  E -->|Yes| G[Late: 2.27 avg stars]
```

**Bottleneck:** The biggest delay happens during transit. Late orders spend 27.9 days there on average, while on-time orders spend 8.0 days. That is about 3.5 times as long.

**Suggested change:** The operations manager should review carrier performance on routes to Alagoas (AL) and Rio de Janeiro (RJ). Alagoas has the highest late rate (21.4%, compared with 6.8% overall), and Rio de Janeiro has 1,495 late orders, 23% of the total.