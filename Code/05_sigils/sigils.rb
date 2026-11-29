# Kapitel 3.4 – Sigils: das Präfix zeigt den Gültigkeitsbereich
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 05_sigils/sigils.rb
#
#   name    lokale Variable     nur in der aktuellen Methode bzw. im aktuellen Block
#   @name   Instanzvariable     gehört zu einem einzelnen Objekt
#   @@name  Klassenvariable     geteilt von Klasse, Instanzen und allen Unterklassen
#   $name   globale Variable    überall sichtbar
#   Name    Konstante           Grossbuchstabe am Anfang (auch Klassennamen)
#   :name   Symbol              kein Gültigkeitsbereich, sondern ein eigener Datentyp

# ---------------------------------------------------------------------------
# 1. Alle Sigils in einer Klasse
# ---------------------------------------------------------------------------
$protokoll = []                    # $  global: von überall erreichbar
MAX = 3                            #    Konstante

class Zaehler
  @@total = 0                      # @@ zählt über ALLE Zähler hinweg

  def initialize(name)
    @name = name                   # @  jedes Objekt hat sein eigenes @name und @count
    @count = 0
  end

  def tick
    schritt = 1                    #    lokal: existiert nur, solange tick läuft
    @count += schritt
    @@total += schritt
    $protokoll << "#{@name}:#{@count}"
    self
  end

  def count = @count
  def self.total = @@total

  # Suffix-Konventionen bei Methodennamen:
  def voll? = @count >= MAX        # ?  liefert true/false
  def reset! = @count = 0          # !  «Achtung»: verändert das Objekt
  def name=(neu)                   # =  Setter, aufrufbar als z.name = "x"
    @name = neu
  end
end

a = Zaehler.new("a")
b = Zaehler.new("b")
a.tick.tick.tick
b.tick

a.count                      #=> 3      @count gehört jedem Objekt einzeln
b.count                      #=> 1
Zaehler.total                #=> 4      @@total teilen sich alle
a.voll?                      #=> true
$protokoll                   #=> ["a:1", "a:2", "a:3", "b:1"]

a.name = "A"                 # sieht aus wie eine Zuweisung, ruft aber die Methode name= auf
a.reset!
a.tick
$protokoll.last              #=> "A:1"

# Weil @x immer eine Instanzvariable ist, braucht Ruby weder `this.x` noch
# Felddeklarationen. Nie gesetzte Instanzvariablen sind einfach nil, Vorsicht
# also bei Tippfehlern: @cuont statt @count gibt nil statt einer Fehlermeldung.

# ---------------------------------------------------------------------------
# 2. Ruby erkennt die Art einer Variable allein am Namen
# ---------------------------------------------------------------------------
lokal = 1
@instanz = 1
defined?(lokal)              #=> "local-variable"
defined?(@instanz)           #=> "instance-variable"
defined?($protokoll)         #=> "global-variable"
defined?(MAX)                #=> "constant"

# ---------------------------------------------------------------------------
# 3. Stolperfalle: @@ wird mit allen Unterklassen GETEILT
# ---------------------------------------------------------------------------
# Es gibt nur EINE Variable @@geraeusch für Tier, Katze und Hund zusammen.
# Jede Unterklasse überschreibt sie auch für alle anderen.

class Tier
  @@geraeusch = "..."
  def self.geraeusch = @@geraeusch
end

class Katze < Tier
  @@geraeusch = "Miau"
end

class Hund < Tier
  @@geraeusch = "Wuff"
end

Katze.geraeusch              #=> "Wuff"   überraschend!
Tier.geraeusch               #=> "Wuff"

# Lösung: eine Instanzvariable des Klassenobjekts (@ direkt im Klassenkörper).
# Weil jede Klasse ein eigenes Objekt ist (siehe 02_oo_mixins/singleton_klassen.rb),
# hat jede ihre eigene Variable.

class Tier2
  @geraeusch = "..."
  class << self
    attr_reader :geraeusch
  end
end

class Katze2 < Tier2
  @geraeusch = "Miau"
end

class Hund2 < Tier2
  @geraeusch = "Wuff"
end

Katze2.geraeusch             #=> "Miau"
Hund2.geraeusch              #=> "Wuff"

# ---------------------------------------------------------------------------
# 4. Konstanten sind nur «fast» konstant
# ---------------------------------------------------------------------------
# Eine Konstante schützt nur vor Neuzuweisung, und auch das nur mit einer
# Warnung. Das Objekt dahinter kann man trotzdem verändern, ausser es ist mit
# freeze eingefroren.

GRUSS = String.new("Hallo")
GRUSS << " Welt"
GRUSS                        #=> "Hallo Welt"
# GRUSS = "neu"              # warning: already initialized constant GRUSS

FIX = "fix".freeze
# FIX << "!"                 # FrozenError: can't modify frozen String: "fix"
