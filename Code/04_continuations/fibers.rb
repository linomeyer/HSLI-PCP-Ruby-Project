# Kapitel 3.3 – Fibers: der moderne Ersatz für Continuations
#
# Die Ergebnisse stehen als Kommentar hinter den Ausdrücken:  ausdruck  #=> ergebnis
# Ausführen: ruby 04_continuations/fibers.rb   (Abschnitte 2 und 4 geben etwas aus,
# weil man dort die Reihenfolge der Abläufe sehen soll)
#
# Eine Fiber ist ein Stück Code, das man pausieren und später fortsetzen kann:
#   fiber.resume    startet die Fiber bzw. setzt sie fort
#   Fiber.yield x   pausiert die Fiber und gibt x an den Aufrufer von resume
# Anders als bei einer Continuation kann man an eine Stelle nur einmal
# zurückkehren («einmal verwendbare Continuation»). Dafür ist sie viel
# einfacher zu verstehen und effizienter.

# ---------------------------------------------------------------------------
# 1. Beispiel aus dem Bericht: Fibonacci-Generator
# ---------------------------------------------------------------------------
# Die Endlosschleife ist kein Problem: Nach jedem Fiber.yield pausiert die
# Fiber, bis jemand das nächste Mal resume aufruft.

fib = Fiber.new do
  a, b = 0, 1
  loop do
    Fiber.yield a            # Wert abliefern und pausieren
    a, b = b, a + b          # läuft erst beim nächsten resume weiter
  end
end

6.times.map { fib.resume }   #=> [0, 1, 1, 2, 3, 5]
fib.resume                   #=> 8    die Fiber macht dort weiter, wo sie war

# ---------------------------------------------------------------------------
# 2. Werte fliessen in beide Richtungen
# ---------------------------------------------------------------------------
#   resume(x)        x kommt in der Fiber als Ergebnis von Fiber.yield an
#   Fiber.yield(y)   y kommt beim Aufrufer als Ergebnis von resume an
# Beim Ausführen sieht man, wie Fiber und Aufrufer sich abwechseln.

f = Fiber.new do |start|
  puts "  [Fiber] gestartet mit #{start}"
  antwort = Fiber.yield :erster_halt
  puts "  [Fiber] bekam #{antwort}"
  :fertig                    # der letzte Wert ist das Ergebnis des letzten resume
end

puts "[Main] erhält #{f.resume(:los)}"
puts "[Main] erhält #{f.resume(:hallo)}"
f.alive?                     #=> false
# f.resume                   # FiberError: attempt to resume a terminated fiber

# ---------------------------------------------------------------------------
# 3. Enumerator: Fibers unter der Haube
# ---------------------------------------------------------------------------
# Enumerator.new verpackt genau so einen Generator, `y << a` entspricht
# Fiber.yield a. Dazu gibt es alle Enumerable-Methoden gratis, auch lazy.

fibonacci = Enumerator.new do |y|
  a, b = 0, 1
  loop do
    y << a
    a, b = b, a + b
  end
end

fibonacci.take(8)                       #=> [0, 1, 1, 2, 3, 5, 8, 13]
fibonacci.lazy.select(&:odd?).first(4)  #=> [1, 1, 3, 5]

# Externe Iteration mit next: So lassen sich zwei Collections im Gleichschritt
# durchlaufen, was mit internen Iteratoren (each) nicht geht.
farben = %w[rot gruen blau].each
zahlen = [1, 2, 3].each
paare = []
loop { paare << [farben.next, zahlen.next] }   # loop endet, wenn next nichts mehr hat
paare                                          #=> [["rot", 1], ["gruen", 2], ["blau", 3]]

# ---------------------------------------------------------------------------
# 4. Kooperatives Multitasking
# ---------------------------------------------------------------------------
# Mehrere Fibers lassen sich abwechselnd ausführen. Jede gibt die Kontrolle
# freiwillig mit Fiber.yield ab (kooperativ, nicht präemptiv wie Threads).
# Ein Scheduler verteilt sie reihum. Nach genau diesem Prinzip arbeitet
# Rubys Fiber-Scheduler für asynchrone I/O: Wartet eine Fiber auf das Netz,
# kommt die nächste dran.

aufgaben = {
  "Download" => Fiber.new { 3.times { |i| Fiber.yield "#{(i + 1) * 33}%" } },
  "Rechnen"  => Fiber.new { 2.times { |i| Fiber.yield "Schritt #{i + 1}" } }
}

until aufgaben.empty?
  aufgaben.each do |name, fiber|
    meldung = fiber.resume
    puts "  #{name}: #{meldung}" if fiber.alive?
  end
  aufgaben.reject! { |_, fiber| !fiber.alive? }
end
# gibt aus: Download: 33%, Rechnen: Schritt 1, Download: 66%, Rechnen: Schritt 2, Download: 99%
