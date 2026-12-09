# frozen_string_literal: true

module Day8
  class Part1 < ::DayChallenge
    def run
      seed = nil
      start = nil
      length = nil

      for_each do |line|
        case line
        in /Seed: ([a-z0-9]+)/
          seed =  Regexp.last_match.captures.first
        in /Password start: (\d+)/
          start = Regexp.last_match.captures.first.to_i - 1
        in /Password length: (\d+)/
          length = Regexp.last_match.captures.first.to_i
        end
      end

      puts [seed, start, length]

      Generator.new(seed).generate(start + length)[start..(start + length - 1)]
    end
  end

  class Generator
    def initialize(seed)
      @text = seed
    end

    def generate(size, step = 0)
      adding = @text[step..(step + step)].reverse
      puts "Step #{step + 1} | pos #{@text.size} | adding #{adding.length}"
      @text[step..(step + step)].reverse
      @text += @text[step..(step + step)].reverse

      generate(size, step + 1) unless @text.size >= size

      @text
    end
  end
end
