# Kapitel 3.3 – define_method: Methoden zur Laufzeit erzeugen
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 04_metaprogrammierung/define_method.rb

# ---------------------------------------------------------------------------
# 1. Methodenfamilien aus Daten erzeugen TODO MIT GHOST METHODS UND VLT. SEND AND HOOK KOMBINIEREN FÜR BEISPIEL BERICHT?
# ---------------------------------------------------------------------------
# define_method(name) { ... } erzeugt eine Methode mit diesem Namen, der Block
# wird ihr Körper. Weil der Klassenkörper ausführbarer Code ist, kann man das
# in einer Schleife tun. (So funktioniert übrigens auch attr_accessor.)
#
# Für jede Farbe entstehen zwei Methoden: rot? und schalte_auf_rot! usw.
# Kommt eine Farbe dazu, ergänzt man nur das Array, nicht den Code.

class Ampel
  FARBEN = %i[rot gelb gruen] # %i[...] = Array von Symbolen

  def initialize = @farbe = :rot

  FARBEN.each do |farbe|
    define_method("#{farbe}?") { @farbe == farbe }
    define_method("schalte_auf_#{farbe}!") { @farbe = farbe }
  end
end

ampel = Ampel.new
ampel.schalte_auf_gruen!
ampel.gruen? #=> true
ampel.rot? #=> false

