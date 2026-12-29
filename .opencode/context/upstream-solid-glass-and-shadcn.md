# Upstream references: Solid Glass and shadcn/ui

User-requested source snapshots and documentation copies for the GTK theme port.

## Complete source snapshots

These directories are full shallow clones at the listed commits, including repository
source, examples, assets, build configuration, and upstream license files. Their `.git`
metadata directories are intentionally omitted so the snapshots are ordinary tracked
project content rather than nested Git repositories.

| Project | Upstream | Commit | Snapshot |
|---|---|---|---|
| Solid Glass | <https://github.com/deeplethe/solid-glass> | `6e8903e494a15491ceda38fafea5056c95a74d44` | `vendor/solid-glass/` |
| shadcn/ui | <https://github.com/shadcn-ui/ui> | `00d00f6a6c64c5854dcfa5be1351d9f00c57383c` | `vendor/shadcn-ui/` |

## Documentation-site Markdown copies

The source snapshots contain the exact MDX/Markdown page bodies used by their
documentation sites. A second copy of each page is kept here with a `.md` extension;
MDX content and embedded examples are preserved verbatim.

| Project | Site content copied | Markdown snapshot |
|---|---|---|
| Solid Glass | `content/**/*.mdx` and `content/**/*.md` (76 pages) | `source-docs/solid-glass/` |
| shadcn/ui v4 | `apps/v4/content/docs/**/*.mdx` and `*.md` (387 pages) | `source-docs/shadcn-ui/` |

The mirrors are point-in-time references, not package dependencies. Refresh them only
when the user requests an upstream update; record the new commit and recopy the docs.
