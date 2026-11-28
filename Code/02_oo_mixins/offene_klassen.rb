# Kapitel 3.1 – Offene Klassen (Monkey Patching) und Refinements
#
# Ausführen: ruby 02_oo_mixins/offene_klassen.rb

puts "== Monkey Patching: eingebaute Klassen erweitern =="

class Integer
  def minuten = self * 60
end

puts "5.minuten #=> #{5.minuten}"

# Auch bestehende Methoden lassen sich ersetzen – global, für das ganze Programm!
class String
  alias_method :original_laenge, :length
  def length = original_laenge * 2        # absichtlich kaputt
end

puts %("abc".length #=> #{"abc".length}   ← Gefahr: betrifft JEDEN String im Prozess)

class String                              # Schaden wieder rückgängig machen
  alias_method :length, :original_laenge
  remove_method :original_laenge
end
puts %("abc".length #=> #{"abc".length}   (repariert))

puts "\n== Refinements: Änderungen nur in einem Gültigkeitsbereich =="

module Zeiteinheiten
  refine Integer do
    def stunden = self * 3600
    def minuten = self * 60
  end
end

module OhneRefinement
  def self.test
    5.stunden
  rescue NoMethodError
    "NoMethodError – Refinement hier nicht aktiv"
  end
end

module MitRefinement
  using Zeiteinheiten                     # nur innerhalb dieses Moduls aktiv
  def self.test = 5.stunden
end

puts "OhneRefinement.test #=> #{OhneRefinement.test}"
puts "MitRefinement.test  #=> #{MitRefinement.test}"

puts "\n== Praxisbeispiel: kleine Zeit-DSL wie in Rails (5.minutes.ago) =="

module ZeitDSL
  refine Integer do
    def sekunden = self
    def minuten = self * 60
    def stunden = minuten * 60
    def tage = stunden * 24
  end

  refine Integer.singleton_class do        # Klassenmethode nur im Refinement
    def parse_dauer(text) = text.to_i
  end
end

using ZeitDSL                             # ab hier bis Dateiende aktiv

def vor(sekunden, von: Time.new(2026, 11, 28, 12, 0, 0)) = von - sekunden
def in_der_zukunft(sekunden, von: Time.new(2026, 11, 28, 12, 0, 0)) = von + sekunden

puts "2.stunden + 30.minuten  #=> #{2.stunden + 30.minuten} s"
puts "vor(90.minuten)         #=> #{vor(90.minuten).strftime("%H:%M")}"
puts "in_der_zukunft(3.tage)  #=> #{in_der_zukunft(3.tage).strftime("%d.%m.%Y")}"

puts "\n== Klassen sind nie 'fertig': Methoden zur Laufzeit hinzufügen =="
class Hund; end
hund = Hund.new
puts "hund.respond_to?(:bellen) #=> #{hund.respond_to?(:bellen)}"
class Hund
  def bellen = "Wuff"
end
puts "hund.bellen               #=> #{hund.bellen}   (auch bereits existierende Objekte!)"
