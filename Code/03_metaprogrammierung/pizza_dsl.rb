# Kapitel 3.2 – Interne DSLs mit instance_eval
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 03_metaprogrammierung/pizza_dsl.rb

# ---------------------------------------------------------------------------
# 1. Beispiel aus dem Bericht
# ---------------------------------------------------------------------------
# instance_eval führt einen Block so aus, als stünde sein Code IN dem Objekt:
# self ist im Block die neue Pizza. Darum darf man `groesse :gross` schreiben
# statt `pizza.groesse(:gross)`: ohne Empfänger und (optional) ohne Klammern.

class Pizza
  def initialize(&block) = instance_eval(&block)
  def groesse(g) = @groesse = g
  def belag(*z)  = (@belag ||= []).concat(z)
  def to_s = "#{@groesse}: #{@belag.join(", ")}"
end

pizza = Pizza.new do
  groesse :gross
  belag :tomate, :mozzarella
end

pizza.to_s                   #=> "gross: tomate, mozzarella"

# ---------------------------------------------------------------------------
# 2. Die Kehrseite: self ist im Block ein anderes
# ---------------------------------------------------------------------------
# Weil instance_eval self austauscht, gehören Instanzvariablen und Methoden im
# Block der Pizza, nicht mehr dem Aufrufer. Das überrascht leicht:

class Kunde
  def initialize = @lieblingsbelag = :salami

  def bestelle
    Pizza.new do
      groesse :mittel
      belag :tomate, @lieblingsbelag   # @lieblingsbelag wird in der PIZZA gesucht
    end
  end
end

Kunde.new.bestelle.to_s      #=> "mittel: tomate, "    die Salami fehlt!

# Lokale Variablen funktionieren dagegen, denn der Block ist eine Closure:
#   lieblingsbelag = @lieblingsbelag
#   Pizza.new { belag lieblingsbelag }

# ---------------------------------------------------------------------------
# 3. Die Alternative: Block mit Parameter (yield self)
# ---------------------------------------------------------------------------
# Viele Bibliotheken (z.B. Rails' form_with) übergeben das Objekt stattdessen
# als Blockparameter. Man schreibt dann `p.belag` statt `belag`, dafür bleibt
# self unverändert und @lieblingsbelag funktioniert wie erwartet.

class Pizza2
  def initialize = yield(self)
  def groesse(g) = @groesse = g
  def belag(*z)  = (@belag ||= []).concat(z)
  def to_s = "#{@groesse}: #{@belag.join(", ")}"
end

class Kunde
  def bestelle2
    Pizza2.new do |p|
      p.groesse :mittel
      p.belag :tomate, @lieblingsbelag   # self ist hier noch der Kunde
    end
  end
end

Kunde.new.bestelle2.to_s     #=> "mittel: tomate, salami"

# Faustregel: instance_eval für kurze, deklarative Konfiguration (Rake,
# RSpec, Routen), yield self, sobald im Block Code des Aufrufers gebraucht wird.
