# Kapitel 3.1 – Mixin Enumerable: wer `each` implementiert, bekommt die ganze Collection-API
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 02_oo_mixins/eigenes_enumerable.rb

# ---------------------------------------------------------------------------
# 1. Eine eigene Collection
# ---------------------------------------------------------------------------
# Enumerable verlangt von der Klasse nur eine einzige Methode: each.
# Alle anderen Methoden (map, select, sort_by, sum, ...) baut das Modul selbst
# auf each auf. Das ist das Mixin-Prinzip in Reinform: eine Methode liefern,
# sechzig bekommen.

class Kurs
  include Enumerable

  Teilnehmer = Struct.new(:name, :note)   # Struct: kleine Klasse mit zwei Feldern

  def initialize = @teilnehmer = []

  def add(name, note)
    @teilnehmer << Teilnehmer.new(name, note)
    self                                   # erlaubt Verkettung: kurs.add(...).add(...)
  end

  # yield übergibt jedes Element an den Block des Aufrufers.
  def each
    return enum_for(:each) unless block_given?   # siehe Abschnitt 3
    @teilnehmer.each { |t| yield t }
    self
  end
end

pcp = Kurs.new.add("Ada", 5.5).add("Bob", 4.0).add("Cleo", 6.0).add("Dan", 3.5)

# ---------------------------------------------------------------------------
# 2. Alles gratis dank Enumerable
# ---------------------------------------------------------------------------
pcp.map(&:name)                               #=> ["Ada", "Bob", "Cleo", "Dan"]
pcp.select { |t| t.note >= 4 }.map(&:name)    #=> ["Ada", "Bob", "Cleo"]
pcp.max_by(&:note).name                       #=> "Cleo"
pcp.sum(&:note) / pcp.count                   #=> 4.75
Enumerable.instance_methods.size              #=> 61

# ---------------------------------------------------------------------------
# 3. Interner vs. externer Iterator
# ---------------------------------------------------------------------------
# Mit Block ist each ein INTERNER Iterator: each steuert die Schleife und ruft
# den Block für jedes Element auf.
# Ohne Block liefert each (dank enum_for) einen Enumerator, also einen
# EXTERNEN Iterator wie in Java: Der Aufrufer holt die Elemente mit next
# selbst ab, wann er will. Intern steckt dahinter eine Fiber (04_continuations).

iter = pcp.each
iter.next.name               #=> "Ada"
iter.next.name               #=> "Bob"
