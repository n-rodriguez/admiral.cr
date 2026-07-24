require "../../src/admiral"

# `active` defaults to true so it exposes the `--no-active` negation; `debug`
# defaults to false to exercise the plain `--debug` switch.
class BoolFlagCommand < Admiral::Command
  define_flag active : Bool, default: true
  define_flag debug : Bool

  def run
    puts "active=#{flags.active} debug=#{flags.debug}"
  end

  def exit(*args)
  end
end
