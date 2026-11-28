# Kapitel 3.3 – Continuations mit callcc: «der Rest der Berechnung» als Objekt
#
# Ausführen: ruby 04_continuations/callcc.rb
# (Ruby gibt beim require eine Warnung aus: "callcc is obsolete; use Fiber instead")

require "continuation"

puts "== 1. Das Beispiel aus dem Bericht: Schleife ohne Schleife =="
zaehler = 0
k = callcc { |c| c }            # aktuelle Continuation einfangen
zaehler += 1
puts "Durchlauf #{zaehler}"     # → Durchlauf 1, 2, 3
k.call(k) if zaehler < 3        # «Zeitreise» zurück hinter callcc
# Warum k.call(k)? Nach dem Sprung ist callcc's Rückgabewert das Argument von call.
# Würden wir k.call ohne Argument aufrufen, wäre k danach nil.

puts "\n== 2. Rückgabewert von callcc =="
# Wird der Block normal beendet, liefert callcc den Blockwert.
# Wird die Continuation aufgerufen, liefert callcc das Argument von call.
puts "normal:    #{callcc { |_c| :blockwert }}"
puts "mit call:  #{callcc { |c| c.call(:sprung); :wird_nie_erreicht }}"

puts "\n== 3. Early Exit / eigenes `break` für beliebige Iteratoren =="

def finde_erstes(collection)
  callcc do |raus|
    collection.each { |x| raus.call(x) if yield(x) }
    nil
  end
end

p finde_erstes([3, 8, 12, 5]) { it > 7 }       #=> 8
p finde_erstes(1..Float::INFINITY) { (it**2).to_s.end_with?("444") } #=> 38

puts "\n== 4. Eigene Exceptions: throw/catch nachgebaut =="

class MeinCatch
  def self.versuche
    handler = nil
    ergebnis = callcc do |nach_catch|
      handler = ->(fehler) { nach_catch.call("abgefangen: #{fehler}") }
      yield handler
    end
    ergebnis
  end
end

def tief_verschachtelt(werfen, tiefe = 0)
  return werfen.call("Fehler in Tiefe #{tiefe}") if tiefe == 5
  tief_verschachtelt(werfen, tiefe + 1)
  "nie erreicht"
end

puts MeinCatch.versuche { |wirf| tief_verschachtelt(wirf) }
puts MeinCatch.versuche { |_wirf| "alles gut" }

puts "\n== 5. Backtracking mit dem amb-Operator (vgl. Prolog) =="
# amb ("ambiguous") wählt einen Wert aus. Scheitert später eine Bedingung,
# springt pruefe! per Continuation zurück zur letzten Wahl und probiert die nächste.
# Das ist genau die Suchstrategie von Prolog – hier in ~20 Zeilen Ruby.

class Amb
  def initialize = @rueckspruenge = []

  def waehle(*optionen)
    optionen.each do |option|
      callcc do |weiter|
        @rueckspruenge << weiter        # «hierher zurück, falls es scheitert»
        return option
      end
    end
    scheitere!                          # alle Optionen erschöpft → eine Ebene höher
  end

  def pruefe!(bedingung) = bedingung || scheitere!

  def scheitere!
    raise "keine Lösung gefunden" if @rueckspruenge.empty?
    @rueckspruenge.pop.call
  end
end

puts "-- Pythagoreische Tripel --"
amb = Amb.new
a = amb.waehle(*1..20)
b = amb.waehle(*a..20)
c = amb.waehle(*b..30)
amb.pruefe!(a * a + b * b == c * c)
puts "erstes Tripel: a=#{a}, b=#{b}, c=#{c}"

puts "\n-- Logikrätsel: Wer wohnt in welchem Stock? --"
# Ada, Bob, Cleo und Dan wohnen in Stock 1–4 (je einer).
#  - Ada wohnt nicht im obersten Stock.
#  - Bob wohnt nicht im untersten Stock.
#  - Cleo wohnt weder ganz oben noch ganz unten.
#  - Dan wohnt höher als Bob.
#  - Cleo wohnt nicht direkt neben Ada.
amb = Amb.new
stock = (1..4).to_a
ada  = amb.waehle(*stock)
bob  = amb.waehle(*stock)
cleo = amb.waehle(*stock)
dan  = amb.waehle(*stock)
amb.pruefe!([ada, bob, cleo, dan].uniq.size == 4)
amb.pruefe!(ada != 4)
amb.pruefe!(bob != 1)
amb.pruefe!(![1, 4].include?(cleo))
amb.pruefe!(dan > bob)
amb.pruefe!((cleo - ada).abs != 1)
{Ada: ada, Bob: bob, Cleo: cleo, Dan: dan}.sort_by { -it[1] }.each do |name, s|
  puts "  Stock #{s}: #{name}"
end
