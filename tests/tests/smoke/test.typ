// Smoke test to ensure fundamental API surface remains intact.

#import "/src/lib.typ": article, version

#if version() != "0.1.0" [
  #panic("Update smoke test when bumping the package version.")
]

#let assert-eq(label, actual, expected) = if actual != expected [
  #panic(
    label
      + " mismatch.\nExpected: "
      + repr(expected)
      + "\nReceived: "
      + repr(actual),
  )
]

#assert-eq("apple article", article("apple"), "an")
#assert-eq("user article", article("user"), "a")
#assert-eq("capitalized an", article("umbrella", capitalized: true), "An")
#assert-eq("capitalized a", article("user", capitalized: true), "A")
#assert(article(none) == none)
#assert(article("   ") == none)

The package compiled successfully.
