# Kapitel 3.1 – Mixin Enumerable: wer `each` implementiert, bekommt die ganze Collection-API
#
# Ausführen: ruby 02_oo_mixins/eigenes_enumerable.rb

class Kurs
  include Enumerable

  Teilnehmer = Struct.new(:name, :note)

  def initialize(titel) = (@titel, @teilnehmer = titel, [])

  def <<(teilnehmer)
    @teilnehmer << teilnehmer
    self                                     # erlaubt Verkettung: kurs << a << b
  end

  # Die EINZIGE Methode, die wir für Enumerable schreiben müssen.
  def each
    return enum_for(:each) unless block_given?   # ohne Block: externer Iterator
    @teilnehmer.each { |t| yield t }
    self
  end
end

pcp = Kurs.new("PCP")
pcp << Kurs::Teilnehmer.new("Ada", 5.5) << Kurs::Teilnehmer.new("Bob", 4.0) <<
  Kurs::Teilnehmer.new("Cleo", 6.0) << Kurs::Teilnehmer.new("Dan", 3.5)

puts "== Alles gratis dank Enumerable =="
puts "map(&:name)              #=> #{pcp.map(&:name)}"
puts "select { note >= 4 }     #=> #{pcp.select { it.note >= 4 }.map(&:name)}"
puts "max_by(&:note).name      #=> #{pcp.max_by(&:note).name}"
puts "sum(&:note) / count      #=> #{(pcp.sum(&:note) / pcp.count).round(2)}"
puts "sort_by(&:note).first    #=> #{pcp.sort_by(&:note).first.name}"
puts "any? { note < 4 }        #=> #{pcp.any? { it.note < 4 }}"
puts "partition (bestanden)    #=> #{pcp.partition { it.note >= 4 }.map { |g| g.map(&:name) }}"
puts "each_with_index          #=> #{pcp.each_with_index.map { |t, i| "#{i + 1}. #{t.name}" }}"
puts "include?                 #=> #{pcp.include?(Kurs::Teilnehmer.new("Ada", 5.5))}"
puts "Methoden aus Enumerable: #{Enumerable.instance_methods.size}"

puts "\n== Externer Iterator (enum_for) =="
iter = pcp.each
puts iter.next.name
puts iter.next.name

puts "\n== Lazy funktioniert ebenfalls =="
p pcp.lazy.select { it.note > 4 }.map(&:name).first(1)

# Bonus: Unendliche, selbstgebaute Collection – Enumerable + lazy
class Primzahlen
  include Enumerable

  def each
    return enum_for(:each) unless block_given?
    (2..).each { |n| yield n if (2..Integer.sqrt(n)).none? { n % it == 0 } }
  end
end

puts "\n== Unendliche Collection =="
puts "erste 10 Primzahlen       #=> #{Primzahlen.new.first(10)}"
puts "erste Primzahl > 1000     #=> #{Primzahlen.new.find { it > 1000 }}"
puts "Primzwillinge (lazy)      #=> #{Primzahlen.new.lazy.each_cons(2).select { |a, b| b - a == 2 }.first(4)}"
