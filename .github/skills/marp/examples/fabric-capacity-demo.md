---
marp: true
theme: fabric
paginate: true
_paginate: false
---

<!-- _class: lead -->

# Fabric Capacity Mechanics
## Understanding Bursting, Smoothing & Throttling
Your Name — Organization

<!-- Speaker notes go in HTML comments like this -->

---

<!-- _class: divider -->

# What is a Capacity Unit?

---

# The CU Model

Fabric bills in **Capacity Units (CUs)** — a universal compute currency

- Every Fabric workload consumes CUs
- Evaluated per **30-second window**
- Two smoothing tiers: **interactive** (5–60 min) and **background** (24h)

> CUs are not SKU-specific. An F64 gives you 64 CUs/second — that's it.

---

# Bursting ≠ Performance Tier

Bursting is **borrowing from the future** — a shock absorber, not free compute

| Aspect | Reality |
|--------|---------|
| What it is | Temporary overdraft on your CU balance |
| What it costs | Repaid in future evaluation windows |
| When it helps | Spiky, unpredictable workloads |
| When it hurts | Sustained overuse → throttling debt |

---

# Three Throttling Thresholds

Progressive enforcement — not a cliff

1. **Smoothed usage > 10 min carry forward** → interactive delay begins
2. **Smoothed usage > 60 min carry forward** → background operations delayed
3. **Sustained overuse** → rejection of new operations

> Target: ~80% sustained utilization leaves headroom for bursts

---

<!-- _class: divider -->

# Scaling Strategies

---

# Four Options

| Strategy | When to use |
|----------|-------------|
| **Optimize** | Bad actors, inefficient queries, unnecessary refreshes |
| **Scale up** | Genuine sustained demand exceeds capacity |
| **Scale out** | Workload isolation needed (dev/prod, noisy neighbor) |
| **Isolate** | Regulatory, security, or blast radius concerns |

**Always optimize first.** Scaling without optimization locks in waste.

---

# The Isolation Sub-Patterns

Three flavors for different scenarios:

### Tryout
Temporary capacity for experimentation — **auto-expire** after evaluation

### Timeout
Move a bad actor to its own capacity — **containment**, not punishment

### Rescue
Emergency capacity during incidents — **pre-provisioned**, break-glass access

---

<!-- _class: invert -->

# Key Takeaway

Capacity management is **behavioral**, not just architectural.

The same F64 performs completely differently depending on
**what runs on it** and **when**.

> Monitor → Understand → Optimize → Scale (in that order)

---

<!-- _class: lead -->

# Questions?

Your Name
@yourhandle
