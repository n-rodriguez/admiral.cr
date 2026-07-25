require "../../src/admiral"

# Defined flag plus leftovers, to pin `--` handling.
class SeparatorCommand < Admiral::Command
  define_flag known : String

  def run
    puts "#{flags.known.inspect}|#{arguments.rest.join(" ")}"
  end

  def exit(*args)
  end
end

# Positional argument plus leftovers, to pin `--` handling around positionals.
class SeparatorArgCommand < Admiral::Command
  define_argument name : String

  def run
    puts "#{arguments.name.inspect}|#{arguments.rest.join(" ")}"
  end

  def exit(*args)
  end
end
