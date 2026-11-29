# Kapitel 3.1 – Meta-Klassen: Klassen sind Objekte, jedes Objekt hat eine Singleton-Klasse
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 02_oo_mixins/singleton_klassen.rb

# ---------------------------------------------------------------------------
# 1. Klassen sind Objekte
# ---------------------------------------------------------------------------
# Eine Klasse ist in Ruby ein ganz normales Objekt, nämlich eine Instanz von Class.
String.class                 #=> Class
Class.class                  #=> Class    Class ist eine Instanz von sich selbst

# Darum kann man Klassen zur Laufzeit erzeugen und in Variablen speichern.
# `class Hund ... end` ist im Grunde nur eine schönere Schreibweise hierfür:
Hund = Class.new do
  def bellen = "Wuff!"
end
Hund.new.bellen              #=> "Wuff!"

# ---------------------------------------------------------------------------
# 2. Singleton-Klassen: Methoden für genau EIN Objekt
# ---------------------------------------------------------------------------
# Jedes Objekt hat zusätzlich eine eigene, versteckte Klasse: die
# Singleton-Klasse (auch «Eigenclass»). Sie steht in der Lookup Chain vor der
# normalen Klasse. Definiert man eine Methode direkt auf einem Objekt, landet
# sie dort und gilt nur für dieses eine Objekt.

s = String.new("hallo")
t = String.new("welt")

def s.schrei = upcase + "!"

s.schrei                     #=> "HALLO!"
t.respond_to?(:schrei)       #=> false    t ist auch ein String, hat die Methode aber nicht
s.singleton_methods          #=> [:schrei]
s.singleton_class.superclass #=> String   die Singleton-Klasse sitzt direkt vor String

# ---------------------------------------------------------------------------
# 3. Es gibt keine «static»-Methoden
# ---------------------------------------------------------------------------
# Innerhalb von `class Person ... end` ist self die Klasse Person selbst.
# `def self.spezies` ist also dasselbe wie `def s.schrei` oben: eine
# Singleton-Methode, nur eben auf dem Objekt Person. Eine «Klassenmethode»
# ist in Ruby nichts anderes.

class Person
  def self.spezies = "Homo sapiens"

  # Klassen-Instanzvariable: gehört dem Objekt Person, nicht den einzelnen Personen.
  @anzahl = 0

  # class << self öffnet die Singleton-Klasse. Alles darin wird Klassenmethode.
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
Person.anzahl                #=> 2
Person.singleton_methods.sort   #=> [:anzahl, :erstelle, :spezies]
Person.singleton_class       #=> #<Class:Person>

# Klassenmethoden werden vererbt. Das funktioniert, weil auch die
# Singleton-Klassen eine Vererbungskette bilden, parallel zu den Klassen:
class Student < Person; end
Student.spezies                       #=> "Homo sapiens"
Student.singleton_class.superclass    #=> #<Class:Person>

# ---------------------------------------------------------------------------
# 4. extend: ein Modul in EIN Objekt mischen
# ---------------------------------------------------------------------------
# include mischt ein Modul in die Klasse, also in alle Instanzen. extend mischt
# es in die Singleton-Klasse eines einzelnen Objekts.

module Superkraft
  def fliegen = "fliegt davon!"
end

clark = Person.new
clark.extend(Superkraft)
clark.fliegen                         #=> "fliegt davon!"
Person.new.respond_to?(:fliegen)      #=> false

# ---------------------------------------------------------------------------
# 5. Praxis: Test-Double ohne Mocking-Framework
# ---------------------------------------------------------------------------
# Im Test will man den echten Netzwerkzugriff vermeiden. Statt einer
# Mock-Bibliothek überschreibt man die Methode nur für diese eine Instanz.

class Wetterdienst
  def temperatur = raise("Netzwerkzugriff im Test!")
end

def kleiderwahl(dienst) = dienst.temperatur < 10 ? "Jacke" : "T-Shirt"

dienst = Wetterdienst.new
def dienst.temperatur = 5             # nur diese Instanz liefert jetzt 5
kleiderwahl(dienst)                   #=> "Jacke"
