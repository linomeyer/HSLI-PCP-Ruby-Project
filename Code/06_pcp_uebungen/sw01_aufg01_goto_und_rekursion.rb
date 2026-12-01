# PCP-Übung Woche 1 (SW01), Aufgabe 1: Imperative, strukturierte & prozedurale Programmierung
#
# Aufgabenstellung (ursprünglich C):
#   a) printNumbersGoto(n)                     – mit Sprunganweisung (goto), ohne Schleife/Rekursion
#   b) printNumbersFor(n)                      – mit for-Schleife, ohne goto/Rekursion
#   c) printNumbersRecursiveFunction(n)        – rekursiv 0..n
#   d) printReverseNumbersRecursiveFunction(n) – rekursiv n..0
#
# Gezeigte Ruby-Konzepte:
#   - Continuations (`callcc`): Ruby kennt kein `goto`, man kann es mit `callcc` aber nachbauen
#   - Kontrollstrukturen (`for` vs. idiomatisches `(0..n).each`)
#   - Rekursion und `print` vs. `puts`
#
# Ausführen: ruby 07_pcp_uebungen/sw01_aufg01_goto_und_rekursion.rb

require "continuation"

# a) Imperativ mit `goto` (simuliert über eine Continuation!)
#    `callcc` speichert die aktuelle Ausführungsstelle (inkl. Call-Stack) in `sprungmarke`.
#    Der Aufruf `sprungmarke.call(sprungmarke)` springt wie ein `goto` genau dorthin zurück.
def print_numbers_goto(n)
  i = 0
  sprungmarke = callcc { |c| c }
  return if i > n

  print "#{i} "
  i += 1
  sprungmarke.call(sprungmarke)
end

# b) Strukturiert mit `for` (und darunter die idiomatische Ruby-Variante mit Range + Block)
def print_numbers_for(n)
  for i in 0..n
    print "#{i} "
  end
end

def print_numbers_idiomatisch(n)
  (0..n).each { |i| print "#{i} " }
end

# c) Prozedural-rekursiv: 0..n (Rekursion steigt zuerst ab, gibt beim Rückkehrpfad aus)
def print_numbers_recursive(n)
  return if n < 0

  print_numbers_recursive(n - 1)
  print "#{n} "
end

# d) Prozedural-rekursiv rückwärts: n..0 (gibt vor dem rekursiven Abstieg aus)
def print_reverse_numbers_recursive(n)
  return if n < 0

  print "#{n} "
  print_reverse_numbers_recursive(n - 1)
end

if __FILE__ == $PROGRAM_NAME
  puts "== SW01 Aufgabe 1: Iteration über 0..7 (inkl. goto via callcc) =="

  print_numbers_goto(7)
  puts "= printNumbersGoto(7)"

  print_numbers_for(7)
  puts "= printNumbersFor(7)"

  print_numbers_idiomatisch(7)
  puts "= printNumbersIdiomatisch(7)"

  print_numbers_recursive(7)
  puts "= printNumbersRecursiveFunction(7)"

  print_reverse_numbers_recursive(7)
  puts "= printReverseNumbersRecursiveFunction(7)"
end
