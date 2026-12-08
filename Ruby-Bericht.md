# Ruby: «Alles ist ein Objekt und alles darf man ändern»

PCP Team-Projekt HS 2026, Luca Bucher & Lino Meyer

## 1. Geschichte und Verbreitung

Ruby wurde ab 1993 von Yukihiro «Matz» Matsumoto in Japan entwickelt und 1995 veröffentlicht. Matz wollte eine Sprache schaffen, die mächtiger als Perl und konsequenter objektorientiert als Python ist. Vor allem sollte sie beim Programmieren aber Spass machen und möglichst intuitiv funktionieren (*Principle of Least Surprise*). Den grossen Durchbruch hatte Ruby 2004 mit dem Web-Framework Ruby on Rails, auf dem bis heute die Kernplattformen von GitHub, Shopify und GitLab laufen. Daneben begegnet man Ruby oft bei DevOps- und Security-Werkzeugen wie dem macOS-Paketmanager Homebrew, Fastlane oder Metasploit. Im Buch *Seven Languages in Seven Weeks* wird Ruby passend mit Mary Poppins verglichen: freundlich, hilfsbereit, ein bisschen magisch und mit viel syntaktischem Zucker. Unsere Beispiele basieren auf Ruby 4.0 (veröffentlicht im Dezember 2025).

## 2. Grundlagen der Sprache

Ruby ist dynamisch, aber stark typisiert. Typen werden also erst zur Laufzeit geprüft, es gibt aber keine stillen Umwandlungen wie in JavaScript: `"5" + 5` bricht sofort mit einem `TypeError` ab. Statt auf Interfaces setzt Ruby auf Duck Typing, entscheidend ist also nur, welche Methoden ein Objekt versteht, nicht welches Interface es implementiert. Primitive Datentypen wie `int` in Java existieren nicht. Selbst Zahlen (`5`), `true` und `nil` sind normale Objekte und eine Rechnung wie `3 + 4` ist eigentlich der Methodenaufruf `3.+(4)`. Wer bei grossen Projekten trotzdem statische Typen möchte, kann diese über externe Tools wie RBS oder Sorbet nachrüsten.

Vom Programmiermodell her verbindet Ruby einen rein objektorientierten Kern (nach dem Vorbild von Smalltalk) mit vielen funktionalen Elementen wie Blöcken, Closures und Lambdas. Ausgeführt wird der Code interpretiert. Die Standard-Implementierung CRuby übersetzt den Quelltext in Bytecode für die virtuelle Maschine YARV, wobei der integrierte JIT-Compiler YJIT häufig genutzten Code spürbar beschleunigt (alternativ läuft JRuby auf der JVM).

Bei den Kontrollstrukturen bietet Ruby neben `if` und `while` auch die Gegenstücke `unless` und `until`, die man zur besseren Lesbarkeit auch hinter eine Anweisung stellen kann (`puts "kalt" unless warm?`). Seit Ruby 3.0 gibt es zudem strukturelles Pattern Matching mit `case/in`. Die wichtigsten Datenstrukturen wie `Array`, `Hash`, `Range` (`1..10`) und `Symbol` (`:name`) sind direkt mit eigenen Literalen eingebaut und über das Modul `Enumerable` stehen auf allen Collections über 60 Methoden wie `map`, `select` oder `sum` bereit (siehe `Code/01_grundlagen/` sowie `Code/06_pcp_uebungen/sw07_aufg06_expression_tree.rb`).

## 3. Ausgewählte Sprachkonzepte

### 3.1 Sigils und Namenskonventionen

Unter Sigils versteht man Präfix-Zeichen vor Variablennamen. Während sie in Perl den Datentyp angeben, sieht man an ihnen in Ruby direkt den Gültigkeitsbereich einer Variable:

| Schreibweise | Bedeutung | Beispiel |
|---|---|---|
| kein Präfix | lokale Variable oder Methode | `schritt = 1` |
| `@` | Instanzvariable (gehört zu einem einzelnen Objekt, immer privat) | `@count` |
| `@@` | Klassenvariable (geteilt über die Klasse und alle Unterklassen) | `@@total` |
| `$` | globale Variable (im ganzen Programm sichtbar) | `$stdout`, `$save` |
| Grossbuchstabe | Konstante bzw. Klassenname (`MAX`, `Person`)  | `MAX = 3` |

Auch bei Methodennamen gehören bestimmte Endungen fest zur Sprache: Ein `?` steht für Methoden mit Wahrheitswert (`voll?`), ein `!` warnt vor Methoden, die das Objekt direkt verändern (`sort!` sortiert das bestehende Array, `sort` gibt eine Kopie zurück) und `=` kennzeichnet Setter (`a.name = "A"` ruft intern die Methode `name=` auf).

Im Vergleich zu Java spart man sich dadurch alle Felddeklarationen und jedes `this.`. Beim Programmieren sind uns aber zwei typische Stolperfallen aufgefallen, die wir in `Code/02_sigils/sigils.rb` genauer zeigen. Erstens liefert eine noch nie gesetzte Instanzvariable keinen Fehler, sondern einfach `nil`, wodurch Tippfehler wie `@cuont` leicht unbemerkt bleiben. Zweitens existiert eine `@@`-Variable nur ein einziges Mal für den gesamten Vererbungsbaum. Überschreibt `Hund < Tier` den Wert von `@@geraeusch`, ändert er sich gleichzeitig auch für `Katze < Tier`. In der Praxis verwendet man auf Klassenebene deshalb meist normale `@`-Variablen, da jede Klasse selbst ein eigenes Objekt ist.

### 3.2 Mixins, Singleton-Klassen und Monkey Patching

Wie Java erlaubt Ruby bei Klassen nur Einfachvererbung (`class Student < Person`). Um trotzdem Code über Klassengrenzen hinweg zu teilen, nutzt Ruby Module als sogenannte Mixins (`include`). Anders als klassische Java-Interfaces bringen Module fertige Methoden mit, die in die Suchkette (`ancestors`) der Klasse gehängt werden. Implementiert eine eigene Klasse nur den Vergleichsoperator `<=>` und bindet `Comparable` ein, funktionieren `<`, `==`, `>` und `between?` sofort automatisch.

Ausserdem besitzt jedes Objekt im Hintergrund eine eigene, versteckte Singleton-Klasse. Damit kann man Methoden definieren, die wirklich nur ein einziges Objekt hat (z.B. `def s.schrei` auf einem einzelnen String). Aus demselben Grund braucht Ruby kein Schlüsselwort `static`. Eine Klassenmethode `def self.foo` ist einfach eine Methode in der Singleton-Klasse des Klassenobjekts.

Noch ungewohnter aus Java-Sicht ist, dass Klassen in Ruby nie abgeschlossen sind. Selbst eingebaute Klassen wie `Integer` oder `String` lassen sich jederzeit wieder öffnen und umbauen (*Monkey Patching*). Das ermöglicht sehr lesbaren Code wie `5.minuten` (oder `3.days.ago` in Rails), ist aber gefährlich, weil solche Änderungen global im gesamten Prozess gelten. Überschreibt man etwa `String#length`, betrifft das sofort auch fremde Bibliotheken. Abhilfe schaffen *Refinements*, die eine Erweiterung mit `using` lokal auf die aktuelle Datei oder das aktuelle Modul begrenzen (Beispiele in `Code/03_oo_mixins/` und `sw01_aufg03_adt_stack.rb`):

```ruby
class Person
  include Comparable                             # liefert <, <=, ==, >, between?, clamp
  attr_reader :alter
  def initialize(alter) = @alter = alter
  def <=>(other) = alter <=> other.alter
end

class Integer; def minuten = self * 60; end      # globales Monkey Patching: 5.minuten #=> 300
module Zeit
  refine Integer do def h = self * 3600 end      # Refinement: erst nach `using Zeit` aktiv
end
```

### 3.3 Metaprogrammierung, Ghost Methods und interne DSLs

Weil eine Klassendefinition in Ruby normaler ausführbarer Code ist, kann ein Programm zur Laufzeit Methoden erzeugen (`define_method`, so funktioniert auch `attr_accessor`) oder per Namen aufrufen (`send`). Findet Ruby beim Aufruf einer Methode in der gesamten Vererbungskette keinen Treffer, wirft es nicht direkt einen Fehler, sondern ruft zuerst `method_missing` auf. Überschreibt man diese Methode, lassen sich sogenannte *Ghost Methods* bauen, die man aufrufen kann, obwohl sie nirgends mit `def` im Code stehen (etwa `Roman.XIV` oder dynamische Abfragen wie `find_by_stadt("Luzern")`). Damit `respond_to?` ehrlich antwortet und echte Tippfehler weiterhin einen `NoMethodError` auslösen, sollte man immer auch `respond_to_missing?` implementieren und für unbekannte Namen `super` aufrufen. Der Nachteil solcher Geistermethoden ist allerdings, dass die IDE sie nicht vorschlagen kann und jeder Aufruf zuerst die ganze Suchkette durchgehen muss.

Kombiniert man optionale Klammern, Blöcke und `instance_eval` (welches `self` innerhalb eines Blocks auf das neue Objekt setzt), lassen sich sehr schlanke interne DSLs schreiben. Wo Clojure solche DSLs über Makros zur Compile-Zeit umsetzt, passiert in Ruby alles zur Laufzeit über normale Methodenaufrufe (siehe `Code/04_metaprogrammierung/` und `sw06_aufg06_stack_maschine.rb`):

```ruby
class Roman
  MUSTER = /\A[MDCLXVI]+\z/
  def self.method_missing(name, *) = name.match?(MUSTER) ? roman_to_int(name.to_s) : super
  def self.respond_to_missing?(name, priv = false) = name.match?(MUSTER) || super
end
Roman.XIV                        #=> 14   (aber Roman.methods.include?(:XIV) #=> false)

class Pizza
  def initialize(&b) = instance_eval(&b)   # self im Block ist die Pizza-Instanz
  def belag(*z) = (@belag ||= []).concat(z)
end
Pizza.new { belag :tomate, :mozzarella }
```

### 3.4 Continuations und Fibers

Mit `Kernel#callcc` (*call with current continuation*, übernommen aus Scheme) kann Ruby den aktuellen Stand der Ausführung inklusive einer Kopie des Call-Stacks als Objekt einfangen. Man kann sich das gut wie ein Savegame in einem Spiel vorstellen: Man merkt sich den Ausgang von `callcc` in einer Variable, während normale Variablen auf dem Heap ihren aktuellen Wert behalten. Ruft man das gespeicherte Objekt später mit `.call(wert)` auf, springt das Programm genau an diese Stelle zurück, selbst wenn die ursprüngliche Methode inzwischen längst beendet wurde. Auf diese Weise lassen sich Kontrollstrukturen wie ein `goto` (SW01) oder automatisches Backtracking wie in Prolog (`amb`-Operator) in wenigen Zeilen nachbauen.

Weil das Kopieren des Stacks teuer ist und der Programmfluss mit `callcc` schnell unübersichtlich wird, gilt es seit Ruby 2.2 als obsolet. Als moderner, deutlich verständlicherer Ersatz dienen *Fibers*. Eine Fiber hat ihren eigenen kleinen Stack, lässt sich mit `Fiber.yield` gezielt pausieren und mit `resume` Schritt für Schritt fortsetzen. Ruby nutzt Fibers unter der Haube unter anderem für externe Iteratoren (`Enumerator#next`) und nicht-blockierendes I/O (siehe `Code/05_continuations/` sowie `sw01_aufg01_goto_und_rekursion.rb` und `sw07_aufg03_unendliche_folgen.rb`):

```ruby
require "continuation"
def waehle(d) = callcc { |ausgang| $save = ausgang; d.shift }
draehte = [:rot, :blau, :gruen]
draht = waehle(draehte)                       # waehle() ist hier eigentlich schon beendet
$save.call(draehte.shift) if draht != :gruen  # Fehlversuch: springt mit nächstem Draht zurück

fib = Fiber.new { a, b = 0, 1; loop { Fiber.yield a; a, b = b, a + b } }
6.times.map { fib.resume }                    #=> [0, 1, 1, 2, 3, 5]
```

## 4. Demo-Code und gelöste PCP-Übungen

Alle Code-Beispiele liegen im Ordner `Code/` und lassen sich gesammelt über `ruby Code/run_all.rb` ausführen (Installation und Dateiübersicht stehen in `Code/README.md`). Neben den Skripten zu den besprochenen Konzepten enthält `Code/06_pcp_uebungen/` sieben in Ruby gelöste Aufgaben aus den PCP-Übungen (SW01 bis SW07), darunter die `goto`-Simulation mit `callcc`, den verketteten Stack mit `Enumerable`, das Färben der Zentralschweizer Karte, die Stack-Maschine als interne DSL und unendliche Zahlenfolgen mit `Fiber`.

## 5. Technisches Team-Fazit

Ruby hat uns vor allem dort überzeugt, wo man mit wenig Code viel ausdrücken möchte. Durch das durchgängige Objektmodell, Mixins und Blöcke schreibt man deutlich kürzeren und oft auch besser lesbaren Code als in Java. Gleichzeitig haben Konzepte wie Ghost Methods, offene Klassen und `instance_eval` einen klaren Preis: Wenn Methoden erst zur Laufzeit entstehen oder bestehende Klassen verändert werden, können Compiler und IDE kaum noch helfen und Fehler fallen oft erst spät beim Ausführen auf. Dazu kommen die geringere Geschwindigkeit gegenüber kompilierten Sprachen und der Global VM Lock (GVL), der echte Parallelität über mehrere CPU-Kerne in Threads einschränkt. Für Web-Backends mit Rails, Skripte oder Prototypen würden wir Ruby gerne einsetzen. Für grosse, langlebige oder stark performance-abhängige Systeme würden wir dagegen klar eine statisch typisierte Sprache wie Java, Kotlin oder Rust bevorzugen.

## 6. Persönliches Fazit

### 6.1 Luca Bucher
Nutzt man die Standard-Features von Ruby, finde ich, dass man den Code relativ gut lesen kann. Die Lesbarkeit hört aber beispielsweise bei Continuations (`callcc`) schnell auf. Da muss man schon sehr bei der Sache sein, dass man den Fluss des Programms noch versteht. Beim Schreiben war es für mich anfangs eher ungewohnt, da ich Ruby vorher noch gar nicht kannte. Wegen der dynamischen Typisierung kann die IDE nicht immer den richtigen Typ einer Variable erraten und schlägt deshalb oft nicht die Methoden vor, die ich gesucht habe (vor allem bei Metaprogrammierung und Ghost Methods). Nur schon aus diesem Grund bevorzuge ich im Alltag eher Sprachen mit statischer Typisierung.

### 6.2 Lino Meyer
*[TODO Lino Meyer: Persönliches Fazit hier ergänzen (ca. 1 Abschnitt zu eigenen Erkenntnissen und Erfahrungen mit Ruby)]*

Quellen: B. Tate, *Seven Languages in Seven Weeks* (2010); P. Perrotta, *Metaprogramming Ruby 2* (2014); offizielle Dokumentation zu Ruby 4.0 (docs.ruby-lang.org); Ruby Issue Tracker Misc #21299 (bugs.ruby-lang.org).
