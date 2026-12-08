# Kapitel 2 – Typsystem: alles ist ein Objekt, dynamisch, aber stark typisiert, Duck Typing

# ---------------------------------------------------------------------------
# 1. Alles ist ein Objekt (keine primitiven Datentypen)
# ---------------------------------------------------------------------------
5.class       #=> Integer
nil.class     #=> NilClass
true.class    #=> TrueClass
Integer.class #=> Class   (auch Klassen sind Objekte)

5.even?           #=> false
5.between?(1, 10) #=> true

# ---------------------------------------------------------------------------
# 2. Operatoren sind normale Methodenaufrufe
# ---------------------------------------------------------------------------
3 + 4    #=> 7
3.+(4)   #=> 7   (`3 + 4` ruft intern die Methode `+` auf dem Objekt 3 auf)

# ---------------------------------------------------------------------------
# 3. Dynamisch, aber stark typisiert
# ---------------------------------------------------------------------------
# Dynamisch: Der Typ hängt am Wert, nicht an der Variable.
x = 42
x.class #=> Integer
x = "zweiundvierzig"
x.class #=> String

# Stark: Keine stillen Typumwandlungen wie in JavaScript.
# "5" + 5        # TypeError: no implicit conversion of Integer into String
"5" + 5.to_s     #=> "55"
"5".to_i + 5     #=> 10

# ---------------------------------------------------------------------------
# 4. Duck Typing statt Interfaces
# ---------------------------------------------------------------------------
# Entscheidend ist nicht die Klasse eines Objekts, sondern ob es die
# aufgerufene Methode versteht.

class Ente
  def quak = "Quak!"
end

class Roboter
  def quak = "ROBO-QUAK!"
end

class Hund; end

def lass_quaken(objekt)
  return "kann nicht quaken" unless objekt.respond_to?(:quak)
  objekt.quak
end

lass_quaken(Ente.new)    #=> "Quak!"
lass_quaken(Roboter.new) #=> "ROBO-QUAK!"
lass_quaken(Hund.new)    #=> "kann nicht quaken"
