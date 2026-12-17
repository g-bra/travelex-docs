<!-- markdownlint-disable MD013 MD033 MD041 -->

## Why

<!-- 1 to 3 sentences: the problem, not the diff. -->

Plane: ABC-123

## How to verify

| Scenario | Evidence (named test, or command run) | Result |
| -------- | ------------------------------------- | ------ |
|          |                                       |        |

<!-- One row per acceptance scenario of the issue, with at least one where something goes wrong. Say where it ran (local, CI, dev). "Tests pass" is not evidence. -->

## After merge

<!-- "Revert." is enough for ordinary code and docs. When this PR touches config, migrations, realms, values, charts or secrets: the environment, the ordered steps, who runs each, and the preflight result on the final base. -->

Revert.

<details>
<summary>Context</summary>

<!-- Optional: reviewer focus (1 to 3 files), validated in dev by (person, environment, date), baseline numbers, companion PRs. -->

</details>

<!--
Standard: https://github.com/g-bra/g-devs/wiki/process-pull-requests
- Open as draft until the table is filled; do not write "DO NOT MERGE".
- Waiting on another PR or a deploy: the `blocked-by` or `awaiting-deploy` label.
- No secrets or real customer data anywhere in this PR.
-->
