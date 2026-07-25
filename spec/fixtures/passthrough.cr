require "../../src/admiral"

# Wrapper-style command: only `--config` is defined, every other token is
# forwarded verbatim through `arguments.rest`.
class PassthroughCommand < Admiral::Command
  allow_undefined_flags

  define_flag config : String, long: "config", short: "c", default: "admiral.yml"

  def run
    puts "#{flags.config}|#{arguments.rest.join(" ")}"
  end

  def exit(*args)
  end
end

# Passthrough command with a required positional argument, to pin the ordering
# contract: declared positionals must precede unknown flags.
class PassthroughArgCommand < Admiral::Command
  allow_undefined_flags

  define_argument environment : String, required: true

  def run
    puts "#{arguments.environment}|#{arguments.rest.join(" ")}"
  end

  def exit(*args)
  end
end

# Passthrough command with a signed integer flag, to guard negative-number
# handling (a dash followed by a digit is a value, never a flag).
class PassthroughNegNumberCommand < Admiral::Command
  allow_undefined_flags

  define_flag num : Int32

  def run
    puts "#{flags.num.inspect}|#{arguments.rest.join(" ")}"
  end

  def exit(*args)
  end
end

# Passthrough parent whose sub-command is *not* opted in: the opt-in is per
# class and must not leak into sub-commands.
class PassthroughParentCommand < Admiral::Command
  class StrictChildCommand < Admiral::Command
    def run
      puts "child ran"
    end

    def exit(*args)
    end
  end

  allow_undefined_flags

  register_sub_command child : StrictChildCommand

  def run
    puts "parent ran|#{arguments.rest.join(" ")}"
  end

  def exit(*args)
  end
end
