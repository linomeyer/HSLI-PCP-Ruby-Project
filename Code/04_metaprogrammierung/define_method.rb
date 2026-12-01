# Kapitel 3.3 – define_method: Methoden zur Laufzeit erzeugen
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 04_metaprogrammierung/define_method.rb

# ---------------------------------------------------------------------------
# 1. Methodenfamilien aus Daten erzeugen
# ---------------------------------------------------------------------------
# define_method(name) { ... } erzeugt eine Methode mit diesem Namen, der Block
# wird ihr Körper. Weil der Klassenkörper ausführbarer Code ist, kann man das
# in einer Schleife tun. (So funktioniert übrigens auch attr_accessor.)
#
# Für jede Farbe entstehen zwei Methoden: rot? und schalte_auf_rot! usw.
# Kommt eine Farbe dazu, ergänzt man nur das Array, nicht den Code.

class Ampel
  FARBEN = %i[rot gelb gruen]          # %i[...] = Array von Symbolen

  def initialize = @farbe = :rot

  FARBEN.each do |farbe|
    define_method("#{farbe}?") { @farbe == farbe }
    define_method("schalte_auf_#{farbe}!") { @farbe = farbe }
  end
end

ampel = Ampel.new
ampel.schalte_auf_gruen!
ampel.gruen?                 #=> true
ampel.rot?                   #=> false

# ---------------------------------------------------------------------------
# 2. Warum das nur mit define_method geht und nicht mit def
# ---------------------------------------------------------------------------
# Oben benutzt der Methodenkörper die Variable `farbe` aus der each-Schleife.
# Das klappt, weil der Block von define_method eine Closure ist: Er merkt sich
# die lokalen Variablen seiner Umgebung.
#
# `def` dagegen ist ein «Scope Gate»: Es öffnet einen komplett neuen
# Gültigkeitsbereich, in dem lokale Variablen von aussen unsichtbar sind.

basis = 100

class Rechner; end

Rechner.define_method(:mit_closure) { basis + 1 }   # sieht basis

class Rechner
  def ohne_closure = basis + 1                      # sieht basis NICHT
end

Rechner.new.mit_closure      #=> 101
# Rechner.new.ohne_closure   # NameError: undefined local variable or method 'basis'
