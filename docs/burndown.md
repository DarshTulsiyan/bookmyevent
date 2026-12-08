# Product and sprint burnup records

## Chart notes

The charts show cumulative integrated story points using the final 60-point backlog: 30 points per sprint. Each story is counted once, on its milestone PR merge date. Release acceptance is tracked separately in [increments.md](increments.md).

Reporting periods are 24 October–2 November for Sprint 1 and 3 November–3 December for Sprint 2. They group integrations; actual sprint dates are pending. The charts use Monday–Friday observations, with weekend merges carried into the next weekday. The scope is held constant at the final estimates, so these charts do not show historical scope changes.

## Product burnup — final scope 60 points

```mermaid
xychart-beta
    title "Product integration burnup"
    x-axis ["10-26", "10-27", "10-28", "10-29", "10-30", "11-02", "11-03", "11-04", "11-05", "11-06", "11-09", "11-10", "11-11", "11-12", "11-13", "11-16", "11-17", "11-18", "11-19", "11-20", "11-23", "11-24", "11-25", "11-26", "11-27", "11-30", "12-01", "12-02", "12-03"]
    y-axis "Integrated story points" 0 --> 60
    line [0, 0, 5, 5, 10, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 34, 34, 34, 34, 34, 34, 34, 34, 37, 37, 49, 52, 55, 60]
```

## Sprint 1 burnup — final scope 30 points

```mermaid
xychart-beta
    title "Sprint 1 integration burnup"
    x-axis ["10-26", "10-27", "10-28", "10-29", "10-30", "11-02"]
    y-axis "Integrated story points" 0 --> 30
    line [0, 0, 5, 5, 10, 30]
```

## Sprint 2 burnup — final scope 30 points

```mermaid
xychart-beta
    title "Sprint 2 integration burnup"
    x-axis ["11-03", "11-04", "11-05", "11-06", "11-09", "11-10", "11-11", "11-12", "11-13", "11-16", "11-17", "11-18", "11-19", "11-20", "11-23", "11-24", "11-25", "11-26", "11-27", "11-30", "12-01", "12-02", "12-03"]
    y-axis "Integrated story points" 0 --> 30
    line [0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 7, 7, 19, 22, 25, 30]
```

## Source milestones

Each row identifies the feature integration used in the charts.

| Story | Points | Merge date | PR | Commit |
|---|---:|---|---|---|
| US-01 | 5 | 2026-10-28 | [#4](https://github.com/DarshTulsiyan/bookmyevent/pull/4) | [804c2c6](https://github.com/DarshTulsiyan/bookmyevent/commit/804c2c6) |
| US-02 | 5 | 2026-10-30 | [#5](https://github.com/DarshTulsiyan/bookmyevent/pull/5) | [1804245](https://github.com/DarshTulsiyan/bookmyevent/commit/1804245) |
| US-03 | 5 | 2026-10-31 | [#7](https://github.com/DarshTulsiyan/bookmyevent/pull/7) | [620d598](https://github.com/DarshTulsiyan/bookmyevent/commit/620d598) |
| US-10 | 3 | 2026-10-31 | [#9](https://github.com/DarshTulsiyan/bookmyevent/pull/9) | [22024e0](https://github.com/DarshTulsiyan/bookmyevent/commit/22024e0) |
| US-05 | 5 | 2026-10-31 | [#12](https://github.com/DarshTulsiyan/bookmyevent/pull/12) | [773dd61](https://github.com/DarshTulsiyan/bookmyevent/commit/773dd61) |
| US-07 | 3 | 2026-11-01 | [#13](https://github.com/DarshTulsiyan/bookmyevent/pull/13) | [b2bc309](https://github.com/DarshTulsiyan/bookmyevent/commit/b2bc309) |
| US-08 | 2 | 2026-11-01 | [#14](https://github.com/DarshTulsiyan/bookmyevent/pull/14) | [a4b407f](https://github.com/DarshTulsiyan/bookmyevent/commit/a4b407f) |
| US-04 | 2 | 2026-11-02 | [#15](https://github.com/DarshTulsiyan/bookmyevent/pull/15) | [29658ef](https://github.com/DarshTulsiyan/bookmyevent/commit/29658ef) |
| US-12 | 2 | 2026-11-15 | [#38](https://github.com/DarshTulsiyan/bookmyevent/pull/38) | [656afcf](https://github.com/DarshTulsiyan/bookmyevent/commit/656afcf) |
| US-16 | 2 | 2026-11-15 | [#40](https://github.com/DarshTulsiyan/bookmyevent/pull/40) | [c048918](https://github.com/DarshTulsiyan/bookmyevent/commit/c048918) |
| US-18 | 3 | 2026-11-26 | [#50](https://github.com/DarshTulsiyan/bookmyevent/pull/50) | [fa5d06c](https://github.com/DarshTulsiyan/bookmyevent/commit/fa5d06c) |
| US-14 | 2 | 2026-11-29 | [#58](https://github.com/DarshTulsiyan/bookmyevent/pull/58) | [ab7f8a2](https://github.com/DarshTulsiyan/bookmyevent/commit/ab7f8a2) |
| US-15 | 3 | 2026-11-29 | [#59](https://github.com/DarshTulsiyan/bookmyevent/pull/59) | [9c74b37](https://github.com/DarshTulsiyan/bookmyevent/commit/9c74b37) |
| US-20 | 3 | 2026-11-29 | [#51](https://github.com/DarshTulsiyan/bookmyevent/pull/51) | [b98c610](https://github.com/DarshTulsiyan/bookmyevent/commit/b98c610) |
| US-19 | 2 | 2026-11-29 | [#52](https://github.com/DarshTulsiyan/bookmyevent/pull/52) | [a8a0730](https://github.com/DarshTulsiyan/bookmyevent/commit/a8a0730) |
| US-17 | 2 | 2026-11-30 | [#63](https://github.com/DarshTulsiyan/bookmyevent/pull/63) | [2281c64](https://github.com/DarshTulsiyan/bookmyevent/commit/2281c64) |
| US-09 | 3 | 2026-12-01 | [#65](https://github.com/DarshTulsiyan/bookmyevent/pull/65) | [82df568](https://github.com/DarshTulsiyan/bookmyevent/commit/82df568) |
| US-06 | 3 | 2026-12-02 | [#62](https://github.com/DarshTulsiyan/bookmyevent/pull/62) | [fc698ae](https://github.com/DarshTulsiyan/bookmyevent/commit/fc698ae) |
| US-11 | 2 | 2026-12-03 | [#67](https://github.com/DarshTulsiyan/bookmyevent/pull/67) | [e55648c](https://github.com/DarshTulsiyan/bookmyevent/commit/e55648c) |
| US-13 | 3 | 2026-12-03 | [#67](https://github.com/DarshTulsiyan/bookmyevent/pull/67) | [e55648c](https://github.com/DarshTulsiyan/bookmyevent/commit/e55648c) |

## Weekly integration notes

| Week | Integration evidence | Burnup interpretation |
|---|---|---|
| 24–30 October | PRs #4 and #5; account, event, and initial admin work | Authentication and event primitives moved the baseline into the first increment. |
| 31 October–6 November | PRs #7, #9, #12, #13, #14, #15 | Tiers, booking, approval, sold-out behavior, and public browsing completed the 30-point Sprint 1 integration scope. |
| 7–13 November | Sudo role and Render/deployment commits | Operational work advanced Sprint 2 but did not add burnup points until story integrations. |
| 14–20 November | PRs #38 and #40; proof upload and interface work | Venue proof and interface scope integrated; access-request workflow began. |
| 21–27 November | Pricing, recommendations, admin review, and test updates | Scope preparation and implementation preceded PR integration milestones. |
| 28 November–4 December | PRs #58, #59, #62, #63, #65, and #67 | Pricing, payment, cancellation, sales, QR, and waitlist work brought the recorded scope to 60 points. |
| 5–7 December | User-story and sprint-review documentation updates; PR #75 | Documentation closeout changed records, not story-point integration. |

The daily data records feature integration, not a claim that every implementation
commit was merged on that day. It uses the final story estimates and a fixed
60-point baseline. It therefore cannot show the historical state of estimates
before story scope changed.

### Point accounting and interpretation

- Sprint 1 has eight stories totaling 30 points.
- Sprint 2 has twelve stories totaling 30 points.
- The product total is 60 points across 20 stories.
- A story appears once in the source-milestone table, even if many commits built it.
- PR integration is the milestone used by the charts.
- A later bug-fix commit does not count as a second story integration.
- Documentation updates do not add product points.
- “Not integrated” is the arithmetic remainder from the final baseline.
- The arithmetic remainder is not measured effort or remaining calendar time.
- These are burnup records because the plotted values accumulate completed scope.
- Use acceptance and release evidence separately when reporting done velocity.

### Source and reconciliation checks

- Commit hashes in the milestone table link to GitHub commits.
- PR titles and merge dates can be cross-checked against the repository PR history.
- The [weekly Scrum history](weekly_scrum_history.md) explains work between milestones.
- The [backlog](backlog.md) defines the final point estimates.
- The [sprint backlogs](sprint_backlogs.md) list the implementation and test work.
- The `burndown_data.csv` date, product, and sprint columns feed the chart values.
- When a story estimate changes, revise the baseline and clearly version the chart.
- Do not alter old dates to make the graph appear smoother.
- Record weekend merges on their actual date in the source table.
- Keep the reporting calendar separate from a team's meeting calendar.

## Daily data

[burndown_data.csv](burndown_data.csv) contains every weekday observation, with integrated and not-yet-integrated points for the product and the active reporting window. “Not integrated” is the final baseline minus integrated points; it is not verified remaining effort. Use the CSV if Mermaid charts are not supported.

## Updating the charts

Update daily points from the project board. Count a story as accepted only after it meets the Definition of Done. Record scope changes and keep the CSV and charts in sync.

Confirm sprint dates and the working-day calendar before using these charts for accepted delivery totals.
