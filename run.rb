# frozen_string_literal: true

# require the helpers
Dir[File.join(__dir__, 'helpers', '**', '*.rb')].sort.each do |file|
  require file
end

Dir[File.join(__dir__, 'days', '*.rb')].sort.each do |file|
  require file
end

Dir[File.join(__dir__, 'days', '**', '*.rb')].sort.each do |file|
  require file
end

# Fetch available days in the code
directories = Dir.glob('*/')
days = directories.filter { |dir| dir.start_with?('day_') }.map { |dir| dir.split('_').last.to_i }

# run the requested day, or the last day
day  = ARGV[0]&.to_i || days.last
part = ARGV[1]&.to_i || 1
# if custom input is provided
input = ARGV[2] || 1

Runner.new(day, part, input).run
