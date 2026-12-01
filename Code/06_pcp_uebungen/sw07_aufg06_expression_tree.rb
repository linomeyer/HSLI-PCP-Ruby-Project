# PCP-Übung Clojure Woche 3 (SW07), Aufgabe 6: Expression Trees & Compiler auf Stack-Maschine
#
# Aufgabenstellung (ursprünglich Clojure):
#   - Repräsentation mathematischer Ausdrücke als Baum mit `Op(op, left, right)` und `Val(value)`
#   - b) Baum für `2 * (4 - 2) + (6 / 3)` manuell konstruieren
#   - d) `eval_expr(tree)` wertet den Baum rekursiv aus
#   - e) `compile_expr(tree)` übersetzt den Baum in Befehle für die Stack-Maschine (SW06, Aufg. 6)
#
# Gezeigte Ruby-Konzepte:
#   - Unveränderliche Value-Objekte (`Data.define` als Ruby-Gegenstück zu Clojures `defrecord`)
#   - Pattern Matching (`case ... in`) zur Dekonstruktion des AST
#   - Metaprogrammierung (`send`) zum Ausführen der binären Operation
#
# Ausführen: ruby 07_pcp_uebungen/sw07_aufg06_expression_tree.rb

require_relative "sw06_aufg06_stack_maschine"

# `Data.define` liefert unveränderliche Datenobjekte inkl. `==`, `deconstruct` und `deconstruct_keys`
Op  = Data.define(:op, :left, :right)
Val = Data.define(:value)

OP_ZU_BEFEHL = { :+ => "ADD", :- => "SUB", :* => "MUL", :/ => "DIV" }.freeze

# d) Rekursive Auswertung über Ruby Pattern Matching + `send`
def eval_expr(expr)
  case expr
  in Val(value:)
    value
  in Op(op:, left:, right:)
    eval_expr(left).send(op, eval_expr(right))
  end
end

# e) Compiler von Expression-Tree → Stack-Maschinen-Befehle (Post-Order-Traversierung)
def compile_expr(expr)
  case expr
  in Val(value:)
    ["LOAD #{value}"]
  in Op(op:, left:, right:)
    compile_expr(left) + compile_expr(right) + [OP_ZU_BEFEHL.fetch(op)]
  end
end

if __FILE__ == $PROGRAM_NAME
  # Beispiel aus der Angabe: (2 + 3) * 4
  expr_bsp = Op.new(:*, Op.new(:+, Val.new(2), Val.new(3)), Val.new(4))

  # Teilaufgabe b): 2 * (4 - 2) + (6 / 3)
  expr_b = Op.new(
    :+,
    Op.new(:*, Val.new(2), Op.new(:-, Val.new(4), Val.new(2))),
    Op.new(:/, Val.new(6), Val.new(3))
  )

  puts "== SW07 Aufgabe 6: AST-Auswertung & Kompilierung auf SW06-Stack-Maschine =="
  [
    ["(2 + 3) * 4", expr_bsp],
    ["2 * (4 - 2) + (6 / 3)", expr_b]
  ].each do |beschreibung, baum|
    direkt = eval_expr(baum)
    befehle = compile_expr(baum)
    vm_wert = StackMaschine.run_program(befehle)

    puts "\nAusdruck: #{beschreibung}"
    puts "  eval_expr    => #{direkt}"
    puts "  kompiliert   => #{befehle.inspect}"
    puts "  StackMaschine=> #{vm_wert} (identisch: #{direkt == vm_wert})"
  end
end
