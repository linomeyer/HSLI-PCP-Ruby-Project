# Führt alle Demo-Skripte nacheinander aus.
#
#   ruby run_all.rb              # alle Kapitel
#   ruby run_all.rb 03           # nur Ordner, die mit "03" beginnen

require "rbconfig"

filter = ARGV.first.to_s
skripte = Dir.glob("[0-9][0-9]_*/*.rb", base: __dir__).sort
skripte.select! { it.start_with?(filter) } unless filter.empty?

fehler = skripte.reject do |skript|
  puts "\n#{"=" * 78}\n  #{skript}\n#{"=" * 78}"
  system(RbConfig.ruby, File.join(__dir__, skript))
end

puts "\n#{skripte.size - fehler.size}/#{skripte.size} Skripte erfolgreich."
fehler.each { puts "  FEHLER: #{it}" }
exit(fehler.empty?)
