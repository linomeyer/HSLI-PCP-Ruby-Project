# Ruby – Demo-Code zum Bericht

Lauffähige Beispiele zu allen Konzepten aus `Ruby-Bericht.md`. Jedes Skript beginnt mit dem
Beispiel aus dem Bericht und beleuchtet dann die Ideen dahinter genauer.

## Wie die Beispiele zu lesen sind

Die Skripte sind als kommentierter Code gedacht, den man **liest**. Ergebnisse stehen direkt
als Kommentar hinter dem Ausdruck:

```ruby
[1, 2, 3].map { |n| n * 2 }   #=> [2, 4, 6]
```

Fehlerfälle stehen auskommentiert daneben (`# "5" + 5   # TypeError ...`). Beim Ausführen
gibt ein Skript nur dort etwas aus, wo die Reihenfolge der Abläufe interessant ist
(Continuations, Fibers, `prepend`, Hooks). Alle `#=>`-Kommentare sind gegen Ruby 4.0 geprüft.

## Setup

- Ruby **4.0** (getestet mit 4.0.10), keine Gems nötig.
  - Windows: [RubyInstaller](https://rubyinstaller.org/) · macOS/Linux: `rbenv`, `asdf` oder Paketmanager

```sh
ruby 05_continuations/callcc.rb    # ein einzelnes Beispiel
ruby run_all.rb                    # alle Beispiele (prüft, dass alles fehlerfrei läuft)
ruby run_all.rb 03                 # nur Ordner 03_…
```

## Struktur

| Ordner / Datei | Bericht | Was man daran lernt |
|---|---|---|
| **01_grundlagen/** | Kap. 2 | |
| `typsystem.rb` | | alles ist ein Objekt, Operatoren als Methoden, dynamisch, aber stark typisiert, Duck Typing |
| `kontrollstrukturen.rb` | | `unless`/`until`, `case/when` mit `===`, Pattern Matching (Guards, Find-Pattern, `deconstruct`) |
| `datenstrukturen.rb` | | Literale, Symbol vs. String, Enumerable-Ketten, `lazy`, `!`-Konvention |
| **02_sigils/** | Kap. 3.1 | |
| `sigils.rb` | | `@`, `@@`, `$`, Konstanten, `defined?`, Falle bei `@@` in Unterklassen, Suffixe `?` `!` `=` |
| **03_oo_mixins/** | Kap. 3.2 | |
| `vererbung_mixins.rb` | | `Comparable` aus einem `<=>`, Method Lookup Chain, `protected`, `prepend` |
| `eigenes_enumerable.rb` | | nur `each` schreiben und die ganze Enumerable-API erhalten |
| `singleton_klassen.rb` | | Klassen als Objekte, Singleton-Methoden, warum es kein «static» gibt, `extend` |
| `offene_klassen.rb` | | Monkey Patching, seine Gefahr, Refinements als Lösung |
| **04_metaprogrammierung/** | Kap. 3.3 | |
| `define_method.rb` | | Methodenfamilien aus Daten erzeugen, Closure vs. Scope Gate (`def`) |
| `ghost_methods.rb` | | `Roman.XIV`, Methodenname als Abfrage (`find_by_*`), Dynamic Proxy, Preis von Ghost Methods |
| `send_und_hooks.rb` | | `send` vs. `public_send`, Hooks `inherited`, `included`, `method_added` |
| `pizza_dsl.rb` | | DSL mit `instance_eval`, die Kehrseite (anderes `self`), Alternative `yield self` |
| **05_continuations/** | Kap. 3.4 | |
| `callcc.rb` | | Schleife per Continuation, eigenes `break`, Backtracking mit `amb` (Logikrätsel wie in Prolog) |
| `fibers.rb` | | Fibonacci-Fiber, Werte in beide Richtungen, Enumerator, kooperatives Multitasking |
| **06_pcp_uebungen/** | Kap. 4 | Gelöste Aufgaben aus den PCP-Wochenübungen (SW01–SW07) in Ruby |
| `sw01_aufg01_goto_und_rekursion.rb` | | C-Übung SW01: `goto` nachgebaut mit `callcc`, `for` vs. Range-Block, Rekursion |
| `sw01_aufg03_adt_stack.rb` | | Java-Übung SW01: verketteter Stack mit Vererbung, Mixins (`Enumerable`, `Comparable`), Singleton-Klasse & Sigils |
| `sw02_aufg04_karte_faerben.rb` | | Prolog-Übung SW02: Zentralschweizer Kantone färben mit `repeated_permutation` & `lazy` |
| `sw06_aufg06_stack_maschine.rb` | | Clojure-Übung SW06: Stack-Maschine per `send`, `define_method` und interner DSL (`instance_eval`) |
| `sw07_aufg03_unendliche_folgen.rb` | | Clojure-Übung SW07: unendliche Zahlenfolgen mit `Fiber` sowie `Enumerator.produce` & `lazy` |
| `sw07_aufg06_expression_tree.rb` | | Clojure-Übung SW07: unveränderliche AST-Knoten (`Data.define`), Pattern Matching (`case/in`) & Compiler |
| `sw07_aufg07_telefonverzeichnis.rb` | | Clojure-Übung SW07: globale Variable `$phone_dir`, `!`-Konvention bei Mutation vs. funktionale Variante |

## Hinweise

- `05_continuations/callcc.rb` gibt beim Start die Warnung `callcc is obsolete; use Fiber instead` aus. Das ist so gewollt (siehe Bericht).
- `03_oo_mixins/offene_klassen.rb` überschreibt kurz `String#length`, um die Gefahr von Monkey Patching zu zeigen, und repariert es danach wieder.
