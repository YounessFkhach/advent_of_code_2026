# frozen_string_literal: true

module Day7
  class Part1 < ::DayChallenge
    def run
      map = ShovelMap.new

      for_each do |line|
        map.discover_line(line)
      end

      map.fill_in_coords_for('SHOVEL').join(',')
    end
  end

  class ShovelMap
    attr_reader :points

    def initialize
      @points = {}
    end

    def fill_in_coords_for(name)
      unless @points[name][:coords]
        case @points[name]
        in { distance: { from:, coords: [x_distance, y_distance] } }
          from_coords = fill_in_coords_for(from)
          @points[name][:coords] = [from_coords[0] + x_distance, from_coords[1] + y_distance]

        in { between: [a, b] }
          a_coords = fill_in_coords_for(a)
          b_coords = fill_in_coords_for(b)
          x = (a_coords[0] + b_coords[0]) / 2
          y = (a_coords[1] + b_coords[1]) / 2
          @points[name][:coords] = [x, y]
        end
      end

      @points[name][:coords]
    end

    def discover_line(line)
      case line
      in /([A-Z]+) is at (\d+),(\d+)$/
        name, x, y = Regexp.last_match.captures

        puts "name: #{name} #{x},#{y}"
        @points[name] = { coords: [x.to_i, y.to_i] }
      in /([A-Z]+) is ([-+]\d+),([-+]\d+) from ([A-Z]+)/
        name, x_distance, y_distance, from = Regexp.last_match.captures

        puts "name: #{name} #{x_distance},#{y_distance} from #{from}"
        @points[name] = { distance: { from: from, coords: [x_distance.to_i, y_distance.to_i] } }
      in /([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/
        name, a, b = Regexp.last_match.captures

        puts "name: #{name} between #{a} and #{b}"
        @points[name] = { between: [a, b] }
      end
    end
  end
end
