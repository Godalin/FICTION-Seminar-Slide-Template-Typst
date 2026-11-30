// Compile in this directory: typst compile main.typ minks.pdf
// The local FICTION Seminar template and logos come from the PTree seminar.
#import "template.typ": *
#import "figs/component-features.typ" as model
#import "figs/algebra.typ" as algebra
#import "figs/lattice.typ" as lattice
#import "@preview/touying:0.7.4": touying-set-config

#let purple = rgb("#58318c")
#let pale = rgb("#f3eef9")
#let green = rgb("#26734d")
#let key(x) = text(fill: purple, weight: "bold", x)
#let panel(x) = block(width: 100%, inset: 12pt, radius: 5pt,
  fill: pale, stroke: .8pt + purple, x)
#let code(x) = panel(text(size: 21pt, x))
#let entry(label, content) = grid(columns: (27%, 1fr), gutter: 14pt,
  key(label), content)

#let motivation(formula, question) = {
  v(1fr)
  align(center, text(size: 29pt, fill: purple, formula))
  v(15pt)
  align(center, text(size: 28pt, question))
  v(1fr)
}

#show: seminar.with(
  title: [Minks: (De)Composing Dependent Mathematical Structures in Rocq],
  authors: (
    (name: "Linyu Yang", email: "linyu.yang@zju.edu.cn", presenter: true),
  ),
  date: [December 2026], outline_: false)

#show: touying-set-config.with((new-section-slide-fn: none,))

= Introduction

== Maintaining Mathematical Hierarchies

#[
#set text(size: 23pt)
#set par(justify: false)
#v(1fr)
#entry([Why It Matters], [A hierarchy lets us prove a theorem once and reuse it in every structure that supplies its assumptions.])
#v(24pt)
#entry([Why It Is Hard], [As a library evolves, we must track which operations its structures share and keep the laws and conversions that depend on them consistent.])
#v(1fr)
]

== Multi-Role Reuse

#motivation(
  $ underbrace("Rng"(a, m), "addition and multiplication")
    + underbrace("Monoid"(m), "same multiplication") ==> "Ring" $,
  [How can the two parents share multiplication \
   while keeping addition distinct?],
)

== Fine-Grained, Role-Preserving Sharing

#motivation(
  $ "CommRing" &--> "Ring" --> "Rng" \
    "CommRing" &--> "CommRng" --> "Rng" $,
  [Do both paths recover the same addition \
   and the same multiplication?],
)

== Automatic Structural Conversions

#motivation(
  $ R : "Ring" quad ==> quad R : "Magma" $,
  [Can a theorem about multiplication \
   accept the ring directly?],
)

== Flexible Relative Decomposition

#motivation(
  $ "Ring" arrow.r.bar underbrace((m, a), "fixed operations"), quad underbrace("IsRingOps"(m, a), "remaining data and laws") $,
  [With multiplication and addition fixed, \
   what else makes a ring?],
)

== Automatic Reassembly

#motivation(
  $ m + a + underbrace("IsRingOps"(m, a), "remaining data and laws") ==> "Ring" $,
  [Can we recover the ring \
   without filling its fields again?],
)

== Composable Relative Interfaces

#motivation(
  $ underbrace(a, "fixed addition") + "IsRingOps"(m, a) ==> "HasAbGroup"(A, approx) $,
  [Can the ring witness supply an abelian group \
   for this very addition?],
)

== From SetC to Monoid

#algebra.to-monoid(purple, pale)

= Background and Related Work

== Comparing Structure-Management Tools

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
  [Multi-Role Reuse],                       [×], [✓], [△], [✓], [✓], [✓],
  [Fine-Grained, Role-Preserving Sharing], [△], [△], [△], [△], [△], [✓],
  [Automatic Structural Conversions],      [✓], [×], [×], [—], [—], [✓],
  [Flexible Relative Decomposition],       [△], [✓], [△], [—], [—], [✓],
  [Automatic Reassembly],                  [△], [△], [△], [—], [—], [✓],
  [Composable Relative Interfaces],        [△], [✓], [△], [—], [—], [✓],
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

== From Inheritance to Component Identity

#[
#set text(size: 22pt)
#set par(justify: false)
#align(center, text(size: 27pt)[
  $ underbrace((A, +, 0), "additive monoid") arrow.l "Ring" arrow.r
    underbrace((A, times, 1), "multiplicative monoid") $
])
#v(16pt)
#let down = grid.cell(colspan: 2, align: center, text(size: 26pt, fill: purple)[$⇓$])
#grid(columns: (27%, 1fr), column-gutter: 14pt, row-gutter: 14pt,
  align: (center + horizon, left + horizon),
  key([Single Inheritance]), [A ring has two monoid views. Single inheritance gives it only one parent. We must encode the other view by hand, making the two roles asymmetric.],
  down,
  key([HB Mixins]), [HB adds new components as mixins. Adding the same mixin twice on one carrier requires extra encoding.],
  down,
  key([Minks Keys]), [Two keys, `hasAdd` and `hasMul`, identify two instances of `HasMagma`. Each law refers to the instance it needs.],
)
]

== Every Feature from One Core

// Vector figure from minks-itp-paper/body/figs/algebraic-component-model.tex.
#v(-20pt)
#block(height: 1fr, width: 100%)[
  #image("figs/algebraic-component-model.pdf", width: 100%, height: 100%, fit: "contain",
    alt: "The ring hierarchy shares component keys for multiplication and introduces fresh keys for addition. Relative interfaces fix selected components and package the rest. IsRingOps fixes both operations; HasCommRing is illustrative.")
]

== Structure Composition

#model.composition()

== Hierarchy Construction

#model.hierarchy()

== Structural Conversions

#model.conversions()

== Relative Decomposition

#model.decomposition()

== Reassembly with the Ring’s Own Operations

#model.ring-reassembly()

== Reassembly of the Additive Group

#model.additive-reassembly()

= Applications

== The Full Hierarchy from SetC to Field

#[
#set text(size: 23pt)
#algebra.to-field(purple, pale)
]

== Semigroup, UMagma, and Monoid

#[
#set par(leading: 5pt)
#code[```rocq
Minks.Mixin IsSemigroup (A : Type)
  extends HasMagma A
  := { mul_assoc : ∀ x y z, (x * y) * z ≈ x * (y * z) }.

Minks.Struct Semigroup
  extends Magma
  with  isSemigroup : IsSemigroup.

Minks.Struct UMagma
  extends PointedMagma
  with  isUnitAt : IsUnitAt.
```]
#code[```rocq
Minks.Struct Monoid
  extends Semigroup, UMagma
  exports HasMonoid [carrier],
          IsMonoid [Magma],
          IsMonoidWithPoint [hasPoint, Magma].
```]
]

== Group and AbGroup

#code[```rocq
Minks.Struct Group
  extends Monoid
  with  hasInverse : HasInverse
  exports HasGroup [carrier],
          IsGroup [Monoid].
```]
#v(8pt)
#code[```rocq
Minks.Struct AbGroup
  extends CommMagma, Group
  exports HasAbGroup [hasEquiv],
          IsAbGroupAt [hasMagma, hasPoint].
```]

== Rng and CommRing

#[
#set par(leading: 5pt)
#code[```rocq
Minks.Struct Rng
  extends Semigroup
  with  hasMagma as hasMul,
        [hasAdd, isAddComm, isAddAssoc, hasZero,
          isAddUnit, hasNeg] : HasAbGroup,
        isDistrib : IsDistributive
          [carrier, hasEquiv, hasAdd, hasMul].
```]
#code[```rocq
Minks.Struct CommRing
  extends Ring, CommRng.
```]
#code[```rocq
Minks.Struct Ring
  extends Rng, Monoid
  with  hasPoint as hasOne
  exports IsRingOps [hasMul, hasAdd].
```]
]

== The Lattice Hierarchy

#lattice.hierarchy(purple, pale)

== Real-World Case Study: Rocq-Cats

#[
#set text(size: 24pt)
// Vector figure from minks-itp-paper/body/figs/monoidal-hierarchy.tex.
#v(-20pt)
#block(height: 1fr, width: 100%)[
  #image("figs/monoidal-hierarchy.pdf", width: 100%, height: 100%, fit: "contain",
    alt: "Bundled monoidal categories, their component dependencies, and the three overlapping interfaces exported over a fixed category.")
]
]

== From MagmoidalCat to MonoidalCat

#[
#set par(leading: 5pt)
#code[```rocq
Minks.Struct MagmoidalCat
  extends BinoidalCat
  with  interchange as isMagmoidal : IsMagmoidal.

Minks.Struct SemigroupalCat
  extends MagmoidalCat
  with  associator : HasTensorAssoc.

Minks.Struct PremonoidalCat
  extends BinoidalCat
  with  associator : HasTensorAssoc,
        unitors : HasTensorUnitors,
        isPremonoidal : IsPremonoidal.

Minks.Struct MonoidalCat
  extends SemigroupalCat, PremonoidalCat
  exports HasMonoidal [carrier].
```]
]

= Conclusion and Discussion

== Summary

#[
#set text(size: 22pt)
#set par(justify: false)
#key[One Component Model, Six Capabilities]
#[
#set text(size: 19pt)
#grid(columns: (0.96fr, 1.04fr), column-gutter: 12pt, row-gutter: 10pt,
  [Multi-Role Reuse], [Fine-Grained, Role-Preserving Sharing],
  [Automatic Structural Conversions], [Flexible Relative Decomposition],
  [Automatic Reassembly], [Composable Relative Interfaces],
)
]
#v(8pt)
#key[Application: Rocq-Cats]

// Integrated Cats (typeprop, 1956fe19). Count declarations under theories/.
Across 619 theory files, 47 use Minks to declare *51 mixins* and
*32 structs*.
#v(8pt)
#key[Future Work]

#[
#set text(size: 19pt)
#set list(spacing: 8pt)
- Formally prove confluence and correctness of the translation to Rocq.
- Infer each new structure’s place in the hierarchy and automatically register the most appropriate coercions.
- Support non-forgetful conversions with `Derive`.
]
#v(8pt)
#key[Publication Plan] #h(8pt) #text(size: 19pt)[ITP short paper, followed by a full-length paper.]
]

== References

#[
#set text(size: 16pt, lang: "en")
#set par(justify: false, leading: .35em)
#set block(spacing: 5pt)
  // Snapshots from minks-itp-paper/body, refreshed manually.
#bibliography(("bib/Rocq.bib", "bib/Manual.bib"), title: none, style: "ieee")
]
