# Kapitel 3.4 – Fibers: der moderne Ersatz für Continuations
#
# Eine Fiber ist ein Stück Code, das man pausieren und später fortsetzen kann:
#   fiber.resume    startet die Fiber bzw. setzt sie fort
#   Fiber.yield x   pausiert die Fiber und gibt x an den Aufrufer von resume
# Anders als bei einer Continuation kann man an eine Stelle nur einmal
# zurückkehren («einmal verwendbare Continuation»). Dafür ist sie viel
# einfacher zu verstehen.

# ---------------------------------------------------------------------------
# 1. Beispiel: Fibonacci-Generator TODO BEISPIEL FÜR BERICHT?
# ---------------------------------------------------------------------------
# Die Endlosschleife ist kein Problem: Nach jedem Fiber.yield pausiert die
# Fiber, bis jemand das nächste Mal resume aufruft.
# Simpel ausgedrückt ist das einfach ein Loop den man bei jedem durchlauf pausiert.

fib = Fiber.new do
  a, b = 0, 1
  loop do
    Fiber.yield a # Wert abliefern und pausieren
    a, b = b, a + b # läuft erst beim nächsten resume weiter
  end
end

6.times.map { fib.resume } #=> [0, 1, 1, 2, 3, 5]
fib.resume #=> 8    die Fiber macht dort weiter, wo sie war

# ---------------------------------------------------------------------------
# 2. Werte fliessen in beide Richtungen
# ---------------------------------------------------------------------------
#   resume(x)        x kommt in der Fiber als Ergebnis von Fiber.yield an
#   Fiber.yield(y)   y kommt beim Aufrufer als Ergebnis von resume an

f = Fiber.new do |start|
  # start = Argument des ersten resume
  antwort = Fiber.yield "gestartet mit #{start}" # pausiert hier
  "bekam #{antwort}" # letzter Wert = Ergebnis des letzten resume
end

f.resume(:los) #=> "gestartet mit los"   Fiber läuft bis zum yield
f.resume(:hallo) #=> "bekam hallo"       :hallo wird zum Ergebnis von Fiber.yield
f.alive? #=> false
# f.resume                   # FiberError: attempt to resume a terminated fiber

# ---------------------------------------------------------------------------
# 3. Enumerator: Generatoren und externe Iteration
# ---------------------------------------------------------------------------
# Die Fibonacci-Fiber aus Abschnitt 1 ist ein «Generator»: Code, der auf
# Nachfrage einen Wert nach dem anderen erzeugt. Ruby hat dafür eine fertige
# Klasse, Enumerator. `y << a` liefert den nächsten Wert ab.

fibonacci = Enumerator.new do |y|
  a, b = 0, 1
  loop do
    y << a
    a, b = b, a + b
  end
end

# Der Vorteil: statt resume von Hand gibt es alle Enumerable-Methoden gratis.
# lazy ist nötig, weil select sonst die unendliche Folge ganz durchlaufen will.
fibonacci.take(8) #=> [0, 1, 1, 2, 3, 5, 8, 13]
fibonacci.lazy.select(&:odd?).first(4) #=> [1, 1, 3, 5]

# Bei take und lazy braucht es noch keine Fiber: Der Block läuft einfach,
# bis genug Werte da sind, und wird dann abgebrochen (interne Iteration).
#
# Eine Fiber kommt erst mit next ins Spiel (externe Iteration): Der Aufrufer
# holt Wert für Wert ab, der Generator muss also zwischendurch pausieren.
# Dafür führt Enumerator den Block in einer Fiber aus.
fibonacci.next #=> 0
fibonacci.next #=> 1

# So lassen sich zwei Collections im Gleichschritt durchlaufen, was mit
# internen Iteratoren (each) nicht geht.
farben = %w[rot gruen blau].each # .each gibt iterator zurück
zahlen = [1, 2, 3].each
paare = []
loop { paare << [farben.next, zahlen.next] } # loop endet, wenn eines der .next nichts mehr hat
paare #=> [["rot", 1], ["gruen", 2], ["blau", 3]]

# ---------------------------------------------------------------------------
# 4. Multitasking
# ---------------------------------------------------------------------------
# Mehrere Fibers lassen sich abwechselnd ausführen. Jede gibt die Kontrolle freiwillig mit Fiber.yield ab
# Ein Scheduler verteilt sie reihum.

aufgaben = {
  "Download" => Fiber.new { 3.times { |i| Fiber.yield "#{(i + 1) * 33}%" } },
  "Rechnen" => Fiber.new { 2.times { |i| Fiber.yield "Schritt #{i + 1}" } }
}

until aufgaben.empty?
  aufgaben.each do |name, fiber|
    meldung = fiber.resume
    puts "  #{name}: #{meldung}" if fiber.alive?
  end
  aufgaben.reject! { |_, fiber| !fiber.alive? } # remove dead fibers
end
# gibt aus: Download: 33%, Rechnen: Schritt 1, Download: 66%, Rechnen: Schritt 2, Download: 99%
