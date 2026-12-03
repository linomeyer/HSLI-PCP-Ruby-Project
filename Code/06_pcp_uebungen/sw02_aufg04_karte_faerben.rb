# PCP-Übung Prolog 1+2 (SW02), Aufgabe 4: Karte färben (Zentralschweizer Kantone)
#
# Aufgabenstellung (ursprünglich Prolog):
#   Die sechs Zentralschweizer Kantone LU, NW, OW, SZ, UR und ZG sollen mit den drei
#   Farben gelb, rot und grün eingefärbt werden. Angrenzende Kantone dürfen nicht
#   dieselbe Farbe haben. Vorgegeben: Uri = gelb, Schwyz = rot.
#   Wie viele Lösungen gibt es?
#
# Gezeigte Ruby-Konzepte:
#   - `Array#repeated_permutation` + `.lazy.map.filter.to_a` (kompakte deklarative Lösung)
#   - Symbole (`%i[gelb rot gruen]`) und Block-Prädikate (`all?`)
#
# Ausführen: ruby 06_pcp_uebungen/sw02_aufg04_karte_faerben.rb


def karte_faerben(farben, nachbarn, fixierte_farben)
  freie_kantone = nachbarn.keys - fixierte_farben.keys

  farben.repeated_permutation(freie_kantone.count)
        .lazy
        .map { |kombi| fixierte_farben.merge(freie_kantone.zip(kombi).to_h) }
        .filter { |belegung| nachbarn.all? { |k, ns| ns.all? { |n| belegung[k] != belegung[n] } } }
        .to_a
end

if __FILE__ == $PROGRAM_NAME
  puts "== SW02 Aufgabe 4: Zentralschweiz färben mit repeated_permutation & lazy filter/map =="
  nachbarn = {
    UR: %i[SZ NW OW],
    SZ: %i[ZG LU NW UR],
    NW: %i[LU OW SZ UR],
    LU: %i[ZG SZ NW OW],
    ZG: %i[LU SZ],
    OW: %i[LU NW UR]
  }
  loesungen = karte_faerben(%i[gelb rot gruen], nachbarn, {SZ: :rot, UR: :gelb})
  puts "Anzahl gefundener Lösungen: #{loesungen.size}"
  loesungen.each_with_index do |loesung, idx|
    puts "Lösung #{idx + 1}: #{loesung.map { |k, f| "#{k}=#{f}" }.join(', ')}"
  end
end
