# frozen_string_literal: true

# A square is defined by 2 opposing corner points
# we will focues on the top_left, and the bottom_right for our case
# a point can be a top_left, if it's not on the first column and not in the last row
# a point can be a bottom_right, if it's not on the last column, and no in the first row
# for each poitn we encounter, we check:
#    - if it's a top_left candidate => we record it in the database
#    - if it's a bottom_right candidate => we look if there are any top lefts it closes
#
# for a bottom right to close a top_left, then need to have the same disatance in X and Y axis
# bottom_right.x - top_left.x = bottom_right.y - top_left.y
#
# and using logic, that also means that, for 2 points to be a match, we need to have
# bottom_right.x - bottom_right.y = top_left.x - top_left.y
# this might be handy, and we will use it as an easy filtering/lookup way to reduce the number of loops
#
# and thinkg about it, if we group by A.x - A.y, we will have a each group be the list of point on the same diagonal line
# so if a new point B belongs to group of diabonls 4, only the points on the same group can be candidates of a top_left
# 0  1 -2 -3 -4
# 1  0 -1 -2 -3
# 2  1  0 -1 -2
# 3  2  1  0 -1
# 4  3  2  1  0

module Day3
  POINT_CHAR = '#'

  class Part1 < ::DayChallenge
    def run
      @x = 0

      # based on our analysis above (I did the ai thinking approach lol)
      # we will create a dictionary of top lefts grouped by their A.x-A.y
      @points = {}
      @squares_count = 0

      for_each do |line|
        process(line)
        @x += 1
      end

      @squares_count
    end

    def process(line)
      line.each_char.with_index do |char, y|
        next unless char == POINT_CHAR

        # we start with botttom right, that way we don't have to check the point with itself
        find_squares(y)
        index_point(y)
      end
      print "\n"
    end

    def index_point(y)
      (@points[@x - y] ||= []) << [@x, y]
    end

    def find_squares(y)
      # all the points on the same diagonal will be a top_left for this point
      top_lefts = @points[@x - y] || []

      # for each top_left, we can now check if there are points that can form a square
      # top_right   => [top_left.x,     bottom_right.y] => diagonal: top_left.x     - bottom_right.y
      # bottom_left => [right_bottom.x, top_left.y]     => diagonal: bottom_right.x - top_lef.y
      squares = top_lefts.filter do |tp|
        next if @points[tp[0] - y]&.find { |p| p[0] == tp[0] && p[1] == y }.nil?
        next if @points[@x - tp[1]]&.find { |p| p[0] == @x && p[1] == tp[1] }.nil?

        true
      end

      @squares_count += squares&.count || 0
    end
  end
end
