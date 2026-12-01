# frozen_string_literal: true

class DayChallenge
  def initialize(day, part, input = nil)
    @day = day
    @part = part
    @input = input || part
  end

  def for_each(&block)
    streamer.for_each(&block)
  end

  def streamer
    input_file = "#{__dir__}/day_#{@day}/input_#{@input}.txt"

    @streamer ||= Helpers::InputStreamer.new(input_file)
  end
end
