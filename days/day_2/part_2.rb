# frozen_string_literal: true

module Day2
  class Part2 < ::DayChallenge
    def run
      for_each do |line|
        distance = Robot2.new(line).run

        puts "Traveled a distance of: #{distance.to_s.bold}"
      end

      nil
    end
  end

  class Robot2
    attr_accessor :program, :distance, :size, :stamp

    PATTERN = 'roygbv'

    def initialize(program)
      @program = program
      @distance = 0
      @size = PATTERN.size

      # used to find the next characther to move to.
      # no matter the current position the next
      # charachter will be in the window of 2 patterns.
      @stamp = (PATTERN * 2).chars
    end

    def run
      # we only need to sort the program once at the beginning.
      # kind of surprised that it was this easy
      sort_program

      program.each_char { move_to_next(_1) }

      distance
    end

    def sort_program
      @program = program.chars.sort_by { -next_loop.index(_1) }.join('')
    end

    def move_to_next(char)
      @distance += steps_to_next(char)
    end

    def steps_to_next(char)
      next_loop.index(char) + 1
    end

    def next_loop
      starting = distance.remainder(size) + 1
      ending   = starting + size

      stamp[starting...ending]
    end
  end
end
