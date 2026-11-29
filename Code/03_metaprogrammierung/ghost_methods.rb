# Kapitel 3.2 – method_missing und respond_to_missing?: «Ghost Methods»
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 03_metaprogrammierung/ghost_methods.rb
#
# Findet Ruby eine Methode in der ganzen Lookup Chain nicht, ruft es als
# letzte Rettung method_missing(name, *args) auf. Standardmässig wirft das
# einen NoMethodError. Überschreibt man method_missing, kann man den Aufruf
# selbst behandeln. So entstehen Methoden, die nirgends definiert sind.

# ---------------------------------------------------------------------------
# 1. Beispiel aus dem Bericht: Roman.XIV
# ---------------------------------------------------------------------------
class Roman
  WERTE  = {"M" => 1000, "D" => 500, "C" => 100, "L" => 50, "X" => 10, "V" => 5, "I" => 1}
  MUSTER = /\A[MDCLXVI]+\z/

  def self.method_missing(name, *args)
    return super unless name.match?(MUSTER)   # keine römische Zahl? normaler NoMethodError
    roman_to_int(name.to_s)
  end

  # Gehört immer dazu: Ohne sie behaupten respond_to? und method(), die
  # Methode gäbe es nicht, obwohl der Aufruf funktioniert.
  def self.respond_to_missing?(name, priv = false) = name.match?(MUSTER) || super

  # Steht ein kleinerer Wert vor einem grösseren, wird er abgezogen:
  # XIV = 10 - 1 + 5 = 14
  def self.roman_to_int(roman)
    werte = roman.chars.map { |c| WERTE[c] }
    werte.each_with_index.sum do |wert, i|
      naechster = werte[i + 1]
      naechster && naechster > wert ? -wert : wert
    end
  end
end

Roman.XIV                    #=> 14
Roman.MCMXCV                 #=> 1995
Roman.respond_to?(:XLII)     #=> true     dank respond_to_missing?
# Roman.hallo                # NoMethodError, weil method_missing super aufruft

# ---------------------------------------------------------------------------
# 2. Der Methodenname als Abfrage: find_by_<feld> wie in Rails
# ---------------------------------------------------------------------------
# Der eigentliche Trick: Der Name selbst trägt Information. method_missing
# zerlegt ihn mit einem regulären Ausdruck, $1 enthält den Feldnamen.

class Repository
  def initialize(datensaetze) = @datensaetze = datensaetze

  def method_missing(name, *args)
    return super unless name.to_s =~ /\Afind_by_(\w+)\z/
    feld = $1.to_sym                           # find_by_stadt → :stadt
    @datensaetze.find { |d| d[feld] == args.first }
  end

  def respond_to_missing?(name, priv = false) = name.start_with?("find_by_") || super
end

leute = Repository.new([
  {name: "Ada", stadt: "Luzern"},
  {name: "Bob", stadt: "Zug"}
])

leute.find_by_name("Bob")    #=> {name: "Bob", stadt: "Zug"}
leute.find_by_stadt("Luzern")   #=> {name: "Ada", stadt: "Luzern"}

# ---------------------------------------------------------------------------
# 3. Dynamic Proxy: alle Aufrufe abfangen und weiterleiten
# ---------------------------------------------------------------------------
# Ein Proxy hat (fast) keine eigenen Methoden. Darum landet jeder Aufruf in
# method_missing und kann dort protokolliert, geprüft oder weitergeleitet
# werden. BasicObject ist die leerste Klasse in Ruby, sie hat nicht einmal
# inspect oder class, die sonst «im Weg» wären.

class Protokollierer < BasicObject
  def initialize(ziel)
    @ziel = ziel
    @log = []
  end

  def method_missing(name, *args, &block)
    @log << name
    @ziel.__send__(name, *args, &block)        # an das echte Objekt weiterreichen
  end

  def respond_to_missing?(name, priv = false) = @ziel.respond_to?(name, priv)

  def __log = @log
end

liste = Protokollierer.new([])
liste.push(3)
liste.push(1)
liste.sort!
liste.__log                  #=> [:push, :push, :sort!]

# ---------------------------------------------------------------------------
# 4. Der Preis von Ghost Methods
# ---------------------------------------------------------------------------
# Ghost Methods existieren nicht wirklich: Introspektion, IDE und
# Autovervollständigung kennen sie nicht, und jeder Aufruf durchsucht zuerst
# die ganze Lookup Chain, bevor method_missing drankommt.
Roman.methods.include?(:XIV) #=> false
