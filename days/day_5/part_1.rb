# frozen_string_literal: true

module Day5
  class Part1 < ::DayChallenge
    def run
      buttons = []

      for_each do |line|
        puts "line: #{line}"

        buttons =  line.split(" ").map { |item| item.gsub("[", '').gsub(']', '') }
      end

      buttons.map { Calculator.new.push(_1)}
      nil
    end
  end


  class Calculator
    def initialize
      @state = 0
    end

    def push(pattern)
      op = operator(pattern)

    end


    def operator(pattern)
      case pattern
      in /^(\d+)$/
        number = Regexp.last_match.captures.first
        puts "input: #{number}"
      in /^\/(\d+)$/
        number = Regexp.last_match.captures.first
        puts "devision: #{number}"
      in /^\*(\d+)$/
        number = Regexp.last_match.captures.first
        puts "multiplication: #{number}"
      in /^(\d+)->(\d+)$/
        source, target = Regexp.last_match.captures
        puts "gsub: #{source} to #{target}"
      in "oct"
        puts "octa base: #{pattern}"
      in "bksp"
        puts "backspace: #{pattern}"
      end
    end

  end
end
