# Kapitel 3.1 – Meta-Klassen: Klassen sind Objekte, jedes Objekt hat eine Singleton-Klasse

# ---------------------------------------------------------------------------
# 1. Klassen sind Objekte
# ---------------------------------------------------------------------------
# Eine Klasse ist in Ruby ein ganz normales Objekt, nämlich eine Instanz von Class.
String.class #=> Class
Class.class #=> Class | Class ist eine Instanz von sich selbst

# Darum kann man Klassen zur Laufzeit erzeugen und in Variablen speichern.
# `class Hund ... end` ist im Grunde nur eine schönere Schreibweise hierfür:
Hund = Class.new do
  def bellen = "Wuff!"
end
Hund.new.bellen #=> "Wuff!"

# ---------------------------------------------------------------------------
# 2. Singleton-Klassen: Methoden für genau EIN Objekt
# ---------------------------------------------------------------------------
# Jedes Objekt hat zusätzlich eine eigene, versteckte Klasse: die
# Singleton-Klasse. Definiert man eine Methode direkt auf einem Objekt, landet
# sie dort und gilt nur für dieses eine Objekt.

s = String.new("hallo")
t = String.new("welt")

def s.schrei = upcase + "!"

s.schrei #=> "HALLO!"
t.respond_to?(:schrei) #=> false    t ist auch ein String, hat die Methode aber nicht
s.singleton_methods #=> [:schrei]

# ---------------------------------------------------------------------------
# 3. Es gibt keine «static»-Methoden
# ---------------------------------------------------------------------------
# Es gibt aber Klassen-Methoden und Klassen-Instanzvariablen die sich fast genau wie static in java verhalten.
# Innerhalb von `class Person ... end` ist self die Klasse Person selbst.
# `def self.spezies` ist also dasselbe wie `def s.schrei` oben: eine
# Singleton-Methode, nur eben auf dem Objekt zur Klasse Person. (Nicht vergessen: die Klasse selbst ist auch ein Objekt)

class Person
  def self.spezies = "Homo sapiens"

  # Klassen-Instanzvariable: gehört dem Objekt Person, nicht den einzelnen Personen Objekten.
  @anzahl = 0

  # class << self öffnet die Singleton-Klasse. Alles darin wird Klassenmethode ("static").
  class << self
    attr_reader :anzahl

    def erstelle
      @anzahl += 1
      new
    end
  end
end

Person.erstelle
Person.erstelle
Person.anzahl #=> 2
Person.singleton_methods #=> [:anzahl, :erstelle, :spezies]

# Klassenmethoden werden vererbt. Das funktioniert, weil auch die
# Singleton-Klassen eine Vererbungskette bilden, parallel zu den Klassen:
class Student < Person; end

Student.spezies #=> "Homo sapiens"
Student.singleton_class.superclass #=> #<Class:Person>

# ---------------------------------------------------------------------------
# 4. extend: ein Modul in ein einzelnes Objekt mischen
# ---------------------------------------------------------------------------

module Superkraft
  def fliegen = "fliegt davon!"
end

superman = Person.new
superman.extend(Superkraft)
superman.fliegen #=> "fliegt davon!"
Person.new.respond_to?(:fliegen) #=> false

# ---------------------------------------------------------------------------
# 5. Praxis: Test-Double ohne Mocking-Framework
# ---------------------------------------------------------------------------
# Im Test will den Aufruf der echten Implementation teilweise vermeiden. Statt einer
# Mock-Bibliothek kann man in Ruby einfach die Methode für eine Instanz überschreiben.

class Wetter
  def temperatur = raise("Nicht aufrufen in einem Test!")
end

def kleiderwahl(w) = w.temperatur < 10 ? "Jacke" : "T-Shirt"

wetter = Wetter.new

def wetter.temperatur = 5 # nur diese Instanz liefert jetzt 5

kleiderwahl(wetter) #=> "Jacke"
