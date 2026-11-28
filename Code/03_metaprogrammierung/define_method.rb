# Kapitel 3.2 – define_method: Methoden dynamisch erzeugen
#
# Ausführen: ruby 03_metaprogrammierung/define_method.rb

puts "== 1. attr_accessor selbst nachbauen =="

class Module
  def mein_attr_accessor(*namen)
    namen.each do |name|
      define_method(name) { instance_variable_get("@#{name}") }
      define_method("#{name}=") { |wert| instance_variable_set("@#{name}", wert) }
    end
  end
end

class Auto
  mein_attr_accessor :marke, :ps
end

auto = Auto.new
auto.marke = "VW"
auto.ps = 150
puts "#{auto.marke}, #{auto.ps} PS"
puts "Generierte Methoden: #{Auto.public_instance_methods(false).sort}"

puts "\n== 2. Weitergedacht: typisierte Attribute mit Default und Validierung =="

module Attribute
  def attribut(name, typ, default: nil, &validierung)
    @attribute ||= []
    @attribute << name

    define_method(name) do
      instance_variable_defined?("@#{name}") ? instance_variable_get("@#{name}") : default
    end

    define_method("#{name}=") do |wert|
      unless wert.is_a?(typ)
        raise TypeError, "#{name} muss #{typ} sein, nicht #{wert.class}"
      end
      if validierung && !validierung.call(wert)
        raise ArgumentError, "ungültiger Wert für #{name}: #{wert.inspect}"
      end
      instance_variable_set("@#{name}", wert)
    end

    define_method("#{name}?") { !send(name).nil? }   # Prädikat gratis dazu
  end

  def attribute = @attribute
end

class Produkt
  extend Attribute

  attribut :name,  String
  attribut :preis, Numeric, default: 0 do |p| p >= 0 end
  attribut :menge, Integer, default: 1 do |m| m.between?(1, 99) end

  def to_s = self.class.attribute.map { |a| "#{a}=#{send(a).inspect}" }.join(", ")
end

kaffee = Produkt.new
puts "Defaults:       #{kaffee}"
kaffee.name = "Kaffee"
kaffee.preis = 4.5
puts "Gesetzt:        #{kaffee}"
puts "kaffee.name?    #=> #{kaffee.name?}"

[[:preis=, "gratis"], [:preis=, -1], [:menge=, 100]].each do |setter, wert|
  kaffee.send(setter, wert)
rescue TypeError, ArgumentError => e
  puts "#{setter}(#{wert.inspect}) -> #{e.class}: #{e.message}"
end

puts "\n== 3. Methodenfamilien aus Daten generieren =="

class Ampel
  ZUSTAENDE = %i[rot gelb gruen].freeze

  attr_reader :zustand

  def initialize = @zustand = :rot

  ZUSTAENDE.each do |farbe|
    define_method("#{farbe}?") { @zustand == farbe }
    define_method("schalte_auf_#{farbe}!") do
      puts "  #{@zustand} -> #{farbe}"
      @zustand = farbe
      self
    end
  end
end

ampel = Ampel.new
ampel.schalte_auf_gruen!.schalte_auf_gelb!
puts "ampel.gelb?  #=> #{ampel.gelb?}"
puts "ampel.rot?   #=> #{ampel.rot?}"
puts "Generiert:   #{Ampel.instance_methods(false).sort}"

puts "\n== 4. define_method ist eine Closure (def nicht!) =="
zaehler = 0
Ampel.define_method(:zaehle) { zaehler += 1 }     # sieht die lokale Variable
3.times { ampel.zaehle }
puts "zaehler nach 3 Aufrufen #=> #{zaehler}"
# Mit `def` wäre `zaehler` im Methodenkörper unbekannt: def öffnet einen neuen Scope.
