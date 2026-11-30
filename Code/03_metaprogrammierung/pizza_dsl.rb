# Kapitel 3.2 – Interne DSLs mit instance_eval

# ---------------------------------------------------------------------------
# 1. Beispiel aus dem Bericht
# ---------------------------------------------------------------------------
# instance_eval führt einen Block so aus, als stünde sein Code IN dem Objekt:
# self ist im Block die neue Pizza. Darum darf man `groesse :gross` schreiben
# statt `pizza.groesse(:gross)`: ohne Empfänger und (optional) ohne Klammern.

class Pizza
  def initialize(&block) = instance_eval(&block)

  def groesse(g) = @groesse = g

  def belag(*z) = (@belag ||= []).concat(z) # *variable ist gleich wie Objekt.. in java

  # ||= heisst zuweisen falls noch leer @belag ist nil am Anfang

  def to_s = "#{@groesse}: #{@belag.join(", ")}"
end

pizza = Pizza.new do
  groesse :gross # Hier wieder Symbols als Werte
  belag :tomate, :mozzarella
end

pizza.to_s #=> "gross: tomate, mozzarella"

# ---------------------------------------------------------------------------
# 2. Die Kehrseite: self ist im Block ein anderes
# ---------------------------------------------------------------------------
# Weil instance_eval self austauscht und so agiert als wäre es in der Pizza Klasse drin,
# funktionieren Instanzvariablen und Methoden von aussen im mitgegebenen Block nicht

class Kunde
  def initialize = @lieblingsbelag = :salami

  def bestelle
    Pizza.new do
      groesse :mittel
      belag :tomate, @lieblingsbelag # @lieblingsbelag wird in der Pizza Klasse gesucht und existiert da nicht!
    end
  end
end

Kunde.new.bestelle.to_s #=> "mittel: tomate, "    der Lieblingsbelag :salami fehlt

# Lokale Variablen funktionieren dagegen, denn der Block ist eine Closure:
#   lieblingsbelag = @lieblingsbelag
#   Pizza.new { belag lieblingsbelag } | { } und do .. end sind beides Blöcke

# ---------------------------------------------------------------------------
# 3. Die Alternative: Block mit Parameter (yield self)
# ---------------------------------------------------------------------------
# Viele Bibliotheken (z.B. Rails' form_with) übergeben das Objekt stattdessen
# als Blockparameter. Man schreibt dann `p.belag` statt `belag`, dafür bleibt
# self unverändert und @lieblingsbelag funktioniert wie erwartet.

class Pizza2
  def initialize = yield(self)

  def groesse(g) = @groesse = g

  def belag(*z) = (@belag ||= []).concat(z)

  def to_s = "#{@groesse}: #{@belag.join(", ")}"
end

class Kunde2
  def bestelle
    Pizza2.new do |p|
      p.groesse :mittel
      p.belag :tomate, @lieblingsbelag # self ist hier noch der Kunde
    end
  end
end

Kunde2.new.bestelle.to_s #=> "mittel: tomate, salami"

# instance_eval für kurze, deklarative Konfiguration verwenden
# und yield self, sobald im Block Code des Aufrufers benötigt wird.
