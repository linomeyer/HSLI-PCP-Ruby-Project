# Kapitel 2 – Datenstrukturen: Array, Hash, Range, Symbol, String und Enumerable
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 01_grundlagen/datenstrukturen.rb

# ---------------------------------------------------------------------------
# 1. Literale: die wichtigsten Collections sind in die Sprache eingebaut
# ---------------------------------------------------------------------------

zahlen = [1, 2, 3, 4, 5, 6]
mixed_array = [1, 2, 3, "x", 5, 6]           # Array: dynamische Liste, Typen dürfen gemischt sein
person = {name: "Ada", alter: 36}     # Hash mit Symbol-Keys, kurz für {:name => "Ada", ...}

(1..5).to_a                  #=> [1, 2, 3, 4, 5]   .. schliesst das Ende ein
(1...5).to_a                 #=> [1, 2, 3, 4]      ... schliesst das Ende aus

mixed_array[-1]                   #=> 6                 negative Indizes zählen von hinten
mixed_array[1..3]                 #=> [2, 3, "x"]         eine Range als Index liefert ein Teilstück
person[:name]                #=> "Ada"
person[:email]               #=> nil               fehlender Key: nil statt Exception

# Anders als HashMap in Java behält ein Hash die Einfügereihenfolge:
h = {z: 1, a: 2}
h[:m] = 3
h.keys                       #=> [:z, :a, :m]

# ---------------------------------------------------------------------------
# 2. Symbol vs. String
# ---------------------------------------------------------------------------
# Ein Symbol (:name) ist ein unveränderlicher Name. Jedes :name im ganzen
# Programm ist dasselbe Objekt. Ein String ist hingegen jedes Mal ein neues Objekt.

:name.equal?(:name)                             #=> true
"Ada".equal?("Ada")                             #=> false

# ---------------------------------------------------------------------------
# 3. Enumerable: über 50 Methoden für jede Collection
# ---------------------------------------------------------------------------
# Statt for-Schleifen verkettet man Methoden. Jede bekommt einen Block
# { |n| ... }: eine kleine anonyme Funktion, die für jedes Element n aufgerufen wird.

# Beispiel aus dem Bericht in drei Schritten: Quadrate der geraden Zahlen summieren.
gerade   = zahlen.select { |n| n.even? }   #=> [2, 4, 6]      select filtert
quadrate = gerade.map { |n| n * n }        #=> [4, 16, 36]    map wandelt jedes Element um
quadrate.sum                                     #=> 56             sum fasst zusammen

# Dasselbe kann auf einer Zeile als Kette gemacht werden. (`&:even?` ist die Kurzform für { |n| n.even? })
zahlen.select(&:even?).map { |n| n * n }.sum   #=> 56

# Einige weitere, die zeigen, wie viel man ohne Schleife ausdrücken kann:
zahlen.partition(&:odd?)     #=> [[1, 3, 5], [2, 4, 6]]     teilt in «true» und «false»
zahlen.each_slice(2).to_a    #=> [[1, 2], [3, 4], [5, 6]]   Päckchen zu je 2
zahlen.reduce(:*)            #=> 720                         1 * 2 * 3 * 4 * 5 * 6
"der hund und der kater".split.tally   #=> {"der" => 2, "hund" => 1, "und" => 1, "kater" => 1}

# ---------------------------------------------------------------------------
# 4. lazy: mit unendlichen Ranges arbeiten
# ---------------------------------------------------------------------------
# (1..) hat kein Ende. Ohne lazy würde map ewig laufen. Mit lazy wird jedes
# Element einzeln durch die ganze Kette geschickt, und zwar nur so lange,
# bis first(5) genug Ergebnisse hat.
(1..).lazy.map { |n| n * n }.select(&:even?).first(5)   #=> [4, 16, 36, 64, 100]

# ---------------------------------------------------------------------------
# 5. Strings sind veränderbar: Methoden mit und ohne !
# ---------------------------------------------------------------------------
# Konvention: Die Variante mit ! verändert das Objekt selbst, die ohne !
# liefert eine veränderte Kopie und lässt das Original in Ruhe.
s = String.new("Hallo")
s.upcase                     #=> "HALLO"          Kopie
s                            #=> "Hallo"          s ist unverändert
s.upcase!
s                            #=> "HALLO"          jetzt ist s selbst verändert
