# frozen_string_literal: true

# A runner class that handles the execution, and the timing
class Runner
  def initialize(day, part = 1, input = nil)
    @day = day
    @part = part
    @input = input
    @day_instance = day_instance
  end

  def run
    puts "Started Day ##{@day} Part ##{@part}..."
    result = timed do
      @day_instance.run
    end

    puts "Done in #{@duration} seconds"

    return unless result

    puts '=' * 20
    puts "Result: #{result.to_s.bold}"
  end

  def day_instance
    klass = "Day#{@day}::Part#{@part}"
    Object.const_get(klass).new(@day, @part, @input)
  rescue StandardError
    raise "Error: Make sure the class #{klass} is available"
  end

  def timed
    before = Time.now
    result = yield
    after = Time.now
    @duration = after - before

    result
  end
end
