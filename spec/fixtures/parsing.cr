require "../../src/admiral"

# Flag with a signed integer value, to exercise negative-number parsing.
class NegNumberFlagCommand < Admiral::Command
  define_flag num : Int32

  def run
    puts flags.num.inspect
  end

  def exit(*args)
  end
end

# Positional signed integer argument.
class NegNumberArgCommand < Admiral::Command
  define_argument pos : Int32

  def run
    puts arguments.pos.inspect
  end

  def exit(*args)
  end
end

# Single defined flag, to exercise unknown-flag rejection.
class UnknownFlagCommand < Admiral::Command
  define_flag known : String

  def run
    puts "ok"
  end

  def exit(*args)
  end
end

# Typed flag, to exercise invalid-value error reporting.
class InvalidValueCommand < Admiral::Command
  define_flag num : Int32

  def run
    puts "ok"
  end

  def exit(*args)
  end
end

# Two short boolean flags, to guard combined short-flag expansion (`-ab`).
class ShortFlagsCommand < Admiral::Command
  define_flag alpha : Bool, short: a
  define_flag beta : Bool, short: b

  def run
    puts "#{flags.alpha} #{flags.beta}"
  end

  def exit(*args)
  end
end
