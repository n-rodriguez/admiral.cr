require "../../src/admiral"

# Parent with a subcommand registered under a name and a short alias.
class ParentCommand < Admiral::Command
  class ChildCommand < Admiral::Command
    def run
      puts "child ran"
    end

    def exit(*args)
    end
  end

  register_sub_command child : ChildCommand, short: c

  def run
    puts "parent ran"
  end

  def exit(*args)
  end
end

# Parent flag read from within the dispatched subcommand, to exercise parent
# context propagation.
class GreetParentCommand < Admiral::Command
  class GreetChildCommand < Admiral::Command
    def run
      parent_flags = parent.flags
      if parent_flags.is_a?(GreetParentCommand::Flags)
        puts parent_flags.greeting
      end
    end

    def exit(*args)
    end
  end

  define_flag greeting : String, default: "hello"

  # Bare single-argument form, exactly as documented in the README.
  register_sub_command greet : GreetChildCommand

  def run
    puts "parent ran"
  end

  def exit(*args)
  end
end
