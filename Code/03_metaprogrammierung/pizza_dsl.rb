# Kapitel 3.2 – Interne DSLs mit instance_eval
#
# Ausführen: ruby 03_metaprogrammierung/pizza_dsl.rb

puts "== 1. Das Beispiel aus dem Bericht =="

class Pizza
  def initialize(&block) = instance_eval(&block)   # self im Block = neue Pizza
  def groesse(g) = @groesse = g
  def belag(*z)  = (@belag ||= []).concat(z)
end

pizza = Pizza.new do
  groesse :gross
  belag :tomate, :mozzarella                      # statt pizza.belag(...)
end
p pizza

puts "\n== 2. Weitergedacht: eine Bestell-DSL mit Verschachtelung, Preisen und Validierung =="

module Pizzeria
  PREISE = {klein: 12, mittel: 16, gross: 20}.freeze
  ZUTATEN = {
    tomate: 0, mozzarella: 0, salami: 3, schinken: 3, pilze: 2,
    peperoni: 2, oliven: 2, rucola: 2.5, kaese: 1.5
  }.freeze

  class Pizza
    attr_reader :name

    def initialize(name, &block)
      @name, @groesse, @belag = name, :mittel, []
      instance_eval(&block) if block
    end

    # --- DSL-Methoden ---
    def groesse(g)
      raise ArgumentError, "unbekannte Grösse #{g}" unless PREISE.key?(g)
      @groesse = g
    end

    def belag(*zutaten)
      unbekannt = zutaten - ZUTATEN.keys
      raise ArgumentError, "unbekannte Zutat(en): #{unbekannt.join(", ")}" if unbekannt.any?
      @belag.concat(zutaten)
    end

    def ohne(*zutaten) = @belag -= zutaten

    # «Ghost Method»: extra_salami, extra_pilze, … ohne sie alle zu definieren
    def method_missing(name, *args)
      return super unless name.start_with?("extra_")
      belag(name.to_s.delete_prefix("extra_").to_sym)
    end

    def respond_to_missing?(name, priv = false) = name.start_with?("extra_") || super

    # --- Auswertung ---
    def preis = PREISE[@groesse] + @belag.sum { ZUTATEN[it] }

    def to_s = format("%-12s %-7s %-45s CHF %6.2f", name, @groesse, @belag.join(", "), preis)
  end

  class Bestellung
    def self.aufgeben(kunde, &block) = new(kunde).tap { it.instance_eval(&block) }

    def initialize(kunde) = (@kunde, @pizzen, @rabatt = kunde, [], 0)

    def pizza(name, anzahl: 1, &block)
      anzahl.times { @pizzen << Pizza.new(name, &block) }
    end

    def rabatt(prozent) = @rabatt = prozent

    # Vorlagen: eine Pizza auf Basis einer anderen
    def margherita(**opts, &extra)
      pizza("Margherita", **opts) do
        belag :tomate, :mozzarella
        instance_eval(&extra) if extra
      end
    end

    def total = @pizzen.sum(&:preis) * (100 - @rabatt) / 100.0

    def quittung
      zeilen = @pizzen.map(&:to_s)
      zeilen << "Rabatt: #{@rabatt}%" if @rabatt.positive?
      zeilen << format("%-66s CHF %6.2f", "TOTAL", total)
      "Bestellung für #{@kunde}\n" + zeilen.map { "  #{it}" }.join("\n")
    end
  end
end

bestellung = Pizzeria::Bestellung.aufgeben("Team PCP") do
  pizza "Diavola" do
    groesse :gross
    belag :tomate, :mozzarella, :salami, :peperoni
  end

  pizza "Funghi", anzahl: 2 do
    belag :tomate, :mozzarella, :pilze
    extra_kaese                                   # → method_missing → belag :kaese
  end

  margherita { groesse :klein }

  margherita do
    extra_rucola
    ohne :mozzarella
  end

  rabatt 10
end

puts bestellung.quittung

puts "\n-- Fehler in der DSL werden sofort gemeldet --"
begin
  Pizzeria::Bestellung.aufgeben("Testkunde") do
    pizza("Hawaii") { belag :tomate, :ananas }
  end
rescue ArgumentError => e
  puts "ArgumentError: #{e.message}"
end

puts "\n== 3. Alternative ohne instance_eval: Block mit Parameter (wie Rails' form_for) =="
# Vorteil: self bleibt unverändert, man sieht explizit, wer die Methode bekommt.
class Rezept
  def self.erstelle = new.tap { yield it }
  def zutat(z) = (@zutaten ||= []) << z
  def to_s = "Rezept: #{@zutaten.join(" + ")}"
end

puts Rezept.erstelle { |r|
  r.zutat "Mehl"
  r.zutat "Wasser"
  r.zutat "Hefe"
}
