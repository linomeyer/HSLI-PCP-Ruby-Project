# Kapitel 3.3 – send: Methoden zur Laufzeit über ihren Namen aufrufen

# ---------------------------------------------------------------------------
# 1. Dynamischer Methodenaufruf mit send
# ---------------------------------------------------------------------------
3.send(:+, 4)          #=> 7
operation = :upcase
"ruby".send(operation) #=> "RUBY"

# ---------------------------------------------------------------------------
# 2. send vs. public_send
# ---------------------------------------------------------------------------
# `send` umgeht sogar `private`. Kommt der Methodenname von aussen (z.B. aus
# Benutzereingaben), nutzt man `public_send`, das Sichtbarkeiten respektiert.

class Tresor
  def initialize = @geheimnis = 42
  private def oeffnen = "Inhalt: #{@geheimnis}"
end

tresor = Tresor.new
tresor.send(:oeffnen) #=> "Inhalt: 42"
# tresor.public_send(:oeffnen) # NoMethodError: private method 'oeffnen' called

# ---------------------------------------------------------------------------
# 3. Hooks: automatisch auf Ereignisse im Klassenmodell reagieren
# ---------------------------------------------------------------------------
# Ruby ruft `inherited` automatisch auf, sobald eine neue Unterklasse entsteht.

class Exporter
  @alle = []
  def self.inherited(unterklasse) = @alle << unterklasse
  def self.alle = @alle
end

class CsvExporter < Exporter; end
class PdfExporter < Exporter; end

Exporter.alle #=> [CsvExporter, PdfExporter]
