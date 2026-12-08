# Kapitel 3.2 – Singleton-Klassen: Methoden auf einzelnen Objekten und warum `static` fehlt

# ---------------------------------------------------------------------------
# 1. Klassen sind selbst normale Objekte (Instanzen von Class)
# ---------------------------------------------------------------------------
String.class #=> Class
Class.class  #=> Class

# ---------------------------------------------------------------------------
# 2. Singleton-Klasse: Methode für genau EIN Objekt
# ---------------------------------------------------------------------------
# Jedes Objekt besitzt im Hintergrund eine eigene, versteckte Singleton-Klasse.
# Definiert man eine Methode direkt auf einem Objekt, gilt sie nur für diese eine Instanz.

s = String.new("hallo")
t = String.new("welt")

def s.schrei = upcase + "!"

s.schrei               #=> "HALLO!"
t.respond_to?(:schrei) #=> false   (andere Strings haben `schrei` nicht)
s.singleton_methods    #=> [:schrei]

# ---------------------------------------------------------------------------
# 3. Warum Ruby kein Schlüsselwort `static` braucht
# ---------------------------------------------------------------------------
# Innerhalb von `class Person` ist `self` das Klassenobjekt `Person`.
# `def self.spezies` ist also genau dasselbe Prinzip wie `def s.schrei` oben:
# eine Einzelobjekt-Methode in der Singleton-Klasse des Objekts `Person`.

class Person
  def self.spezies = "Homo sapiens"
end

Person.spezies           #=> "Homo sapiens"
Person.singleton_class   #=> #<Class:Person>
Person.singleton_methods #=> [:spezies]
