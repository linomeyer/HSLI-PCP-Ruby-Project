# Kapitel 2 – Kontrollstrukturen: unless/until, Modifier, case/when mit ===, Pattern Matching
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 01_grundlagen/kontrollstrukturen.rb

# ---------------------------------------------------------------------------
# 1. unless / until: die «negativen» Gegenstücke zu if / while
# ---------------------------------------------------------------------------
temperatur = 12

unless temperatur > 20       # bedeutet: if !(temperatur > 20)
  zustand = "kalt"
end
zustand                      #=> "kalt"

n = 1
until n > 100                # bedeutet: while !(n > 100)
  n *= 2
end
n                            #=> 128

# ---------------------------------------------------------------------------
# 2. Modifier: die Bedingung hinten anhängen
# ---------------------------------------------------------------------------
# Für kurze Anweisungen liest sich das fast wie ein englischer Satz.

meldung = "Jacke anziehen" unless temperatur > 20
meldung                      #=> "Jacke anziehen"

n = 1
n *= 2 until n > 100         # dieselbe Schleife wie oben, in einer Zeile
n                            #=> 128

# ---------------------------------------------------------------------------
# 3. if ist ein Ausdruck und liefert einen Wert
# ---------------------------------------------------------------------------
# Man kann das Ergebnis eines if direkt einer Variable zuweisen.

status = if temperatur > 20 then "warm" else "kalt" end
status                       #=> "kalt"
temperatur > 20 ? "warm" : "kalt"   #=> "kalt"   der ternäre Operator geht auch

# ---------------------------------------------------------------------------
# 4. case/when vergleicht mit ===
# ---------------------------------------------------------------------------
# `when X` prüft intern `X === wert`. Jede Klasse definiert === passend:
#
#   Range   (0..9) === 7       prüft, ob der Wert im Bereich liegt
#   Class   Integer === 7      prüft, ob der Wert eine Instanz der Klasse ist
#   Regexp  /\d+/ === "42"     prüft, ob der String zum Muster passt
#   Proc    ->(w) {..} === w   ruft das Lambda mit dem Wert auf
#
# So kann ein einziges case nach Wertebereich, Typ und Muster unterscheiden.

def beschreibe(wert)
  case wert
  when nil            then "nichts"
  when 0..9           then "Zahl zwischen 0 und 9"
  when Integer        then "grosse Zahl"
  when /\A\d+\z/      then "Zahl als String"         # \A und \z: ganzer String
  when String, Symbol then "Text"                    # mehrere Alternativen mit Komma
  when ->(w) { w.respond_to?(:each) } then "etwas Aufzählbares"
  else "unbekannt"
  end
end

beschreibe(nil)              #=> "nichts"
beschreibe(7)                #=> "Zahl zwischen 0 und 9"
beschreibe(3.14)             #=> "Zahl zwischen 0 und 9"   die Range passt auch für Floats
beschreibe(1234)             #=> "grosse Zahl"
beschreibe("42")             #=> "Zahl als String"
beschreibe(:hallo)           #=> "Text"
beschreibe([1, 2])           #=> "etwas Aufzählbares"

# ---------------------------------------------------------------------------
# 5. Pattern Matching mit case/in (seit Ruby 3.0)
# ---------------------------------------------------------------------------
# case/when vergleicht nur. case/in zerlegt dagegen eine Datenstruktur und
# bindet Teile davon an Variablen (ähnlich wie in Haskell oder Elixir).
#
#   {x: 0, y: 0}               passt nur auf genau diese Werte
#   {x: Integer => x, y: 0}    prüft den Typ UND speichert den Wert in x
#   {x: 0, y:}                 `y:` allein speichert den Wert in y
#   ... if x == y              zusätzliche Bedingung (Guard)

def wo_liegt(punkt)
  case punkt
  in {x: 0, y: 0}            then "Ursprung"
  in {x: Integer => x, y: 0} then "auf x-Achse bei #{x}"
  in {x: 0, y:}              then "auf y-Achse bei #{y}"
  in {x:, y:} if x == y      then "auf der Diagonalen"
  in {x:, y:}                then "irgendwo (#{x}|#{y})"
  end
end

wo_liegt({x: 0, y: 0})       #=> "Ursprung"
wo_liegt({x: 3, y: 0})       #=> "auf x-Achse bei 3"
wo_liegt({x: 0, y: -2})      #=> "auf y-Achse bei -2"
wo_liegt({x: 4, y: 4})       #=> "auf der Diagonalen"
wo_liegt({x: 1, y: 2})       #=> "irgendwo (1|2)"

# Auch Arrays lassen sich zerlegen. `*` steht für «beliebig viele Elemente».

def analysiere(liste)
  case liste
  in []                           then "leer"
  in [x]                          then "ein Element: #{x}"
  in [Integer => a, Integer => b] then "zwei Zahlen, Summe #{a + b}"
  in [erstes, *, letztes]         then "von #{erstes} bis #{letztes}"
  end
end

analysiere([])               #=> "leer"
analysiere([:a])             #=> "ein Element: a"
analysiere([3, 4])           #=> "zwei Zahlen, Summe 7"
analysiere(%w[a b c d])      #=> "von a bis d"

# Find-Pattern [*, muster, *]: sucht das Muster irgendwo im Array.
case [1, 42, "x", 7]
in [*, String => s, *]
  s                          #=> "x"
end

# Besonders praktisch für verschachtelte Daten, z.B. eine JSON-Antwort.
# Ein einziges Muster prüft die Struktur und holt gleichzeitig den Namen heraus.
antwort = {status: "ok", daten: {user: {name: "Ada", rollen: [:admin, :dev]}}}

ergebnis =
  case antwort
  in {status: "ok", daten: {user: {name: String => name, rollen: [*, :admin, *]}}}
    "#{name} ist Admin"
  in {status: "error", message:}
    "Fehler: #{message}"
  end
ergebnis                     #=> "Ada ist Admin"

# Eigene Klassen werden matchbar, wenn sie deconstruct (für [...]-Muster)
# oder deconstruct_keys (für {...}-Muster) anbieten.

class Punkt
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
  end

  def deconstruct = [x, y]
  def deconstruct_keys(_keys) = {x: x, y: y}
end

case Punkt.new(5, 0)
in Punkt[x, 0]               # prüft die Klasse und zerlegt mit deconstruct
  x                          #=> 5
end

# Kurzformen in einer Zeile:
#   wert => muster   zerlegt (und wirft einen Fehler, wenn es nicht passt)
#   wert in muster   prüft nur und liefert true oder false
config = {db: {host: "localhost", port: 5432}}
config => {db: {host:, port:}}
host                         #=> "localhost"
port                         #=> 5432
config in {db: {port: Integer}}   #=> true
