# Kapitel 3.3 – Fibers: der moderne Ersatz für Continuations
#
# Ausführen: ruby 04_continuations/fibers.rb

puts "== 1. Das Beispiel aus dem Bericht: Fibonacci-Generator =="
fib = Fiber.new { a, b = 0, 1; loop { Fiber.yield a; a, b = b, a + b } }
p 6.times.map { fib.resume }      #=> [0, 1, 1, 2, 3, 5]

puts "\n== 2. Ablauf sichtbar gemacht: Fiber und Aufrufer wechseln sich ab =="
f = Fiber.new do |start|
  puts "  [Fiber] gestartet mit #{start}"
  antwort = Fiber.yield :erster_halt
  puts "  [Fiber] bekam #{antwort}"
  Fiber.yield :zweiter_halt
  :fertig
end

puts "[Main]  resume(:los)    -> #{f.resume(:los)}"
puts "[Main]  resume(:hallo)  -> #{f.resume(:hallo)}"
puts "[Main]  resume          -> #{f.resume}"
puts "[Main]  f.alive?        -> #{f.alive?}"
begin
  f.resume
rescue FiberError => e
  puts "[Main]  resume          -> FiberError: #{e.message}   («einmal verwendbar»)"
end

puts "\n== 3. Enumerator: Fibers unter der Haube =="
# Enumerator.new baut intern auf einer Fiber auf – `y << x` entspricht Fiber.yield.
fibonacci = Enumerator.new do |y|
  a, b = 0, 1
  loop { y << a; a, b = b, a + b }
end

p fibonacci.take(10)
p fibonacci.lazy.select(&:odd?).map { it * 10 }.first(5)
puts "erste Fibonacci-Zahl mit 100 Stellen: Index #{fibonacci.find_index { it.digits.size >= 100 }}"

puts "\n-- Externe Iteration: zwei Collections im Gleichschritt --"
farben = %w[rot gruen blau].each
zahlen = [1, 2, 3, 4].each
loop { puts "  #{farben.next} – #{zahlen.next}" }   # loop fängt StopIteration ab

puts "\n== 4. Pipeline aus Fibers (Producer → Filter → Consumer) =="
# Jede Stufe holt sich nur so viele Werte, wie sie braucht (Pull-Prinzip).
produzent = Fiber.new do
  %w[ruby java Rust go Clojure prolog haskell].each { Fiber.yield it }
  nil
end

grossbuchstaben = Fiber.new do
  while (wort = produzent.resume)
    Fiber.yield wort.capitalize if wort.length > 2
  end
  nil
end

while (wort = grossbuchstaben.resume)
  puts "  verarbeitet: #{wort}"
end

puts "\n== 5. Kooperatives Multitasking: ein Mini-Scheduler =="
# Fibers geben die Kontrolle freiwillig ab (Fiber.yield). Ein Scheduler verteilt
# sie reihum – das ist das Grundprinzip hinter dem Fiber-Scheduler für async I/O.

class MiniScheduler
  def initialize = @aufgaben = []

  def starte(name, &block)
    @aufgaben << [name, Fiber.new(&block)]
  end

  def laufen
    until @aufgaben.empty?
      name, fiber = @aufgaben.shift
      meldung = fiber.resume
      if fiber.alive?
        puts "  #{name.ljust(10)} #{meldung}"
        @aufgaben << [name, fiber]          # hinten wieder anstellen
      else
        puts "  #{name.ljust(10)} ✔ fertig"
      end
    end
  end
end

s = MiniScheduler.new
s.starte("Download") { 3.times { |i| Fiber.yield "#{(i + 1) * 33}% geladen" } }
s.starte("Rechnen")  { 2.times { |i| Fiber.yield "Schritt #{i + 1}/2" } }
s.starte("Logger")   { Fiber.yield "schreibe Log" }
s.laufen

puts "\n== 6. Echter Fiber-Scheduler: nebenläufige Wartezeiten =="
# Mit einem Fiber-Scheduler (z.B. Gem 'async') blockiert sleep/IO nur die eigene
# Fiber. Hier zum Vergleich dasselbe mit Threads (sie geben den GVL beim Warten frei):
start = Time.now
%w[A B C].map { |n| Thread.new { sleep 0.2; n } }.each(&:join)
puts "  3 × sleep(0.2) nebenläufig: #{(Time.now - start).round(2)} s statt 0.6 s"
