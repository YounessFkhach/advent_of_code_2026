# frozen_string_literal: true

module Day6
  class Part1 < ::DayChallenge
    def run
      # each point, and all the points it connects to { 1: [2, 4], 2: [1 , 6, 9]..}
      @map = {}
      for_each do |line|
        source, targets = line.split('-')
        targets = targets.split(',')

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
      while @map.size > 1
        perimeter_points = @map.select { _2.size < 4 }.keys

        perimeter_points.each do |point|
          delete(point)
        end
      end

      @map.keys[0]
    end

    def delete(point)
      # we remove the point mapping
      targets_to_clean = @map.delete(point)

      # we remove that point from all other poitns mappings
      targets_to_clean.each do |target|
        @map[target] = @map[target] - [point]
      end
    end
  end
end
