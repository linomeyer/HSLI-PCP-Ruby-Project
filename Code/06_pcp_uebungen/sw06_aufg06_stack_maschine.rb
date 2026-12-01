# PCP-Übung Clojure Woche 2 (SW06), Aufgabe 6: Stack-Maschine & interne DSL
#
# Aufgabenstellung (ursprünglich Clojure):
#   Befehle: LOAD x, ADD, MUL, SUB, DIV (ganzzahlige Division)
#   - `run_command(stack, befehl)` → liefert neuen Stack (Top ist Index 0)
#   - `run_program(befehle)`       → führt Befehlsfolge aus, gibt oberstes Element zurück
#   - Ausdrücke: (2 + 3) * 4 = 20, (4 + 5) * (2 + 3) = 45, 5 * (6 / (7 - 4)) = 10
#
# Gezeigte Ruby-Konzepte:
#   - Metaprogrammierung:
#     1. `define_method` erzeugt die binären Operatoren ADD/SUB/MUL/DIV dynamisch
#     2. `send` führt den passenden Ruby-Operator (`:+`, `:-`, `:*`, `:/`) direkt auf den Zahlen aus
#     3. Interne DSL mit `instance_eval`: Stack-Programme als natürlicher Ruby-Block
#
# Ausführen: ruby 07_pcp_uebungen/sw06_aufg06_stack_maschine.rb

class StackMaschine
  OPERATOREN = {
    "ADD" => :+,
    "SUB" => :-,
    "MUL" => :*,
    "DIV" => :/
  }.freeze

  # Metaprogrammierung 1 & 2:
  # Für jeden Operator aus `OPERATOREN` wird dynamisch eine Methode `exec_ADD`, `exec_SUB`, ...
  # erzeugt, die mit `send` den entsprechenden Ruby-Methodenaufruf auf den Operanden ausführt.
  OPERATOREN.each do |befehl, ruby_op|
    define_singleton_method(:"exec_#{befehl}") do |stack|
      rechts, links, *rest = stack
      raise "Stack-Underflow bei #{befehl}" if links.nil?

      [links.send(ruby_op, rechts), *rest]
    end
  end

  def self.exec_LOAD(stack, wert)
    [wert, *stack]
  end

  # Entspricht `(run-command stack command)` aus Aufgabe 6c/e
  def self.run_command(stack, command)
    case command.strip
    when /\ALOAD\s+(-?\d+)\z/
      exec_LOAD(stack, Regexp.last_match(1).to_i)
    when /\A(ADD|SUB|MUL|DIV)\z/
      public_send(:"exec_#{Regexp.last_match(1)}", stack)
    else
      raise ArgumentError, "Unbekannter Befehl: #{command.inspect}"
    end
  end

  # Entspricht `(run-program commands)` aus Aufgabe 6d
  def self.run_program(commands)
    final_stack = commands.reduce([]) { |stack, cmd| run_command(stack, cmd) }
    final_stack.first
  end

  # Metaprogrammierung 3: Interne DSL mit `instance_eval` + `define_method`
  class DslKontext
    def initialize
      @stack = []
    end

    def load(wert)
      @stack = StackMaschine.exec_LOAD(@stack, wert)
    end

    OPERATOREN.each_key do |befehl|
      define_method(befehl.downcase) do
        @stack = StackMaschine.public_send(:"exec_#{befehl}", @stack)
      end
    end

    def ergebnis = @stack.first
  end

  def self.dsl(&block)
    kontext = DslKontext.new
    kontext.instance_eval(&block)
    kontext.ergebnis
  end
end

if __FILE__ == $PROGRAM_NAME
  puts "== 1. Einzelne Befehle (run_command) =="
  p StackMaschine.run_command([], "LOAD 1")             #=> [1]
  p StackMaschine.run_command([1, 2], "LOAD 3")         #=> [3, 1, 2]
  p StackMaschine.run_command([1, 2, 9, 9, 9], "ADD")   #=> [3, 9, 9, 9]
  p StackMaschine.run_command([2, 3, 9, 9, 9], "MUL")   #=> [6, 9, 9, 9]
  p StackMaschine.run_command([4, 7, 9, 9, 9], "SUB")   #=> [3, 9, 9, 9]

  puts "\n== 2. Programme ausführen (run_program) =="
  prog1 = ["LOAD 2", "LOAD 3", "ADD", "LOAD 4", "MUL"]
  prog2 = ["LOAD 4", "LOAD 5", "ADD", "LOAD 2", "LOAD 3", "ADD", "MUL"]
  prog3 = ["LOAD 5", "LOAD 6", "LOAD 7", "LOAD 4", "SUB", "DIV", "MUL"]

  puts "(2 + 3) * 4       = #{StackMaschine.run_program(prog1)}"   #=> 20
  puts "(4 + 5) * (2 + 3) = #{StackMaschine.run_program(prog2)}"   #=> 45
  puts "5 * (6 / (7 - 4)) = #{StackMaschine.run_program(prog3)}"   #=> 10

  puts "\n== 3. Dasselbe als interne Ruby-DSL (instance_eval + define_method) =="
  ergebnis = StackMaschine.dsl do
    load 5
    load 6
    load 7
    load 4
    sub
    div
    mul
  end
  puts "DSL-Ergebnis für 5 * (6 / (7 - 4)) = #{ergebnis}"
end
