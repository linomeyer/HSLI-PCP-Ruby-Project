# PCP-Übung Clojure Woche 3 (SW07), Aufgabe 7: Globales Telefonverzeichnis
#
# Aufgabenstellung (ursprünglich Clojure mit `atom`):
#   a) Warum widerspricht diese Interaktion dem rein funktionalen Prinzip?
#      → Sie mutiert globalen, geteilten Zustand (Seiteneffekte statt referentieller Transparenz).
#   b) `look_at(dir, name)`      → sucht Telefonnummer oder liefert `nil`
#   c) `add_entry(dir, name, nr)` → fügt neuen Eintrag hinzu
#
# Gezeigte Ruby-Konzepte:
#   - Sigils: Globale Variable `$phone_dir` (mit `$`-Präfix)
#   - Suffix-Konvention (`add_entry!` für Mutation vs. unveränderliches `freeze`-Beispiel)
#   - Symbole als Hash-Keys (`{ name: "Anna", phone: 1234 }`)
#
# Ausführen: ruby 06_pcp_uebungen/sw07_aufg07_telefonverzeichnis.rb

# Globales Verzeichnis mit `$`-Sigil (wie `my-phone-dir` in Clojure)
$phone_dir = [
  { name: "Anna", phone: 1234 },
  { name: "Ben",  phone: 5678 }
]

# b) Suche anhand des Vornamens (ohne Seiteneffekt)
def look_at(dir, name)
  eintrag = dir.find { |person| person[:name] == name }
  eintrag&.fetch(:phone)
end

# c) Mutierendes Hinzufügen (`!` signalisiert Zustandsänderung)
def add_entry!(dir, name, phone)
  dir << { name: name, phone: phone }
  nil
end

# Zum Kontrast (Teilaufgabe a): Funktionale Variante ohne Mutation eines geteilten Zustands
def add_entry_funktional(dir, name, phone)
  dir + [{ name: name, phone: phone }]
end

if __FILE__ == $PROGRAM_NAME
  puts "== 1. Interaktion gemäss SW07 Aufgabe 7 mit globalem Sigil $phone_dir =="
  puts "look_at($phone_dir, 'Anna')          #=> #{look_at($phone_dir, 'Anna').inspect}"
  puts "look_at($phone_dir, 'Ben')           #=> #{look_at($phone_dir, 'Ben').inspect}"
  puts "look_at($phone_dir, 'Alex')          #=> #{look_at($phone_dir, 'Alex').inspect}"
  puts "add_entry!($phone_dir, 'Alex', 2468) #=> #{add_entry!($phone_dir, 'Alex', 2468).inspect}"
  puts "look_at($phone_dir, 'Alex')          #=> #{look_at($phone_dir, 'Alex').inspect}"

  puts "\n== 2. Funktional vs. Mutierend (zu Teilaufgabe a) =="
  unveraenderlich = $phone_dir.freeze
  neues_dir = add_entry_funktional(unveraenderlich, "Clara", 9999)
  puts "Original bleibt unverändert (#{unveraenderlich.size} Einträge), neues Verzeichnis hat #{neues_dir.size} Einträge."

  begin
    add_entry!(unveraenderlich, "Clara", 9999)
  rescue FrozenError => e
    puts "Mutieren eines eingefrorenen Arrays -> FrozenError: #{e.message}"
  end
end
