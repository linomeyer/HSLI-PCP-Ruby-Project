# Kapitel 2 – Typsystem: alles ist ein Objekt, dynamisch, aber stark typisiert, Duck Typing
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Das Skript läuft ohne Fehler: ruby 01_grundlagen/typsystem.rb

# ---------------------------------------------------------------------------
# 1. Alles ist ein Objekt
# ---------------------------------------------------------------------------
# Ruby kennt keine primitiven Datentypen wie int oder boolean in Java.
# Jeder Wert ist ein Objekt und gehört zu einer Klasse, auch Zahlen, nil und true.

5.class                      #=> Integer
nil.class                    #=> NilClass
true.class                   #=> TrueClass

# Auch Klassen sind Objekte, nämlich Instanzen der Klasse Class.
Integer.class                #=> Class

# Weil 5 ein Objekt ist, kann man direkt Methoden darauf aufrufen:
5.even?                      #=> false
5.between?(1, 10)            #=> true
-7.abs                       #=> 7

# ---------------------------------------------------------------------------
# 2. Operatoren sind Methoden
# ---------------------------------------------------------------------------
# `3 + 4` ist nur eine schönere Schreibweise für den Methodenaufruf `3.+(4)`:
# Das Objekt 3 bekommt die Nachricht «+» mit dem Argument 4.
# Darum kann jede Klasse Operatoren selbst definieren (siehe <=> in 02_oo_mixins).

3 + 4                        #=> 7
3.+(4)                       #=> 7
3.send(:*, 4)                #=> 12   send ruft die Methode mit diesem Namen auf

# ---------------------------------------------------------------------------
# 3. Integer haben beliebige Grösse
# ---------------------------------------------------------------------------
# Kein Überlauf wie bei int oder long in Java.

2**100                       #=> 1267650600228229401496703205376

# ---------------------------------------------------------------------------
# 4. Dynamisch typisiert: Variablen haben keinen Typ
# ---------------------------------------------------------------------------
# Der Typ gehört zum Wert, nicht zur Variable. Es gibt keine Typdeklaration,
# und dieselbe Variable darf nacheinander Werte verschiedener Typen enthalten.
# Geprüft wird erst zur Laufzeit, wenn eine Methode aufgerufen wird.

x = 42
x.class                      #=> Integer
x = "zweiundvierzig"
x.class                      #=> String

# ---------------------------------------------------------------------------
# 5. Aber stark typisiert: keine stillen Umwandlungen
# ---------------------------------------------------------------------------
# JavaScript macht aus "5" + 5 heimlich "55". Ruby verweigert das:
#
#   "5" + 5                  # TypeError: no implicit conversion of Integer into String
#
# Man muss ausdrücklich umwandeln:

"5" + 5.to_s                 #=> "55"
"5".to_i + 5                 #=> 10
"abc".to_i                   #=> 0    to_i ist tolerant ...
# Integer("abc")             # ArgumentError  ... Integer() dagegen streng

# ---------------------------------------------------------------------------
# 6. Duck Typing
# ---------------------------------------------------------------------------
# «Wenn es watschelt wie eine Ente und quakt wie eine Ente, ist es eine Ente.»
# Eine Methode prüft nicht die Klasse ihres Arguments, sondern nur, ob das
# Objekt die benötigte Methode versteht. Ein gemeinsames Interface braucht es nicht.

class Ente
  def quak = "Quak!"
end

class Roboter                # hat mit Ente nichts zu tun
  def quak = "*bzzt* QUAK"
end

class Hund; end              # kann nicht quaken

def lass_quaken(tier)
  return "kann nicht quaken" unless tier.respond_to?(:quak)
  tier.quak
end

lass_quaken(Ente.new)        #=> "Quak!"
lass_quaken(Roboter.new)     #=> "*bzzt* QUAK"
lass_quaken(Hund.new)        #=> "kann nicht quaken"

# Typisch in der Standardbibliothek: Alles, was `<<` versteht, taugt als Ziel.
# Die Methode weiss nicht (und muss nicht wissen), ob sie in einen String,
# ein Array oder eine Datei schreibt.

def protokolliere(ziel)
  ziel << "Zeile 1\n" << "Zeile 2\n"
end

protokolliere(String.new)    #=> "Zeile 1\nZeile 2\n"
protokolliere([])            #=> ["Zeile 1\n", "Zeile 2\n"]
# protokolliere($stdout)     # würde direkt auf die Konsole schreiben
