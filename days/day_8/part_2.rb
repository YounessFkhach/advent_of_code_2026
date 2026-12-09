# frozen_string_literal: true

module Day8
  class Part2 < ::DayChallenge
    SHIFT = 100_000_000_000_000
    def run
      seed = nil
      start = nil
      length = nil

      for_each do |line|
        case line
        in /Seed: ([a-z]+)/
          seed =  Regexp.last_match.captures.first
        in /Password start: (\d+)/
          start = Regexp.last_match.captures.first.to_i + SHIFT
        in /Password length: (\d+)/
          length = Regexp.last_match.captures.first.to_i
        end
      end

      result = []
      (1..length).each do |position|
        result << Generator2.new(seed).back_track(start + position - 1 - seed.size)
      end

      result.join('')
    end
  end

  # the problem is in the shape of
  # given our big number is x = 1_000_000_000_000
  # and n is our step
  # we have: seed_size + 1 + 2 + 3 +..... + n >~ x + start
  # we know that x = (n * (n+1))/2 if x = 1 + 2 + 3 + 4 .... + n
  # we tru to find n  that will take us there without going step by step

  class Generator2
    def initialize(seed)
      @seed = seed
    end

    def generate(size, step = 0)
      @text += @text[step..(step + step)].reverse
      puts "Step #{step} | #{@text}"

      generate(size, step + 1) unless @text.size >= size

      @text
    end

    def back_track(position)
      # if we are in the negative, that means we finised our 1+2+3...+n, and all is left is to ready the original seed
      return @seed[position + @seed.size - 1] if position < 0

      step = steps_to_reach(position)
      step_start = ((step - 1) * step) / 2 + 1
      index_in_step = position - step_start
      reverse_index_in_step = step - 1 - index_in_step

      back_track(step - @seed.size + reverse_index_in_step)
    end

    def steps_to_reach(size)
      # we know that x = (n * (n+1))/2 if x = 1 + 2 + 3 + 4 .... + n
      # that means x > n^2/2
      # meaning n > sqrt(2x)
      # so we start from the first integer > than sqr(2x)
      n = Math.sqrt(2 * size).floor

      n += 1 while (n * (n + 1)) / 2 < size
      n
    end
  end
end
