# Kapitel 3.2 – method_missing & respond_to_missing?: «Ghost Methods»
#
# Ausführen: ruby 03_metaprogrammierung/ghost_methods.rb

puts "== 1. Römische Zahlen als Klassenmethoden: Roman.XIV =="

class Roman
  WERTE = {"M" => 1000, "D" => 500, "C" => 100, "L" => 50, "X" => 10, "V" => 5, "I" => 1}.freeze
  MUSTER = /\A[MDCLXVI]+\z/

  def self.method_missing(name, *args)
    return super unless name.match?(MUSTER)
    roman_to_int(name.to_s)                        # «Ghost Method»
  end

  def self.respond_to_missing?(name, priv = false) = name.match?(MUSTER) || super

  # Subtraktionsregel: steht ein kleinerer Wert vor einem grösseren, wird er abgezogen (IV = 4)
  def self.roman_to_int(roman)
    werte = roman.chars.map { WERTE.fetch(it) }
    werte.each_with_index.sum do |w, i|
      naechster = werte[i + 1]
      naechster && naechster > w ? -w : w
    end
  end
end

puts "Roman.XIV                   #=> #{Roman.XIV}"
puts "Roman.MCMXCV                #=> #{Roman.MCMXCV}   (Ruby wurde veröffentlicht)"
puts "Roman.MMXXVI                #=> #{Roman.MMXXVI}"
puts "Roman.respond_to?(:XLII)    #=> #{Roman.respond_to?(:XLII)}"
puts "Roman.method(:XLII).call    #=> #{Roman.method(:XLII).call}   (geht nur dank respond_to_missing?)"
begin
  Roman.hallo
rescue NoMethodError => e
  puts "Roman.hallo                 -> NoMethodError (super!): #{e.message[/undefined method '[^']+'/]}"
end

puts "\n== 2. Rails-artige Finder: find_by_<feld> und find_all_by_<feld> =="

class Repository
  def initialize(datensaetze) = @datensaetze = datensaetze

  def method_missing(name, *args)
    case name.to_s
    when /\Afind_by_(\w+)\z/     then @datensaetze.find { passt?(it, $1, args) }
    when /\Afind_all_by_(\w+)\z/ then @datensaetze.select { passt?(it, $1, args) }
    else super
    end
  end

  def respond_to_missing?(name, priv = false)
    name.to_s.match?(/\Afind_(all_)?by_\w+\z/) || super
  end

  private

  # find_by_name_and_stadt("Ada", "Luzern") -> Felder [name, stadt]
  def passt?(datensatz, felder, werte)
    felder.split("_and_").zip(werte).all? { |feld, wert| datensatz[feld.to_sym] == wert }
  end
end

leute = Repository.new([
  {name: "Ada",  stadt: "Luzern", rolle: :dev},
  {name: "Bob",  stadt: "Zug",    rolle: :ops},
  {name: "Cleo", stadt: "Luzern", rolle: :ops}
])

p leute.find_by_name("Bob")
p leute.find_all_by_stadt("Luzern").map { it[:name] }
p leute.find_by_stadt_and_rolle("Luzern", :ops)
p leute.respond_to?(:find_by_irgendwas)

puts "\n== 3. Dynamic Proxy: alle Aufrufe abfangen und weiterleiten =="

class Protokollierer < BasicObject            # BasicObject: fast keine eigenen Methoden
  def initialize(ziel) = (@ziel, @log = ziel, [])

  def method_missing(name, *args, &block)
    @log << "#{name}(#{args.map(&:inspect).join(", ")})"
    @ziel.__send__(name, *args, &block)
  end

  def respond_to_missing?(name, priv = false) = @ziel.respond_to?(name, priv)

  def __log = @log
end

liste = Protokollierer.new([])
liste << 3 << 1
liste.push(2)
liste.sort!
::Kernel.puts "Inhalt: #{liste.inspect}"     # auch inspect wird weitergeleitet!
::Kernel.puts "Log:    #{liste.__log.inspect}"

puts "\n== 4. Ghost Methods vs. define_method: der Preis =="
puts "Roman.methods.include?(:XIV) #=> #{Roman.methods.include?(:XIV)}"
puts "→ Ghost Methods sind unsichtbar für Introspektion, IDE und Autovervollständigung,"
puts "  und jeder Aufruf geht zuerst die ganze Lookup Chain durch (langsamer)."
