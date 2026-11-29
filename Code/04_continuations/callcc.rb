# Kapitel 3.3 – Continuations mit callcc: «der Rest der Berechnung» als Objekt
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Ausführen: ruby 04_continuations/callcc.rb   (Abschnitt 1 gibt etwas aus)
# Ruby warnt beim require: "callcc is obsolete; use Fiber instead". Das ist so gewollt.

require "continuation"

# ---------------------------------------------------------------------------
# 1. Beispiel aus dem Bericht: Schleife ohne Schleife
# ---------------------------------------------------------------------------
# callcc { |c| ... } übergibt dem Block die aktuelle Continuation c: ein
# Objekt, das für «alles, was nach callcc noch passiert» steht. Ruft man
# später k.call auf, springt das Programm genau hinter callcc zurück und
# läuft von dort weiter, inklusive Call-Stack. Lokale Variablen behalten
# dabei ihren aktuellen Wert, darum zählt zaehler weiter hoch.

zaehler = 0
k = callcc { |c| c }         # Continuation einfangen: k zeigt auf «hier»
zaehler += 1
puts "Durchlauf #{zaehler}"  # gibt aus: Durchlauf 1, Durchlauf 2, Durchlauf 3
k.call(k) if zaehler < 3     # zurückspringen hinter callcc

# Warum k.call(k)? Nach dem Sprung liefert callcc das Argument von call.
# Die Zuweisung `k = callcc ...` wird also erneut ausgeführt, diesmal mit
# diesem Argument. Mit k.call ohne Argument wäre k danach nil.

# ---------------------------------------------------------------------------
# 2. Rückgabewert von callcc
# ---------------------------------------------------------------------------
# Endet der Block normal, liefert callcc den Wert des Blocks. Ruft der Block
# die Continuation auf, bricht er sofort ab, und callcc liefert das Argument.

callcc { |c| :blockwert }                       #=> :blockwert
callcc { |c| c.call(:sprung); :nie_erreicht }   #=> :sprung

# ---------------------------------------------------------------------------
# 3. Kontrollfluss selbst bauen: ein eigenes «break»
# ---------------------------------------------------------------------------
# Mit Continuations lassen sich Sprachkonstrukte wie break, return oder
# Exceptions als gewöhnliche Funktionen nachbauen. Hier springt raus.call(x)
# aus der each-Schleife direkt ans Ende von callcc, und callcc liefert x.

def finde_erstes(collection)
  callcc do |raus|
    collection.each { |x| raus.call(x) if yield(x) }
    nil                                          # nichts gefunden
  end
end

finde_erstes([3, 8, 12, 5]) { |x| x > 7 }       #=> 8

# ---------------------------------------------------------------------------
# 4. Backtracking mit dem amb-Operator (wie in Prolog)
# ---------------------------------------------------------------------------
# Hier zeigt sich, was Continuations können, was break & Co. nicht können:
# Man kann auch in eine Berechnung ZURÜCKspringen, die schon weitergelaufen ist.
#
# waehle(1, 2, 3) gibt zuerst 1 zurück, merkt sich aber per Continuation die
# Stelle. Scheitert später eine Bedingung (pruefe!), springt das Programm zur
# letzten Wahl zurück und probiert dort den nächsten Wert. Sind alle Werte
# durch, geht es eine Wahl weiter nach oben. Das ist genau die Tiefensuche,
# mit der Prolog Lösungen sucht.

class Amb
  def initialize = @rueckspruenge = []

  def waehle(*optionen)
    optionen.each do |option|
      callcc do |naechste_option|
        @rueckspruenge << naechste_option    # bei Misserfolg: hierher zurück
        return option
      end
    end
    scheitere!                               # alle Optionen erschöpft
  end

  def pruefe!(bedingung) = bedingung || scheitere!

  def scheitere!
    raise "keine Lösung" if @rueckspruenge.empty?
    @rueckspruenge.pop.call
  end
end

# Logikrätsel: Ada, Bob, Cleo und Dan wohnen in Stock 1 bis 4, jede Person in
# einem anderen Stock. Der Code liest sich fast wie die Aufgabenstellung, die
# Suche nach der Lösung übernimmt amb.

amb  = Amb.new
ada  = amb.waehle(1, 2, 3, 4)
bob  = amb.waehle(1, 2, 3, 4)
cleo = amb.waehle(1, 2, 3, 4)
dan  = amb.waehle(1, 2, 3, 4)

amb.pruefe!([ada, bob, cleo, dan].uniq.size == 4)   # alle in verschiedenen Stockwerken
amb.pruefe!(ada != 4)                               # Ada wohnt nicht ganz oben
amb.pruefe!(bob != 1)                               # Bob wohnt nicht ganz unten
amb.pruefe!(cleo != 1 && cleo != 4)                 # Cleo wohnt weder oben noch unten
amb.pruefe!(dan > bob)                              # Dan wohnt höher als Bob
amb.pruefe!((cleo - ada).abs != 1)                  # Cleo wohnt nicht direkt neben Ada

[ada, bob, cleo, dan]        #=> [1, 2, 3, 4]
