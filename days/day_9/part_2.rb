# frozen_string_literal: true

module Day9
  class Part2 < ::DayChallenge
    def run
      board = Board2.new
      for_each do |line|
        board.push line
      end

      puts board
      board.refresh

      puts ''
      puts board
      puts ''

      puts "Path found: ": board.find_closed_loop.size

      board.time
    end
  end

  class Board2
    attr_accessor :matrix

    def initialize(matrix = [])
      @matrix = matrix
    end

    def push(line)
      x = @matrix.size
      @matrix.push(line.split('').map.with_index { Trace2.new(self, x, _2, _1) })
    end

    def refresh
      @matrix.each { _1.each(&:refresh) }
    end

    def find_closed_loop(path = [], trace = @matrix[0][0])
      # we start from the first corner
      # we follow the the value, or the possible values in direction of [top, right, bottom, left]
      # until we find a way that goes back to the first point
      refresh

      form = matrix.map do
        _1.map do |t|
          if path.include?([t.x, t.y]) || (t.x == trace.x && t.y == trace.y)
            t.value.bold
          else
            '.'
          end
        end.join('')
      end.join("\n")
      puts form
      puts ''

      raise path if path.size == height * width
      return if path.include?([trace.x, trace.y])

      # return if path.size == 100

      last_trace = path.last ? matrix[path.last[0]][path.last[1]] : nil
      # we find points we can go to, knowing we came from last one in path
      next_traces = trace.next_traces_from(last_trace)
      # puts "path #{path.map(&:to_s)} => #{trace}"
      p(next_traces.map { [_1.x, _1.y] })

      return find_closed_loop([[trace.x, trace.y]], next_traces[0]) if path.empty?

      next_traces.find do |next_trace|
        board = clone
        trace = board.at(trace)
        previous = board.at(last_trace)
        next_trace = board.at(next_trace)

        board.matrix[trace.x][trace.y].value = trace.value_for_connection(previous, next_trace)

        board.find_closed_loop(path + [[trace.x, trace.y]], next_trace)
      end
    end

    def time
      @matrix.sum { _1.sum(&:time) }
    end

    def at(trace)
      matrix[trace.x][trace.y]
    end

    def width
      @matrix.first.size
    end

    def height
      @matrix.size
    end

    def corners
      list = []
      [0, height - 1].each do |x|
        [0, width - 1].each do |y|
          list << @matrix[x][y]
        end
      end
      list
    end

    def clone
      board = Board2.new
      matrix.map do
        board.matrix << _1.map do |trace|
          Trace2.new(board, trace.x, trace.y, trace.value)
        end
      end

      board
    end

    def replace(trace, value); end

    def to_s
      @matrix.map { _1.join('') }.join("\n")
    end
  end

  class Trace2
    attr_accessor :x, :y, :value, :board

    BASE_TIMES = {
      '|': 2,
      '-': 3,
      'F': 5,
      '7': 7,
      'L': 11,
      'J': 13
    }.freeze

    def initialize(board, x, y, value)
      @board = board
      @x = x
      @y = y
      @value = value
    end

    def time
      return 0 unless good?

      BASE_TIMES[@value.to_sym] * (1 + x + y * 1000)
    end

    def refresh
      return unless damaged? # we are good here, nothing to do

      value_before = @value

      if sides.size == 2
        fill_in(sides)
      elsif filled_in_sides.size == 2
        fill_in(filled_in_sides)
      else
        fill_with_possible_values
      end

      refresh_sides if value_before != @value
    end

    def possible_values
      return [@value] if good?

      possible = %w[- | F 7 L J]

      blocked_sides.each do |side_key|
        case side_key
        in :top
          possible -= ['|', 'L', 'J']
        in :right
          possible -= ['-', 'L', 'F']
        in :bottom
          possible -= ['|', '7', 'F']
        in :left
          possible -= ['-', '7', 'J']
        end
      end

      filled_in_sides.keys.each do |side_key|
        case side_key
        in :top
          possible -= ['-', 'F', '7']
        in :right
          possible -= ['|', 'J', '7']
        in :bottom
          possible -= ['-', 'L', 'J']
        in :left
          possible -= ['|', 'L', 'F']
        end
      end

      possible
    end

    def next_traces_from(from)
      sides.values - [from]
    end

    def value_for_connection(a, b)
      case [sides.key(a), sides.key(b)].sort
      in [:right, :top]
        'L'
      in [:bottom, :top]
        '|'
      in [:left, :top]
        'J'
      in [:bottom, :right]
        'F'
      in [:left, :right]
        '-'
      in [:bottom, :left]
        '7'
      end
    end

    def blocked_sides
      sides_coords.keys - sides.keys
    end

    def fill_in(from)
      side_keys = from.keys
      @value = case side_keys
               in [:top, :right]
                 'L'
               in [:top, :bottom]
                 '|'
               in [:top, :left]
                 'J'
               in [:right, :bottom]
                 'F'
               in [:right, :left]
                 '-'
               in [:bottom, :left]
                 '7'
               end
    end

    def fill_with_possible_values
      # puts "#{x},#{y} blocked: #{blocked_sides} possible_value: #{possible_values}"
      return unless possible_values.size == 1

      puts 'assigining'
      @value = possible_values.first
    end

    def refresh_sides
      sides.values.map(&:refresh)
    end

    def filled_in_sides
      sides.select { _2.good? }
    end

    # Array of available sides
    def sides
      sides_coords.select { in_board?(_2) }
                  .map { [_1, board.matrix[_2[0]][_2[1]]] } # turn coordinates to Trace objects
                  .select { can_connect_to?(_1[1]) }
                  .to_h
    end

    def sides_coords
      @sides_coords ||= {
        top: [x - 1, y],
        right: [x, y + 1],
        bottom: [x + 1, y],
        left: [x, y - 1]
      }
    end

    def can_connect_to?(trace)
      return false if trace.obstructed?
      return true if trace.damaged?

      case trace.value
      in '-'
        x == trace.x
      in '|'
        y == trace.y
      in 'F'
        x == trace.x && y > trace.y || y == trace.y && x > trace.x
      in '7'
        x == trace.x && y < trace.y || y == trace.y && x > trace.x
      in 'L'
        x == trace.x && y > trace.y || y == trace.y && x < trace.x
      in 'J'
        x == trace.x && y < trace.y || y == trace.y && x < trace.x
      end
    end

    def in_board?(coords)
      (0..(board.height - 1)).include?(coords[0]) &&
        (0..(board.width - 1)).include?(coords[1])
    end

    def corner?
      board.corners.include?(self)
    end

    def obstructed?
      @value == '#'
    end

    def damaged?
      @value == '.'
    end

    def good?
      !damaged? && !obstructed?
    end

    def to_s
      @value
    end
  end
end
