# Kapitel 2 – Kontrollstrukturen: unless/until, Modifier, case/when mit ===, Pattern Matching
#
# Ausführen: ruby 01_grundlagen/kontrollstrukturen.rb

puts "== unless / until und nachgestellte Modifier =="
temperatur = 12
puts "kalt" unless temperatur > 20

n = 1
n *= 2 until n > 100
puts "erste Zweierpotenz > 100: #{n}"

# if ist ein Ausdruck und liefert einen Wert
status = if temperatur > 20 then "warm" else "kalt" end
puts "status = #{status}"

puts "\n== case/when vergleicht mit === =="
# `when X` ruft intern `X === wert` auf. Jede Klasse definiert === sinnvoll:
#   Range#=== prüft Enthaltensein, Class#=== prüft is_a?, Regexp#=== prüft Match,
#   Proc#=== ruft das Lambda auf.
def beschreibe(wert)
  case wert
  when nil                then "nichts"
  when 0..9               then "Zahl zwischen 0 und 9"   # Range#=== klappt auch für 3.14
  when Integer            then "grosse Zahl"
  when /\A\d+\z/          then "Zahl als String"
  when String, Symbol     then "Text"
  when ->(w) { w.respond_to?(:each) } then "etwas Aufzählbares"
  else "unbekannt"
  end
end

[nil, 7, 1234, "42", "hallo", :sym, [1, 2], 3.14].each do |w|
  puts "#{w.inspect.ljust(8)} -> #{beschreibe(w)}"
end

puts "\n== Pattern Matching mit case/in (seit Ruby 3.0) =="

def wo_liegt(punkt)
  case punkt
  in {x: 0, y: 0}             then "Ursprung"
  in {x: Integer => x, y: 0}  then "auf x-Achse bei #{x}"
  in {x: 0, y: Integer => y}  then "auf y-Achse bei #{y}"
  in {x:, y:} if x == y       then "auf der Diagonalen"     # Guard
  in {x:, y:}                 then "irgendwo (#{x}|#{y})"
  end
end

[{x: 0, y: 0}, {x: 3, y: 0}, {x: 0, y: -2}, {x: 4, y: 4}, {x: 1, y: 2}].each do |p|
  puts "#{p} -> #{wo_liegt(p)}"
end

puts "\n-- Arrays, Splat und Find-Pattern --"
def analysiere(liste)
  case liste
  in []                        then "leer"
  in [x]                       then "ein Element: #{x}"
  in [Integer => a, Integer => b] then "zwei Zahlen, Summe #{a + b}"
  in [first, *, last]          then "von #{first} bis #{last}"
  end
end
puts analysiere([])
puts analysiere([:a])
puts analysiere([3, 4])
puts analysiere(%w[a b c d])

# Find-Pattern: sucht irgendwo im Array
case [1, 42, "x", 7]
in [*, String => s, *]
  puts "erster String im Array: #{s.inspect}"
end

puts "\n-- Verschachtelte Daten, z.B. eine JSON-Antwort --"
antwort = {status: "ok", daten: {user: {name: "Ada", rollen: [:admin, :dev]}}}

case antwort
in {status: "ok", daten: {user: {name: String => name, rollen: [*, :admin, *]}}}
  puts "#{name} ist Admin"
in {status: "error", message:}
  puts "Fehler: #{message}"
end

puts "\n-- Eigene Klassen matchbar machen: deconstruct / deconstruct_keys --"
class Punkt
  attr_reader :x, :y
  def initialize(x, y) = (@x, @y = x, y)
  def deconstruct = [x, y]                       # für Array-Pattern
  def deconstruct_keys(_keys) = {x:, y:}         # für Hash-Pattern
end

case Punkt.new(5, 0)
in Punkt[x, 0] then puts "Punkt auf x-Achse bei #{x}"
end

case Punkt.new(2, 3)
in Punkt(x:, y:) if y > x then puts "Punkt oberhalb der Diagonalen"
end

puts "\n-- Einzeiler: => (zerlegen) und in (prüfen) --"
config = {db: {host: "localhost", port: 5432}}
config => {db: {host:, port:}}                   # Rightward Assignment
puts "host=#{host}, port=#{port}"
puts "Port ist Integer? #{config in {db: {port: Integer}}}"
