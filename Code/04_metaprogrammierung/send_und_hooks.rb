# Kapitel 3.3 – send und Hooks (inherited, included, method_added)

# ---------------------------------------------------------------------------
# 1. send: Methoden über ihren Namen aufrufen
# ---------------------------------------------------------------------------

3.send(:+, 4) #=> 7
operation = :upcase
"ruby".send(operation) #=> "RUBY"

# send ignoriert sogar private. public_send respektiert die Sichtbarkeit und
# ist darum die sichere Wahl, wenn der Name von aussen kommt.
class Tresor
  def initialize = @geheimnis = 42

  private def oeffnen = "Inhalt: #{@geheimnis}"
end

tresor = Tresor.new
tresor.send(:oeffnen) #=> "Inhalt: 42"
# tresor.public_send(:oeffnen)   # NoMethodError: private method 'oeffnen' called

# Auch Instanzvariablen sind von aussen erreichbar. Kapselung ist in Ruby
# also eine Abmachung und keine fixe Grenze
tresor.instance_variable_get(:@geheimnis) #=> 42

# ---------------------------------------------------------------------------
# 2. Hooks: Ruby meldet Ereignisse
# ---------------------------------------------------------------------------
# Hooks sind normale Methoden, die Ruby automatisch aufruft, wenn etwas mit
# einer Klasse oder einem Modul passiert:
#   inherited(sub)    jemand schreibt `class Sub < DieseKlasse`
#   included(klasse)  jemand schreibt `include DiesesModul`
#   method_added(m)   in der Klasse wird eine Methode definiert

# ---------------------------------------------------------------------------
# 3. inherited: Unterklassen registrieren sich selbst
# ---------------------------------------------------------------------------
# Ein Plugin-System ohne Konfigurationsdatei: Wer von Exporter erbt, ist
# automatisch registriert.

class Exporter
  @alle = []

  def self.inherited(unterklasse)
    super
    @alle << unterklasse
  end

  def self.alle = @alle
end

class CsvExporter < Exporter; end

class JsonExporter < Exporter; end

Exporter.alle #=> [CsvExporter, JsonExporter]

# ---------------------------------------------------------------------------
# 4. included: Instanz- und Klassenmethoden aus einem Modul
# ---------------------------------------------------------------------------
# include liefert nur Instanzmethoden. Soll ein Modul auch Klassenmethoden
# mitbringen (wie hier `pflichtfelder`), erweitert es die Klasse im Hook
# included zusätzlich mit extend. Das ist das Muster hinter
# ActiveSupport::Concern in Rails.

module Pflichtfelder
  def self.included(klasse)
    super
    klasse.extend(KlassenMethoden)
  end

  # diese werden als Klassenmethoden "static" included
  module KlassenMethoden
    def pflichtfelder(*felder) = @pflichtfelder = felder

    def pflicht = @pflichtfelder
  end

  # diese wird als Instanzmethode included
  def fehlend = self.class.pflicht.select { |feld| send(feld).nil? } # send(feld) -> ruf getter von feld auf
end

class Benutzer
  include Pflichtfelder
  attr_accessor :name, :email
  pflichtfelder :name, :email # Klassenmethode aus dem Modul
end

benutzer = Benutzer.new # neuer Benutzer kennt Pflichtfelder noch, da auf Singleton-Klasse (static)
benutzer.name = "Ada"
benutzer.fehlend #=> [:email]

# ---------------------------------------------------------------------------
# 5. method_added: auf neue Methoden reagieren
# ---------------------------------------------------------------------------
# Ruby ruft method_added nach jeder Methodendefinition auf. Hier nutzen wir
# das, um jede neue Methode automatisch mit einer Ausgabe zu umhüllen. Der
# Wrapper liegt in einem vorangestellten Modul (prepend) und ruft mit super
# die Originalmethode auf.

module Protokolliert
  def method_added(name)
    super

    # Beim ersten mal: neues anonymes Modul erzeugen und vor die Klasse hängen.
    # self ist hier die Klasse (Rechner), prepend also = Rechner.prepend(...).
    unless @wrapper
      @wrapper = Module.new
      prepend @wrapper
    end

    # Gleichnamige Methode im Wrapper: Ausgabe, dann mit super Original aufrufen.
    @wrapper.define_method(name) do |*args|
      puts "→ #{name}(#{args.join(", ")})"
      super(*args)
    end
  end
end

class Rechner
  extend Protokolliert

  def plus(a, b) = a + b

  def mal(a, b) = a * b
end

Rechner.new.plus(3, 4) #=> 7    und Ausgabe: → plus(3, 4)
Rechner.new.mal(6, 7) #=> 42   und Ausgabe: → mal(6, 7)
