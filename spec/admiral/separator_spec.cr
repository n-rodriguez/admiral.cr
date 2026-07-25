require "spec"
require "../fixtures/*"

describe "the `--` separator" do
  it "is consumed and never reaches arguments.rest" do
    File.tempfile("test") do |io|
      SeparatorCommand.run(["--known", "value", "--", "--not-a-flag"], output: io)
      io.rewind
      io.gets_to_end.should eq "\"value\"|--not-a-flag\n"
    end
  end

  it "is consumed even when nothing follows it" do
    File.tempfile("test") do |io|
      SeparatorCommand.run(["--"], output: io)
      io.rewind
      io.gets_to_end.should eq "nil|\n"
    end
  end

  it "only consumes the first occurrence" do
    File.tempfile("test") do |io|
      SeparatorCommand.run(["--", "a", "--", "b"], output: io)
      io.rewind
      io.gets_to_end.should eq "nil|a -- b\n"
    end
  end

  it "leaves positional resolution unchanged" do
    File.tempfile("test") do |io|
      SeparatorArgCommand.run(["--", "alpha", "--beta"], output: io)
      io.rewind
      io.gets_to_end.should eq "\"alpha\"|--beta\n"
    end
  end

  it "still rejects an undefined flag placed before it" do
    File.tempfile("test") do |io|
      SeparatorCommand.run(["--typo", "--"], error: io)
      io.rewind
      io.gets_to_end.should eq "The following flag is not defined: --typo".colorize(:red).to_s + "\n"
    end
  end

  it "is consumed in passthrough mode too" do
    File.tempfile("test") do |io|
      PassthroughCommand.run(["--", "-d"], output: io)
      io.rewind
      io.gets_to_end.should eq "admiral.yml|-d\n"
    end
  end
end
