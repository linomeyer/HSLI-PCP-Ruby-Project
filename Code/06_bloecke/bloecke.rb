# Kapitel 3.5 – Blöcke: eigene Kontrollstrukturen, Closures, Procs und Lambdas
#
# Ausführen: ruby 06_bloecke/bloecke.rb

puts "== 1. Das Beispiel aus dem Bericht =="

def zweimal = (yield; yield)            # eigene Kontrollstruktur
zaehler = 0
zweimal { zaehler += 1 }                # Block verändert lokale Variable
puts "zaehler #=> #{zaehler}"

def erstes_negatives(zahlen)
  zahlen.each { |n| return n if n < 0 } # return verlässt die ganze Methode
  nil
end
puts "erstes_negatives([3, -2, 5]) #=> #{erstes_negatives([3, -2, 5])}"

puts "\n== 2. Eigene Kontrollstrukturen =="

def wiederhole_bis_erfolg(versuche: 3)
  versuche.times do |i|
    return yield(i + 1)
  rescue => e
    puts "  Versuch #{i + 1} fehlgeschlagen: #{e.message}"
  end
  raise "aufgegeben nach #{versuche} Versuchen"
end

ergebnis = wiederhole_bis_erfolg do |versuch|
  raise "Timeout" if versuch < 3        # simuliert eine wackelige Verbindung
  "Verbindung steht (Versuch #{versuch})"
end
puts ergebnis

def mein_while(bedingung, &rumpf)       # while als gewöhnliche Methode
  return unless bedingung.call
  rumpf.call
  mein_while(bedingung, &rumpf)
end

i = 0
mein_while(-> { i < 3 }) { print "  i=#{i}"; i += 1 }
puts

puts "\n== 3. Ressourcen sicher verwalten (wie File.open mit Block) =="

class Verbindung
  def self.oeffne(host)
    v = new(host)
    return v unless block_given?        # ohne Block: Aufrufer muss selbst schliessen
    begin
      yield v
    ensure
      v.schliessen                      # wird IMMER ausgeführt, auch bei Exceptions
    end
  end

  def initialize(host) = (@host = host; puts "  ↗ verbunden mit #{host}")
  def sende(daten) = puts("  → #{daten}")
  def schliessen = puts("  ↘ #{@host} geschlossen")
end

Verbindung.oeffne("db.hslu.ch") { it.sende("SELECT 1") }

begin
  Verbindung.oeffne("api.hslu.ch") do |v|
    v.sende("GET /")
    raise "Absturz!"
  end
rescue => e
  puts "  Fehler abgefangen: #{e.message} (Verbindung wurde trotzdem geschlossen)"
end

puts "\n-- Zeitmessung als Block-Methode --"
def messe(bezeichnung)
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  ergebnis = yield
  puts "  #{bezeichnung}: #{((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000).round(2)} ms"
  ergebnis
end
summe = messe("Summe bis 1 Mio") { (1..1_000_000).sum { it } }
puts "  = #{summe}"

puts "\n== 4. Closures: Blöcke merken sich ihre Umgebung =="

def zaehler_fabrik
  stand = 0
  erhoehen = -> { stand += 1 }
  lesen    = -> { stand }
  [erhoehen, lesen]                     # beide teilen sich DIESELBE Variable
end

plus, lies = zaehler_fabrik
3.times { plus.call }
puts "lies.call #=> #{lies.call}"

addierer = ->(n) { ->(x) { x + n } }    # Currying von Hand
plus5 = addierer.(5)
puts "plus5.(10) #=> #{plus5.(10)}"
mal = ->(a, b) { a * b }.curry
verdoppeln = mal[2]
puts "[1, 2, 3].map(&verdoppeln) #=> #{[1, 2, 3].map(&verdoppeln)}"

puts "\n== 5. Proc vs. Lambda: zwei Arten, einen Block als Objekt zu speichern =="

pr = proc { |a, b| "a=#{a.inspect}, b=#{b.inspect}" }
la = lambda { |a, b| "a=#{a}, b=#{b}" }

puts "-- Argumente --"
puts "  proc.call(1)        #=> #{pr.call(1)}        (lax, wie ein Block)"
begin
  la.call(1)
rescue ArgumentError => e
  puts "  lambda.call(1)      -> ArgumentError: #{e.message}   (streng, wie eine Methode)"
end
puts "  proc.call([1, 2])   #=> #{pr.call([1, 2])}     (Array wird entpackt)"

puts "-- return --"
def teste_lambda
  l = -> { return :aus_lambda }
  l.call
  :nach_lambda                          # wird erreicht: return verlässt nur das Lambda
end

def teste_proc
  pr = proc { return :aus_proc }
  pr.call
  :nach_proc                            # wird NICHT erreicht: return verlässt die Methode
end
puts "  teste_lambda #=> #{teste_lambda}"
puts "  teste_proc   #=> #{teste_proc}"
puts "  lambda?: #{la.lambda?} / #{pr.lambda?}"

puts "\n== 6. Block ↔ Proc ↔ Methode umwandeln mit & =="
def nimm_block(&block) = block          # & macht aus dem Block ein Proc-Objekt
gespeichert = nimm_block { it * 3 }
puts "gespeichert.class      #=> #{gespeichert.class}"
puts "[1, 2].map(&gespeichert) #=> #{[1, 2].map(&gespeichert)}"   # & macht Proc wieder zum Block
puts "%w[a b].map(&:upcase)  #=> #{%w[a b].map(&:upcase)}"        # Symbol#to_proc
puts "[1, 4, 9].map(&Math.method(:sqrt)) #=> #{[1, 4, 9].map(&Math.method(:sqrt))}"

puts "\n-- Funktionskomposition mit >> und << --"
trimmen = :strip.to_proc
gross   = :upcase.to_proc
rufen   = ->(s) { "#{s}!" }
laut = trimmen >> gross >> rufen
puts %(laut.("  hallo  ") #=> #{laut.("  hallo  ")})

puts "\n== 7. block_given?, yield mit mehreren Werten, Rückgabewert des Blocks =="
def jedes_paar(hash)
  return enum_for(:jedes_paar, hash) unless block_given?
  hash.map { |k, v| yield k, v }        # Rückgabewerte des Blocks einsammeln
end

noten = {ada: 5.5, bob: 4.0}
p jedes_paar(noten) { |name, note| "#{name}: #{note >= 4 ? "bestanden" : "nicht bestanden"}" }
p jedes_paar(noten).to_a                # ohne Block → Enumerator
