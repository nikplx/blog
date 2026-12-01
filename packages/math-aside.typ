// Inline math with a hidden, click-to-open side drawer.
//
//   #math-aside($E = m c^2$, title: "Mass–energy equivalence")[
//     Detailed explanation, with *markup*, lists, and more math.
//   ]
//
// The aside body is rendered into an inert <template>. The global dialog in
// `src/layouts/BlogPost.astro` clones it into the drawer when clicked.

#let math-aside(body, aside, title: "Detailed explanation") = {
  html.elem(
    "span",
    attrs: (class: "math-aside"),
    {
      html.elem(
        "button",
        attrs: (
          class: "math-aside-trigger",
          type: "button",
          "aria-haspopup": "dialog",
          "aria-controls": "math-aside-dialog",
          "aria-expanded": "false",
          title: title,
        ),
        html.elem("span", attrs: (class: "math-aside-math"), body),
      )
      html.elem(
        "template",
        attrs: (class: "math-aside-template", "data-title": title),
        aside,
      )
    },
  )
}
