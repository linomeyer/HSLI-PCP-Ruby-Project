# PCP-Übung Prolog 1+2 (SW02), Aufgabe 4: Karte färben (Zentralschweizer Kantone)
#
# Aufgabenstellung (ursprünglich Prolog):
#   Die sechs Zentralschweizer Kantone LU, NW, OW, SZ, UR und ZG sollen mit den drei
#   Farben gelb, rot und grün eingefärbt werden. Angrenzende Kantone dürfen nicht
#   dieselbe Farbe haben. Vorgegeben: Uri = gelb, Schwyz = rot.
#   Wie viele Lösungen gibt es?
#
# Gezeigte Ruby-Konzepte:
#   - Continuations (`callcc`): Bau eines Prolog-artigen Backtracking-Operators (`Amb`)
#   - Symbole (`:gelb`, `:rot`, `:gruen`) und funktionale Bedingungen
#
# Ausführen: ruby 07_pcp_uebungen/sw02_aufg04_karte_faerben.rb

require "continuation"

# Minimaler Backtracking-Solver mittels Continuations (vgl. `04_continuations/callcc.rb`)
class Amb
  Exhausted = Class.new(StandardError)

  def initialize = @checkpoints = []

  def waehle(*optionen)
    optionen.each do |option|
      callcc do |weiter|
        @checkpoints << weiter
        return option
      end
    end
    scheitere!
  end

  def pruefe!(bedingung) = bedingung || scheitere!

  def scheitere!
    raise Exhausted if @checkpoints.empty?
    @checkpoints.pop.call
  end
end

def loese_karte_faerben
  farben = %i[gelb rot gruen]
  amb = Amb.new
  loesungen = []

  begin
    # Vorgegebene Farben (UR = gelb, SZ = rot)
    ur = :gelb
    sz = :rot

    # Freie Kantone über non-deterministische Wahl (`amb.waehle`) belegen
    nw = amb.waehle(*farben)
    lu = amb.waehle(*farben)
    zg = amb.waehle(*farben)
    ow = amb.waehle(*farben)

    # Nachbarschaftsbedingungen der Zentralschweizer Kantone (gemäss Karte):
    #   LU grenzt an ZG, SZ, NW, OW
    #   ZG grenzt an LU, SZ
    #   SZ grenzt an ZG, LU, NW, UR
    #   NW grenzt an LU, OW, SZ, UR
    #   OW grenzt an LU, NW, UR (Engelberg)
    #   UR grenzt an SZ, NW, OW
    nachbarn = [
      [lu, zg], [lu, sz], [lu, nw], [lu, ow],
      [zg, sz],
      [sz, nw], [sz, ur],
      [nw, ow], [nw, ur],
      [ow, ur]
    ]
    nachbarn.each { |a, b| amb.pruefe!(a != b) }

    loesungen << { LU: lu, NW: nw, OW: ow, SZ: sz, UR: ur, ZG: zg }

    # Backtracking erzwingen, um ALLE möglichen Lösungen zu finden (wie `;` in Prolog)
    amb.scheitere!
  rescue Amb::Exhausted
    loesungen
  end
end

if __FILE__ == $PROGRAM_NAME
  puts "== SW02 Aufgabe 4: Zentralschweiz färben mit callcc-Backtracking =="
  loesungen = loese_karte_faerben
  puts "Anzahl gefundener Lösungen: #{loesungen.size}"
  loesungen.each_with_index do |loesung, idx|
    puts "Lösung #{idx + 1}: #{loesung.map { |k, f| "#{k}=#{f}" }.join(', ')}"
  end
end
