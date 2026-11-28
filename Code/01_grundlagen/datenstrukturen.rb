# Kapitel 2 – Datenstrukturen: Array, Hash, Range, Symbol, String und Enumerable
#
# Ausführen: ruby 01_grundlagen/datenstrukturen.rb

puts "== Literale direkt in der Sprache =="
zahlen = [1, 2, 3, 4, 5, 6]
person = {name: "Ada", alter: 36}               # Symbol-Keys
bereich = 1..10                                 # inklusive 10
halb    = 1...10                                # exklusive 10
woerter = %w[apfel birne kirsche]               # Array von Strings
p zahlen, person, bereich.to_a, halb.last(2), woerter

puts "\n== Hash behält die Einfügereihenfolge =="
h = {}
h[:z] = 1; h[:a] = 2; h[:m] = 3
p h.keys                                        #=> [:z, :a, :m]

puts "\n== Symbol vs. String =="
puts ":name.equal?(:name)   #=> #{:name.equal?(:name)}     (immer dasselbe Objekt)"
puts "String.new('x').equal?(String.new('x')) #=> #{String.new("x").equal?(String.new("x"))}"

puts "\n== Enumerable: über 50 Methoden für jede Collection =="
puts "Beispiel aus dem Bericht:"
puts "  [1, 2, 3, 4, 5, 6].select(&:even?).map { |n| n * n }.sum #=> #{zahlen.select(&:even?).map { |n| n * n }.sum}"

puts "\nWeitere Beispiele:"
puts "  partition(&:odd?)    #=> #{zahlen.partition(&:odd?).inspect}"
puts "  each_slice(2)        #=> #{zahlen.each_slice(2).to_a.inspect}"
puts "  each_cons(3).first 2 #=> #{zahlen.each_cons(3).first(2).inspect}"
puts "  reduce(:*)           #=> #{zahlen.reduce(:*)}"
puts "  minmax               #=> #{zahlen.minmax.inspect}"
puts "  zip(woerter)         #=> #{zahlen.zip(woerter).first(3).inspect}"
puts "  sum / count          #=> Ø #{zahlen.sum.fdiv(zahlen.count)}"

text = "der hund und der kater und die maus"
puts "\nWorthäufigkeit mit tally:"
p text.split.tally.sort_by { |_, n| -n }.first(3)

puts "\ngroup_by und transform_values:"
leute = [
  {name: "Ada", abteilung: :dev},
  {name: "Bob", abteilung: :ops},
  {name: "Cleo", abteilung: :dev}
]
p leute.group_by { it[:abteilung] }.transform_values { |l| l.map { it[:name] } }
# `it` ist (seit Ruby 3.4) der implizite Blockparameter

puts "\n== Ranges sind mehr als Zahlenfolgen =="
p ("a".."e").to_a
p (1..20).step(5).to_a
puts "(1..).lazy: unendliche Range, nur das Nötige wird berechnet"
p (1..).lazy.map { it * it }.select(&:even?).first(5)

puts "\n== Strings sind veränderbar (ausser eingefroren) =="
s = +"Hallo"            # unary + liefert eine veränderbare Kopie
s << ", Welt"
s.upcase!
p s
p "Ruby".chars, "Ruby".reverse, "ruby " * 3
