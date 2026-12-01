# [Advent Of Code 2026](https://adventofcode.com/2026/) Solutions 

## How to use

```ruby
ruby run.rb {dayX} {partX} !{optionInputFile by default it reads input_1.txt}

# example: running day 1 part 1
ruby run.rb 1 1 

# example: running day 1 part 2 with the test input (input_test.txt)
ruby run.rb 1 2 test
```


## Structure
Each Day usually has 2 Parts (Stars). so for each part we device it's own class in `days/day_x/part_x.rb`

and each class is needs to have a single `#run` method that is called by the runner

```ruby
module DayX
  class PartX < ::DayChallenge
    def run
      # runs the logic
      ...
      # has access to #for_each that yeilds line by line
      for_each do |line|
        # do something ...
      end

      # returns the results at the end
      result
    end
  end
end
```



> Notice no AI is used when solving these issues. just the good old neovim with google search for documentations
