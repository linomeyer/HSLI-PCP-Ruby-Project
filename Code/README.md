# Ruby – Demo-Code zum Bericht

Lauffähige Beispiele zu allen Konzepten aus `Ruby-Bericht.md`. Jedes Skript enthält
zuerst das Beispiel aus dem Bericht und denkt es dann weiter.

## Setup

- Ruby **4.0** (getestet mit 4.0.10). Ab Ruby 3.4 laufen fast alle Beispiele; `it` als Blockparameter braucht ≥ 3.4.
  - Windows: [RubyInstaller](https://rubyinstaller.org/) · macOS/Linux: `rbenv`, `asdf` oder Paketmanager
- Keine Gems nötig, nur die Standardbibliothek.

```sh
ruby -v                                   # Version prüfen
ruby 02_oo_mixins/vererbung_mixins.rb     # ein einzelnes Beispiel
ruby run_all.rb                           # alle Beispiele
ruby run_all.rb 03                        # nur Kapitel 3.2 (Ordner 03_…)
```

## Struktur

| Ordner / Datei | Bericht | Inhalt |
|---|---|---|
| **01_grundlagen/** | Kap. 2 | |
| `typsystem.rb` | | alles ist ein Objekt, Operatoren als Methoden, dynamisch und stark typisiert, Duck Typing |
| `kontrollstrukturen.rb` | | `unless`/`until`, Modifier, `case/when` mit `===`, Pattern Matching (Guards, Find-Pattern, `deconstruct_keys`, `=>`) |
| `datenstrukturen.rb` | | Array, Hash, Range, Symbol, String, Enumerable (`tally`, `group_by`, `lazy`) |
| **02_oo_mixins/** | Kap. 3.1 | |
| `vererbung_mixins.rb` | | `Person`/`Student` mit `Comparable` und `Begruessbar`, Lookup Chain, `protected`/`private`, `prepend` für Logging und ein generisches `memoize` |
| `eigenes_enumerable.rb` | | eigene Collection mit nur `each` → ganze Enumerable-API, unendliche Primzahlen-Collection mit `lazy` |
| `singleton_klassen.rb` | | Klassen als Objekte, `def s.schrei`, `class << self`, Klassen-Instanzvariablen, `extend`, Test-Stubs |
| `offene_klassen.rb` | | Monkey Patching (und seine Gefahr), Refinements, eine Zeit-DSL à la `5.minutes` |
| **03_metaprogrammierung/** | Kap. 3.2 | |
| `define_method.rb` | | `attr_accessor` nachgebaut, typisierte Attribute mit Validierung, Methodenfamilien, `define_method` als Closure |
| `ghost_methods.rb` | | `Roman.XIV` vollständig, Rails-artige `find_by_name_and_stadt`, Dynamic Proxy mit `BasicObject` |
| `send_und_hooks.rb` | | `send` vs. `public_send`, Kommando-Interpreter, Hooks `inherited` (Plugin-Registry), `included` (Concern-Muster), `method_added` (automatische Zeitmessung) |
| `pizza_dsl.rb` | | Pizza-DSL aus dem Bericht, erweitert zur Bestell-DSL mit Verschachtelung, Vorlagen, Preisen und Validierung |
| **04_continuations/** | Kap. 3.3 | |
| `callcc.rb` | | Schleife per Continuation, Early Exit, `throw/catch` nachgebaut, **Backtracking mit `amb`** (Pythagoras, Logikrätsel à la Prolog) |
| `fibers.rb` | | Fibonacci-Fiber, `resume`/`yield`-Ablauf, `Enumerator`, Fiber-Pipeline, Mini-Scheduler (kooperatives Multitasking) |
| **05_sigils/** | Kap. 3.4 | |
| `sigils.rb` | | `@`, `@@`, `$`, Konstanten, Symbole, `defined?`, Falle bei `@@` in Unterklassen, Suffixe `?` `!` `=` |
| **06_bloecke/** | Kap. 3.5 | |
| `bloecke.rb` | | `yield`, eigene Kontrollstrukturen (Retry, `while`), Ressourcen-Handling mit `ensure`, Closures, Currying, Proc vs. Lambda, `&`-Umwandlungen, Komposition mit `>>` |

## Hinweise

- `04_continuations/callcc.rb` gibt beim Start die Warnung `callcc is obsolete; use Fiber instead` aus. Das ist so gewollt (siehe Bericht).
- `02_oo_mixins/offene_klassen.rb` überschreibt kurz `String#length`, um die Gefahr von Monkey Patching zu zeigen, und repariert es danach wieder.
