# Kapitel 3.2 – Vererbung, Mixins und die Method Lookup Chain

# ---------------------------------------------------------------------------
# 1. Beispiel aus dem Bericht: Einfachvererbung + zwei Mixins
# ---------------------------------------------------------------------------
# Ein Modul ist eine Sammlung von Methoden, von der man keine Objekte erzeugen
# kann. Mit `include` wird es in eine Klasse «eingemischt»: Seine Methoden
# stehen dann allen Instanzen zur Verfügung. Anders als ein Java-Interface
# bringt ein Modul echte Implementierungen mit.

module Begruessbar
  # Das Modul verlässt sich darauf, dass die Klasse eine Methode `name` hat.
  def begruesse = "Hallo, ich bin #{name}"
end

class Person
  include Comparable, Begruessbar
  attr_reader :name, :alter # erzeugt die Getter name und alter

  def initialize(name, alter)
    @name = name
    @alter = alter
  end

  # Comparable verlangt nur eine Methode: <=> (der «Raumschiff-Operator»).
  # Sie liefert -1, 0 oder 1, je nachdem ob self kleiner, gleich oder grösser ist.
  def <=>(other) = alter <=> other.alter
end

class Student < Person; end

# Einfachvererbung: Student erbt alles von Person

ada = Person.new("Ada", 36)
bob = Student.new("Bob", 22)
cleo = Person.new("Cleo", 50)

# Aus dem einen <=> baut Comparable <, <=, ==, >, >=, between? und clamp:
ada > bob #=> true
bob.between?(bob, ada) #=> true

# Und weil sort und max intern <=> benutzen, funktionieren auch sie:
[cleo, ada, bob].sort.map(&:name) #=> ["Bob", "Ada", "Cleo"]
[cleo, ada, bob].max.name #=> "Cleo"

bob.begruesse #=> "Hallo, ich bin Bob"    Mixin-Methoden werden mitvererbt

# ---------------------------------------------------------------------------
# 2. Method Lookup Chain
# ---------------------------------------------------------------------------
# Ruft man eine Methode auf, sucht Ruby sie der Reihe nach in dieser Liste und
# nimmt den ersten Treffer. Eingemischte Module stehen direkt hinter der Klasse,
# die sie einbindet.
# Es gibt immer eine klar definierte Reihenfolge.

Student.ancestors.take(5) #=> [Student, Person, Comparable, Begruessbar, Object]

# owner zeigt, wo eine Methode tatsächlich definiert ist:
Student.instance_method(:name).owner #=> Person
Student.instance_method(:between?).owner #=> Comparable

# ---------------------------------------------------------------------------
# 3. Kapselung: Instanzvariablen sind immer privat
# ---------------------------------------------------------------------------
# Von aussen kommt man nur über Methoden an @alter heran. Person hat nur einen
# Getter (attr_reader), also gibt es keinen Setter:
#
#   ada.alter = 37           # NoMethodError: undefined method 'alter='
#
# Methoden können public (standard), protected oder private sein. protected
# ist in Ruby anders als in Java: Andere Objekte DERSELBEN Klasse dürfen die
# Methode aufrufen, von aussen geht es nicht.

class Konto
  def initialize(saldo) = @saldo = saldo

  def >(other) = saldo > other.saldo # other.saldo ist erlaubt, weil protected

  protected attr_reader :saldo
end

Konto.new(100) > Konto.new(50) #=> true
# Konto.new(100).saldo -> NoMethodError: protected method 'saldo' called
