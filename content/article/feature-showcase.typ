#import "/typ/templates/blog.typ": *

#show: main.with(
  title: "Feature Showcase: Citations and Math Asides",
  desc: [A short demonstration of the bibliography and clickable math-aside features.],
  date: "2026-11-20",
  tags: (
    blog-tags.typst,
    blog-tags.electronic-structure,
    blog-tags.misc,
  ),
  bib-file: "/content/article/feature-showcase.bib",
)

= Citing literature

Citations are written as ordinary Typst references. This sentence cites
@ewald1921, this one cites @boys1950, and this one cites a recent review,
@ye2026. Citing @ewald1921 again reuses its number instead of creating a new
entry.

Every citation becomes a small superscript link that jumps to the matching
entry in the *References* section at the bottom of the post. Only works that
were actually cited are listed, and the numbering follows the order of first
citation.

Normal references still work alongside bibliography entries. For instance, the
figure below is referenced as @showcase-figure rather than as a citation.

#figure(
  rect(width: 60%, height: 4em, fill: luma(235), stroke: luma(180), align(center + horizon)[
    A placeholder figure
  ]),
  caption: [A figure referenced with `@showcase-figure`. Bibliography interception leaves it alone.],
)<showcase-figure>

= Math asides

Math asides attach a longer explanation to a piece of inline math without
cluttering the prose. The math itself looks almost normal, with a dotted
accent underline and a small `i` badge to show that it is clickable.

The most famous equation in physics is #math-aside(
  $E = m c^2$,
  title: "Mass–energy equivalence",
)[
  This relation says that mass and energy are two forms of the same quantity.
  In natural units ($c = 1$) it simply reads

  $ E = m. $

  A few consequences:

  - A small mass corresponds to a very large energy, because $c^2$ is huge.
  - The relation is Lorentz invariant, so all inertial observers agree on it.
  - For a moving particle the full expression is $E^2 = (p c)^2 + (m c^2)^2$.

  The equation is not a statement about converting matter into energy; it is a
  statement about the energy content of a system at rest.
]

The explanation stays out of the way until the math is clicked. On a wide
screen it opens in a drawer on the right; on a narrow screen it slides up from
the bottom.

A second example shows that the aside can contain display math and a short
derivation. Consider the Gaussian #math-aside(
  $e^(-x^2)$,
  title: "Why Gaussians are special",
)[
  The Gaussian is special because its Fourier transform is again a Gaussian.
  With the convention

  $ hat(f)(k) = integral_(-infinity)^infinity f(x) e^(-2 pi i k x) dif x, $

  one finds

  $ integral_(-infinity)^infinity e^(-x^2) e^(-2 pi i k x) dif x = sqrt(pi) e^(-pi^2 k^2). $

  This self-similarity is why Gaussians appear everywhere from probability
  theory to the Gaussian product theorem used in electronic-structure theory,
  see @boys1950.
]

Both citations in the aside and the surrounding text share the same numbering,
so @boys1950 keeps its number wherever it appears.

= Closing notes

The bibliography is loaded from `content/article/feature-showcase.bib` through
the `bib-file` option. Alternatively, one can omit `bib-file` and end the post
with `#bibliography("/content/article/feature-showcase.bib")` instead. The
two forms can be combined without producing a duplicate References section.
