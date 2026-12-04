# frozen_string_literal: true

module Day4
  class Part1 < ::DayChallenge
    def run
      sum = 0

      for_each do |line|
        @line = line
        # charachters available in the line
        @dictionary = line.chars.uniq.reject { _1 == '?' }

        sum += if @dictionary.size <= 1
                 # the answer is one, if we have only one character repeating
                 1
               else
                 process_line
               end
      end

      sum
    end

    def process_line
      stamps = []
      winner = nil

      @line.chars.each do |char|
        # puts "Stamps Before: #{stamps.map { _1.join('') }}"
        stamps = process_char(stamps, char)
        # puts "Stamps After: #{stamps.map { _1.join('') }}"

        winner = stamps.filter { |s| full_stamp?(s) }.min_by(&:size)
        # puts "test: #{winner}"

        break if winner
      end

      winner.size
    end

    def process_char(stamps, char)
      return expand_stamp([], char) if stamps.empty?

      new_stamps = []
      stamps.each do |stamp|
        new_stamps.concat(expand_stamp(stamp, char))
      end

      new_stamps
    end

    def expand_stamp(stamp, char)
      children_stamps = []

      # if the char is ?, we branch out to every possible state using the dictionary
      if char == '?'
        @dictionary.each do |char|
          children_stamps << stamp + [char]
        end
      elsif can_stamp?([stamp] + [char])
        # we expand our stamp with the current char
        children_stamps << stamp + [char]
      end

      children_stamps
    end

    def can_stamp?(_stamp)
      @line.chars.each_with_index.all? { @line[_2] = _1 }
    end

    def full_stamp?(stamp)
      stamp_size = stamp.size
      !stamp.include?('?') && @line.chars.each_with_index.all? do |char, index|
        char == '?' || char == stamp[index.modulo(stamp_size)]
      end
    end
  end
end
