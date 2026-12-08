# Product and sprint burnup records

## What these charts show

These are **retrospective integration burnups**, prepared on 7 December 2026 from the PR milestones below. A burnup is accepted by the professor as an alternative to burndown. Each story contributes its final estimate once its milestone PR is merged. This is an integration proxy, not accepted velocity or proof that all Definition of Done gates passed on that date.

The baseline is the final 60-point scope (30 points per sprint). It is held constant for comparison; it does not claim all later stories were known or estimated at project start. Scope-selection dates and historical estimate changes are not available in these files. The team must use tracker exports to reconstruct an actual scope line and accepted-work chart where possible.

**Provisional reporting windows:** Sprint 1 = 24 October–2 November 2026; Sprint 2 = 3 November–3 December 2026. Confirm actual sprint dates before submission. These windows organize observed integrations; they are not verified sprint calendars. There were zero integrated baseline points at the start of each window.

The chart includes each Monday–Friday in these windows, carrying weekend merges into the next working-day observation. It includes 26 November as a weekday; the team's actual holiday/working calendar is not recorded. Dates use the Git date strings shown by `git log --date=short`, without a timezone conversion. Multiple PRs or follow-up fixes for one story do not earn extra points. The final report date is not a completion milestone.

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

These references can be checked in Git or on GitHub. “Milestone” means the selected integration point, not the last change ever made to the feature.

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

## Daily data

[burndown_data.csv](burndown_data.csv) contains every weekday observation, with integrated and not-yet-integrated points for the product and the active reporting window. “Not integrated” is the final baseline minus integrated points; it is not verified remaining effort. The CSV is the readable fallback when Mermaid charts are not supported.

## Maintaining the actual assessment chart

At the end of each actual working day, capture the tracker snapshot, current scope points, and cumulative points whose Definition of Done evidence is complete. Do not burn partial story points. Keep incomplete stories in remaining work even if their code is merged. Record scope changes explicitly instead of silently changing the baseline. Regenerate the product and sprint charts from the same daily data and link the dated tracker snapshots.

These reconstructed charts do not demonstrate timely historical maintenance. Original board activity and daily records are still needed for that criterion. If the actual sprint dates or story estimates differ, update the windows, source data, and charts together.
