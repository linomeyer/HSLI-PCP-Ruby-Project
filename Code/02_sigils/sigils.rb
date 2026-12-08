# Kapitel 3.1 – Sigils und Namenskonventionen

# ---------------------------------------------------------------------------
# 1. Alle Sigils und Methoden-Endungen in einer Klasse
# ---------------------------------------------------------------------------
$protokoll = [] # $  global: im ganzen Programm sichtbar
MAX = 3         #    Konstante (Grossbuchstabe am Anfang)

class Zaehler
  @@total = 0   # @@ Klassenvariable: geteilt über Klasse und Unterklassen

  def initialize(name)
    @name = name # @  Instanzvariable: gehört jedem Objekt einzeln (immer privat)
    @count = 0
  end

  def tick
    schritt = 1  #    lokale Variable: gilt nur in dieser Methode
    @count += schritt
    @@total += schritt
    $protokoll << "#{@name}:#{@count}"
    self
  end

  def count = @count
  def self.total = @@total

  # Methoden-Endungen:
  def voll? = @count >= MAX   # ?  Wahrheitswert (true/false)
  def reset! = (@count = 0)   # !  verändert das Objekt direkt
  def name=(neu)              # =  Setter, aufrufbar als a.name = "A"
    @name = neu
  end

  # Stolperfalle 1: Eine nie gesetzte Instanzvariable wirft keinen Fehler!
  def tippfehler_demo = @cuont
end

a = Zaehler.new("a")
b = Zaehler.new("b")
a.tick.tick.tick
b.tick

a.count        #=> 3
b.count        #=> 1
Zaehler.total  #=> 4
a.voll?        #=> true
a.name = "A"
a.reset!

# Mutierende (!)-Variante vs. Kopie bei eingebauten Methoden:
zahlen = [3, 1, 2]
zahlen.sort    #=> [1, 2, 3]   liefert neues Array, `zahlen` bleibt [3, 1, 2]
zahlen.sort!   #=> [1, 2, 3]   sortiert `zahlen` direkt in-place

# Stolperfalle 1 in Aktion: Tippfehler @cuont liefert still nil statt Fehler
a.tippfehler_demo #=> nil

# ---------------------------------------------------------------------------
# 2. Stolperfalle 2: @@ wird über den gesamten Vererbungsbaum geteilt
# ---------------------------------------------------------------------------
class Tier
  @@geraeusch = "..."
  def self.geraeusch = @@geraeusch
end

class Katze < Tier
  @@geraeusch = "Miau"
end

class Hund < Tier
  @@geraeusch = "Wuff" # überschreibt dieselbe Variable auch für Tier und Katze!
end

Katze.geraeusch #=> "Wuff"

# Lösung: Normale Instanzvariable @ auf Klassenebene (weil jede Klasse selbst ein Objekt ist)
class TierSauber
  @geraeusch = "..."
  class << self
    attr_reader :geraeusch
  end
end

class KatzeSauber < TierSauber
  @geraeusch = "Miau"
end

class HundSauber < TierSauber
  @geraeusch = "Wuff"
end

KatzeSauber.geraeusch #=> "Miau"
HundSauber.geraeusch  #=> "Wuff"
