# Kapitel 2 – Kontrollstrukturen: unless/until, nachgestellte Bedingungen, case/when & case/in

# ---------------------------------------------------------------------------
# 1. unless und until (die Gegenstücke zu if und while)
# ---------------------------------------------------------------------------
temperatur = 12

unless temperatur > 20 # entspricht: if !(temperatur > 20)
  zustand = "kalt"
end
zustand #=> "kalt"

n = 1
until n > 100 # entspricht: while !(n > 100)
  n *= 2
end
n #=> 128

# ---------------------------------------------------------------------------
# 2. Nachgestellte Bedingungen (Modifier) und if als Ausdruck
# ---------------------------------------------------------------------------
meldung = "Jacke anziehen" unless temperatur > 20
meldung #=> "Jacke anziehen"

status = if temperatur > 20 then "warm" else "kalt" end
status #=> "kalt"

# ---------------------------------------------------------------------------
# 3. case/when vergleicht intern über === (Ranges, Klassen, Regex)
# ---------------------------------------------------------------------------
def beschreibe(wert)
  case wert
  when nil           then "nichts"
  when 0..9          then "Zahl zwischen 0 und 9"
  when Integer       then "grosse Zahl"
  when /\A\d+\z/     then "Zahl als String"
  when String, Symbol then "Text"
  else "unbekannt"
  end
end

beschreibe(7)      #=> "Zahl zwischen 0 und 9"
beschreibe("42")   #=> "Zahl als String"
beschreibe(:hallo) #=> "Text"

# ---------------------------------------------------------------------------
# 4. Strukturelles Pattern Matching mit case/in (seit Ruby 3.0)
# ---------------------------------------------------------------------------
# Zerlegt Hashes oder Arrays nach ihrer Struktur und bindet Werte direkt an Variablen.

def wo_liegt(punkt)
  case punkt
  in { x: 0, y: 0 }            then "Ursprung"
  in { x: Integer => x, y: 0 } then "auf x-Achse bei #{x}"
  in { x: 0, y: }              then "auf y-Achse bei #{y}"
  in { x:, y: }                then "Punkt (#{x}|#{y})"
  end
end

wo_liegt({ x: 0, y: 0 })  #=> "Ursprung"
wo_liegt({ x: 3, y: 0 })  #=> "auf x-Achse bei 3"
wo_liegt({ x: 1, y: 2 })  #=> "Punkt (1|2)"
