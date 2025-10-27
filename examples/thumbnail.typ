// Thumbnail render for the aoran package using the `article` helper.

#import "/src/lib.typ": article, version

#set page(
  width: 110pt,
  height: auto,
  margin: 14pt,
)

#let samples = ("ukulele", "umbrella", "user")
#let lines = samples.map(word => article(word, capitalized: true) + " " + word)

#box(
  fill: rgb("1e1e1e"),
  width: auto,
  inset: 12pt,
  radius: 12pt,
  stroke: none,
  [
    #text(size: 24pt, weight: "bold", fill: rgb("f5f5f5"))[`a||an`]
    #v(3pt)
    #text(size: 10pt, fill: rgb("d1d1d1"))[ #(lines.join("\n")) ]
    #v(8pt)
    #text(size: 9pt, fill: rgb("aaaaaa"))[v#version()]
  ],
)
