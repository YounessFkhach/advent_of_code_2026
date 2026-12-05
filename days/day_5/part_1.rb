# frozen_string_literal: true

module Day5
  class Part1 < ::DayChallenge
    def run
      patterns = []
      for_each do |line|
        patterns = line.scan(%r{\[(oct|bksp|[*/]?\d+|\d+->\d+)\]})
      end

      operations = patterns.map { pattern_to_operation(_1[0]) }

      solve(operations)
    end

    def solve(operations)
      # The easy, braindead solution, is just to brutforce it with 3 nested loops
      # since we are limited to  only 3 button pressed (foreshadowing for part 2)

      # each number we can generate, we push it to the numbers array
      # at the end we will dedup
      numbers = []

      operations.each do |a|
        operations.each do |b|
          operations.each do |c|
            numbers << Calculator.new.apply(a).apply(b).apply(c).value
          end
        end
      end

      numbers.uniq.sum
    end

    # turn a patern "1->9" to { operation: :gsub, params: ["1", "9"]}
    #                 "*2" to { operation: :mult, params: [2]}
    def pattern_to_operation(pattern)
      case pattern
      in /^(\d+)$/
        number = Regexp.last_match.captures.first
        { operation: :input, params: [number.to_i] }
      in /^\*(\d+)$/
        number = Regexp.last_match.captures.first
        { operation: :mult, params: [number.to_i] }
      in %r{^/(\d+)$}
        number = Regexp.last_match.captures.first
        { operation: :div, params: [number.to_i] }
      in /^(\d+)->(\d+)$/
        source, target = Regexp.last_match.captures
        { operation: :gsub, params: [source, target] }
      in 'oct'
        { operation: :octa, params: [] }
      in 'bksp'
        { operation: :bksp, params: [] }
      end
    end
  end

  class Calculator
    attr_reader :value

    def initialize
      @value = 0
    end

    def apply(operation)
      @value = public_send(operation[:operation], @value, *operation[:params])

      self
    end

    def input(value, new)
      if value.zero?
        new
      else
        value * 10 + new
      end
    end

    def mult(value, new)
      value * new
    end

    def div(value, new)
      (value / new).floor
    end

    def octa(value)
      value.to_s(8).to_i
    end

    def gsub(value, old, new)
      value.to_s.gsub(old, new).to_i
    end

    def bksp(value)
      value.to_s[0..-2].to_i
    end
  end
end
