<!--
Report that pdlc-pr-classifier writes between
<!-- pdlc-pr-classifier:start --> and <!-- pdlc-pr-classifier:end -->
in the PR body, or as its PR comment.
-->

### Risk: <LOW / MEDIUM / HIGH>, <ready / not ready>

<One sentence: what this level means for this PR, e.g. "Ready to merge
automatically once checks pass." / "Needs a high-level review." / "Needs a
detailed review.">

**Why**

| Rule | Level | Evidence |
| --- | --- | --- |
| `<rule id>` | high | `<files, line counts, or quoted lines>` |

**Gates**

| Gate | Result |
| --- | --- |
| CI on `<short sha>` | pass / fail / pending |
| Merge conflicts | none / yes |
| Blocking review threads | 0 / n |
| auto-qa | pass / fail / not run |
| auto-pr-reviewer | no must-fix / must-fix found / not run |

<If a PDLC task:> Spec: <link to implementation spec>, task `<T01>` (AFK/HITL).

_Classified at `<short sha>` by pdlc-pr-classifier; a new push makes this stale._
