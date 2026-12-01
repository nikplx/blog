// A small BibTeX reader and HTML citation renderer for the blog.
//
// Usage (paths are resolved from the project root, so start with `/`):
//
//   @smith2020
//   ...
//   #bibliography("/content/article/refs.bib")
//
// or pass `bib-file: "/content/article/refs.bib"` to `main.with(...)` and let
// the template append the references section automatically.

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

#let entries-state = state("bib-entries", (:))
#let references-rendered = state("bib-references-rendered", false)

// ---------------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------------

#let _read-balanced(src, start) = {
  let i = start + 1
  let depth = 1
  while i < src.len() and depth > 0 {
    let c = src.at(i)
    if c == "\\" {
      i += 2
    } else {
      if c == "{" {
        depth += 1
      } else if c == "}" {
        depth -= 1
      }
      i += 1
    }
  }
  (value: src.slice(start + 1, calc.max(start + 1, i - 1)), end: i)
}

#let _read-quoted(src, start) = {
  let i = start + 1
  let buf = ""
  while i < src.len() {
    let c = src.at(i)
    if c == "\\" and i + 1 < src.len() {
      buf += src.slice(i, i + 2)
      i += 2
    } else if c == "\"" {
      i += 1
      break
    } else {
      buf += c
      i += 1
    }
  }
  (value: buf, end: i)
}

#let _read-bare(src, start) = {
  let i = start
  while i < src.len() {
    let c = src.at(i)
    if c in " \t\n\r,#}=" {
      break
    }
    i += 1
  }
  (value: src.slice(start, i), end: i)
}

#let _parse-value(src, start, macros) = {
  let i = start
  let parts = ()
  while true {
    while i < src.len() and src.at(i) in " \t\n\r" {
      i += 1
    }
    if i >= src.len() {
      break
    }
    let c = src.at(i)
    let res = if c == "{" {
      _read-balanced(src, i)
    } else if c == "\"" {
      _read-quoted(src, i)
    } else {
      _read-bare(src, i)
    }
    let val = if c == "{" or c == "\"" {
      res.value
    } else {
      macros.at(lower(res.value), default: res.value)
    }
    parts.push(val)
    i = res.end
    while i < src.len() and src.at(i) in " \t\n\r" {
      i += 1
    }
    if i < src.len() and src.at(i) == "#" {
      i += 1
    } else {
      break
    }
  }
  (value: parts.join(""), end: i)
}

#let _parse-entry(src, start, end, macros, kind) = {
  let i = start
  let key-end = i
  let depth = 0
  while key-end < end {
    let c = src.at(key-end)
    if c == "{" {
      depth += 1
    } else if c == "}" {
      depth -= 1
    } else if c == "," and depth == 0 {
      break
    }
    key-end += 1
  }
  let key = src.slice(i, key-end).trim()
  let fields = (__type: kind)
  i = if key-end < end { key-end + 1 } else { key-end }
  while i < end {
    while i < end and (src.at(i) in " \t\n\r,") {
      i += 1
    }
    if i >= end {
      break
    }
    let rest = src.slice(i, end)
    let eq = rest.position("=")
    if eq == none {
      break
    }
    let name = lower(rest.slice(0, eq).trim())
    i += eq + 1
    let res = _parse-value(src, i, macros)
    fields.insert(name, res.value)
    i = res.end
    while i < end and src.at(i) != "," and src.at(i) != "}" {
      i += 1
    }
    if i < end and src.at(i) == "," {
      i += 1
    }
  }
  (key: key, fields: fields)
}

/// Parse the contents of a `.bib` file into a dictionary of entry fields.
#let parse(src) = {
  let src = src.replace("\r\n", "\n").replace("\r", "\n")
  // Drop full-line comments. This keeps `%` inside values intact as long as it
  // is not at the start of a line.
  src = src
    .split("\n")
    .filter(line => not line.trim().starts-with("%"))
    .join("\n")

  let entries = (:)
  let macros = (:)
  let re = regex("@([A-Za-z]+)\\s*\\{")
  for m in src.matches(re) {
    let kind = lower(m.captures.at(0))
    let open = m.end - 1
    let res = _read-balanced(src, open)
    let end = res.end - 1
    let start = m.end
    if kind == "comment" or kind == "preamble" {
      continue
    }
    if kind == "string" {
      let rest = src.slice(start, end)
      let eq = rest.position("=")
      if eq != none {
        let name = lower(rest.slice(0, eq).trim())
        let v = _parse-value(src, start + eq + 1, macros)
        macros.insert(name, v.value)
      }
      continue
    }
    let e = _parse-entry(src, start, end, macros, kind)
    if e.key != "" {
      entries.insert(e.key, e.fields)
    }
  }
  entries
}

/// Load one or more `.bib` files and merge their entries.
#let read-bib(paths) = {
  let paths = if type(paths) == array { paths } else { (paths,) }
  let out = (:)
  for p in paths {
    for (k, v) in parse(read(p)) {
      out.insert(k, v)
    }
  }
  out
}

// ---------------------------------------------------------------------------
// Formatting
// ---------------------------------------------------------------------------

#let _replace-all(s, pairs) = {
  for (from, to) in pairs {
    s = s.replace(from, to)
  }
  s
}

#let _clean(s) = {
  if s == none {
    return ""
  }
  s = s.replace("{", "").replace("}", "")
  s = s.replace("---", "—").replace("--", "–").replace("~", " ")
  s = _replace-all(s, (
    ("\\\"a", "ä"), ("\\\"A", "Ä"),
    ("\\\"o", "ö"), ("\\\"O", "Ö"),
    ("\\\"u", "ü"), ("\\\"U", "Ü"),
    ("\\'e", "é"), ("\\`e", "è"), ("\\^e", "ê"),
    ("\\'E", "É"), ("\\`E", "È"), ("\\^E", "Ê"),
    ("\\'a", "á"), ("\\`a", "à"), ("\\^a", "â"), ("\\~a", "ã"),
    ("\\'o", "ó"), ("\\`o", "ò"), ("\\^o", "ô"), ("\\~o", "õ"),
    ("\\'u", "ú"), ("\\`u", "ù"), ("\\^u", "û"),
    ("\\'i", "í"), ("\\`i", "ì"), ("\\^i", "î"),
    ("\\~n", "ñ"), ("\\cc", "ç"), ("\\c c", "ç"),
    ("\\ss", "ß"), ("\\o", "ø"), ("\\aa", "å"),
    ("\\ae", "æ"), ("\\l", "ł"),
    ("\\&", "&"), ("\\%", "%"), ("\\_", "_"),
    ("\\#", "#"), ("\\$", "$"), ("\\{", "{"), ("\\}", "}"),
  ))
  s.replace(regex("\\s+"), " ").trim()
}

#let _sentence(s) = {
  let s = s.trim()
  if s == "" or s.ends-with(".") or s.ends-with("?") or s.ends-with("!") {
    s
  } else {
    s + "."
  }
}

#let _authors(fields) = {
  let raw = _clean(fields.at("author", default: ""))
  if raw == "" {
    return ""
  }
  let names = raw
    .split(regex("\\s+and\\s+"))
    .map(n => n.trim())
    .filter(n => n != "")
  let n = names.len()
  if n == 0 {
    ""
  } else if n == 1 {
    names.at(0)
  } else if n == 2 {
    names.at(0) + " and " + names.at(1)
  } else {
    names.slice(0, n - 1).join(", ") + ", and " + names.at(n - 1)
  }
}

/// Render one bibliography entry as HTML-ready Typst content.
#let format-entry(f) = {
  let typ = f.at("__type", default: "misc")
  let bits = ()
  let author = _authors(f)
  if author != "" {
    bits.push(_sentence(author))
  }

  let title = _clean(f.at("title", default: ""))
  let journal = _clean(f.at("journal", default: ""))
  let booktitle = _clean(f.at("booktitle", default: ""))
  let year = _clean(f.at("year", default: f.at("date", default: "")))
  let vol = _clean(f.at("volume", default: ""))
  let num = _clean(f.at("number", default: f.at("issue", default: "")))
  let pages = _clean(f.at("pages", default: ""))
  let publisher = _clean(
    f.at("publisher", default: f.at("school", default: f.at("institution", default: ""))),
  )
  let address = _clean(f.at("address", default: ""))
  let edition = _clean(f.at("edition", default: ""))
  let doi = _clean(f.at("doi", default: ""))
  let url = _clean(f.at("url", default: ""))
  let eprint = _clean(f.at("eprint", default: ""))

  let is-book = typ in ("book", "thesis", "phdthesis", "mastersthesis")
  if title != "" {
    if is-book {
      bits.push(emph(title) + ".")
    } else {
      bits.push("“" + title + ".”")
    }
  }

  if typ == "article" and journal != "" {
    let j = emph(journal)
    if vol != "" {
      j = j + " " + vol
    }
    if num != "" {
      j = j + ", no. " + num
    }
    if year != "" {
      j = j + " (" + year + ")"
    }
    if pages != "" {
      j = j + ": " + pages
    }
    bits.push(j + ".")
  } else if typ in ("inproceedings", "incollection", "conference") and booktitle != "" {
    let b = "In " + emph(booktitle)
    if pages != "" {
      b = b + ", pp. " + pages
    }
    if publisher != "" {
      b = b + ". " + publisher
    }
    if year != "" {
      b = b + ", " + year
    }
    bits.push(b + ".")
  } else {
    if edition != "" {
      bits.push(edition + " ed.")
    }
    if vol != "" {
      bits.push("vol. " + vol)
    }
    if num != "" {
      bits.push("no. " + num)
    }
    if pages != "" {
      bits.push("pp. " + pages)
    }
    if publisher != "" {
      bits.push(publisher)
    }
    if address != "" {
      bits.push(address)
    }
    if year != "" {
      bits.push("(" + year + ").")
    }
  }

  if doi != "" {
    bits.push(link("https://doi.org/" + doi, "doi:" + doi))
  } else if eprint != "" {
    bits.push(link("https://arxiv.org/abs/" + eprint, "arXiv:" + eprint))
  } else if url != "" {
    bits.push(link(url, url))
  }

  bits.join(" ")
}

// ---------------------------------------------------------------------------
// Citations and references
// ---------------------------------------------------------------------------

#let _unique-keys(keys) = {
  let out = ()
  for k in keys {
    if k not in out {
      out.push(k)
    }
  }
  out
}

/// Render an in-text citation marker for `key`.
///
/// Numbering comes from a document-wide query rather than mutable state: the
/// query remains stable even when the citation lives inside an inert
/// `<template>` (as in math asides), where state updates would leak into the
/// surrounding document.
#let cite(key, entries) = context {
  if key not in entries {
    panic("Unknown bibliography key: " + key)
  }
  let marked = query(<bib-cite>)
  let order = ()
  for m in marked {
    let k = m.value.at("key")
    if k not in order {
      order.push(k)
    }
  }
  let n = order.position(k => k == key) + 1
  html.elem(
    "a",
    attrs: (
      href: "#ref-" + key,
      class: "bib-cite",
      "aria-label": "Reference " + str(n),
    ),
    {
      // Keep the marker inside the link so it does not add whitespace before
      // following punctuation.
      [#metadata((key: key)) <bib-cite>]
      text(str(n))
    },
  )
}

/// Show rule for references: turn `@bibkey` into a citation, leave other
/// references (figures, equations, …) untouched.
#let render-ref(it) = context {
  let entries = entries-state.final()
  let k = str(it.target).trim("<").trim(">")
  if k in entries {
    cite(k, entries)
  } else {
    it
  }
}

/// Render the references section. Returns nothing when nothing was cited.
#let render-references(title: [References]) = context {
  let entries = entries-state.final()
  let marked = query(<bib-cite>)
  let order = ()
  for m in marked {
    let k = m.value.at("key")
    if k not in order {
      order.push(k)
    }
  }
  if order.len() == 0 {
    return
  }
  references-rendered.update(true)
  html.elem(
    "section",
    attrs: (id: "references", class: "references"),
    {
      html.elem("h2", title)
      html.elem(
        "ol",
        attrs: (class: "reference-list"),
        for k in order {
          html.elem(
            "li",
            attrs: (id: "ref-" + k, class: "reference"),
            format-entry(entries.at(k)),
          )
        },
      )
    },
  )
}

/// Explicit bibliography call: set the entries and render the references here.
#let bibliography(paths, title: [References]) = {
  entries-state.update(read-bib(paths))
  render-references(title: title)
}

/// Set entries without rendering. Used by the template's `bib-file` option.
#let bibliography-auto(paths) = {
  entries-state.update(read-bib(paths))
}

/// Append references at the end of the document unless `#bibliography(...)`
/// already rendered them.
#let references-if-needed() = context {
  if not references-rendered.final() {
    render-references()
  }
}
