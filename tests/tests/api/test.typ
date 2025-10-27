// API coverage test ensuring every public helper supports its parameters.

#import "/src/lib.typ": article, version

#if type(version()) != str [
  #panic("Version helper must return a string.")
]

#if version() != "0.1.0" [
  #panic("Update API test when bumping the package version.")
]

// Basic behaviour.
#assert(article("owl") == "an")
#assert(article("fox") == "a")
#assert(article("RF module") == "an")

// capitalised form via parameter.
#assert(article("owl", capitalized: true) == "An")
#assert(article("fox", capitalized: true) == "A")
#assert(article("RF module", capitalized: true) == "An")

// Trimming and robustness.
#assert(article("  apple  ") == "an")
#assert(article("  user  ") == "a")
#assert(article("   ") == none)
#assert(article(none) == none)

API surface exercised successfully.
