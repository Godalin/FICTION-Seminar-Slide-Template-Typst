#import "@preview/fletcher:0.5.8": diagram, node, edge

// Declared parent edges from the algebra example, restricted to the nodes
// on each slide. The additive export is drawn separately as a dotted edge.
#let algebra-parents = (
  ("SetC", "Magma"), ("SetC", "PointedSetC"),
  ("Magma", "Semigroup"), ("Magma", "PointedMagma"),
  ("PointedSetC", "PointedMagma"), ("PointedMagma", "UMagma"),
  ("Semigroup", "Monoid"), ("UMagma", "Monoid"),
  ("Monoid", "Group"), ("Magma", "CommMagma"),
  ("Group", "AbGroup"), ("CommMagma", "AbGroup"),
  ("Semigroup", "Rng"), ("Rng", "CommRng"), ("CommMagma", "CommRng"),
  ("Rng", "Ring"), ("Monoid", "Ring"),
  ("Ring", "CommRing"), ("CommRng", "CommRing"), ("CommRing", "Field"),
)
#let algebra(positions, purple, pale, size: 20pt, inset: 5pt, components: (:)) = {
  let pos(name) = {
    let (x, y) = positions.at(name)
    (x * 1pt, -y * 1pt)
  }
  let nodes = positions.pairs().map(((name, _)) => {
    let title = text(size: size, weight: "bold", name)
    let body = if name in components {
      align(center, stack(dir: ttb, spacing: 6pt, title,
        text(size: 16pt, fill: purple, components.at(name))))
    } else { title }
    node(pos(name), body, name: label(name), corner-radius: 4pt)
  })
  let edges = algebra-parents.filter(((a,b)) => a in positions and b in positions)
    .map(((parent, child)) => edge(label(child), label(parent), "-|>"))
  if "Rng" in positions and "AbGroup" in positions {
    edges.push(edge(<Rng>, <AbGroup>, "-|>",
      stroke: (paint: purple, thickness: 1.6pt, dash: "dotted")))
  }
  align(center, diagram(node-stroke: .8pt + purple, node-fill: pale,
    node-inset: inset, node-shape: rect, ..nodes, ..edges))
}

#let sharing-diamond(purple, pale) = algebra(
  (Rng: (0, 160), Ring: (-115, 80), CommRng: (115, 80), CommRing: (0, 0)),
  purple, pale, size: 24pt, inset: 7pt,
  components: (
    Rng: [operations $+$ and $times$],
    Ring: [unit for $times$],
    CommRng: [commutativity of $times$],
  ))

#let to-monoid(purple, pale) = algebra(
  (SetC: (240, 330), Magma: (124, 241), PointedSetC: (356, 241),
   PointedMagma: (356, 161), Semigroup: (124, 81), UMagma: (356, 81),
   Monoid: (240, 0)),
  purple, pale, size: 24pt, inset: 7pt,
  components: (
    SetC: [`carrier`, `hasEquiv`],
    Magma: [\+ `hasMagma`],
    PointedSetC: [\+ `hasPoint`],
    Semigroup: [\+ `isSemigroup`],
    UMagma: [\+ `isUnitAt`],
  ))

#let to-field(purple, pale) = {
  let graph = algebra((
    Field: (199, 0), CommRing: (199, 40),
    CommRng: (0, 80), Ring: (366, 80),
    Rng: (128, 120), AbGroup: (203, 161),
    CommMagma: (0, 202), Group: (227, 202), Monoid: (254, 244),
    Semigroup: (128, 285), UMagma: (254, 285), PointedMagma: (254, 326),
    Magma: (96, 367), PointedSetC: (254, 367), SetC: (178, 408),
  ), purple, pale, size: 18pt, inset: 3.3pt)
  let legend = grid(
    columns: (24pt, auto, 15pt, 24pt, auto), column-gutter: 5pt,
    align: horizon,
    line(length: 24pt, stroke: 0.9pt), text(size: 16pt)[Declared parent], [],
    line(length: 24pt, stroke: (paint: purple, thickness: 1.6pt, dash: "dotted")),
    text(size: 16pt)[Additive group via `HasAbGroup`],
  )
  v(-19pt)
  align(center, stack(dir: ttb, spacing: 8pt, graph, legend))
}
