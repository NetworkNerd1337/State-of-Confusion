# Maintaining This Wiki

How this wiki works, how it looks, and how to add a page.

> **Purpose:** keep the wiki a mirror of the repo — never a second source of truth.

| Time | Level | You need first |
| --- | --- | --- |
| 5 minutes | Novice | Nothing |

## How publishing works

The source of truth is `docs/wiki/` in the repository. The file `.github/workflows/wiki.yml` publishes those pages to the GitHub wiki on every push to `main` (and can be run by hand with **Run workflow**). The workflow clones the wiki's git repository, syncs `docs/wiki/` into it, and pushes — but only when something actually changed.

That makes the wiki a **mirror**. Edits made in the GitHub wiki editor are overwritten on the next push. To change a page, edit the file in `docs/wiki/` and open a pull request.

## First run

The wiki's git repository does not exist until the first page is created. If the publish workflow fails at the clone step, open the **Wiki** tab on GitHub, create any first page, then re-run the workflow.

## How to add a page

1. Create a new `.md` file in `docs/wiki/`. Page filenames use hyphens, for example `The-Reference-Cloud.md`. Do not put a `README.md` in `docs/wiki/`.
2. Add the page to `_Sidebar.md` under the right heading.
3. Add it to `Contents.md` with one line saying what it is for.
4. Link to it from the page that comes before it in the reading order, using the `**Next:**` line.

## Style and theme

GitHub wikis do not support custom CSS or themes, so the visual identity comes from three things: Mermaid diagrams with colored class definitions, shields.io badges, and consistent page furniture.

### Palette

A terminal / cloud-console palette. Use it in Mermaid `classDef` lines and in any colored text:

| Role | Color |
| --- | --- |
| Charcoal dark fill | `#1A1A1A` |
| Terminal green stroke and text | `#4ADE80` (bright) / `#22C55E` (standard) |
| Amber / bronze accent — warnings and checkpoints | `#C9A86A` |
| Blue — live systems and networks | `#38BDF8` |

Mermaid class definitions:

- **Cloud and code:** charcoal fill, green stroke — `classDef cloud fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5`
- **Network and live systems:** dark blue fill, blue stroke — `classDef net fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5`
- **State and checkpoints:** charcoal fill, amber stroke — `classDef state fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5`
- **The learner / you:** green fill — `classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5`

### Badges

Home carries shields.io badges in flat style: labs count (green), cost `$0` (green), license Apache-2.0 (blue), and the live CI workflow status badge linked to the repo's Actions page.

### Page furniture

Every lab and reference page starts the same way and ends the same way:

1. A `# Title` heading.
2. A one-line purpose, as a blockquote (`> **Purpose:** …`).
3. A small meta table with columns `Time | Level | You need first`.
4. The page content.
5. A final line naming the next page as a link to it — for example, a lab page ends with a "Next" link to the following lab page.

Home, the sidebar, the footer, Contents, and Reading Order are navigation pages and follow their own layouts instead.

### Rules for every page

- Pages are lessons and guides, not duplicates of repo files. Teach the why and the checkpoints; link to the repo for exact commands.
- Internal wiki links point at a page that exists in `docs/wiki/`, using that page's file name (without `.md`) as the link target — for example, a link to the Home page targets `Home`.
- Links to repo files are full URLs: `https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/...`.
- No placeholder text. Every fact comes from the repo.

**Next:** [Home](Home)
