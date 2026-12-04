# frozen_string_literal: true

module Day4
  class Part2 < ::DayChallenge
    def run
      @line = ''

      for_each do |chunk|
        @line += chunk
      end

      if mapping.keys.size <= 1
        # the answer is one, if we have only one character repeating
        1
      else
        process
      end
    end

    def process
      winner = nil

      # the stamp cannot be smaller than the size of all the charachters we have
      # so we start from taht, until we hit the line size
      # we use that numebr to create a stamp/chunk on that size
      (mapping.keys.size..@line.size).each do |size|
        # we create a relative mapping based on the size of our chunk
        # { "r": [0, 2], b: [3] ..}
        relative_mapping = mapping.map do |char, positions|
          [char, positions.map { |pos| pos.modulo(size) }]
        end.to_h

        # We get a match if we split the line into chunks of {size}
        # and we have:
        # - all the characters positione still ligne up with the chunking
        #   example:
        #   `rrgbrrgbr` mapping                    => { r: [0, 1, 4, 5], g: [2, 6], b: [7]}
        #   `rrgbrrgbr` relative mapping of mod(3) => { r: [0, 1, 1, 2], g: [2, 0], b: [1]} => multiple conflicts on positions 0, 1, 2
        #   `rrgbrrgbr` relative mapping of mod(4) => { r: [0, 1, 0, 1], g: [2, 2], b: [3]} => no conflict => success
        match = relative_mapping.all? do |char, relative_positions|
          relative_positions.all? do |relative_position|
            char_can_be_stampped?(char, relative_position) &&
              char_can_be_stampped_alone?(char, relative_mapping)
          end
        end

        if match
          winner = size
          break
        end
      end

      winner
    end

    # the stamp respects this char position, either via:
    # - char exists in correct position
    # - we have a ? in the position that the char can be placed on
    def char_can_be_stampped?(char, relative_position)
      [char, '?'].include?(@line[relative_position])
    end

    def char_can_be_stampped_alone?(char, relative_mapping)
      # no other char has the same relative position on the stamp
      # meaning this char only can be placed there
      relative_mapping.all? do |other_char, other_positions|
        char == other_char || !relative_mapping[char].intersect?(other_positions)
      end
    end

    # create a mapping of each character, with it's positions
    # { "r": [0, 2], b: [3] ..}
    def mapping
      @mapping ||= @line.chars.each_with_index.each_with_object({}) do |curr, map|
        char, index = curr
        next if char == '?'

        map[char] ||= []
        map[char] << index
      end
    end
  end
end
