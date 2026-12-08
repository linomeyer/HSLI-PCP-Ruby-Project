# Ruby – «Alles ist ein Objekt, und alles darf man ändern»

*PCP Team-Projekt HS 2026 · Team: Luca Bucher & Lino Meyer*

## 1. Vision, Geschichte & Verbreitung

Ruby wurde ab 1993 von **Yukihiro «Matz» Matsumoto** in Japan entwickelt und 1995 veröffentlicht. Matz wollte eine Sprache schaffen, die «mächtiger als Perl und objektorientierter als Python» ist und nicht die Maschine, sondern den Menschen ins Zentrum stellt (*Developer Happiness*, *Principle of Least Surprise*). Der weltweite Durchbruch gelang 2004 mit dem Web-Framework **Ruby on Rails** (*Convention over Configuration*), das bis heute grosse Plattformen wie GitHub, Shopify und GitLab im Kern antreibt; daneben ist Ruby vor allem bei DevOps- und Security-Tools mit internen DSLs stark verbreitet (u.a. Homebrew, Vagrant, Chef, Fastlane, Metasploit). Im Buch *Seven Languages in Seven Weeks* wird Ruby durch **Mary Poppins** verkörpert: freundlich, hilfsbereit, manchmal fast magisch – und mit viel syntaktischem Zucker («a spoonful of sugar»). Aktuell ist **Ruby 4.0** (Dezember 2025).

## 2. Grundlagen der Sprache

| Merkmal | Umsetzung in Ruby (im Vergleich zu Java / Clojure / Prolog) |
|---|---|
| **Typsystem** | **Dynamisch** (Typprüfung zur Laufzeit), aber **stark** (`"5" + 5` wirft `TypeError`, keine implizite Typumwandlung). **Duck Typing** statt Interfaces («entscheidend ist, welche Methoden ein Objekt versteht»). **Keine primitiven Typen**: Selbst `5`, `nil` und `true` sind vollwertige Objekte, Operatoren sind Methodenaufrufe (`3.+(4) #=> 7`). Statische Typannotationen existieren optional extern (RBS, Sorbet). |
| **Paradigmen** | Multi-Paradigmen-Sprache: rein **objektorientierter** Kern nach Smalltalk-Vorbild, kombiniert mit starken **funktionalen** Mitteln (Blöcke/Closures, `Proc`, `Lambda`, `map`/`select`/`reduce`) und imperativen Konstrukten. |
| **Ausführung** | **Interpretiert**: Die Referenzimplementierung CRuby/MRI kompiliert Quellcode in Bytecode für die VM **YARV**, unterstützt durch den integrierten JIT-Compiler **YJIT**. Alternativen sind **JRuby** (JVM) und TruffleRuby (GraalVM). |
| **Kontrollstrukturen** | Neben `if`/`while` auch `unless`/`until` (alle als nachgestellte Modifier nutzbar: `puts "kalt" unless warm?`), `case/when` über `===` (prüft Ranges, Klassen, Regex) sowie strukturelles **Pattern Matching** mit `case/in` (seit Ruby 3.0). |
| **Datenstrukturen** | Direkte Sprachliterale für `Array`, `Hash` (erhält Einfügereihenfolge), `Range` (`1..10`), `Symbol` (`:name`, internierter Bezeichner) und `String`. Das Mixin **`Enumerable`** stellt über 60 Collection-Operationen bereit (auch verzögert via `.lazy`). |
| **Besonderheiten** | Klassenbasierte OO (`Person.new`), aber **alle Klassen bleiben zur Laufzeit offen**. Mixins, Singleton-Klassen und Metaprogrammierung machen Ruby zur Paradesprache für **interne DSLs** (Rails, RSpec, Rake). |

```ruby
# Strukturelles Pattern Matching (case/in) & funktionale Enumerable-Kette:
case {x: 3, y: 0}
in {x: 0, y: 0}            then "Ursprung"
in {x: Integer => x, y: 0} then "auf x-Achse bei #{x}"   # => trifft zu (x = 3)
end

[1, 2, 3, 4, 5, 6].select(&:even?).map { |n| n * n }.sum #=> 56
```

*(Demo-Code: `Code/01_grundlagen/typsystem.rb`, `kontrollstrukturen.rb`, `datenstrukturen.rb`, `Code/06_pcp_uebungen/sw07_aufg06_expression_tree.rb`)*

## 3. Interessante Sprachkonzepte

### 3.1 Sigils und Namenskonventionen

Als **Sigils** bezeichnet man Präfix-Zeichen an Bezeichnern. Anders als in Perl codieren sie in Ruby nicht den Datentyp, sondern den **Gültigkeitsbereich (Scope)** direkt im Namen:

| Zeichen | Bedeutung | Beispiel & Verhalten |
|---|---|---|
| *(keins)* | lokale Variable oder Methode | `schritt = 1` (nur in aktueller Methode / Block sichtbar) |
| `@` | Instanzvariable (pro Objekt) | `@count` (immer privat; kein `this.` und keine Felddeklaration nötig) |
| `@@` | Klassenvariable (Hierarchie!) | `@@total` (ein einziger Speicherplatz für Klasse **und alle Unterklassen**) |
| `$` | globale Variable | `$protokoll`, `$stdout` (im gesamten Prozess sichtbar) |
| Grossbuchstabe | Konstante / Klassenname | `MAX = 3`, `Person` (Neuzuweisung erzeugt nur Warnung; Schutz via `.freeze`) |
| `:` | Symbol (eigener Datentyp) | `:name` (unveränderlicher, im Speicher nur einmal abgelegter Name) |

Ergänzt werden Sigils durch **Methoden-Suffixe**: `?` kennzeichnet Prädikate (`voll?`), `!` warnt vor «gefährlichen» bzw. in-place mutierenden Varianten (`sort!` verändert das Original, `sort` liefert eine Kopie), und `=` definiert Setter (`a.name = "A"` ist syntaktischer Zucker für `a.name=("A")`). Gegenüber Java entfällt viel Boilerplate, doch es entstehen zwei typische Fehlerquellen: Erstens liefern nie initialisierte Instanzvariablen ohne Fehlermeldung `nil` (ein Tippfehler wie `@cuont` bleibt beim Lesen unbemerkt). Zweitens wird `@@` über den gesamten Vererbungsbaum geteilt – setzt `class Hund < Tier` die Variable `@@laut = "Wuff"`, überschreibt das auch `Katze.laut`! Da Klassen selbst Objekte sind, nutzt man in Ruby stattdessen meist **Klassen-Instanzvariablen** (`@laut` direkt im Klassenkörper).

*(Demo-Code: `Code/02_sigils/sigils.rb`, `Code/06_pcp_uebungen/sw07_aufg07_telefonverzeichnis.rb`)*

### 3.2 Objektorientierung: Mixins, Singleton-Klassen und Monkey Patching

**Einfachvererbung & Mixins.** Wie Java besitzt Ruby nur Einfachvererbung (`class Student < Person`), und Instanzvariablen sind strikt gekapselt (Zugriff von aussen nur über Methoden, z.B. per `attr_reader`). Statt Mehrfachvererbung werden **Module als Mixins** mit `include` in die Method-Lookup-Chain (`ancestors`) eingehängt (oder mit `prepend` sogar *vor* die Klasse geschaltet). Wer nur `<=>` implementiert, erhält über `include Comparable` alle Vergleichsoperatoren (`<`, `==`, `>`, `between?`, `clamp`) gratis; wer `each` implementiert, bekommt mit `Enumerable` über 60 Collection-Methoden:

```ruby
module Begruessbar
  def begruesse = "Hallo, ich bin #{name}"
end

class Person
  include Comparable, Begruessbar
  attr_reader :name, :alter
  def initialize(name, alter) = (@name, @alter = name, alter)
  def <=>(other) = alter <=> other.alter
end
class Student < Person; end

Student.ancestors   #=> [Student, Person, Begruessbar, Comparable, Object, Kernel, BasicObject]
```

**Singleton-Klassen (warum `static` fehlt).** Jede Klasse ist selbst eine Instanz von `Class`, und jedes Objekt kann eine eigene versteckte **Singleton-Klasse** («Eigenclass») erhalten. Definiert man `def s.schrei = upcase + "!"`, existiert `schrei` ausschliesslich auf diesem einen String `s`. Klassenmethoden (`def self.foo`) sind in Ruby daher kein Spezialkonstrukt wie Javas `static`, sondern gewöhnliche Methoden in der Singleton-Klasse des Klassenobjekts (`Person.singleton_class #=> #<Class:Person>`).

**Offene Klassen (Monkey Patching) & Refinements.** `class Integer` legt keine neue Klasse an, sondern öffnet die bestehende `Integer`-Klasse erneut. Erweiterungen wirken sofort auf alle – auch bereits existierende – Instanzen (`5.minuten #=> 300`, in Rails `3.days.ago`). Die Schattenseite: Überschreibt man bestehende Methoden wie `String#length`, gilt die Änderung **global im gesamten Prozess** und kann fremde Bibliotheken subtil beschädigen. Moderne Ruby-Programme kapseln solche Erweiterungen daher als **Refinements**, die erst per `using` und strikt **lexikalisch lokal** in der aktuellen Datei oder im Modul aktiv werden:

```ruby
class Integer; def minuten = self * 60; end      # globales Monkey Patching: 5.minuten #=> 300

module Zeiteinheiten                             # sichere Alternative: Refinement
  refine Integer do
    def stunden = self * 3600
  end
end
# 2.stunden wirft ausserhalb NoMethodError – erst nach `using Zeiteinheiten` liefert es 7200
```

*(Demo-Code: `Code/03_oo_mixins/offene_klassen.rb`, `vererbung_mixins.rb`, `eigenes_enumerable.rb`, `singleton_klassen.rb`, `Code/06_pcp_uebungen/sw01_aufg03_adt_stack.rb`)*

### 3.3 Metaprogrammierung, Ghost Methods und interne DSLs

Da Klassenkörper in Ruby zur Definitionszeit ganz normal ausgeführt werden, lässt sich Code dynamisch generieren und umlenken:
- **`define_method`** erzeugt Methoden zur Laufzeit aus Daten (z.B. Statusmethoden aus einem Array; so baut Ruby auch `attr_accessor`).
- **`method_missing` («Ghost Methods»)**: Findet Ruby eine Methode weder in der Singleton-Klasse noch in Klasse, Mixins oder Oberklassen bis hinauf zu `BasicObject`, ruft es `method_missing(name, *args)` auf. Überschreibt man diesen Hook, lassen sich Aufrufe verarbeiten, für die nirgends ein `def` existiert – etwa `Roman.XIV` oder dynamische Abfragen wie `find_by_stadt("Luzern")`. Damit Introspection (`respond_to?`, `method(...)`) konsistent bleibt und echte Tippfehler weiterhin einen `NoMethodError` auslösen, muss man stets `respond_to_missing?` ergänzen und im Zweifel `super` aufrufen. Der Preis von Ghost Methods: Sie tauchen nicht in `Roman.methods` auf, bieten kein IDE-Autocomplete und umgehen beim Suchen die komplette Vererbungskette.
- **`send` & Hooks:** `obj.send(:methode, arg)` ruft Methoden per Namen auf (auch private; `public_send` respektiert Sichtbarkeit), während Hooks wie `inherited` oder `included` automatisch auf Ereignisse im Klassenmodell reagieren.

```ruby
class Roman
  MUSTER = /\A[MDCLXVI]+\z/
  def self.method_missing(name, *args)
    return super unless name.match?(MUSTER)       # unbekannter Name → NoMethodError via super
    roman_to_int(name.to_s)                       # «Ghost Method»: Name selbst trägt den Wert
  end
  def self.respond_to_missing?(name, priv = false) = name.match?(MUSTER) || super
end
Roman.XIV                     #=> 14
Roman.methods.include?(:XIV)  #=> false
```

Zusammen mit optionalen Klammern und `instance_eval` (das `self` innerhalb eines übergebenen Blocks auf das Empfängerobjekt setzt) entstehen elegante **interne DSLs** – im Gegensatz zu Clojures Compile-Zeit-Makros rein zur Laufzeit. Eine wichtige Nuance zeigt unser Demo-Code in `pizza_dsl.rb`: Weil `instance_eval` das `self` austauscht, sind eigene Instanzvariablen des Aufrufers (`@lieblingsbelag`) im DSL-Block nicht mehr sichtbar; braucht man den äusseren Kontext, übergibt man stattdessen einen Blockparameter (`yield self`).

```ruby
class Pizza
  def initialize(&block) = instance_eval(&block)  # self im Block = neue Pizza-Instanz
  def groesse(g) = @groesse = g
  def belag(*z)  = (@belag ||= []).concat(z)
end
Pizza.new { groesse :gross; belag :tomate, :mozzarella }
```

*(Demo-Code: `Code/04_metaprogrammierung/ghost_methods.rb`, `define_method.rb`, `send_und_hooks.rb`, `pizza_dsl.rb`, `Code/06_pcp_uebungen/sw06_aufg06_stack_maschine.rb`)*

### 3.4 Continuations (`callcc`) und Fibers

Eine **Continuation** repräsentiert «den Rest der laufenden Berechnung» als Objekt (`Kernel#callcc`, bekannt aus Scheme). Anschaulich wirkt sie wie ein **Savegame im Spiel**: `callcc { |c| c }` speichert die aktuelle Programmposition inklusive des gesamten Call-Stacks; ein späteres `k.call(...)` lädt diesen Speicherpunkt und kehrt *erneut* aus `callcc` zurück, während veränderliche Variablen ihren aktuellen Wert behalten. Damit lassen sich Kontrollstrukturen wie ein C-artiges `goto` (PCP-Übung SW01), ein vorzeitiges `break` aus tiefen Aufrufen oder mit wenigen Zeilen McCarthys nichtdeterministischer **`amb`-Operator** nachbauen, der Logikrätsel per Tiefensuche und automatischem **Backtracking wie Prolog** löst:

```ruby
require "continuation"          # Warnung: "callcc is obsolete; use Fiber instead"
def waehle(optionen) = callcc { |ausgang| $save = ausgang; optionen.shift }

draehte = [:rot, :blau, :gruen]
draht = waehle(draehte)         # waehle() ist hier bereits komplett beendet!
puts "Schneide :#{draht}..."
$save.call(draehte.shift) if draht != :gruen  # BOOM! waehle() kehrt mit nächstem Draht zurück
puts "Entschärft mit :#{draht}!"              # → :rot, :blau, dann Entschärft mit :gruen!
```

Technisch muss CRuby für beliebige Mehrfach-Rücksprünge den C-/VM-Stack kopieren und wiederherstellen. Das kostet Performance, verträgt sich schlecht mit C-Erweiterungen und erzeugt schnell schwer durchschaubaren «Spaghetti-Kontrollfluss». Deshalb ist `callcc` seit Ruby 2.2 als **obsolet** eingestuft (ein Antrag auf endgültige Entfernung wurde 2025 jedoch wegen des hohen Lehrwerts für Ruby 4.0 abgelehnt). Der moderne Ersatz sind **Fibers**: leichtgewichtige, kooperative Koroutinen mit eigenem kleinem Stack, die mit `Fiber.yield` gezielt pausieren und mit `resume` genau dort fortfahren (Werte können dabei in beide Richtungen übergeben werden). Fibers sind viel einfacher nachvollziehbar und bilden unter der Haube die Basis für externe Iteratoren (`Enumerator#next`, etwa um zwei unendliche Folgen im Gleichschritt zu durchlaufen) sowie für nicht-blockierendes Async-I/O:

```ruby
fib = Fiber.new { a, b = 0, 1; loop { Fiber.yield a; a, b = b, a + b } }
6.times.map { fib.resume }      #=> [0, 1, 1, 2, 3, 5]
```

*(Demo-Code: `Code/05_continuations/callcc.rb`, `fibers.rb`, `Code/06_pcp_uebungen/sw01_aufg01_goto_und_rekursion.rb`, `sw07_aufg03_unendliche_folgen.rb`)*

## 4. Demo-Code & gelöste PCP-Übungen

Sämtliche lauffähigen Skripte liegen unter `Code/` (Setup & Übersicht in `Code/README.md`, Gesamttest über `ruby Code/run_all.rb`). Die Kapitelordner `01_grundlagen/` bis `05_continuations/` starten jeweils mit dem Kernbeispiel aus dem Bericht und zeigen anschliessend weiterführende Muster sowie Stolperfallen (u.a. `@@`-Vererbungsfalle vs. Klassen-Instanzvariablen, globales Monkey Patching vs. Refinements, `find_by_*`-Abfragen, `self`-Wechsel bei `instance_eval` und ein vollständiges 4-Stockwerke-Logikrätsel mit `amb`-Backtracking). Darüber hinaus enthält `06_pcp_uebungen/` **sieben in Ruby gelöste Aufgaben aus den PCP-Übungen** (SW01–SW07): `goto` & Rekursion mittels `callcc` (SW01), verketteter ADT-Stack mit `Enumerable`/`Comparable` & Singleton-Methode (SW01), Zentralschweizer Karte färben (SW02), Stack-Maschine als interne DSL (SW06), unendliche Zahlenfolgen mit `Fiber` und `Enumerator.produce` (SW07), Expression-Tree-Compiler mit `Data.define` & Pattern Matching (SW07) sowie das Telefonverzeichnis mit `$`-Sigil und `!`-Konvention (SW07).

## 5. Technisches Team-Fazit

Ruby ist eine **aussergewöhnlich ausdrucksstarke, konsistente und angenehm lesbare** Sprache. Durch das reine Objektmodell, Mixins und Blöcke schrumpft typischer Java-Boilerplate auf wenige Zeilen zusammen. Gleichzeitig zeigen Ghost Methods, offene Klassen und `instance_eval` die zentrale Design-Abwägung der Sprache: Ruby tauscht statische Garantien bewusst gegen maximale Flexibilität zur Laufzeit. Wo Methoden dynamisch entstehen oder bestehende Klassen verändert werden, stossen IDE-Autovervollständigung, Refactoring-Tools und statische Prüfung an Grenzen, und Fehler treten oft erst zur Laufzeit auf. Hinzu kommen die trotz YJIT geringere Roh-Performance gegenüber kompilierten Sprachen sowie der Global VM Lock (GVL), der echte CPU-Parallelität in Threads verhindert. Für **Web-Backends (Rails), Skripting, schnelle Prototypen und interne DSLs** würden wir Ruby sofort einsetzen; für grosse, performance-kritische oder **statisch typisierte** Systeme würden wir Java, Kotlin oder Rust vorziehen.

## 6. Persönliches Fazit

### Luca Bucher
Nutzt man die Standard-Features von Ruby, finde ich, dass man den Code sehr gut lesen kann. Die Lesbarkeit hört aber beispielsweise bei Continuations (`callcc`) schnell auf – da muss man schon sehr bei der Sache sein, um den Programmfluss noch zu durchschauen. Beim Schreiben war der Einstieg für mich anfangs ungewohnt, da ich Ruby noch gar nicht kannte. Wegen der dynamischen Typisierung kann die IDE nicht immer den Typ einer Variable herleiten und schlägt deshalb oft nicht die Methoden vor, die ich gesucht habe (besonders bei Metaprogrammierung und Ghost Methods). Schon aus diesem Grund bevorzuge ich im Alltag weiterhin Sprachen mit statischer Typisierung.

### Lino Meyer
*[TODO Lino Meyer: Persönliches Fazit hier ergänzen (ca. 1 Abschnitt zu persönlichen Erkenntnissen, Aha-Momenten und Erfahrungen mit Ruby)]*

---
*Quellen: B. Tate, «Seven Languages in Seven Weeks», 2010 · P. Perrotta, «Metaprogramming Ruby 2», 2014 · docs.ruby-lang.org (Ruby 4.0) · bugs.ruby-lang.org, Misc #21299*
