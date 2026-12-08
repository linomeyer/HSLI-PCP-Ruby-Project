# Kapitel 3.2 – Einfachvererbung, Mixins und die Method Lookup Chain

# ---------------------------------------------------------------------------
# 1. Einfachvererbung + Mixins (Comparable und eigenes Modul)
# ---------------------------------------------------------------------------
# Ein Modul bringt echte Methodenimplementierungen mit, die mit `include`
# in eine Klasse eingebunden werden.

module Begruessbar
  def begruesse = "Hallo, ich bin #{name}"
end

class Person
  include Comparable, Begruessbar
  attr_reader :name, :alter # erzeugt die Getter-Methoden `name` und `alter`

  def initialize(name, alter)
    @name = name
    @alter = alter
  end

  # Comparable verlangt nur den Vergleichsoperator <=>:
  def <=>(other) = alter <=> other.alter
end

class Student < Person; end

ada = Person.new("Ada", 36)
bob = Student.new("Bob", 22)

# Aus <=> liefert Comparable automatisch <, <=, ==, >, >=, between? und clamp:
ada > bob              #=> true
bob.between?(bob, ada) #=> true
bob.begruesse          #=> "Hallo, ich bin Bob"

# ---------------------------------------------------------------------------
# 2. Method Lookup Chain (Suchreihenfolge bei Methodenaufrufen)
# ---------------------------------------------------------------------------
# Eingebundene Module stehen in der Suchkette direkt hinter der Klasse:
Student.ancestors.take(5)                #=> [Student, Person, Begruessbar, Comparable, Object]
Student.instance_method(:between?).owner #=> Comparable
