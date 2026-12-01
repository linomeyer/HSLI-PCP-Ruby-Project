# PCP-Übung Woche 1 (SW01), Aufgabe 3: ADT Stack als verkettete Liste
#
# Aufgabenstellung (ursprünglich Java):
#   - Klasse `Element` mit `value` und Referenz `next` auf den Nachfolger
#   - Klasse `Stack` mit `push`, `top`, `pop`, `print`, `isEmpty`, `size`
#   - Teilaufgabe b): Sinn einer `clear`-Operation diskutieren & umsetzen
#
# Gezeigte Ruby-Konzepte:
#   - Objektorientierung: Vererbung (`LinkedStack < AbstractStack`)
#   - Mixins (`include Enumerable`, `include Comparable`) → >50 Collection-Methoden gratis
#   - Meta-Klassen (Singleton-Klasse an genau einer Stack-Instanz: `class << debug_stack`)
#   - Sigils (`@` Instanzvariable, `@@` Klassenvariable) & Suffixe (`?`, `!`, `<<`)
#
# Ausführen: ruby 07_pcp_uebungen/sw01_aufg03_adt_stack.rb

# Knoten der verketteten Liste
class Element
  attr_reader :value
  attr_accessor :next

  def initialize(value, nxt = nil)
    @value = value      # @ → Instanzvariable (privat, Zugriff nur via Methoden)
    @next  = nxt
  end

  def to_s = @value.to_s
end

# Abstrakte Basisklasse zur Demonstration von Vererbung & Mixins
class AbstractStack
  include Enumerable    # verlangt nur `each` → liefert map, select, sum, to_a, ...
  include Comparable    # verlangt nur `<=>`  → liefert <, <=, ==, >, >=, between?

  @@total_stacks_created = 0   # @@ → Klassenvariable (über alle Subklassen geteilt)

  def initialize
    @@total_stacks_created += 1
  end

  def self.total_created = @@total_stacks_created

  # Gemeinsame Template-Methoden für alle Subklassen
  # `count` kommt direkt vom Mixin `Enumerable` → kein redundantes `@size`-Attribut nötig!
  def size = count
  def empty? = size.zero?
  def is_empty? = empty?

  def <=>(other)
    return nil unless other.is_a?(AbstractStack)
    size <=> other.size
  end

  # Operator-Überladung: `stack << 42` als idiomatisches Alias für `push`, erlaubt Chaining
  def <<(value)
    push(value)
    self
  end

  def print_stack
    if empty?
      puts "print - Stack is empty"
    else
      puts "print - Stack contains: #{map(&:value).join(', ')}, top Element = #{top.value}"
    end
  end
end

# Verkettete Implementierung gemäss SW01 Aufgabe 3
class LinkedStack < AbstractStack
  def initialize
    super
    @top_element = nil
  end

  # O(1)-Check direkt auf der Referenz (überschreibt `AbstractStack#empty?`)
  def empty? = @top_element.nil?

  def push(element)
    node = element.is_a?(Element) ? element : Element.new(element)
    node.next = @top_element
    @top_element = node
    self
  end

  def top
    if empty?
      puts "ERROR - top: stack empty!"
      return nil
    end
    @top_element
  end

  def pop
    return false if empty?

    @top_element = @top_element.next
    true
  end

  # Teilaufgabe 3b: `clear!` macht dank Garbage Collector Sinn – ein einziger Schritt genügt.
  # (`!` kennzeichnet nach Ruby-Konvention eine mutierende/«gefährliche» Methode.)
  def clear!
    @top_element = nil
    self
  end

  # Einzige Methode, die das Mixin `Enumerable` (inkl. `count` für `size`) benötigt:
  def each
    return to_enum(:each) unless block_given?

    aktuell = @top_element
    while aktuell
      yield aktuell
      aktuell = aktuell.next
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  puts "== 1. Testsequenz gemäss SW01 Aufgabe 3 =="
  my_stack = LinkedStack.new
  puts "my_stack.size    = #{my_stack.size}"
  puts "my_stack.empty?  = #{my_stack.empty?}"
  my_stack.print_stack
  my_stack.top

  my_stack.push(Element.new(42))
  my_stack.push(Element.new(77))
  my_stack.push(Element.new(1))
  puts "my_stack.size    = #{my_stack.size}"
  puts "my_stack.empty?  = #{my_stack.empty?}"
  my_stack.print_stack

  my_stack.push(Element.new(33))
  my_stack.pop
  my_stack.push(Element.new(33))
  my_stack.print_stack
  puts "top Element is #{my_stack.top.value}"

  puts "\n== 2. Ruby-Bonus: Mixins (Enumerable & Comparable) =="
  werte = my_stack.map(&:value)
  puts "map(&:value)         #=> #{werte.inspect}"
  puts "select { it.value > 30 } #=> #{my_stack.select { it.value > 30 }.map(&:value).inspect}"
  puts "sum(&:value)         #=> #{my_stack.sum(&:value)}"

  kleiner_stack = LinkedStack.new << 10 << 20   # Chaining via `<<`
  puts "my_stack > kleiner_stack #=> #{my_stack > kleiner_stack} (über Comparable)"

  puts "\n== 3. Meta-Klasse (Singleton-Klasse einer einzelnen Instanz) =="
  # Nur `kleiner_stack` erhält eine zusätzliche Methode – alle anderen Stacks bleiben unberührt.
  class << kleiner_stack
    def debug_info
      "Singleton-Debug: #{size} Elemente (#{map(&:value).join(' -> ')})"
    end
  end
  puts kleiner_stack.debug_info
  puts "my_stack.respond_to?(:debug_info) #=> #{my_stack.respond_to?(:debug_info)}"
  puts "Ancestors von LinkedStack: #{LinkedStack.ancestors.take(5).inspect}"

  puts "\n== 4. Klassenvariable @@ & clear! =="
  puts "Erzeugte Stacks gesamt (@@total_stacks_created): #{AbstractStack.total_created}"
  kleiner_stack.clear!
  print "Nach clear!: "
  kleiner_stack.print_stack
end
