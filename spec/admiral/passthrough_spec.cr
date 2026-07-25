require "spec"
require "../fixtures/*"

describe "undefined flags" do
  context "by default" do
    it "rejects a single undefined flag" do
      File.tempfile("test") do |io|
        UnknownFlagCommand.run(["--typo"], error: io)
        io.rewind
        io.gets_to_end.should eq "The following flag is not defined: --typo".colorize(:red).to_s + "\n"
      end
    end

    it "rejects several undefined flags in one message" do
      File.tempfile("test") do |io|
        UnknownFlagCommand.run(["--typo", "--other"], error: io)
        io.rewind
        io.gets_to_end.should eq "The following flags are not defined: --typo, --other".colorize(:red).to_s + "\n"
      end
    end
  end

  context "with allow_undefined_flags" do
    it "forwards unknown short and long flags to arguments.rest" do
      File.tempfile("test") do |io|
        PassthroughCommand.run(["-d", "--dry-run"], output: io)
        io.rewind
        io.gets_to_end.should eq "admiral.yml|-d --dry-run\n"
      end
    end

    it "forwards `--flag=value` and `--flag value` forms in original order" do
      File.tempfile("test") do |io|
        PassthroughCommand.run(["--profile=web", "--progress", "plain"], output: io)
        io.rewind
        io.gets_to_end.should eq "admiral.yml|--profile=web --progress plain\n"
      end
    end

    it "still parses a defined long flag and removes it from rest" do
      File.tempfile("test") do |io|
        PassthroughCommand.run(["--config", "custom.yml", "-d"], output: io)
        io.rewind
        io.gets_to_end.should eq "custom.yml|-d\n"
      end
    end

    it "still parses a defined short flag and removes it from rest" do
      File.tempfile("test") do |io|
        PassthroughCommand.run(["--profile=web", "-c", "custom.yml"], output: io)
        io.rewind
        io.gets_to_end.should eq "custom.yml|--profile=web\n"
      end
    end

    it "treats negative numbers as values, not as flags" do
      File.tempfile("test") do |io|
        PassthroughNegNumberCommand.run(["--num", "-42", "-13"], output: io)
        io.rewind
        io.gets_to_end.should eq "-42|-13\n"
      end
    end
  end

  context "sub-commands" do
    it "does not opt a sub-command in when its parent is opted in" do
      File.tempfile("test") do |io|
        PassthroughParentCommand.run(["child", "--typo"], error: io)
        io.rewind
        io.gets_to_end.should eq "The following flag is not defined: --typo".colorize(:red).to_s + "\n"
      end
    end

    it "still tolerates unknown flags on the parent itself" do
      File.tempfile("test") do |io|
        PassthroughParentCommand.run(["--typo"], output: io)
        io.rewind
        io.gets_to_end.should eq "parent ran|--typo\n"
      end
    end
  end

  context "positional ordering contract" do
    it "resolves a positional declared before the unknown flags" do
      File.tempfile("test") do |io|
        PassthroughArgCommand.run(["staging", "--profile", "web"], output: io)
        io.rewind
        io.gets_to_end.should eq "staging|--profile web\n"
      end
    end

    it "refuses to guess a positional placed after an unknown flag" do
      File.tempfile("test") do |io|
        PassthroughArgCommand.run(["--profile", "web", "staging"], error: io)
        io.rewind
        io.gets_to_end.should eq "Argument required: environment".colorize(:red).to_s + "\n"
      end
    end
  end
end
