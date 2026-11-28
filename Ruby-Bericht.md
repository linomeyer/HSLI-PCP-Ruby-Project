# Ruby – «Alles ist ein Objekt, und alles darf man ändern»

*PCP Team-Projekt HS 2026 · Team: [Name 1] & [Name 2]*

## 1. Vision, Geschichte & Verbreitung

Ruby wurde ab 1993 von **Yukihiro «Matz» Matsumoto** in Japan entwickelt und 1995 veröffentlicht. Ruby soll «mächtiger als Perl und objektorientierter als Python» sein und vor allem Programmierer:innen glücklich machen («developer happiness», *Principle of Least Surprise*). Der Durchbruch kam 2004 mit dem Web-Framework **Ruby on Rails**, das heute noch u.a. GitHub, Shopify und GitLab antreibt. Im Buch *Seven Languages in Seven Weeks* bekommt Ruby die Filmfigur **Mary Poppins**: Sie ist hilfsbereit, freundlich und ein bisschen magisch, und «a spoonful of sugar» (syntaktischer Zucker) macht die Medizin leichter. Die aktuelle Version ist Ruby 4.0 (Dezember 2025).

## 2. Grundlagen der Sprache

**Typsystem.** Ruby ist **dynamisch** typisiert (Typprüfung zur Laufzeit), aber **stark**: Es gibt keine stillen Umwandlungen, `"5" + 5` wirft einen `TypeError`. Statt auf Klassen setzt Ruby auf **Duck Typing**: Entscheidend ist, welche Methoden ein Objekt versteht. **Primitive Datentypen gibt es nicht**, nur Referenzen auf Objekte. Selbst `5`, `nil` und `true` sind Objekte, und Operatoren sind gewöhnliche Methoden. Typannotationen sind optional und nur extern möglich (RBS, Sorbet).

```ruby
5.class    #=> Integer        3.+(4)    #=> 7        nil.class    #=> NilClass
```

**Paradigmen.** Ruby ist eine Multi-Paradigmen-Sprache mit einem rein **objektorientierten** Kern nach dem Vorbild von Smalltalk. Dazu kommen viele **funktionale** Elemente (Blöcke, Lambdas, Closures, `map`/`reduce`) und klassische imperative Konstrukte.

**Ausführung.** Ruby wird **interpretiert**. Die Referenzimplementierung CRuby/MRI übersetzt den Quellcode in Bytecode für die virtuelle Maschine **YARV**, der JIT-Compiler **YJIT** beschleunigt häufig ausgeführten Code. Alternativ läuft Ruby mit **JRuby** auf der JVM oder mit TruffleRuby auf GraalVM.

**Kontrollstrukturen.** Neben `if` und `while` gibt es die Gegenstücke `unless` und `until`, alle auch als nachgestellte Modifier (`puts "kalt" unless warm?`). `case/when` vergleicht mit dem Operator `===` und passt so auf Ranges, Klassen oder Regex. Seit Ruby 3.0 gibt es zudem **Pattern Matching** mit `case/in`:

```ruby
case {x: 3, y: 0}
in {x: 0, y: 0}             then "Ursprung"
in {x: Integer => x, y: 0}  then "auf x-Achse bei #{x}"   # => dieser Zweig
end
```

**Datenstrukturen.** `Array` und `Hash` (behält die Einfügereihenfolge) sind mit eigenen Literalen direkt in die Sprache eingebaut, dazu `Range` (`1..10`), `Symbol` (`:name`) und `String`. Das Modul **Enumerable** liefert über 50 Methoden für alle Collections:

```ruby
[1, 2, 3, 4, 5, 6].select(&:even?).map { |n| n * n }.sum   #=> 56
```

**Besonderheiten.** Objekte entstehen über Klassen (`Person.new`), aber diese Klassen sind jederzeit offen und veränderbar. Mixins, Singleton-Klassen, Blöcke und eine sehr mächtige **Metaprogrammierung** machen Ruby ideal für **interne DSLs** wie Rails, RSpec oder Rake. Diese Konzepte zeigt Kapitel 3.

## 3. Interessante Sprachkonzepte

### 3.1 Objektorientierung: Vererbung, Mixins und Meta-Klassen

**Vererbung.** 

Wie Java kennt Ruby nur **Einfachvererbung** (`class Student < Person`). Sichtbarkeiten gibt es zwar (`private`, `protected`), aber Instanzvariablen sind immer privat. Zugriff von aussen geht nur über Methoden, z.B. über per `attr_reader` generierte Getter.

**Mixins.** 

Statt Mehrfachvererbung gibt es **Module**, die mit `include` in eine Klasse «eingemischt» werden. Anders als ein Java-Interface bringt ein Modul echte Implementierungen mit. Implementiert eine Klasse z.B. nur `<=>`, erhält sie über das Mixin `Comparable` gratis `<`, `>`, `between?` und `clamp`. Wer `each` implementiert, bekommt mit `Enumerable` die ganze Collection-API.

```ruby
module Begruessbar
  def begruesse = "Hallo, ich bin #{name}"
end

class Person
  include Comparable, Begruessbar
  attr_reader :name, :alter
  def initialize(name, alter) = (@name, @alter = name, alter)
  def <=>(other) = alter <=> other.alter        # nur das implementieren …
end
class Student < Person; end

ada, bob = Person.new("Ada", 36), Student.new("Bob", 22)
ada > bob              #=> true   … und <, >, == usw. gibt's gratis
Student.ancestors      #=> [Student, Person, Comparable, Begruessbar, Object, …]
```

Die Liste `ancestors` zeigt die **Method Lookup Chain**: Module werden in die Vererbungskette eingefügt. Mit `prepend` landen sie sogar *vor* der Klasse und können so Methoden umhüllen.

**Meta-Klassen (Singleton-Klassen).** Klassen sind selbst Objekte (Instanzen von `Class`). Zudem besitzt jedes Objekt eine eigene, versteckte **Singleton-Klasse** («Eigenclass»). Dort kann man Methoden für *genau ein* Objekt definieren. Mit `def s.schrei = upcase + "!"` erhält z.B. nur *dieser eine* String `s` die Methode `schrei`. «Statische» Methoden wie in Java gibt es deshalb gar nicht: `def self.foo` ist eine Methode in der Singleton-Klasse des Klassenobjekts (`Person.singleton_class #=> #<Class:Person>`).

**Offene Klassen.** Jede Klasse, auch eingebaute, kann jederzeit erweitert werden (*Monkey Patching*): `class Integer; def minuten = self * 60; end` ergibt `5.minuten #=> 300`. **Refinements** begrenzen solche Änderungen auf einen Gültigkeitsbereich.

### 3.2 Metaprogrammierung

In Ruby ist Code, der Code schreibt, Alltag. Weil Klassendefinitionen **ausführbarer Code** sind, können zur Laufzeit Methoden erzeugt, abgefangen und aufgerufen werden:

- **`define_method`** erzeugt Methoden dynamisch, z.B. Getter/Setter für eine Liste von Feldnamen (so funktioniert auch `attr_accessor`).
- **`method_missing`** fängt Aufrufe nicht existierender Methoden ab. Das ist die Basis für «Ghost Methods» wie Rails' `find_by_name`. Dazu gehört immer `respond_to_missing?`.
- **`send`** ruft Methoden über ihren Namen auf (`3.send(:+, 4) #=> 7`), `instance_variable_get/set` greift auf den inneren Zustand zu.
- **Hooks** wie `included`, `inherited` oder `method_added` reagieren auf Ereignisse im Klassenmodell.

```ruby
class Roman                                       # Roman.XIV  #=> 14
  def self.method_missing(name, *args)
    return super unless name.match?(/\A[IVX]+\z/)
    roman_to_int(name.to_s)                       # «Ghost Method»
  end
  def self.respond_to_missing?(name, priv = false) = name.match?(/\A[IVX]+\z/) || super
end
```

Zusammen mit Blöcken und der Möglichkeit, Klammern wegzulassen, entstehen so **interne DSLs**, die fast wie Konfiguration aussehen, z.B. `has_many :comments` in Rails oder `expect(x).to eq 5` in RSpec. Der Trick dahinter ist oft `instance_eval`: Es führt einen Block mit einem **anderen `self`** aus, sodass Methoden ohne Empfänger aufgerufen werden können.

```ruby
class Pizza
  def initialize(&block) = instance_eval(&block)   # self im Block = neue Pizza
  def groesse(g) = @groesse = g
  def belag(*z)  = (@belag ||= []).concat(z)
end

Pizza.new do
  groesse :gross
  belag :tomate, :mozzarella                      # statt pizza.belag(...)
end
```

Clojure erreicht Ähnliches über Makros zur Compile-Zeit, Ruby dagegen zur Laufzeit über Objekte und Nachrichten.

### 3.3 Continuations

Eine **Continuation** ist «der Rest der Berechnung» als Objekt. Ruby kann sie mit `Kernel#callcc` (*call with current continuation*, bekannt aus Scheme) einfangen. Ein späteres `k.call` springt an die Stelle direkt nach dem `callcc` zurück, und zwar inklusive Call-Stack. Damit lassen sich Schleifen, Ausnahmen, Generatoren oder Backtracking (vgl. Prolog) selbst bauen.

```ruby
require "continuation"          # Warnung: "callcc is obsolete; use Fiber instead"
zaehler = 0
k = callcc { |c| c }            # aktuelle Continuation einfangen
zaehler += 1
puts "Durchlauf #{zaehler}"     # → Durchlauf 1, 2, 3
k.call(k) if zaehler < 3        # «Zeitreise» zurück hinter callcc
```

Continuations gelten seit Ruby 2.2 als **obsolet**, sind aber auch in Ruby 4.0 noch als Bibliothek enthalten. Ein Vorschlag zur Entfernung wurde 2025 u.a. mit Verweis auf den Lehrwert abgelehnt. Der moderne Ersatz sind **Fibers** (kooperative Koroutinen, quasi «einmal verwendbare» Continuations). Sie bilden die Grundlage für externe Iteratoren (`Enumerator`, `lazy`) und für asynchrone I/O mit dem Fiber-Scheduler:

```ruby
fib = Fiber.new { a, b = 0, 1; loop { Fiber.yield a; a, b = b, a + b } }
6.times.map { fib.resume }      #=> [0, 1, 1, 2, 3, 5]
```

### 3.4 Sigils

Als **Sigils** bezeichnet man Präfix-Zeichen, die etwas über einen Bezeichner aussagen. In Ruby zeigen sie den **Gültigkeitsbereich** an, nicht wie in Perl den Typ:

| Zeichen | Bedeutung | Beispiel |
|----|------------|-----|
| *(keins)* | lokale Variable / Methode | `zaehler` |
| `@` | Instanzvariable (pro Objekt) | `@count` |
| `@@` | Klassenvariable (geteilt in der ganzen Hierarchie) | `@@total` |
| `$` | globale Variable | `$debug`, `$stdout` |
| Grossbuchstabe | Konstante (auch Klassennamen) | `MAX`, `Person` |
| `:` | Symbol (unveränderlicher, eindeutiger Name) | `:name` |

Dazu kommen **Suffix-Konventionen** bei Methodennamen: `?` steht für ein Prädikat (`voll?`, `empty?`), `!` für eine «gefährliche»/mutierende Variante (`sort!` vs. `sort`), `=` für einen Setter (`host=`). Weil `@x` immer eine Instanzvariable ist, braucht Ruby weder `this.x` noch Feld-Deklarationen. Der Gültigkeitsbereich ist direkt im Namen sichtbar.

### 3.5 Blöcke

Fast jede Methode kann einen **Block** (`{ … }` oder `do … end`) entgegennehmen und ihn mit `yield` aufrufen. So schreibt man eigene Kontrollstrukturen wie `each`, `times` oder `File.open` als gewöhnliche Methoden. Ein Block ist eine **Closure**: Er kann lokale Variablen der Umgebung lesen *und verändern*. Ein `return` im Block beendet die *umgebende Methode* und nicht nur den Block. Deshalb verhalten sich Blöcke wie fest eingebaute Schleifen.

```ruby
def zweimal = (yield; yield)            # eigene Kontrollstruktur
zaehler = 0
zweimal { zaehler += 1 }                # Block verändert lokale Variable
zaehler                                 #=> 2

def erstes_negatives(zahlen)
  zahlen.each { |n| return n if n < 0 } # return verlässt die ganze Methode
  nil
end
erstes_negatives([3, -2, 5])            #=> -2
```

## 4. Demo-Code

Lauffähige Beispiele zu allen Konzepten liegen im Ordner `Code/`, ein Unterordner pro Kapitel: `01_grundlagen/`, `02_oo_mixins/`, `03_metaprogrammierung/`, `04_continuations/`, `05_sigils/`, `06_bloecke/`. Jedes Skript beginnt mit dem Beispiel aus dem Bericht und baut es weiter aus, z.B. zu einer Bestell-DSL, Rails-artigen `find_by_*`-Methoden oder Backtracking mit `callcc` (`amb`-Operator). `ruby run_all.rb` führt alle Beispiele aus, PCP-Übungen `[…]` (Setup siehe `Code/README.md`).

## 5. Technisches Team-Fazit

Ruby ist eine **sehr ausdrucksstarke und angenehm zu lesende** Sprache. Konsequente Objektorientierung, Blöcke und Mixins erlauben deutlich kompakteren Code als in Java. Die Metaprogrammierung ist beeindruckend, hat aber ihren Preis: Weil Methoden erst zur Laufzeit entstehen, helfen IDE und Compiler weniger, und Fehler zeigen sich spät. Dazu kommen die vergleichsweise geringe Performance und der Global VM Lock, der echte Parallelität einschränkt (Ractors sind noch experimentell). Für **Web-Backends (Rails), Skripting, Prototypen und DSLs** würden wir Ruby gerne einsetzen. Für grosse, performance-kritische oder stark typisierte Systeme würden wir eher zu Java, Kotlin oder Rust greifen.

## 6. Persönliches Fazit

**[Name 1]:** *[min. 1 Abschnitt: persönliche Erkenntnisse, Erfahrungen, Überraschungen …]*

**[Name 2]:** *[min. 1 Abschnitt]*

---
*Quellen: B. Tate, «Seven Languages in Seven Weeks», 2010 · P. Perrotta, «Metaprogramming Ruby 2», 2014 · docs.ruby-lang.org (Ruby 4.0) · bugs.ruby-lang.org, Misc #21299*
