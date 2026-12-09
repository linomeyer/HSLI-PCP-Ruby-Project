# ---------------------------------------------------------------------------
# CONTINUATIONS Beispiel: «Bombe entschärfen mit Savegame» (Mini-Backtracking)
# ---------------------------------------------------------------------------
# Spannend wird es, wenn man den Ausgang von callcc speichert und erst aufruft,
# nachdem die Methode `waehle` längst beendet ist. Dann kehrt `waehle` ein
# zweites und drittes Mal zurück – jeweils mit dem nächsten Draht!

def waehle(optionen)
  callcc { |ausgang| $save = ausgang; optionen.shift }
end

draehte = [:rot, :blau, :gruen]
draht = waehle(draehte) # waehle() ist hier schon komplett fertig!

puts "Schneide :#{draht} durch..."
if draht != :gruen
  puts "  BOOM! Lade Savegame..."
  $save.call(draehte.shift) # waehle() kehrt nochmals mit neuem Draht zurück!
end
puts "  Bombe entschärft mit :#{draht}!"

# ---------------------------------------------------------------------------
# FIBERS Beispiel: Fibonacci-Generator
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