# Kapitel 3.4 – Continuations mit callcc: «der Rest der Berechnung» als Objekt
# Hinweis: continuations sind seit ruby 2.2 obsolet und es wird geraten stattdessen Fibers zu verwenden, siehe fibers.rb

require "continuation"

# Vorstellung: eine Continuation ist wie ein Save in einem Game.
#
#   callcc { |c| ... }   legt einen Save an
#   c.call(x)            lädt den Speicherpunkt: das Programm springt dorthin
#                        zurück, und callcc gibt diesmal x zurück
#
# Wichtig: Gespeichert wird nur, WO man im Programm ist (inkl. Call-Stack),
# nicht, WAS in den Variablen steht. Variablen behalten beim Zurückspringen
# ihren aktuellen Wert.

# ---------------------------------------------------------------------------
# 1. callcc ist ein Ausdruck mit Rückgabewert
# ---------------------------------------------------------------------------
# Ohne Sprung verhält sich callcc wie jede andere Methode mit Blcok: Es liefert einfach den Wert des Blocks

callcc { |c| :blockwert } #=> :blockwert

# Ruft der Block c.call(x) auf, bricht er sofort ab, und callcc liefert x.
# Wie ein return aus dem Block.

callcc { |c| c.call(:sprung); :nie_erreicht } #=> :sprung

# ---------------------------------------------------------------------------
# 2. Beispiel: «Bombe entschärfen mit Savegame» (Mini-Backtracking)
# ---------------------------------------------------------------------------
# Spannend wird es, wenn man den Ausgang von callcc speichert und erst aufruft,
# nachdem die Methode `waehle` längst beendet ist. Dann kehrt `waehle` ein
# zweites und drittes Mal zurück – jeweils mit dem nächsten Draht!

def waehle(optionen)
  callcc { |ausgang| $save = ausgang; optionen.shift }
end

draehte = [:rot, :blau, :gruen]
draht = waehle(draehte)                 # waehle() ist hier schon komplett fertig!

puts "Schneide :#{draht} durch..."
if draht != :gruen
  puts "  BOOM! Lade Savegame..."
  $save.call(draehte.shift)             # waehle() kehrt nochmals mit neuem Draht zurück!
end
puts "  Bombe entschärft mit :#{draht}!"

# ---------------------------------------------------------------------------
# 3. Kontrollfluss selbst bauen: ein eigenes «break»
# ---------------------------------------------------------------------------
# Mit Continuations lassen sich Sprachkonstrukte wie break, return oder
# Exceptions als normale Funktionen nachbauen. Hier springt raus.call(x)
# aus der each-Schleife direkt ans Ende von callcc, und callcc liefert x.

def finde_erstes(collection)
  callcc do |raus|
    collection.each { |x| raus.call(x) if yield(x) }
    nil # nichts gefunden
  end
end

finde_erstes([3, 8, 12, 5]) { |x| x > 7 } #=> 8

# ---------------------------------------------------------------------------
# 4. Backtracking wie in Prolog
# ---------------------------------------------------------------------------
# waehle(1, 2, 3) gibt zuerst 1 zurück, merkt sich aber mit der Continuation die
# Stelle. Scheitert später eine Bedingung (pruefe), springt das Programm zur
# letzten Wahl zurück und probiert dort den nächsten Wert. Sind alle Werte
# durch, geht es eine Wahl weiter nach oben.
# Das ist wie die Tiefensuche, mit der Prolog Lösungen sucht.

class Amb
  def initialize = @rueckspruenge = []

  def waehle(*optionen)
    optionen.each do |option|
      callcc do |naechste_option|
        @rueckspruenge << naechste_option # bei fail: hierher zurück
        return option
      end
    end
    failed
  end

  def pruefe(bedingung) = bedingung || failed

  def failed
    raise "keine Lösung" if @rueckspruenge.empty?
    @rueckspruenge.pop.call
  end
end

# Logikrätsel: Ada, Bob, Cleo und Dan wohnen in Stock 1 bis 4, jede Person in
# einem anderen Stock. Der Code liest sich fast wie die Aufgabenstellung, die
# Suche nach der Lösung übernimmt amb.

amb = Amb.new

ada = amb.waehle(1, 2, 3, 4)
bob = amb.waehle(1, 2, 3, 4)
cleo = amb.waehle(1, 2, 3, 4)
dan = amb.waehle(1, 2, 3, 4)

amb.pruefe([ada, bob, cleo, dan].uniq.size == 4) # alle in verschiedenen Stockwerken
amb.pruefe(ada != 4) # Ada wohnt nicht ganz oben
amb.pruefe(bob != 1) # Bob wohnt nicht ganz unten
amb.pruefe(cleo != 1 && cleo != 4) # Cleo wohnt weder oben noch unten
amb.pruefe(dan > bob) # Dan wohnt höher als Bob
amb.pruefe((cleo - ada).abs != 1) # Cleo wohnt nicht direkt neben Ada

puts [ada, bob, cleo, dan] #=> [1, 2, 3, 4]
