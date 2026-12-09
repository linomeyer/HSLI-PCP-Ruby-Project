# Ruby: «Alles ist ein Objekt und alles darf man ändern»

PCP Team-Projekt HS 2026, Luca Bucher & Lino Meyer

## 1. Geschichte und Verbreitung

Ruby wurde ab 1993 von Yukihiro «Matz» Matsumoto in Japan entwickelt und 1995 veröffentlicht. Matz wollte eine Sprache schaffen, die mächtiger als Perl und konsequenter objektorientiert als Python ist. Vor allem sollte sie beim Programmieren aber Spass machen und möglichst intuitiv funktionieren (*Principle of Least Surprise*). Den grossen Durchbruch hatte Ruby 2004 mit dem Web-Framework Ruby on Rails, auf dem bis heute die Kernplattformen von GitHub, Shopify und GitLab laufen. Daneben begegnet man Ruby oft bei DevOps- und Security-Werkzeugen wie dem macOS-Paketmanager Homebrew, Fastlane oder Metasploit. Im Buch *Seven Languages in Seven Weeks* wird Ruby passend mit Mary Poppins verglichen: freundlich, hilfsbereit, ein bisschen magisch und mit viel syntaktischem Zucker. Unsere Beispiele basieren auf Ruby 4.0 (veröffentlicht im Dezember 2025).

## 2. Grundlagen der Sprache

Ruby ist dynamisch, aber stark typisiert. Typen werden also erst zur Laufzeit geprüft, es gibt aber keine stillen Umwandlungen wie in JavaScript: `"5" + 5` bricht sofort mit einem `TypeError` ab. Statt auf Interfaces setzt Ruby auf Duck Typing. Entscheidend ist nur, welche Methoden ein Objekt versteht, nicht von welcher Klasse es abstammt. Primitive Datentypen wie `int` in Java existieren nicht. Selbst Zahlen (`5`), `true` und `nil` sind normale Objekte, und eine Rechnung wie `3 + 4` ist eigentlich der Methodenaufruf `3.+(4)` (siehe `Code/01_grundlagen/typsystem.rb`). Wer bei grösseren Projekten trotzdem statische Typen prüfen möchte, kann diese über externe Werkzeuge wie RBS oder Sorbet ergänzen.

Vom Programmiermodell her verbindet Ruby einen rein objektorientierten Kern (nach dem Vorbild von Smalltalk) mit vielen funktionalen Elementen wie Blöcken, Closures und Lambdas. Ausgeführt wird der Code interpretiert: Die Standard-Implementierung CRuby übersetzt den Quelltext zuerst in Bytecode für die virtuelle Maschine YARV. Häufig ausgeführte Stellen übersetzt der integrierte JIT-Compiler zur Laufzeit in schnellen Maschinencode. Daneben gibt es alternative Laufzeitumgebungen wie beispielsweise JRuby auf der JVM.

Bei den Kontrollstrukturen bietet Ruby neben `if` und `while` auch die verneinten Gegenstücke `unless` und `until`, die man bei kurzen Bedingungen direkt hinter eine Anweisung stellen kann (`puts "kalt" unless warm?`). Seit Ruby 3.0 gibt es ausserdem Pattern Matching mit `case/in`, womit man verschachtelte Datenstrukturen direkt prüfen und zerlegen kann (`Code/01_grundlagen/kontrollstrukturen.rb`).

Wichtige Datenstrukturen wie `Array`, `Hash`, `Range` (`1..10`) und `Symbol` sind direkt in die Syntax eingebaut. Ein `Symbol` wie `:name` ist dabei ein unveränderlicher Bezeichner, der im Speicher nur einmal existiert und vor allem für Namen oder Hash-Schlüssel verwendet wird. Über das Modul `Enumerable` stehen auf allen Collections über 60 Methoden wie `map`, `select` oder `sum` bereit (`Code/01_grundlagen/datenstrukturen.rb`).

## 3. Ausgewählte Sprachkonzepte

### 3.1 Sigils und Namenskonventionen

Unter Sigils versteht man Präfix-Zeichen vor Variablennamen. Während sie in Perl den Datentyp angeben, erkennt man an ihnen in Ruby sofort den Gültigkeitsbereich einer Variable:

| Schreibweise | Bedeutung | Beispiel |
|---|---|---|
| kein Präfix | lokale Variable oder Methode | `schritt = 1` |
| `@` | Instanzvariable (gehört zu einem einzelnen Objekt, immer privat) | `@count` |
| `@@` | Klassenvariable (geteilt über die Klasse und alle Unterklassen) | `@@total` |
| `$` | globale Variable (im ganzen Programm sichtbar) | `$stdout`, `$save` |
| Grossbuchstabe | Konstante bzw. Klassenname | `MAX = 3`, `Person` |

Auch bei Methodennamen gehören feste Endungen zur Sprache: Ein `?` steht für Methoden mit Wahrheitswert (`voll?`), ein `!` warnt vor Methoden, die das Objekt direkt verändern (`sort!` sortiert das bestehende Array, `sort` gibt eine Kopie zurück), und `=` kennzeichnet Setter (`a.name = "A"` ruft intern die Methode `name=` auf).

Im Vergleich zu Java spart man sich dadurch alle Felddeklarationen und jedes `this.`. Beim Programmieren sind uns aber zwei typische Stolperfallen aufgefallen, die wir in `Code/02_sigils/sigils.rb` zeigen. Erstens wirft eine noch nie gesetzte Instanzvariable keinen Fehler, sondern liefert einfach `nil`, wodurch Tippfehler wie `@cuont` leicht übersehen werden. Zweitens existiert eine `@@`-Variable nur ein einziges Mal für den gesamten Vererbungsbaum: Überschreibt `Hund < Tier` den Wert von `@@geraeusch`, ändert er sich gleichzeitig auch für `Katze < Tier`. Auf Klassenebene nutzt man deshalb meistens normale `@`-Variablen, da jede Klasse selbst ein eigenes Objekt ist.

### 3.2 Mixins, Singleton-Klassen und Monkey Patching

Wie Java erlaubt Ruby bei Klassen nur Einfachvererbung (`class Student < Person`). Um trotzdem fertige Funktionalität über Klassengrenzen hinweg zu teilen, nutzt Ruby Module als sogenannte Mixins (`include`). Anders als klassische Java-Interfaces bringen Module echte Methodenimplementierungen mit, die in die Methodensuchkette (`ancestors`) der Klasse eingefügt werden. Implementiert eine Klasse etwa nur den Vergleichsoperator `<=>` und bindet `Comparable` ein, funktionieren `<`, `==`, `>` und `between?` automatisch (`Code/03_oo_mixins/vererbung_mixins.rb`, analog genügt `each` für `Enumerable` in `eigenes_enumerable.rb`).

Zudem besitzt jedes Objekt im Hintergrund eine eigene, versteckte Singleton-Klasse. Damit lassen sich Methoden definieren, die nur auf einer einzigen Instanz existieren (z.B. `def s.schrei` auf einem einzelnen String). Weil in Ruby auch eine Klasse wie `Person` selbst ein Objekt ist, braucht es kein Schlüsselwort `static`: Eine Klassenmethode `def self.spezies` ist einfach eine solche Einzelobjekt-Methode auf dem Objekt `Person` (`Code/03_oo_mixins/singleton_klassen.rb`).

Noch ungewohnter aus Java-Sicht ist, dass Klassen in Ruby nie abgeschlossen sind. Selbst eingebaute Klassen wie `Integer` oder `String` lassen sich jederzeit wieder öffnen und erweitern (*Monkey Patching*). Das ermöglicht sehr gut lesbare Ausdrücke wie `5.minuten`, ist aber heikel, weil solche Änderungen global im gesamten Programm wirken. Überschreibt jemand `String#length`, betrifft das sofort auch fremde Bibliotheken. Mit *Refinements* lässt sich dieses Problem lösen: Eine Erweiterung wird mit `refine` verpackt und gilt erst dort, wo ausdrücklich `using` steht, lokal für die jeweilige Datei oder das Modul (`Code/03_oo_mixins/offene_klassen.rb`):

```ruby
class Person
  include Comparable                    # liefert <, <=, ==, >, between? automatisch
  attr_reader :alter                    # erzeugt die Getter-Methode `alter`
  def initialize(alter) = @alter = alter
  def <=>(other) = alter <=> other.alter
end

class Integer; def minuten = self * 60; end     # global: 5.minuten #=> 300
module Zeit
  refine Integer do def h = self * 3600 end     # lokal begrenzt (Refinement)
end
using Zeit                                      # ab hier in dieser Datei aktiv: 2.h #=> 7200
```

### 3.3 Metaprogrammierung, Ghost Methods und interne DSLs

Weil eine Klassendefinition in Ruby normaler ausführbarer Code ist, kann ein Programm zur Laufzeit Methoden erzeugen (`define_method`, wie es intern auch `attr_reader` macht), Methoden über ihren Namen aufrufen (`send`) oder mit Hooks wie `inherited` auf neue Unterklassen reagieren (`Code/04_metaprogrammierung/define_method.rb` und `send_und_hooks.rb`). Findet Ruby beim Aufruf einer Methode in der gesamten Vererbungskette keinen Treffer, ruft es als letzten Schritt `method_missing` auf. Überschreibt man diese Methode, entstehen sogenannte *Ghost Methods*: Man kann etwa `Roman.XIV` oder `find_by_stadt("Luzern")` aufrufen, obwohl nirgends eine Methode `XIV` im Code definiert wurde (`ghost_methods.rb`). Damit Abfragen wie `respond_to?` dazu passen und echte Tippfehler weiterhin einen `NoMethodError` werfen, ergänzt man immer `respond_to_missing?` und ruft im Standardfall `super` auf. Der Nachteil ist, dass die IDE solche Methoden vor der Ausführung nicht kennt und jeder Aufruf erst die ganze Suchkette durchlaufen muss.

Auf ähnliche Weise entstehen in Ruby sogenannte *interne DSLs* (also Code, der sich fast wie eine eigene kleine Konfigurationssprache liest, z.B. in Rails oder bei Build-Skripten). Das `Pizza`-Beispiel unten zeigt das Zusammenspiel: Normalerweise müsste man `p = Pizza.new; p.groesse(:gross); p.belag(:tomate)` schreiben. In Ruby darf man jedoch die runden Klammern weglassen und einen Block an `Pizza.new` übergeben. Damit man im Block auch das `p.` vor jedem Aufruf weglassen kann, führt `initialize` den Block mit `instance_eval` aus. `instance_eval` wechselt für die Dauer des Blocks das aktuelle Objekt (`self`) auf die neue `Pizza`-Instanz, sodass Aufrufe wie `groesse :gross` direkt auf ihr ausgeführt werden (`pizza_dsl.rb`). Im Gegensatz zu Clojure, wo Makros solchen Code schon vor der Ausführung umbauen, sind das in Ruby ganz normale Methodenaufrufe zur Laufzeit:

```ruby
class Roman
  MUSTER = /\A[MDCLXVI]+\z/
  def self.method_missing(name, *) = name.match?(MUSTER) ? roman_to_int(name.to_s) : super
  def self.respond_to_missing?(name, priv = false) = name.match?(MUSTER) || super
end
Roman.XIV                        #=> 14   (taucht aber nicht in Roman.methods auf)

class Pizza
  def initialize(&block) = instance_eval(&block)  # führt den Block im Kontext der neuen Pizza aus
  def groesse(g) = @groesse = g
  def belag(*zutaten) = (@belag ||= []).concat(zutaten)
end
Pizza.new { groesse :gross; belag :tomate, :mozzarella }
```

### 3.4 Continuations und Fibers

Mit `Kernel#callcc` (*call with current continuation*, übernommen aus Scheme) kann Ruby die aktuelle Stelle im Programmablauf mitsamt Call-Stack einfangen und als Objekt speichern. Anschaulich funktioniert das wie ein Savegame: Im Beispiel unten speichert `waehle` kurz vor dem Verlassen seinen Ausgang in `$save` und gibt beim ersten Durchlauf `:rot` zurück. Eigentlich ist der Aufruf von `waehle` damit beendet. Weil `:rot` aber nicht zum Ziel führt, springt `$save.call(...)` wieder genau an den Ausgang von `callcc` zurück. Dadurch kehrt die bereits beendete Methode `waehle` ein zweites und drittes Mal zurück, diesmal mit `:blau` und schliesslich mit `:gruen` (normale Variablen behalten beim Zurückspringen ihren aktuellen Wert). Nach genau diesem Muster lässt sich mit wenigen Zeilen automatisches Backtracking wie in Prolog nachbauen (`Amb`-Klasse in `Code/05_continuations/callcc.rb`).

Weil Ruby für solche Mehrfach-Rücksprünge jedes Mal den gesamten Call-Stack im Speicher kopieren muss und der Ablauf rasch schwer nachvollziehbar wird, gilt `callcc` seit Ruby 2.2 als obsolet. Der moderne und deutlich einfacher lesbare Ersatz sind *Fibers* (`Code/05_continuations/fibers.rb`). Eine Fiber lässt sich mit `Fiber.yield` gezielt pausieren und mit `resume` genau an dieser Stelle fortsetzen, läuft aber immer nur vorwärts. Auf Fibers basieren in Ruby unter anderem externe Iteratoren (`Enumerator#next`) und kooperatives, nicht-blockierendes I/O:

```ruby
require "continuation"
def waehle(d) = callcc { |ausgang| $save = ausgang; d.shift }
draehte = [:rot, :blau, :gruen]
draht = waehle(draehte)                       # gibt erst :rot zurück; waehle() ist danach beendet
$save.call(draehte.shift) if draht != :gruen  # springt zurück: waehle() liefert :blau, dann :gruen

fib = Fiber.new { a, b = 0, 1; loop { Fiber.yield a; a, b = b, a + b } }
6.times.map { fib.resume }                    #=> [0, 1, 1, 2, 3, 5]
```

## 4. Demo-Code und gelöste PCP-Übungen

Alle Code-Beispiele liegen im Ordner `Code/` und lassen sich gesammelt über `ruby Code/run_all.rb` starten (Setup und Übersicht in `Code/README.md`). Die Ordner `01_grundlagen/` bis `05_continuations/` enthalten die auf diesen Bericht abgestimmten Beispiele zu allen vorgestellten Sprachkonzepten. Ergänzend dazu befinden sich in `06_pcp_uebungen/` unsere gelösten Aufgaben aus den PCP-Übungen (SW01 bis SW07).

## 5. Technisches Team-Fazit

Ruby hat uns vor allem dort überzeugt, wo man mit wenig Code viel ausdrücken möchte. Durch das durchgängige Objektmodell, Mixins und Blöcke schreibt man deutlich kürzeren und oft auch besser lesbaren Code als in Java. Gleichzeitig haben Konzepte wie Ghost Methods, offene Klassen und `instance_eval` einen klaren Preis: Wenn Methoden erst zur Laufzeit entstehen oder bestehende Klassen verändert werden, können Compiler und IDE kaum noch helfen und Fehler fallen oft erst spät beim Ausführen auf. Dazu kommen die geringere Geschwindigkeit gegenüber kompilierten Sprachen und der Global VM Lock (GVL), der echte Parallelität über mehrere CPU-Kerne in Threads einschränkt. Für Web-Backends mit Rails, Skripte oder Prototypen würden wir Ruby gerne einsetzen. Für grosse, langlebige oder stark performance-abhängige Systeme würden wir dagegen klar eine statisch typisierte Sprache wie Java, Kotlin oder Rust bevorzugen.

## 6. Persönliches Fazit

### 6.1 Luca Bucher

Nutzt man die Standard-Features von Ruby, finde ich, dass man den Code relativ gut lesen kann. Die Lesbarkeit hört aber beispielsweise bei Continuations (`callcc`) schnell auf. Da muss man schon sehr bei der Sache sein, dass man den Fluss des Programms noch versteht. Beim Schreiben war es für mich anfangs eher ungewohnt, da ich Ruby vorher noch gar nicht kannte. Wegen der dynamischen Typisierung kann die IDE nicht immer den richtigen Typ einer Variable erraten und schlägt deshalb oft nicht die Methoden vor, die ich gesucht habe (vor allem bei Metaprogrammierung und Ghost Methods). Nur schon aus diesem Grund bevorzuge ich im Alltag eher Sprachen mit statischer Typisierung.

### 6.2 Lino Meyer

Positiv aufgefallen an Ruby ist mir vor allem, wie vielseitig die Sprache ist. Man kann objektorientiert, funktional oder mit Metaprogramming fast wie in Prolog Probleme lösen. Zusammen mit Mixins, Continuations, etc. gibt es viele verschiedene herangehensweisen für jedes Projekt. Überrascht hat mich vor allem, wie einfach der Einstieg in Ruby ist. Die Syntax ist sehr simpel und man schreibt sehr schnell funktionierenden Code. Mit all den Features weiteren Features, wie z.B. Continuations oder Metaprogramming wird es aber sehr schnell sehr komplex und unübersichtlich. Ich empfinde Ruby also als «easy to learn, hard to master». All diese Möglichkeiten finde ich grundsätzlich als etwas Positives, weil man damit sehr elegante oder coole Lösungen bauen kann, aber man schiesst sich damit auch schnell ins Bein. Gerade weil alles zur Laufzeit änderbar ist, läuft man schnell in ein Problem. Mit mehr Ruby Erfahrung wird das aber wohl einfacher.

Für kleinere Projekte und Skripte finde ich Ruby auf jeden Fall sehr intereassant. Ich denke aber sobald ein Projekt grösser wird, werden all die Möglichkeiten die Ruby bietet, zusammen mit der dynamischen Typisierung, schnell zu einem Problem. Dort fühle ich mich mit einer statisch typisierten Sprache wohler.

Quellen:
- B. Tate, *Seven Languages in Seven Weeks* (2010)
- P. Perrotta, *Metaprogramming Ruby 2* (2014)
- offizielle Dokumentation zu Ruby 4.0 (docs.ruby-lang.org)
- Ruby Issue Tracker Misc #21299 (bugs.ruby-lang.org)
- Wikipedia (de.wikipedia.org/wiki/Ruby_(Programmiersprache))
