# Kapitel 3.2 – define_method: Methoden zur Laufzeit erzeugen
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 03_metaprogrammierung/define_method.rb

# ---------------------------------------------------------------------------
# 1. attr_accessor selbst nachbauen
# ---------------------------------------------------------------------------
# attr_accessor ist kein Schlüsselwort, sondern eine ganz normale Methode der
# Klasse Module. Weil der Klassenkörper ausführbarer Code ist, läuft sie beim
# Laden der Klasse und erzeugt Getter und Setter. Mit define_method geht das
# genauso:
#   define_method(name) { ... }        erzeugt eine Methode mit diesem Namen
#   instance_variable_get("@marke")    liest eine Instanzvariable über ihren Namen

class Module
  def mein_attr_accessor(*namen)
    namen.each do |name|
      define_method(name) { instance_variable_get("@#{name}") }
      define_method("#{name}=") { |wert| instance_variable_set("@#{name}", wert) }
    end
  end
end

class Auto
  mein_attr_accessor :marke, :ps       # ein normaler Methodenaufruf im Klassenkörper
end

auto = Auto.new
auto.marke = "VW"
auto.marke                   #=> "VW"
Auto.instance_methods(false).sort   #=> [:marke, :marke=, :ps, :ps=]

# ---------------------------------------------------------------------------
# 2. Methodenfamilien aus Daten erzeugen
# ---------------------------------------------------------------------------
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
# 3. Warum das nur mit define_method geht und nicht mit def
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
