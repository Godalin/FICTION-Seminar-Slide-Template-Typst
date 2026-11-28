// Overlay coordinates follow the 802 × 662 reference rendering of the paper figure.
#let nodes = (
  commring: (48, 37, 123, 34), ring: (13, 102, 87, 34),
  commrng: (119, 102, 98, 34), rng: (85, 162, 98, 33),
  monoid: (2, 368, 76, 34), magma: (75, 519, 98, 33),
  hierarchy: (2, 2, 227, 568), semigroup: (50, 439, 112, 34),
  abgroup: (30, 261, 86, 33), ab-export: (61, 205, 67, 25),
  distrib: (243, 47, 277, 53),
  mul: (244, 432, 134, 86), add: (386, 433, 133, 66),
  neg: (386, 102, 133, 53), add-comm: (386, 165, 133, 53),
  add-unit: (386, 227, 133, 55), zero: (386, 291, 133, 65),
  add-assoc: (386, 369, 133, 54),
  ops: (550, 128, 246, 111), ab-view: (550, 253, 246, 92),
  decompose: (407, 599, 198, 25), reassemble: (407, 625, 198, 35),
)

#let annotated-model(names, routes, alt, other-ancestors: ()) = {
  let ink = "#9b1847"
  let boxes = names.map(name => nodes.at(name))
  let holes = boxes.map(((x, y, w, h)) =>
    "M" + str(x) + " " + str(y) + "h" + str(w) + "v" + str(h) + "h-" + str(w) + "Z"
  ).join(" ")
  let frames = boxes.map(((x, y, w, h)) =>
    "<rect x='" + str(x) + "' y='" + str(y) + "' width='" + str(w) +
    "' height='" + str(h) + "' rx='5'/>"
  ).join()
  let arrow(d, dash: none) = {
    let style = if dash == none { "" } else { " stroke-dasharray='" + dash + "'" }
    ("<path d='" + d + "' stroke='white' stroke-width='6'/>" +
     "<path d='" + d + "' stroke='" + ink + "' stroke-width='2.8'" + style + " marker-end='url(#tip)'/>")
  }
  let arrows = routes.map(route => if type(route) == str { arrow(route) } else {
    arrow(route.d, dash: route.dash)
  }).join()
  // The paper's selected hierarchy omits several ancestors. Continue the
  // conversion trunk into a labelled inset without moving the original nodes.
  let inset = if other-ancestors == () { "" } else {
    let rows = other-ancestors.enumerate().map(((i, name)) => {
      let y = 232 + 40 * i
      ("<rect x='258' y='" + str(y - 14) + "' width='169' height='28' rx='4' fill='white' stroke='" + ink + "' stroke-width='2'/>" +
       "<text x='342' y='" + str(y + 5) + "' fill='#23172a' font-family='DejaVu Sans Mono' font-size='15' text-anchor='middle'>" + name + "</text>" +
       "<g fill='none'>" + arrow("M228 " + str(y) + " H255") + "</g>")
    }).join()
    ("<rect x='238' y='183' width='207' height='234' rx='6' fill='white' stroke='#bcaeb4'/>" +
     "<text x='342' y='204' font-family='DejaVu Sans' font-size='13' font-weight='bold' fill='#462838' text-anchor='middle'>Other ancestor views</text>" + rows)
  }
  let svg = ("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 802 662' width='802' height='662'>" +
    "<defs><marker id='tip' viewBox='0 0 8 8' refX='7' refY='4' markerWidth='4' markerHeight='4' orient='auto'><path d='M0 0L8 4L0 8Z' fill='" + ink + "'/></marker></defs>" +
    "<path fill='white' fill-opacity='.62' fill-rule='evenodd' d='M0 0H802V662H0Z " + holes + "'/>" +
    "<g fill='none' stroke='" + ink + "' stroke-width='2.5'>" + frames + "</g>" +
    "<g fill='none' stroke-linecap='round' stroke-linejoin='round'>" + arrows + "</g>" + inset + "</svg>")
  v(-20pt)
  block(height: 1fr, width: 100%)[
    #place(top + left, image("algebraic-component-model.pdf", width: 100%, height: 100%, fit: "contain", alt: alt))
    #image(bytes(svg), width: 100%, height: 100%, fit: "contain", alt: alt)
  ]
}
