# Kapitel 2 – Typsystem: dynamisch, aber stark · alles ist ein Objekt · Duck Typing
#
# Ausführen: ruby 01_grundlagen/typsystem.rb

puts "== Alles ist ein Objekt =="
puts "5.class       #=> #{5.class}"
puts "nil.class     #=> #{nil.class}"
puts "true.class    #=> #{true.class}"
puts "Integer.class #=> #{Integer.class}"          # auch Klassen sind Objekte
puts "5.methods.size #=> #{5.methods.size}"         # eine Zahl hat >100 Methoden

puts "\n== Operatoren sind Methoden =="
puts "3.+(4)        #=> #{3.+(4)}"
puts "3.send(:*, 4) #=> #{3.send(:*, 4)}"
puts "[1, 2].<<(3)  #=> #{[1, 2].<<(3).inspect}"
puts "5.between?(1, 10) #=> #{5.between?(1, 10)}"

puts "\n== Keine Überläufe: Integer hat beliebige Genauigkeit =="
puts "2**100 #=> #{2**100}"

puts "\n== Dynamisch: Variablen haben keinen Typ, nur Werte =="
x = 42
puts "x = 42      -> #{x.class}"
x = "zweiundvierzig"
puts "x = \"...\"   -> #{x.class}"

puts "\n== Stark: keine stillen Umwandlungen =="
begin
  "5" + 5
rescue TypeError => e
  puts %("5" + 5     -> TypeError: #{e.message})
end
puts %("5" + 5.to_s -> #{("5" + 5.to_s).inspect}   (explizit umwandeln))
puts %("5".to_i + 5 -> #{"5".to_i + 5})
puts %(Integer("abc") wirft ArgumentError, "abc".to_i liefert #{"abc".to_i})

puts "\n== Duck Typing: Was zählt, sind die Methoden, nicht die Klasse =="

class Ente
  def quak = "Quak!"
end

class Roboter
  def quak = "*bzzt* QUAK.EXE"
end

class Hund; end

def lass_quaken(tier)
  return "#{tier.class} kann nicht quaken" unless tier.respond_to?(:quak)
  "#{tier.class}: #{tier.quak}"
end

[Ente.new, Roboter.new, Hund.new].each { |t| puts lass_quaken(t) }

# Ein typisches Beispiel aus der Standardbibliothek: Alles, was `<<` versteht,
# kann als "Ausgabeziel" dienen – ein String, ein Array oder $stdout.
def protokolliere(ziel)
  ziel << "Zeile 1\n" << "Zeile 2\n"
end

puts "\nprotokolliere(String) -> #{protokolliere(+"").inspect}"
puts "protokolliere(Array)  -> #{protokolliere([]).inspect}"
print "protokolliere($stdout):\n"
protokolliere($stdout)
