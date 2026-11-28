# Kapitel 3.2 – send, Introspektion und Hooks (included, inherited, method_added)
#
# Ausführen: ruby 03_metaprogrammierung/send_und_hooks.rb

require "json"

puts "== 1. send: Methoden über ihren Namen aufrufen =="
puts "3.send(:+, 4)           #=> #{3.send(:+, 4)}"
operation = %i[upcase reverse length].sample
puts "\"ruby\".send(:#{operation})  #=> #{"ruby".send(operation)}"

# Praxis: einfacher Kommando-Interpreter ohne riesiges case/when
class Taschenrechner
  def plus(a, b) = a + b
  def minus(a, b) = a - b
  def mal(a, b) = a * b

  def ausfuehren(eingabe)
    befehl, *zahlen = eingabe.split
    return "unbekannter Befehl: #{befehl}" unless respond_to?(befehl)
    public_send(befehl, *zahlen.map(&:to_i))
  end
end

rechner = Taschenrechner.new
["plus 3 4", "mal 6 7", "minus 10 3", "system rm -rf"].each do |cmd|
  puts "  #{cmd.ljust(14)} -> #{rechner.ausfuehren(cmd)}"
end

puts "\n== 2. send umgeht private, public_send nicht =="
class Tresor
  def initialize = @geheimnis = "42"
  private def oeffnen = "Inhalt: #{@geheimnis}"
end

tresor = Tresor.new
puts "tresor.send(:oeffnen)                   #=> #{tresor.send(:oeffnen)}"
begin
  tresor.public_send(:oeffnen)
rescue NoMethodError
  puts "tresor.public_send(:oeffnen)            -> NoMethodError"
end
puts "tresor.instance_variable_get(:@geheimnis) #=> #{tresor.instance_variable_get(:@geheimnis)}"
puts "tresor.instance_variables               #=> #{tresor.instance_variables}"
puts "→ Kapselung ist in Ruby eine Konvention, keine Sicherheitsgrenze."

puts "\n== 3. Hook inherited: Plugin-Registry ohne Konfiguration =="

class Exporter
  @alle = {}

  class << self
    attr_reader :alle

    def inherited(unterklasse)
      super
      name = unterklasse.name.delete_suffix("Exporter").downcase.to_sym
      Exporter.alle[name] = unterklasse
    end

    def fuer(format) = alle.fetch(format).new
  end
end

class CsvExporter < Exporter
  def export(daten) = daten.map { it.join(",") }.join("\n")
end

class JsonExporter < Exporter
  def export(daten) = daten.to_json
end

puts "Registriert: #{Exporter.alle.keys}"
daten = [[1, "Ada"], [2, "Bob"]]
puts Exporter.fuer(:csv).export(daten)
puts Exporter.fuer(:json).export(daten)

puts "\n== 4. Hook included: Instanz- UND Klassenmethoden aus einem Modul =="
# Das klassische Muster hinter ActiveSupport::Concern

module Validierbar
  def self.included(klasse)
    super
    klasse.extend(KlassenMethoden)
    klasse.instance_variable_set(:@regeln, [])
  end

  module KlassenMethoden
    def validiert(feld, nachricht, &regel)
      @regeln << [feld, nachricht, regel]
    end

    attr_reader :regeln
  end

  def fehler
    self.class.regeln.reject { |feld, _, regel| regel.call(send(feld)) }
      .map { |feld, nachricht, _| "#{feld} #{nachricht}" }
  end

  def gueltig? = fehler.empty?
end

class Benutzer
  include Validierbar
  attr_accessor :name, :email

  validiert(:name,  "darf nicht leer sein") { !it.to_s.strip.empty? }
  validiert(:email, "braucht ein @")        { it.to_s.include?("@") }

  def initialize(name, email) = (@name, @email = name, email)
end

[Benutzer.new("Ada", "ada@hslu.ch"), Benutzer.new("", "kaputt")].each do |b|
  puts "#{b.name.inspect.ljust(6)} gueltig? #{b.gueltig?}  #{b.fehler}"
end

puts "\n== 5. Hook method_added: auf neue Methoden reagieren =="

module Zeitmessung
  def messe_alle!
    @messen = true
  end

  # Wird von Ruby aufgerufen, sobald in der Klasse eine Methode definiert wird.
  def method_added(name)
    super
    return unless @messen
    # Wrapper in ein vorangestelltes Modul legen (prepend) – so bleibt die
    # Originalmethode unangetastet und ist per `super` erreichbar.
    @messmodul ||= Module.new.tap { prepend it }
    @messmodul.define_method(name) do |*args, &block|
      start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      ergebnis = super(*args, &block)
      dauer = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000
      puts "  ⏱ #{name} dauerte #{dauer.round(3)} ms"
      ergebnis
    end
  end
end

class Berechnung
  extend Zeitmessung
  messe_alle!                                    # alle folgenden Methoden werden gemessen

  def summe(n) = (1..n).sum
  def quadratsumme(n) = (1..n).sum { it * it }
end

b = Berechnung.new
puts "summe(1_000_000)        #=> #{b.summe(1_000_000)}"
puts "quadratsumme(1_000_000) #=> #{b.quadratsumme(1_000_000)}"
