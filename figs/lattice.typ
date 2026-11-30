#import "@preview/fletcher:0.5.8": diagram, node, edge

#let hierarchy(purple, pale) = {
  let positions = (
    BoundedLattice: (146, 0),
    LatticeWithBottom: (66, 61), LatticeWithTop: (226, 61),
    Lattice: (146, 140), CompleteLattice: (490, 61),
    MeetSemilattice: (52, 217), JoinSemilattice: (195, 217),
    CompleteMeetSemilattice: (374, 217), CompleteJoinSemilattice: (586, 217),
    Poset: (315, 300), SetC: (315, 374),
  )
  let components = (
    SetC: [`carrier`, `hasEquiv`], Poset: [\+ `hasOrder`, `isPoset`],
    MeetSemilattice: [\+ `hasMeet`], JoinSemilattice: [\+ `hasJoin`],
    LatticeWithBottom: [\+ `hasBottom`], LatticeWithTop: [\+ `hasTop`],
    CompleteMeetSemilattice: [\+ `hasAMeet`], CompleteJoinSemilattice: [\+ `hasAJoin`],
  )
  let parents = (
    ("Poset", "SetC"),
    ("MeetSemilattice", "Poset"), ("JoinSemilattice", "Poset"),
    ("Lattice", "MeetSemilattice"), ("Lattice", "JoinSemilattice"),
    ("LatticeWithBottom", "Lattice"), ("LatticeWithTop", "Lattice"),
    ("BoundedLattice", "LatticeWithBottom"), ("BoundedLattice", "LatticeWithTop"),
    ("CompleteMeetSemilattice", "Poset"), ("CompleteJoinSemilattice", "Poset"),
    ("CompleteLattice", "CompleteMeetSemilattice"), ("CompleteLattice", "CompleteJoinSemilattice"),
  )
  let nodes = positions.pairs().map(((name, coords)) => {
    let title = text(size: 16.5pt, weight: "bold", name)
    let body = if name in components {
      align(center, stack(dir: ttb, spacing: 5pt, title,
        text(size: 13pt, fill: purple, components.at(name))))
    } else { title }
    let (x, y) = coords
    node((x * 1pt, -y * 1pt), body, name: label(name), corner-radius: 4pt)
  })
  let edges = parents.map(((child, parent)) => edge(label(child), label(parent), "-|>"))
  let derived = (paint: purple, thickness: 1.6pt, dash: "dashed")
  edges.push(edge(<CompleteLattice>, <Lattice>, "-|>",
    text(size: 15pt, fill: purple)[$inf {x,y} = x and y, quad sup {x,y} = x or y$],
    stroke: derived, label-side: left, label-angle: auto, label-sep: 4pt))
  edges.push(edge(<CompleteLattice>, <BoundedLattice>, "-|>",
    text(size: 15pt, fill: purple)[$inf emptyset = top, quad sup emptyset = bot$],
    stroke: derived, label-side: right, label-angle: auto, label-sep: 4pt))
  let graph = diagram(node-stroke: .8pt + purple, node-fill: pale,
    node-inset: 4pt, node-shape: rect, ..nodes, ..edges)
  let legend = grid(
    columns: (24pt, auto, 15pt, 24pt, auto), column-gutter: 5pt, align: horizon,
    line(length: 24pt, stroke: .9pt), text(size: 16pt)[Forgetful parent view], [],
    line(length: 24pt, stroke: derived), text(size: 16pt)[Derived structure],
  )
  v(-19pt)
  align(center, stack(dir: ttb, spacing: 9pt, graph, legend))
}
