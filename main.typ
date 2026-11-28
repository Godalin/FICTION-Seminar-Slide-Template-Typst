// Compile in this directory: typst compile main.typ minks.pdf
// The local FICTION Seminar template and logos come from the PTree seminar.
#import "template.typ": *
#import "component-features.typ": annotated-model
#import "@preview/touying:0.7.4": touying-set-config
#import "@preview/fletcher:0.5.8": diagram, node, edge

#let purple = rgb("#58318c")
#let pale = rgb("#f3eef9")
#let green = rgb("#26734d")
#let key(x) = text(fill: purple, weight: "bold", x)
#let panel(x) = block(width: 100%, inset: 12pt, radius: 5pt,
  fill: pale, stroke: .8pt + purple, x)
#let repo = "https://github.com/Godalin/rocq-cats/blob/cf756763/"
#let citepath(path, label) = text(size: 13pt, fill: gray,
  link(repo + path, label))
#let alg = "minks/examples/Algebra.v"
#let mon = "theories/Cat/Monoidal/"
#let fig(..items) = align(center, diagram(
  spacing: (2.2em, 1.05em), node-stroke: .8pt + purple,
  node-fill: pale, node-inset: 6pt, node-shape: rect,
  ..items.pos(),
))
#let n(x,y,name) = node((x,y), text(size: 19pt, weight: "bold", name), corner-radius: 4pt)
#let arr(a,b) = edge(a,b,"-|>")
#let code(x) = panel(text(size: 21pt, x))
#let entry(label, content) = grid(columns: (27%, 1fr), gutter: 14pt,
  key(label), content)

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
#let algebra(positions, size: 20pt, inset: 5pt) = {
  let pos(name) = {
    let (x, y) = positions.at(name)
    (x * 1pt, -y * 1pt)
  }
  let nodes = positions.pairs().map(((name, _)) => node(pos(name),
    text(size: size, weight: "bold", name), name: label(name), corner-radius: 4pt))
  let edges = algebra-parents.filter(((a,b)) => a in positions and b in positions)
    .map(((a,b)) => arr(label(a), label(b)))
  if "Rng" in positions {
    nodes.push(node((10pt, 15pt), align(left, text(size: 15pt)[
      Solid: declared parent\
      #text(fill: purple)[Dotted: additive export `HasAbGroup`]
    ]), stroke: none, fill: none))
    edges.push(edge(<AbGroup>, <Rng>, "-|>",
      stroke: (paint: purple, thickness: 1.6pt, dash: "dotted")))
  }
  align(center, diagram(node-stroke: .8pt + purple, node-fill: pale,
    node-inset: inset, node-shape: rect, ..nodes, ..edges))
}

#show: seminar.with(
  title: [Minks: (De)Composing Dependent Mathematical Structures in Rocq],
  authors: (
    (name: "Linyu Yang", email: "linyu.yang@zju.edu.cn", presenter: true),
  ),
  date: [December 2026], outline_: false)

#show: touying-set-config.with((new-section-slide-fn: none,))

= Introduction

== From SetC to Monoid

#algebra(
  (SetC: (240, 245), Magma: (145, 185), PointedSetC: (335, 185),
   PointedMagma: (335, 124), Semigroup: (145, 64), UMagma: (335, 64),
   Monoid: (240, 0)),
  size: 24pt, inset: 7pt)
#v(14pt)
#align(center)[Which multiplication do associativity and the unit laws share?]

= Background and Related Work

== Hierarchies in Rocq

#[
#set text(size: 23pt)
#entry([Record], [Package operations and laws.])
#v(12pt)
#entry([Type class], [Find a witness in context.])
#v(12pt)
#entry([Coercion], [Use a group as a monoid.])
#v(12pt)
#entry([Canonical], [Infer a structure from a projection.])
#v(22pt)
#text(size: 16pt)[Hierarchy Builder generates packed hierarchies from mixins and factories. @cohenHierarchyBuilderAlgebraic2020]
]

== Comparing structure-management tools

#[
#set text(size: 19pt, lang: "en")
#set par(justify: false)
#show regex("[✓△×—]"): set text(font: "DejaVu Sans")
#show link: set text(fill: purple)
#table(
  columns: (2.9fr, .55fr, .55fr, .55fr, .6fr, .65fr, .8fr),
  align: (left, center, center, center, center, center, center),
  inset: (x: 4pt, y: 8pt),
  stroke: none,
  fill: (x, y) => if y == 0 { pale },
  table.header([*Capability*], [*HB*], [*PF*], [*AC*], [*TPC*], [*MMT*], [*Minks*]),
  [Multi-role reuse],                       [×], [✓], [△], [✓], [✓], [✓],
  [Fine-grained, role-preserving sharing], [△], [△], [△], [△], [△], [✓],
  [Flexible relative decomposition],       [△], [✓], [△], [—], [—], [✓],
  [Composable relative interfaces],        [△], [✓], [△], [—], [—], [✓],
  [Automatic reassembly],                  [△], [△], [△], [—], [—], [✓],
  [Automatic structural conversions],      [✓], [×], [×], [—], [—], [✓],
  table.hline(stroke: .6pt + purple),
)
#v(5pt)
#text(size: 17pt)[
  ✓ Direct support #h(1fr) △ Manual adaptation #h(1fr)
  × Documented restriction #h(1fr) — N/A at this model level
]
#v(5pt)
#set text(size: 16pt)
#grid(columns: (auto, 1fr), column-gutter: 9pt, row-gutter: 8pt,
  [*HB*], [Hierarchy Builder generates packed hierarchies in Rocq. @cohenHierarchyBuilderAlgebraic2020],
  [*PF*], [PackageFormer varies which fields become parameters (prototype). @alhassyDoItYourselfModuleSystems2021 @al-hassyLanguageFeatureUnbundle2019],
  [*AC*], [Agda Context expresses dependencies in a parameter context. @alhassyDoItYourselfModuleSystems2021],
  [*TPC*], [Theory Presentation Combinators combine theories over a shared base (MathScheme). @caretteTheoryPresentationCombinators2012 @caretteBuildingDiamondsTheories2019],
  [*MMT*], [Diagram combinators act on theories and their morphisms. @ScalableModuleSystem2013 @rabeDiagramCombinatorsMMT2019],
)
#text(size: 14pt, fill: gray)[Provisional assessments from the short paper.]
]

= Design and Implementation

== Every feature from one core

// Vector figure from minks-itp-paper/body/figs/algebraic-component-model.tex.
#v(-20pt)
#block(height: 1fr, width: 100%)[
  #image("algebraic-component-model.pdf", width: 100%, height: 100%, fit: "contain",
    alt: "The ring hierarchy shares component keys for multiplication and introduces fresh keys for addition. Relative interfaces fix selected components and package the rest. IsRingOps fixes both operations; HasCommRing is illustrative.")
]

== Structure composition

#annotated-model(("rng", "monoid", "ring", "semigroup", "abgroup", "ab-export", "distrib"), (
  "M117 161 C117 145 72 152 72 137",
  "M23 367 V172 Q23 154 33 146 Q39 141 40 137",
  "M123 438 V252 C123 232 151 227 151 210 V197",
  "M241 80 Q226 80 226 96 V167 Q226 178 214 178 H185",
  (d: "M73 260 Q75 246 90 232 M112 205 L116 197", dash: "5 4"),
), "A multiplicative Semigroup, the additive components of HasAbGroup, and distributivity form Rng. Rng and Monoid then form Ring over their shared multiplicative semigroup.")

== Hierarchy construction

#annotated-model(("hierarchy",), (),
  "The left column shows the algebraic hierarchy. Solid arrows follow declared parents. The dashed edge reuses the additive group through its exported interface.")

== Structural conversions

#annotated-model(("ring", "rng", "monoid", "semigroup", "magma"), (
  "M73 137 C73 152 117 143 117 160",
  "M40 137 Q40 144 33 151 Q23 159 23 172 V366",
  "M100 128 Q105 142 119 142 H217 Q228 142 228 153 V527 Q228 537 218 537 H175",
  "M228 455 H164",
), "Ring coerces to each of its nine ancestors. Four targets already appear at left; the inset shows the five omitted from the overview.",
  other-ancestors: ("UMagma", "PointedMagma", "PointedSetC", "SetC", "TypeCarrier"))

== Relative decomposition

#annotated-model(("ring", "mul", "add", "ops", "decompose"), (
  "M523 175 H549",
), "Fix multiplication and addition in Ring. The remaining components form IsRingOps.")

== Reassembly with the ring’s own operations

#annotated-model(("ring", "mul", "add", "ops", "decompose", "reassemble"), (
  "M523 175 H549", "M549 194 H524",
), "Every ring supplies IsRingOps for its own multiplication and addition. Reassembling that witness over those same operations recovers the ring.")

== Reassembly of the additive group

#annotated-model(("ops", "add", "add-comm", "add-assoc", "zero", "add-unit", "neg", "ab-view"), (
  "M549 194 H524", "M524 290 H549",
), "Over the same setoid, take the fixed addition and project its commutativity, associativity, zero, unit laws and inverse from IsRingOps. Instance search assembles these six components into HasAbGroup.")

== A law for one chosen operation

#[
#set text(size: 23pt)
#code[```rocq
Minks.Mixin IsSemigroup (A : Type)
  extends HasMagma A
  := { mul_assoc : ∀ x y z,
         (x * y) * z ≈ x * (y * z) }.
```]
#v(18pt)
#key[extends] selects the multiplication and its equality.
]

== Same type, different keys

#[
#set text(size: 23pt)
#code[```rocq
hasZero : HasPoint A
hasOne  : HasPoint A
```]
#v(18pt)
Both select an element of $A$. A unit law must name the right one.
]

== Composing two structures over the same magma

#code[```rocq
Minks.Struct Monoid
  extends Semigroup, UMagma
  exports HasMonoid [carrier],
          IsMonoid [Magma],
          IsMonoidWithPoint [hasPoint, Magma].
```]
#v(16pt)
#align(center)[Both parents contribute laws about the same multiplication.]

== What an export fixes

#[
#set text(size: 23pt)
#table(columns: (1.4fr,1fr,1.65fr), inset:9pt,stroke:.6pt+purple,
  fill:(x,y)=>if y==0 { pale },
  [*Monoid export*],[*Given*],[*Still needed*],
  [`HasMonoid`],[$A$],[$≈$, $·$, associativity, unit, unit laws],
  [`IsMonoid`],[Magma],[Associativity, unit, unit laws],
  [`IsMonoidWithPoint`],[Magma, point],[Associativity, unit laws])
#v(18pt)
One Rocq class per row. Minks can reuse its remaining components.
]

== From a declaration to Rocq

#[
#set text(size: 23pt)
#entry([Mixin], [A Rocq class for a component and its dependencies.])
#v(14pt)
#entry([Struct], [A packed record with projections to its components and views of its parents.])
#v(14pt)
#entry([Export], [A class for the remaining components over a chosen base.])
#v(16pt)
#align(center)[Rocq-Elpi generates these declarations. The Rocq kernel checks them.]
]

== Using a relative interface

#[
#set text(size: 23pt)
#code[```rocq
Context (M : Monoid) `{I : !HasInverse M}.

Definition completed : Group := GroupOfIsGroup M _.
```]
#v(18pt)
#key[`_`] asks for `IsGroup M`. Its inverse comes from `I`.
]

= Applications

== From SetC to Field

#[
#set text(size: 23pt)
#algebra((
  SetC: (210, 326), Magma: (114, 291), PointedSetC: (302, 291),
  PointedMagma: (297, 255), Semigroup: (150, 221), UMagma: (305, 220),
  Monoid: (300, 184), Group: (265, 147), CommMagma: (0, 147),
  AbGroup: (241, 111), Rng: (150, 77), CommRng: (0, 43),
  Ring: (428, 43), CommRing: (238, 10), Field: (238, -24),
), size: 18pt, inset: 3.3pt)
]

== A rng uses the abelian group for addition

#[
#set text(size: 23pt)
#code[```rocq
Minks.Struct Rng
  extends Semigroup
  with  hasMagma as hasMul,
        [hasAdd, isAddComm, isAddAssoc, hasZero,
         isAddUnit, hasNeg] : HasAbGroup,
        isDistrib : IsDistributive
          [carrier, hasEquiv, hasAdd, hasMul].
```]
#v(15pt)
#align(center)[Multiplication is inherited. Addition comes from the abelian group.]
]

== From a commutative ring to a field

#[
#set text(size: 23pt)
#code[```rocq
Minks.Struct Field
  extends CommRing
  with hasFieldInverse : HasFieldInverse
         [carrier, hasZero, hasOne, hasEquiv, hasMul].
```]
#v(18pt)
#align(center)[$0 ≉ 1$ #h(1.8em) $("nz" : x ≉ 0) ==> x · "recip"(x, "nz") ≈ 1$]
#v(9pt)
#align(center)[The reciprocal takes a witness `nz` that $x ≉ 0$.]
]

== The field with two elements

#[
#set text(size: 24pt)
#entry([Carrier], [Booleans])
#v(10pt)
#entry([Addition], [XOR])
#v(10pt)
#entry([Multiplication], [AND])
#v(18pt)
#code[```rocq
Example one_plus_one
  : 1[F2] +[F2] 1[F2] = 0[F2] := eq_refl.
```]
#v(6pt)
#citepath(alg,[ModTwo.F2 · executable example])
]

== Two paths to a symmetric monoidal category

#[
#set text(size: 24pt)
// Vector figure from minks-itp-paper/body/figs/monoidal-hierarchy.tex.
#v(-20pt)
#block(height: 1fr, width: 100%)[
  #image("monoidal-hierarchy.pdf", width: 100%, height: 100%, fit: "contain",
    alt: "Bundled monoidal categories, their component dependencies, and the three overlapping interfaces exported over a fixed category.")
]
]

== What the two joins generate

#[
#set text(size: 24pt)
#code[```rocq
Minks.Struct MonoidalCat
  extends SemigroupalCat, PremonoidalCat
  exports HasMonoidal [carrier].

Minks.Struct SymMonoidalCat
  extends MonoidalCat, SymPremonoidalCat
  exports HasSymMonoidal [carrier].
```]
#v(12pt)
Both joins inherit their data. Only the parent lists and exports are needed.
]

== Monoid objects use the monoidal part

#[
#set text(size: 24pt)
#code[```rocq
Context (C : Cat) `{S : !HasSymMonoidal C}.
Definition monoids : Cat := MonoidCat C.
```]
#v(16pt)
The inferred `HasMonoidal C` uses the original tensor, associator and unitors.
#v(10pt)
#citepath("tests/category/MonoidalExports.v",[Five component checks by eq_refl])
]

= Conclusion and Discussion

== What the case studies show

#[
#set text(size: 24pt)
#entry([In Cats], [51 mixins and 32 structures across 47 theory files.])
#v(17pt)
#entry([Shared roles], [A ring keeps addition and multiplication distinct. The monoidal parents share one tensor.])
#v(17pt)
#entry([Open], [Prove that elaboration preserves component sharing.])
#v(22pt)
#text(size:15pt)[#link("https://github.com/Godalin/minks-itp-paper/issues/1")[Paper outline] · #citepath("minks/doc/formal-semantics.pdf",[Formal specification]) · #citepath(mon+"Monoidal.v",[Cats at cf756763])]
]

== References

#[
#set text(size: 16pt, lang: "en")
#set par(justify: false, leading: .35em)
#set block(spacing: 5pt)
  // Snapshots from minks-itp-paper/body, refreshed manually.
#bibliography(("bib/Rocq.bib", "bib/Manual.bib"), title: none, style: "ieee")
]
