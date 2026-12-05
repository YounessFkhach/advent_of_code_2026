# frozen_string_literal: true

module Day5
  class Part2 < ::DayChallenge
    def run
      patterns = []
      for_each do |line|
        patterns = line.scan(%r{\[(oct|bksp|[*/]?\d+|\d+->\d+)\]})
      end

      operations = patterns.map { pattern_to_operation(_1[0]) }

      # Now that we are not limited by the number of buttons
      # we need to find other limits, that will reduce the amount of loops and recursions
      # limits:
      # :input cannot be applied if the value is 4 digits
      # :mult(x) cannot be applied if value > 10_000/x
      # :octa cannot be applied if value > 4096 -1 (4069 is 10_000 in base 8)

      # now this makes me think that the possible operations are really related to the current value.
      # thus we need to take the operations inside the calculator

      # now since both operations and values are inside the caculatre
      # we can also detect when we already found a possible number
      # if a number is already explored (already in the list). we stop exploring it further

      calculator = Calculator2.new(operations)
      calculator.explore
      calculator.numbers.sum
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

  class Calculator2
    attr_reader :value, :numbers

    def initialize(operations)
      @operations = operations
      @value = 0
      @numbers = [0]
    end

    def explore
      index = 0

      while index < @numbers.size
        number = @numbers[index]

        # for each number, we find the possible operations that we can do on it
        # we apply each, and we end up with a new number for each one
        # if the numebr is good (4digits or less) and not already in the list of numbers, we add it to the list
        # we are done, if we catch up to the size of the list (meaning nothing else was added)
        possible_operations(number).each do |operation|
          new_number = apply_to(number, operation)

          @numbers << new_number if new_number < 10_000 && !@numbers.include?(new_number)
        end

        index += 1
      end
    end

    def apply(operation)
      @value = apply_to(@value, operation)

      self
    end

    def apply_to(number, operation)
      public_send(operation[:operation], number, *operation[:params])
    end

    # :input cannot be applied if the value is 4 digits
    # :mult(x) cannot be applied if value > 10_000/x
    # :octa cannot be applied if value > 4096 -1 (4069 is 10_000 in base 8)
    def possible_operations(number)
      # first we select the ones that are fixed
      possible_types = %i[bksp gsub div] # always possible
      possible_types << :input if number < 1_000 # we can only append if we are 3 digits or less
      possible_types << :octa if number < 4096 # possible depenindg on nmber only

      @operations.select do |op|
        possible_types.include?(op[:operation]) ||
          (op[:operation] == :mult && number <= 10_000 / op[:params][0]) # mult depends on number and param/x
      end
    end

    def possible_multiplications_
      @operations.select { _1[:operation] == :mult }.map { _1[:params][0] }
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
