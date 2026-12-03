# frozen_string_literal: true

# For part2 we change the approach
# . . . . X . .
# . . . . . . .
# X . . . . . .
# . . . . . . .
# . . . . . . X
# . . . . . . .
# . .[X]
# still considering the current point as the bottom_right point
# now we try to find the bottom_left point.
# bottom_left can be any point that is on the left of current => has y < current.y
# we find all those candidates. and for each candidate. we record the movment we did on X and Y axis
# that movement should be the same to find the other 2 points (with rotation)
#
# to improve memory usage and lookup perf, instead of keeping track of all the matrix
# we only map the actual points on a simpler lookup table
# points { 0: [4] }
#
# now for the movement.
# if we moved 2left 4up => -4x -2y to get the bottom_left
# we will move 2up 4right => -2x + 4y to get top_left...

module Day3
  class Part2 < ::DayChallenge
    def run
      @x = 0
      @y = 0

      # points { 0: [4] }
      @points = {}
      @squares_count = 0

      for_each do |line|
        @width ||= line.size
        process(line)

        @x += 1
      end

      @squares_count
    end

    def process(line)
      line.each_char.with_index do |char, y|
        next unless char == POINT_CHAR

        @y = y

        # we start with botttom right, that way we don't have to check the point with itself
        find_squares
        index_point
      end
    end

    def index_point
      (@points[@x] ||= []) << @y
    end

    def find_squares
      # start from top row til we get to the row of the current point
      sum = (1..@x).map do |ax|
        squares = @points[ax]&.filter do |ay|
          # we find every point that is before current point on the y axis
          next if ay >= @y

          # we calculate how we moved from our current poitn (bottom_right) to this point (bottom_left)
          movement = [@x - ax, @y - ay]

          # we use the same movement (transposed) to move to top_left starting from bottom_left and see if it exists
          next unless find_top_left([ax, ay], movement)

          # we use the same movement (transposed) to move to top_left starting from bottom_right/current
          next unless find_top_right(movement)

          true
        end&.size || 0

        squares
      end.sum

      @squares_count += sum
    end

    def find_top_left(p, movement)
      top_left_x = p[0] - movement[1]
      top_left_y = p[1] + movement[0]

      @points[top_left_x]&.include?(top_left_y)
    end

    def find_top_right(movement)
      top_right_x = @x - movement[1]
      top_right_y = @y + movement[0]

      @points[top_right_x]&.include?(top_right_y)
    end
  end
end
