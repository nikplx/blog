// Lays out arbitrary content side by side as columns, one per trailing
// bracket body. `grid`/`stack` are silently dropped during Typst's HTML
// export target, so this builds the row out of raw HTML elements instead,
// styled via `.subfigure-row` in global.css. Unlike a figure-based layout,
// this is NOT itself a figure — each panel is just whatever content you
// give it, so put a `#figure(...)` inside a panel yourself if you want one
// numbered/captioned/referenceable.
//
//   #side-by-side(ratios: (2.5, 1))[
//     Lorem ipsum dolor sit amet...
//   ][
//     #figure(image("a.png"), caption: [Caption.])<label>
//   ]
#let side-by-side(..panels, ratios: none) = {
  let bodies = panels.pos()
  let grows = if ratios != none { ratios } else { (1,) * bodies.len() }
  html.elem("div", attrs: (class: "subfigure-row"), {
    for (b, g) in bodies.zip(grows) {
      html.elem(
        "div",
        attrs: (class: "subfigure-panel", style: "flex-grow: " + str(g)),
        b,
      )
    }
  })
}

// A figure floated to one side, with body text flowing around it: one
// bracket body for the image, one for the caption. `place` is silently
// dropped during HTML export (like `grid`/`stack`), so this uses a raw CSS
// `float` instead, via `.float-figure` in global.css.
//
// The label can't be attached the usual `<name>` way, since that would
// label the wrapping div rather than the figure (making it unreferenceable
// via `@name`) — pass it as `tag: "name"` instead.
//
//   #float-figure(width: "50%", side: "right", tag: "name")[
//     #image("a.png")
//   ][
//     Caption text.
//   ]
#let float-figure(body, caption, width: "50%", side: "right", tag: none) = {
  let fig = figure(body, caption: caption)
  html.elem(
    "div",
    attrs: (
      class: "float-figure float-figure-" + side,
      style: "width: " + width,
    ),
    if tag != none [#fig#label(tag)] else [#fig],
  )
}
