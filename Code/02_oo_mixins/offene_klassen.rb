# Kapitel 3.1 – Offene Klassen (Monkey Patching) und Refinements

# ---------------------------------------------------------------------------
# 1. Monkey Patching: eingebaute Klassen erweitern
# ---------------------------------------------------------------------------
# `class Integer` erstellt keine neue Klasse, sondern öffnet die bestehende
# wieder. Was man hinzufügt, gilt ab sofort für ALLE Integer.
# So funktioniert z.B. `5.minutes.ago` in Ruby on Rails.

class Integer
  def minuten = self * 60
end

5.minuten #=> 300

# Das wirkt sogar auf Objekte, die schon vorher existierten:
class Hund; end

hund = Hund.new
hund.respond_to?(:bellen) #=> false

class Hund
  def bellen = "Wuff"
end

hund.bellen #=> "Wuff"

# ---------------------------------------------------------------------------
# 2. Die Gefahr: Änderungen sind global
# ---------------------------------------------------------------------------
# Man kann auch bestehende Methoden ersetzen. Das betrifft dann jeden String
# im ganzen Programm, auch in fremden Bibliotheken, die sich auf das
# normale Verhalten verlassen.

class String
  alias_method :original_laenge, :length # Original unter neuem Namen speichern
  def length = original_laenge * 2
end

"abc".length #=> 6    jeder String im Programm ist betroffen

class String # wieder reparieren
  alias_method :length, :original_laenge
  remove_method :original_laenge
end

"abc".length #=> 3

# ---------------------------------------------------------------------------
# 3. Refinements: Änderungen nur in einem Gültigkeitsbereich
# ---------------------------------------------------------------------------
# refine beschreibt eine Änderung, die erst mit `using` aktiv wird, und zwar
# nur im Modul bzw. in der Datei, wo using steht. Andere Teile des
# Programms (und fremde Bibliotheken) sehen die Änderung nicht.

module Zeiteinheiten
  refine Integer do
    def stunden = self * 3600
  end
end

module OhneRefinement
  def self.test
    5.stunden
  rescue NoMethodError
    "NoMethodError"
  end
end

module MitRefinement
  using Zeiteinheiten # nur innerhalb dieses Moduls aktiv
  def self.test = 5.stunden
end

OhneRefinement.test #=> "NoMethodError"
MitRefinement.test #=> 18000
