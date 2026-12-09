# frozen_string_literal: true

module Day7
  class Part2 < ::DayChallenge
    def run
      map = ShovelMap2.new

      for_each do |line|
        map.discover_line(line)
      end

      point = 'X'
      map.map_coords until map.coordinates_map[point]

      map.coordinates_map[point].join(',')
    end
  end

  # instead of having a single Point mapping { A: { between: [G, H] }, B: {..}}
  # a point can actually have multiple mappings { A: [{ between: [G, H] }, { between: [Y, Z]} ...], b: [{..} ..]...}
  # we update the logic, while keeping thes same part1 idea
  # and we will introduce a reverse lookup when a point X is only referenced in another point mapping

  class ShovelMap2
    attr_reader :points, :coordinates_map

    def initialize
      @points = {}
      @coordinates_map = {}
    end

    def map_coords
      puts "mapped: #{@coordinates_map.size}"

      index = 0
      while index < @coordinates_map.size
        name, coords = @coordinates_map.to_a[index]
        # puts "name: #{name}"

        # map forward
        @points.each do |point, mappings|
          next if @coordinates_map[point]

          mappings.each do |mapping|
            next unless mapping.dig(:distance, :from) == name || mapping[:between]&.include?(name)

            case mapping
            in { distance: { coords: [x_distance, y_distance] } }
              @coordinates_map[point] = [coords[0] + x_distance, coords[1] + y_distance]
            in { between: [a, b] }
              other_point = name == a ? b : a
              other_coords = @coordinates_map[other_point]

              if other_coords
                x = (coords[0] + other_coords[0]) / 2
                y = (coords[1] + other_coords[1]) / 2
                @coordinates_map[point] = [x, y]
              end
            end
          end
        end

        # map backwords
        # for a given point A with known x,y
        # if we have A distanc dx,dy from D => we try to find D based on A
        # if we have A between B an C => we try to find B or C based on A an C or A and B
        @points[name]&.each do |mapping|
          case mapping
          in { distance: { from:, coords: [x_distance, y_distance] } }
            next if @coordinates_map[from]

            @coordinates_map[from] = [coords[0] - x_distance, coords[1] - y_distance]
          in { between: [a, b] }
            # nothhing to do if both are already mapped
            next if @coordinates_map[a] && @coordinates_map[b]
            # nothing to do if we don't have atleast one more known point
            next if !@coordinates_map[a] && !@coordinates_map[b]

            missing_point, other_point = @coordinates_map[a] ? [b, a] : [a, b]
            other_point_coords = @coordinates_map[other_point]

            # magic calculation to find the point B given A is between B and C
            x = other_point_coords[0] + 2 * (coords[0] - other_point_coords[0])
            y = other_point_coords[1] + 2 * (coords[1] - other_point_coords[1])

            @coordinates_map[missing_point] = [x, y]
          end
        end

        index += 1
      end

      # Fucking hell
      # we can have a point A between B and C
      # and                 D between B and C
      # that means if we have A coords, we can apply them to D coords
      @points.each do |name, mappings|
        next if @coordinates_map[name]

        mappings.each do |mapping|
          next unless mapping[:between]

          @points.each do |other_name, other_mappings|
            next if other_name == name

            found = other_mappings.any? do
              _1[:between] && (
                (mapping[:between][0] == _1[:between][0] && mapping[:between][1] == _1[:between][1]) ||
                (mapping[:between][0] == _1[:between][1] && mapping[:between][1] == _1[:between][0]))
            end

            next unless found

            puts 'applied 1' if @coordinates_map[other_name]
            @coordinates_map[name] = @coordinates_map[other_name] if @coordinates_map[other_name]
            break
          end
        end
      end

      # having a between and a distance from at the same time can allow you to get all position of the 3 points having only one
      # A between B and C
      # B is 12 away from C
      # A x,y
      # OR
      # A between B and C
      # A is 12 away from B
      # C x,y
      # => A is 12 away from C
      @points.each do |name, mappings|
        # we find between instructions with 2 or more points that are not mapped

        mappings.each do |mapping|
          next unless mapping[:between]

          all_points = [name] + mapping[:between]

          unmapped = all_points.select { !@coordinates_map[_1] }
          mapped = (all_points - unmapped)[0]

          next if unmapped.size != 2

          # puts '+=' * 10
          # puts "unmapped: #{unmapped}, mapped: #{mapped}"
          # p "#{unmapped[0]} is #{@points[unmapped[0]]}"
          # p "#{unmapped[1]} is #{@points[unmapped[1]]}"

          # we find all the facts that connects the other 2 points with distance
          # connection = [@points[unmapped[0]], @points[unmapped[1]]].flatten.compact.find do |missing_map|
          #  from = missing_map.dig(:distance, :from)
          #  unmapped.include? from
          # end

          connections = []
          @points.each do |point, other_mappings|
            other_mappings.each do |other_mapping|
              connections << other_mapping if ([point, other_mapping.dig(:distance, :from)] - unmapped).empty?
            end
          end

          # puts "connection: #{connection}"

          next if connections.empty?

          puts "looking for #{mapped} connections with #{unmapped}"
          puts "Connections found #{connections}"
          connection = connections.last

          if mapped == name
            # A between B and C
            # B is 12 away from C
            # A x,y
            # => A is 12/2 away from C
            x_from = @coordinates_map[mapped] + connection.dig(:distance, :coords)[0] / 2
            y_from = @coordinates_map[mapped] + connection.dig(:distance, :coords)[1] / 2
            @coordinates_map[connection.dig(:distance, :from)] = [x_from, y_from]
            raise 'hell'
          elsif mapped == connection.dig(:distance, :from)
            # A between B and C
            # A is 12 away from B
            # C x,y
            # => B is 12 away from C
            x_b = @coordinates_map[mapped] + connection.dig(:distance, :coords)[0]
            y_b = @coordinates_map[mapped] + connection.dig(:distance, :coords)[1]

            @coordinates_map[(unmapped - [mapped])[0]] = [x_b, y_b]
            raise 'hell1'
          else
            # A between B and C
            # C is 12 away from A
            # B x,y
            # => c is 12/2 away from B
            x_c = @coordinates_map[mapped] + connection.dig(:distance, :coords)[0] / 2
            y_c = @coordinates_map[mapped] + connection.dig(:distance, :coords)[1] / 2

            @coordinates_map[(unmapped - [mapped])[0]] = [x_c, y_c]
            raise 'hell2'
          end
        end
      end

      # if a point A is between B and C, and A between D and C
      # that means B and D are equal
      @points.each do |_name, mappings|
        mappings.each_with_index do |mapping1, index1|
          next unless mapping1[:between]

          mappings.each_with_index do |mapping2, index2|
            next if index1 >= index2
            next unless mapping2[:between]
            next if (mapping1[:between] - mapping2[:between]).empty?

            next unless mapping1[:between].intersect? mapping2[:between]

            a, b = (mapping1[:between] + mapping2[:between]) - mapping1[:between].intersection(mapping2[:between])

            # puts "#{mapping1[:between]} AND #{mapping2[:between]} | diff: #{a}, #{b}"

            if @coordinates_map[a] && !@coordinates_map[b]
              @coordinates_map[b] = @coordinates_map[a]
              puts 'applied 2'
            elsif @coordinates_map[b] && !@coordinates_map[a]
              @coordinates_map[a] = @coordinates_map[b]
              puts 'applied 3'
            end
          end
        end
      end

      # if a point A is between B and C, and A between D and E
      # if B is distance x from E => C is distance x from D
      # so we look for points that are center of 2 different lines (4 different points)
      @points.each do |_name, mappings|
        mappings.each_with_index do |mapping1, index1|
          next unless mapping1[:between]

          mappings.each_with_index do |mapping2, index2|
            next if index1 >= index2
            next unless mapping2[:between]
            next if (mapping1[:between] - mapping2[:between]).size < 2

            # puts "#{name} is between #{mapping1[:between]} and #{mapping2[:between]}"
            connection = nil
            mapping1[:between].each do |a|
              mapping2[:between].each do |b|
                # we try to find a distance from a to b or b to a
                test = @points[a]&.find { _1.dig(:distance, :from) == b } ||
                       @points[b]&.find { _1.dig(:distance, :from) == a }

                if test
                  connection = test
                  break
                end
              end
            end

            puts connection if connection
            raise 'yes' if connection
          end
        end
      end

      # find 4 points part of the same line
      # can only be if A is between B and C, and C is between B and D...
      # if we have distance from A to D, then we can find b and c (divide by 3)
      @points.each do |name, mappings|
        mappings.each_with_index do |mapping1, _index1|
          next unless mapping1[:between]

          # the other between must start from one of the edes (current[:between])
          line = [mapping1[:between][0], name, mapping1[:between][1]]
          while true
            puts "Line #{line} is #{line.size}"
            new_line = extend_line(line)

            break if new_line.size == line.size

            line = new_line

            puts "Line #{line} is #{line.size}"

            if line.first == line.last
              # that means the points must all be equal
              # we find the first point that is mapped, and we apply it to the others
              mapped = line.find { @coordinates_map[_1] }

              if mapped
                line.each do |point|
                  @coordinates_map[point] = @coordinates_map[mapped]
                  puts 'applied!!'
                end
              end
            end

            distance = find_distance(line)

            puts "Found #{distance} in the line #{line}" if distance

            line = new_line
          end
        end
      end
    end

    def extend_line(line)
      new_line = line
      a, b = line.first(2)
      y, z = line.last(2)

      a_extender = @points[a]&.find { _1.dig(:between)&.include?(b) }
      puts "#{a} a_extender #{a_extender}"
      new_line = [a_extender.dig(:between) - [b], line].flatten if a_extender
      z_extender = @points[z]&.find { _1.dig(:between)&.include?(y) }
      puts "#{z} z_extender #{z_extender}"
      new_line = [a_extender.dig(:between) - [b], line].flatten if a_extender
      new_line = [line, z_extender.dig(:between) - [y]].flatten if z_extender

      new_line
    end

    def find_distance(points)
      a = points.first
      b = points.last

      @points[a]&.find { _1.dig(:distance, :from) == b } ||
        @points[b]&.find { _1.dig(:distance, :from) == a }
    end

    def discover_line(line)
      case line
      in /([A-Z]+) is at (\d+),(\d+)$/
        name, x, y = Regexp.last_match.captures

        @coordinates_map[name] = [x.to_i, y.to_i]
      in /([A-Z]+) is ([-+]\d+),([-+]\d+) from ([A-Z]+)/
        name, x_distance, y_distance, from = Regexp.last_match.captures

        @points[name] ||= []
        @points[name] << { distance: { from: from, coords: [x_distance.to_i, y_distance.to_i] } }
      in /([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/
        name, a, b = Regexp.last_match.captures

        @points[name] ||= []
        @points[name] << { between: [a, b] }
      end
    end
  end
end
