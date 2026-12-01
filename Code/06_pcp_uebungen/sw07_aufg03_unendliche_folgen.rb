# PCP-Übung Clojure Woche 3 (SW07), Aufgabe 3: Unendliche Zahlenfolgen
#
# Aufgabenstellung (ursprünglich Clojure):
#   Generieren Sie unendliche Zahlenfolgen und prüfen Sie die ersten 20 Zahlen mit `take`:
#   1. 2, 4, 6, 8, 10, 12, ...
#   2. 3, 9, 27, 81, 243, ...
#   3. 1, 3, 7, 15, 31, 63, 127, ...
#   4. 1, 1, 2, 3, 5, 8, 13, 21, 34, ...
#
# Gezeigte Ruby-Konzepte:
#   - `Fiber` (kooperative Koroutinen / «einmal verwendbare» Continuations mit `Fiber.yield` & `resume`)
#   - `Enumerator.produce` & `Enumerator::Lazy` (funktionale unendliche Streams wie in Clojure)
#   - Symbol-to-Proc (`&:first`) und `it`-Blockparameter
#
# Ausführen: ruby 07_pcp_uebungen/sw07_aufg03_unendliche_folgen.rb

# Variante A: Direkt mit `Fiber` (moderne Alternative zu `callcc`-Continuations)
def folge_mit_fiber(start, &naechster)
  Fiber.new do
    wert = start
    loop do
      Fiber.yield wert
      wert = naechster.call(wert)
    end
  end
end

def fibonacci_fiber
  Fiber.new do
    a, b = 1, 1
    loop do
      Fiber.yield a
      a, b = b, a + b
    end
  end
end

def take_fiber(fiber, anzahl)
  Array.new(anzahl) { fiber.resume }
end

# Variante B: Idiomatisch mit `Enumerator.produce` (entspricht Clojures `iterate`)
gerade_lazy     = Enumerator.produce(2) { it + 2 }
dreier_lazy     = Enumerator.produce(3) { it * 3 }
zweier_m1_lazy  = Enumerator.produce(1) { it * 2 + 1 }
fibonacci_lazy  = Enumerator.produce([1, 1]) { |a, b| [b, a + b] }.lazy.map(&:first)

if __FILE__ == $PROGRAM_NAME
  puts "== 1. Unendliche Folgen mit Fiber (Pause/Resume via Continuation-Nachfolger) =="
  f1 = folge_mit_fiber(2) { it + 2 }
  f2 = folge_mit_fiber(3) { it * 3 }
  f3 = folge_mit_fiber(1) { it * 2 + 1 }
  f4 = fibonacci_fiber

  puts "2, 4, 6, ...    : #{take_fiber(f1, 10).inspect}"
  puts "3, 9, 27, ...   : #{take_fiber(f2, 10).inspect}"
  puts "1, 3, 7, 15, ...: #{take_fiber(f3, 10).inspect}"
  puts "Fibonacci       : #{take_fiber(f4, 15).inspect}"

  puts "\n== 2. Unendliche Folgen mit Enumerator.produce & Lazy (erste 20 Werte) =="
  puts "gerade (20)     : #{gerade_lazy.take(20).inspect}"
  puts "3er-Potenz (12) : #{dreier_lazy.take(12).inspect}"
  puts "2^n - 1 (15)    : #{zweier_m1_lazy.take(15).inspect}"
  puts "Fibonacci (20)  : #{fibonacci_lazy.take(20).to_a.inspect}"

  puts "\n== 3. Lazy-Pipeline: erste 5 geraden Fibonacci-Zahlen > 100 =="
  p fibonacci_lazy.select { it.even? && it > 100 }.take(5).to_a
end
