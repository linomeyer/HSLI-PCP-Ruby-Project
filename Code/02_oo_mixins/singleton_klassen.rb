# Kapitel 3.1 – Meta-Klassen: Klassen sind Objekte, jedes Objekt hat eine Singleton-Klasse
#
# Ausführen: ruby 02_oo_mixins/singleton_klassen.rb

puts "== Klassen sind Objekte =="
puts "String.class            #=> #{String.class}"
puts "Class.superclass        #=> #{Class.superclass}"
puts "Class.class             #=> #{Class.class}          (Henne-Ei: Class ist Instanz von sich selbst)"

# Klassen kann man wie jedes Objekt zur Laufzeit erzeugen, in Variablen speichern …
Hund = Class.new do
  def bellen = "Wuff!"
end
puts "Class.new erzeugt Klasse: #{Hund.name} -> #{Hund.new.bellen}"

klasse = [String, Array, Hash].sample
puts "Zufällig gewählte Klasse instanziieren: #{klasse}.new #=> #{klasse.new.inspect}"

puts "\n== Methoden für genau EIN Objekt =="
s = String.new("hallo")
t = String.new("welt")

def s.schrei = upcase + "!"

puts "s.schrei                #=> #{s.schrei}"
puts "t.respond_to?(:schrei)  #=> #{t.respond_to?(:schrei)}"
puts "s.singleton_methods     #=> #{s.singleton_methods}"
puts "s.singleton_class       #=> #{s.singleton_class.inspect}"
puts "Lookup: #{s.singleton_class.ancestors.take(3).inspect}"

puts "\n== Es gibt keine 'static'-Methoden: def self.x landet in der Singleton-Klasse =="
class Person
  @anzahl = 0                          # Instanzvariable des KLASSENobjekts

  class << self                        # öffnet die Singleton-Klasse von Person
    attr_reader :anzahl
    def erstelle(*args)
      @anzahl += 1
      new(*args)
    end
  end

  def self.spezies = "Homo sapiens"    # gleichwertig zu oben
end

Person.erstelle
Person.erstelle
puts "Person.anzahl                #=> #{Person.anzahl}"
puts "Person.spezies               #=> #{Person.spezies}"
puts "Person.singleton_class       #=> #{Person.singleton_class.inspect}"
puts "Person.singleton_methods     #=> #{Person.singleton_methods.sort}"

# Klassenmethoden werden mitvererbt, weil auch die Singleton-Klassen eine Hierarchie bilden:
class Student < Person; end
puts "Student.spezies              #=> #{Student.spezies}"
puts "Student.singleton_class.superclass #=> #{Student.singleton_class.superclass.inspect}"

puts "\n== extend: ein Modul nur in EIN Objekt mischen =="
module Superkraft
  def fliegen = "#{@name} fliegt davon!"
end

clark = Object.new
clark.instance_variable_set(:@name, "Clark")
clark.extend(Superkraft)
puts clark.fliegen
puts "Object.new.respond_to?(:fliegen) #=> #{Object.new.respond_to?(:fliegen)}"

puts "\n== Praxis: Test-Double ohne Mocking-Framework =="
class Wetterdienst
  def temperatur = raise("Netzwerkzugriff im Test!")
end

def kleiderwahl(dienst) = dienst.temperatur < 10 ? "Jacke" : "T-Shirt"

dienst = Wetterdienst.new
def dienst.temperatur = 5               # nur diese Instanz überschreiben
puts "kleiderwahl(gestubbter Dienst) #=> #{kleiderwahl(dienst)}"

puts "\n== Ausnahme: Zahlen und Symbole haben keine Singleton-Klasse =="
# (def 42.foo ist schon ein Syntaxfehler, darum über eine Variable)
zahl = 42
begin
  def zahl.foo = 1
rescue TypeError => e
  puts "def zahl.foo -> TypeError: #{e.message}"
end
