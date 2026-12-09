# Ruby – Demo-Code zum Bericht

## Inhalt

* Lauffähige Beispiele zu allen Konzepten aus `Ruby-Bericht.pdf`.
* Zusätzliche Beispiele rund um die Grundlagen, Sigils, Mixins, Metaprogrammierung und Continuations & Fibers
* 7 PCP-Übungen aus Prolog, Clojure oder C, in Ruby umgesetzt

## Setup

Ruby **4.0** (getestet mit 4.0.10), keine Gems nötig.

- Windows: [RubyInstaller](https://rubyinstaller.org/)
- macOS/Linux: `rbenv`, `asdf` oder Paketmanager

Siehe auch: [Offizielle Installationsanleitung von Ruby](https://www.ruby-lang.org/de/documentation/installation/)

```sh
ruby 05_continuations/callcc.rb    # ein einzelnes Beispiel
ruby run_all.rb                    # alle Beispiele (prüft, dass alles fehlerfrei läuft)
ruby run_all.rb 03                 # nur Ordner 03_…
```

## Struktur

| Ordner / Datei                      | Bericht  | Was man daran lernt                                                                                              |
|-------------------------------------|----------|------------------------------------------------------------------------------------------------------------------|
| **01_grundlagen/**                  | Kap. 2   |                                                                                                                  |
| `typsystem.rb`                      |          | alles ist ein Objekt, Operatoren als Methoden, dynamisch, aber stark typisiert, Duck Typing                      |
| `kontrollstrukturen.rb`             |          | `unless`/`until`, nachgestellte Bedingungen, `case/when` mit `===`, Pattern Matching (`case/in`)                 |
| `datenstrukturen.rb`                |          | Literale, Symbol vs. String, Enumerable-Ketten, `lazy`                                                           |
| **02_sigils/**                      | Kap. 3.1 |                                                                                                                  |
| `sigils.rb`                         |          | `@`, `@@`, `$`, Konstanten, Suffixe `?` `!` `=`, Tippfehler-Falle (`nil`) & `@@`-Vererbungsfalle                 |
| **03_oo_mixins/**                   | Kap. 3.2 |                                                                                                                  |
| `vererbung_mixins.rb`               |          | Einfachvererbung, `Comparable` aus einem `<=>`, Method Lookup Chain (`ancestors`)                                |
| `eigenes_enumerable.rb`             |          | nur `each` schreiben und die ganze Enumerable-API erhalten                                                       |
| `singleton_klassen.rb`              |          | Klassen als Objekte, Singleton-Methoden (`def s.schrei`), warum es kein `static` braucht                         |
| `offene_klassen.rb`                 |          | Monkey Patching (`5.minuten`), globale Gefahr (`String#length`), Refinements als lokale Lösung                   |
| **04_metaprogrammierung/**          | Kap. 3.3 |                                                                                                                  |
| `define_method.rb`                  |          | Methodenfamilien zur Laufzeit aus Daten erzeugen                                                                 |
| `ghost_methods.rb`                  |          | `Roman.XIV`, Methodenname als Abfrage (`find_by_*`), `respond_to_missing?` & Preis von Ghost Methods             |
| `send_und_hooks.rb`                 |          | `send` vs. `public_send`, Klassen-Hook `inherited`                                                               |
| `pizza_dsl.rb`                      |          | Interne DSL mit `instance_eval`, die Kehrseite (anderes `self`), Alternative `yield self`                        |
| **05_continuations/**               | Kap. 3.4 |                                                                                                                  |
| `callcc.rb`                         |          | `callcc`-Grundprinzip, Bomben-Savegame (`waehle`), eigenes `break`, Backtracking mit `amb` (wie Prolog)          |
| `fibers.rb`                         |          | Fibonacci-Fiber (`yield`/`resume`), `Enumerator#next`, kooperatives Multitasking                                 |
| **06_pcp_uebungen/**                | Kap. 4   | Gelöste Aufgaben aus den PCP-Wochenübungen (SW01–SW07) in Ruby                                                   |
| `sw01_aufg01_goto_und_rekursion.rb` |          | C-Übung SW01: `goto` nachgebaut mit `callcc`, `for` vs. Range-Block, Rekursion                                   |
| `sw01_aufg03_adt_stack.rb`          |          | Java-Übung SW01: verketteter Stack mit Vererbung, Mixins (`Enumerable`, `Comparable`), Singleton-Klasse & Sigils |
| `sw02_aufg04_karte_faerben.rb`      |          | Prolog-Übung SW02: Zentralschweizer Kantone färben mit `repeated_permutation` & `lazy`                           |
| `sw06_aufg06_stack_maschine.rb`     |          | Clojure-Übung SW06: Stack-Maschine per `send`, `define_method` und interner DSL (`instance_eval`)                |
| `sw07_aufg03_unendliche_folgen.rb`  |          | Clojure-Übung SW07: unendliche Zahlenfolgen mit `Fiber` sowie `Enumerator.produce` & `lazy`                      |
| `sw07_aufg06_expression_tree.rb`    |          | Clojure-Übung SW07: unveränderliche AST-Knoten (`Data.define`), Pattern Matching (`case/in`) & Compiler          |
| `sw07_aufg07_telefonverzeichnis.rb` |          | Clojure-Übung SW07: globale Variable `$phone_dir`, `!`-Konvention bei Mutation vs. funktionale Variante          |
| **99_presentation_examples/**       | -        | Herauskopierte Code-Snippets aus obigen Files für die Präsentation                                               |

## Hinweise

- `05_continuations/callcc.rb` gibt beim Start die Warnung `callcc is obsolete; use Fiber instead` aus. Das ist so
  gewollt (siehe Bericht).
- `03_oo_mixins/offene_klassen.rb` überschreibt kurz `String#length`, um die Gefahr von Monkey Patching zu zeigen und
  repariert es danach wieder.
