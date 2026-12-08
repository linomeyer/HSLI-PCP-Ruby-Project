# Kapitel 3.2 – Mixin Enumerable: wer `each` implementiert, bekommt die ganze Collection-API

# ---------------------------------------------------------------------------
# 1. Eine eigene Collection
# ---------------------------------------------------------------------------
# Enumerable verlangt von der Klasse nur eine einzige Methode: each.
# Alle anderen Methoden (map, select, sort_by, sum, ...) baut das Modul selbst
# auf each auf. Das ist ein super Beispiel für das Mixin-Prinzip: eine Methode liefern, sechzig bekommen.

class Kurs
  include Enumerable
  Teilnehmer = Struct.new(:name, :note)

  def initialize = @teilnehmer = []

  # yield übergibt jedes Element an den Block des Aufrufers.
  def each
    @teilnehmer.each { |t| yield t }
    self
  end

  def add(name, note)
    @teilnehmer << Teilnehmer.new(name, note)
    self # erlaubt Verkettung: kurs.add(...).add(...) java: return this;
  end
end

pcp = Kurs.new.add("Ada", 5.5).add("Bob", 4.0).add("Cleo", 6.0).add("Dan", 3.5)

# ---------------------------------------------------------------------------
# 2. Alles gratis dank Enumerable
# ---------------------------------------------------------------------------
puts pcp.map(&:name) #=> ["Ada", "Bob", "Cleo", "Dan"]
puts
puts pcp.select { |t| t.note >= 4 }.map(&:name) #=> ["Ada", "Bob", "Cleo"]
puts
puts pcp.max_by(&:note).name #=> "Cleo"
puts
puts pcp.sum(&:note) / pcp.count #=> 4.75
puts
puts Enumerable.instance_methods.size #=> 61

