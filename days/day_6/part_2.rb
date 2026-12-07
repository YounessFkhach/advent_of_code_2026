# frozen_string_literal: true

module Day6
  class Part2 < ::DayChallenge
    COORDINATES = [[11, 20], [10, 22], [12, 20]].freeze
    ANSWER_POINT = 7
    # COORDINATES = [[47, 30], [29, 59], [56, 35]].freeze
    # ANSWER_POINT = 2026

    def run
      # each point, and all the points it connects to { 1: [2, 4], 2: [1 , 6, 9]..}
      @map = {}
      for_each do |line|
        source, targets = line.split('-')
        source = source.to_i
        targets = targets.split(',').map(&:to_i)

        (@map[source] ||= []).concat(targets)

        targets.each do |target|
          (@map[target] ||= []) << source
        end
      end

      # now we have a map of the shape:  { 1: [2, 4], 2: [1 , 6, 9]..}

      # each time, we find the points that have less than 4 connections
      # those are points that are at the perimeter of the square
      # we remove it, and remove it from all the targest of other points
      # after doing that we end up with a smaller square
      # we repeat until we end up with a single point (that's that's the center)
      #
      distances = {}
      while @map.size > 1
        perimeter_points = @map.select { _2.size < 4 }.keys

        from_center = (perimeter_points.size / 4) / 2
        points_found = [1, 2, 3].select { perimeter_points.include? _1 }
        puts "from_center: #{from_center} - found: #{points_found.join(', ')}" if points_found.size > 0
        points_found.map { distances[_1] = from_center }

        puts "#{ANSWER_POINT} is #{from_center} away from center" if perimeter_points.include?(ANSWER_POINT)

        perimeter_points.each do |point|
          delete(point)
        end
      end

      possibilities = { x: [], y: [] }
      distances.each do |point, distance|
        possibilities[:x] << ANSWER_POINT[point - 1][0] - distance
        possibilities[:x] << ANSWER_POINT[point - 1][0] + distance
        possibilities[:y] << ANSWER_POINT[point - 1][1] - distance
        possibilities[:y] << ANSWER_POINT[point - 1][1] + distance
      end

      p possibilities

      @map.keys[0]
    end

    def shortest_distance(a, b); end

    def delete(point)
      # we remove the point mapping
      targets_to_clean = @map.delete(point)

      # we remove that point from all other poitns mappings
      targets_to_clean.each do |target|
        @map[target] = @map[target] - [point]
      end
    end

    # c.x = ax - d
    # c.x = ax + d
    # c.y = ay - d
    # c.y = ay + d

    # result.x = #ax +- (63-35) && bx +- (63-35) && cx +- (51-35)
    # abs(result.#x - 35) == abs(a.x - 63) == abs(b.x-63)
    # result.x =  ax +- (63-35) && by +- (63-35)
    #            #
    # center.x =  a.x +- 63 == b.x +-63 == c.x +-51
    #            #
    # center.x > #ax - 63
    # center.x < #ax + 36
  end
end
