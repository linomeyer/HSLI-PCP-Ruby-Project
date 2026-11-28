# Kapitel 3.4 – Sigils: das Präfix zeigt den Gültigkeitsbereich
#
# Ausführen: ruby 05_sigils/sigils.rb

$debug = true                          # $  globale Variable
MAX = 3                                # Grossbuchstabe → Konstante

class Zaehler
  @@total = 0                          # @@ Klassenvariable (ganze Hierarchie)

  def initialize(name)
    @name = name                       # @  Instanzvariable (pro Objekt)
    @count = 0
  end

  def tick
    schritt = 1                        # lokale Variable (nur in dieser Methode)
    @count += schritt
    @@total += schritt
    puts "  [debug] #{@name}: #{@count} (total #{@@total})" if $debug
    self
  end

  def voll? = @count >= MAX            # ?  Prädikat
  def reset! = (@count = 0; self)      # !  «gefährlich»/mutierend
  def name=(neu)                       # =  Setter → z.name = "x"
    @name = neu
  end

  def self.total = @@total
end

puts "== 1. Alle Sigils im Einsatz =="
a, b = Zaehler.new("a"), Zaehler.new("b")
a.tick.tick.tick
b.tick
puts "a.voll? #=> #{a.voll?}   b.voll? #=> #{b.voll?}"
puts "Zaehler.total #=> #{Zaehler.total}"
a.name = "A"
a.reset!.tick

puts "\n== 2. defined? zeigt, was Ruby am Namen erkennt =="
lokal = 1
@instanz = 1
$global = 1
{
  "lokal" => defined?(lokal),
  "@instanz" => defined?(@instanz),
  "Zaehler.class_variables" => Zaehler.class_variables.inspect,   # @@ hängt am lexikalischen Scope
  "$global" => defined?($global),
  "MAX" => defined?(MAX),
  "puts" => defined?(puts),
  "@gibts_nicht" => defined?(@gibts_nicht).inspect
}.each { |name, art| puts "  #{name.ljust(22)} -> #{art}" }

puts "\n== 3. Nicht initialisierte Instanzvariablen sind nil (keine Exception) =="
class Leer
  def lies = @nie_gesetzt.inspect
end
puts "Leer.new.lies #=> #{Leer.new.lies}"
begin
  nie_gesetzt_lokal
rescue NameError => e
  puts "lokale Variable ohne Zuweisung -> NameError: #{e.message[/undefined local variable or method '[^']+'/]}"
end

puts "\n== 4. Stolperfalle: @@ wird mit allen Unterklassen GETEILT =="
class Tier
  @@geraeusch = "..."
  def self.geraeusch = @@geraeusch
end

class Katze < Tier
  @@geraeusch = "Miau"                 # überschreibt die Variable von Tier!
end

class Hund < Tier
  @@geraeusch = "Wuff"                 # … und die von Katze
end

puts "Tier.geraeusch  #=> #{Tier.geraeusch}"
puts "Katze.geraeusch #=> #{Katze.geraeusch}   ← überrascht!"

puts "\n-- Lösung: Instanzvariable des Klassenobjekts (class-level @) --"
class Tier2
  @geraeusch = "..."
  class << self
    attr_reader :geraeusch
  end
end

class Katze2 < Tier2
  @geraeusch = "Miau"
end

class Hund2 < Tier2
  @geraeusch = "Wuff"
end

puts "Tier2  #=> #{Tier2.geraeusch}, Katze2 #=> #{Katze2.geraeusch}, Hund2 #=> #{Hund2.geraeusch}"

puts "\n== 5. Konstanten sind nur «fast» konstant =="
GRUSS = String.new("Hallo")           # (String-Literale werden künftig eingefroren)
GRUSS << " Welt"                       # Objekt mutieren: erlaubt!
puts "GRUSS nach << #=> #{GRUSS}"
FROZEN = "fix".freeze
begin
  FROZEN << "!"
rescue FrozenError => e
  puts "FROZEN << '!' -> FrozenError: #{e.message}"
end
# Neuzuweisung (GRUSS = "x") ist ebenfalls erlaubt, erzeugt aber eine Warnung.

puts "\n== 6. Vordefinierte globale Variablen =="
puts "  $PROGRAM_NAME  #=> #{$PROGRAM_NAME}"
puts "  $stdout.class  #=> #{$stdout.class}"
"PCP 2026" =~ /(\d+)/
puts "  $~ / $1 nach Regex-Match #=> #{$~[0]} / #{$1}"
puts "  $LOAD_PATH.size #=> #{$LOAD_PATH.size}"

puts "\n== 7. Symbole: eindeutige, unveränderliche Namen =="
puts ":name.object_id == :name.object_id         #=> #{:name.object_id == :name.object_id}"
puts "String.new('n').object_id == String.new('n').object_id #=> false"
puts ":name.frozen?                              #=> #{:name.frozen?}"
puts "Symbole als Methodennamen: [1,2,3].map(&:to_s) #=> #{[1, 2, 3].map(&:to_s)}"
puts "Symbole als Hash-Keys:     #{{name: "Ada"}.keys.first.class}"

puts "\n== 8. Suffix-Konventionen in der Standardbibliothek =="
liste = [3, 1, 2]
sortiert = liste.sort
puts "sort  → neues Array #{sortiert}, Original unverändert #{liste}"
liste.sort!
puts "sort! → Original verändert: #{liste}"
puts "[].empty? #=> #{[].empty?},  0.zero? #=> #{0.zero?},  nil.nil? #=> #{nil.nil?}"
