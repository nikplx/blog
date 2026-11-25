# blog

Source for [Niklas Paulicks'](https://blog.paulicks.com) personal blog: posts on electronic
structure theory, tensor decompositions, and programming, plus a few static pages (about,
publications, acknowledgements).

Built with [Astro](https://astro.build/), rendering articles from [Typst](https://typst.app/)
via [Tylant](https://github.com/Myriad-Dreamin/tylant). See [Acknowledgements](https://blog.paulicks.com/acknowledgements/)
for credits.

## Development

```bash
pnpm install
pnpm dev       # local dev server
pnpm build     # static build to dist/
pnpm preview   # preview the production build
```

New posts can be scaffolded with `pnpm create:post`.

## Writing

### Bibliography

Add a BibTeX file (for example `content/article/ewald.bib`) and cite entries
with Typst references:

```typ
#import "/typ/templates/blog.typ": *

#show: main.with(
  title: "My Post",
  date: "2026-11-20",
  bib-file: "/content/article/ewald.bib", // optional, see below
)

As shown by @ye2026 ...
```

`@key` becomes a superscript link to the matching entry in a `References`
section. Only cited entries are listed, numbered in order of first citation.

With `bib-file`, the references section is appended automatically. If you
prefer standard Typst style, omit `bib-file` and put the call at the end of the
post instead:

```typ
#bibliography("/content/article/ewald.bib")
```

Both forms can be present; the references section is only rendered once.

Bibliography paths are resolved from the project root, so they must start with
`/` (e.g. `/content/article/refs.bib`).

### Math asides

Wrap a math snippet and a longer explanation with `math-aside`:

```typ
The energy relation is #math-aside(
  $E = m c^2$,
  title: "Mass–energy equivalence",
)[
  This is the longer explanation. It can contain *markup*, lists,
  and more math: $E^2 = (p c)^2 + (m c^2)^2$.
]
```

The explanation is hidden by default. Clicking the math opens it in a side
drawer (a bottom sheet on small screens). Close it with `×`, `Esc`, or by
clicking outside the drawer.

## Deployment

The repo is connected to Cloudflare Pages via its GitHub integration. Pushes to
`main` build and deploy automatically; other branches/PRs get preview deployments.

## License

This repository is licensed under the [Apache License 2.0](./LICENSE).
