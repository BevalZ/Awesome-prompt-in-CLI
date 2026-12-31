# Academic prompt collection and terminal UI

## Goals

- Give researchers a reproducible example they can find, inspect, and copy in their language.
- Make the README show what the collection covers and which commands work.
- Keep the terminal easy to scan. Use ClipFerry's compact groups, one blue accent, and clear separation between titles and supporting text. Keep choices legible without color.

## Non-goals

Keep the Bash entry points, menu numbers, Markdown format, and position-based IDs. This work excludes a desktop app, hosted AI services, release tags, and bulk changes to existing translations.

## Baseline

At `f142a20`, the latest change fixed CI on 2026-06-15. The README last changed on 2026-06-14.

| Area | Finding |
| --- | --- |
| README | 850 lines and 20 second-level headings. Three navigation sections precede the overview. The Quick Start and Features links land on earlier headings. |
| Links | Two of 53 page links point to a summary without an anchor. One of three relative links targets the missing `PROMPT_FORMAT.md`. The Actions page and badge both returned HTTP 200. |
| Examples | Four Markdown examples close their outer fences at the first embedded code block. |
| English index | General has 102 prompts, mathematics and statistics has 8, and medical sciences has 3. Business, computer science, engineering, humanities, natural sciences, and social sciences have no entries. |
| Translations | All 12 languages have all nine files. The sync check reports six empty categories and 12 count mismatches. Eleven affect general prompts and one affects Chinese mathematics and statistics. Counts alone cannot confirm that translations match. |

## Work plan

Each row has an independent acceptance check.

| Step | Change | Check |
| --- | --- | --- |
| 1 | Add a reproducibility prompt for comparing a paper's F1 score with evaluation code. Start in the empty computer science category. | Each language has the same first entry. A search for `F1` finds it. Rebuilding the index preserves every prior ID and position. |
| 2 | Put a working search near the top of the README. Fix navigation, coverage claims, and nested examples. | Follow each local link in the rendered document. Run the search and inspect the four examples. |
| 3 | Simplify the welcome screen, home menu, and search controls. Keep headings short and align the numbered choices. | Try English and Chinese at 40 and 80 columns. Check plain output, invalid choices, and end of input. |
| 4 | Show only the matching prompt's title, metadata, and body. Keep browsing, search, and copy consistent. | Test adjacent prompts, a long prompt, empty categories, and returning to results. |
| 5 | Check the remaining translation gaps by position before adding more examples. | Compare each source and target heading and body. Flag ambiguous matches for review. |

## Verification

Run these checks in a clean checkout with Bash, jq, ShellCheck, and Bats. The sync script writes a local report.

```bash
git log -1 --format='%cs %s' f142a20 -- README.md
git show f142a20:README.md | wc -l
git show f142a20:Prompts/prompt_index.json | jq '.categories | map_values(.prompts | length)'
bash scripts/test.sh
bash scripts/lint.sh
bash scripts/check_index_fresh.sh
bash scripts/utils/validate_prompts_sync.sh
bash scripts/build_index.sh
git diff --exit-code -- Prompts/prompt_index.json
```

After each push, check the Quality Checks run for that commit on `main`.
