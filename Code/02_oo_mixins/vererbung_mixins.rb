# Kapitel 3.1 – Vererbung, Mixins und die Method Lookup Chain
#
# Ausführen: ruby 02_oo_mixins/vererbung_mixins.rb

# --- Beispiel aus dem Bericht ------------------------------------------------

module Begruessbar
  def begruesse = "Hallo, ich bin #{name}"
end

class Person
  include Comparable, Begruessbar
  attr_reader :name, :alter
  def initialize(name, alter) = (@name, @alter = name, alter)
  def <=>(other) = alter <=> other.alter        # nur das implementieren …
  def to_s = "#{name} (#{alter})"
end

class Student < Person; end

ada, bob = Person.new("Ada", 36), Student.new("Bob", 22)

puts "== Comparable: aus <=> werden <, >, between?, clamp, sort, max =="
puts "ada > bob                 #=> #{ada > bob}"
puts "bob.between?(bob, ada)    #=> #{bob.between?(bob, ada)}"
cleo = Person.new("Cleo", 50)
puts "cleo.clamp(bob, ada)      #=> #{cleo.clamp(bob, ada)}"
puts "[cleo, ada, bob].sort     #=> #{[cleo, ada, bob].sort.map(&:to_s)}"
puts "[cleo, ada, bob].max      #=> #{[cleo, ada, bob].max}"

puts "\n== Mixin-Methode in der Unterklasse =="
puts bob.begruesse

puts "\n== Method Lookup Chain =="
p Student.ancestors.take(5)
# Wo ist eine Methode eigentlich definiert?
puts "Student#begruesse kommt aus  #{Student.instance_method(:begruesse).owner}"
puts "Student#between? kommt aus   #{Student.instance_method(:between?).owner}"
puts "Student#name kommt aus       #{Student.instance_method(:name).owner}"

# --- Instanzvariablen sind immer privat ----------------------------------------

puts "\n== Kapselung: Instanzvariablen nur über Methoden erreichbar =="
begin
  ada.alter = 37
rescue NoMethodError => e
  puts "ada.alter = 37 -> NoMethodError (#{e.message[/undefined method '[^']+'/]})"
end
# (nur per Metaprogrammierung: ada.instance_variable_get(:@alter), siehe Kapitel 3.2)

class Konto
  def initialize(saldo) = @saldo = saldo

  def >(other) = saldo > other.saldo      # protected: andere Konten dürfen lesen

  def abheben(betrag)
    pruefe_deckung!(betrag)
    @saldo -= betrag
  end

  protected

  attr_reader :saldo

  private

  def pruefe_deckung!(betrag)
    raise ArgumentError, "nicht gedeckt" if betrag > @saldo
  end
end

a, b = Konto.new(100), Konto.new(50)
puts "Konto a > b                #=> #{a > b}"
begin
  a.saldo
rescue NoMethodError
  puts "a.saldo von aussen          -> NoMethodError (protected)"
end
begin
  b.abheben(80)
rescue ArgumentError => e
  puts "b.abheben(80)               -> #{e.message}"
end

# --- prepend: ein Modul VOR die Klasse hängen und Methoden umhüllen -----------

puts "\n== prepend: Methoden umhüllen (z.B. Logging, Caching) =="

module Protokolliert
  def abheben(betrag)
    puts "  [LOG] abheben(#{betrag}) ..."
    ergebnis = super                          # ruft Konto#abheben auf
    puts "  [LOG] neuer Saldo: #{ergebnis}"
    ergebnis
  end
end

class Konto
  prepend Protokolliert                       # offene Klasse: nachträglich ergänzen
end

p Konto.ancestors.take(3)                     #=> [Protokolliert, Konto, Object]
a.abheben(30)

# Ein generisches Memoization-Modul, das sich vor beliebige Methoden hängt:
module Memo
  def memoize(name)
    cache = {}
    prepend(Module.new do
      define_method(name) do |*args|
        cache.fetch(args) { cache[args] = super(*args) }
      end
    end)
  end
end

class Mathe
  extend Memo
  def fib(n) = n < 2 ? n : fib(n - 1) + fib(n - 2)
  memoize :fib
end

t = Time.now
puts "\nMathe.new.fib(80) mit memoize #=> #{Mathe.new.fib(80)}  (#{((Time.now - t) * 1000).round(2)} ms)"
puts "Ohne Cache würde das ~10^16 Aufrufe brauchen."
