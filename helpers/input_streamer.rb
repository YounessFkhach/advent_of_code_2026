# frozen_string_literal: true

# A runner class that handles the execution, and the timing
module Helpers
  class InputStreamer
    def initialize(file_path)
      @file_path = file_path
    end

    def for_each(&block)
      stream_lines(&block)
    end

    private

    def stream_lines
      File.open(@file_path, 'r') do |file|
        file.each_line do |line|
          yield line.chomp
        end
      end
    end
  end
end
