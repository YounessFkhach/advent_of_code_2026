# frozen_string_literal: true

module Day1
  class Part1 < ::DayChallenge
    def run
      counts = {}

      for_each do |line|
        line_int = line.to_i
        counts[line_int] = (counts[line_int] || 0) + 1
      end

      counts.to_a
            .sort_by { |item| -item[1] }[0..2]
            .reduce(1) { |acc, item| acc * item[0] }
    end
  end
end
