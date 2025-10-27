// Basic usage example for the aoran package.

// When developing locally, use a workspace-relative import:
#import "/src/lib.typ": article, version

// Once published, replace with:
// #import "@preview/aoran:0.1.0": article, version

#set document(title: "aoran basic usage")

#let words = ("apple", "ukulele", "user experience", "RF module", "hourglass")

= Getting Started

The `article` helper returns `"a"` or `"an"` (optionally capitalised) for a
given string. Combine it with any content you like:

#for word in words [
  - #(article(word)) #(word)
]

= Capitalised Form

Use the `capitalized: true` parameter for sentence starts:

#let title = "umbrella"
#article(title, capitalized: true) umbrella makes a bold statement.

= Version

This example was rendered against version #version().
