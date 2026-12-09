# ---------------------------------------------------------------------------
# Beispiel: Roman.XIV
# ---------------------------------------------------------------------------
class Roman
  WERTE = { "M" => 1000, "D" => 500, "C" => 100, "L" => 50, "X" => 10, "V" => 5, "I" => 1 }
  MUSTER = /\A[MDCLXVI]+\z/

  def self.method_missing(name, *args)
    return super unless name.match?(MUSTER) # keine römische Zahl? normaler NoMethodError
    roman_to_int(name.to_s)
  end

  # Gehört immer dazu: Ohne sie behaupten respond_to? und method(), die
  # Methode gäbe es nicht, obwohl der Aufruf funktioniert.
  def self.respond_to_missing?(name, priv = false) = name.match?(MUSTER) || super

  # Steht ein kleinerer Wert vor einem grösseren, wird er abgezogen:
  # XIV = 10 - 1 + 5 = 14
  def self.roman_to_int(roman)
    werte = roman.chars.map { |c| WERTE[c] }
    werte.each_with_index.sum do |wert, i|
      naechster = werte[i + 1]
      naechster && naechster > wert ? -wert : wert
    end
  end
end

puts Roman.XIV #=> 14
puts Roman.MCMXCV #=> 1995
puts Roman.respond_to?(:XLII) #=> true     dank respond_to_missing
Roman.hallo # NoMethodError, weil method_missing super aufruft

