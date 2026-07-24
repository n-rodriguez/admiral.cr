require "spec"
require "../fixtures/*"

describe "argument parsing" do
  context "negative numbers" do
    it "keeps a multi-digit negative flag value intact" do
      File.tempfile("test") do |io|
        NegNumberFlagCommand.run(["--num", "-42"], output: io)
        io.rewind
        io.gets_to_end.should eq "-42\n"
      end
    end

    it "keeps a negative flag value attached with `=` intact" do
      File.tempfile("test") do |io|
        NegNumberFlagCommand.run(["--num=-42"], output: io)
        io.rewind
        io.gets_to_end.should eq "-42\n"
      end
    end

    it "accepts a negative positional argument" do
      File.tempfile("test") do |io|
        NegNumberArgCommand.run(["-42"], output: io)
        io.rewind
        io.gets_to_end.should eq "-42\n"
      end
    end
  end

  context "unknown flags" do
    it "rejects an unknown flag even without a `--` separator" do
      File.tempfile("test") do |io|
        UnknownFlagCommand.run(["--typo"], error: io)
        io.rewind
        io.gets_to_end.should eq "The following flag is not defined: --typo".colorize(:red).to_s + "\n"
      end
    end
  end

  context "invalid typed values" do
    it "reports a friendly error instead of crashing" do
      File.tempfile("test") do |io|
        InvalidValueCommand.run(["--num", "abc"], error: io)
        io.rewind
        io.gets_to_end.should eq "'abc' is not a valid Int32 value".colorize(:red).to_s + "\n"
      end
    end
  end

  context "combined short flags" do
    it "expands `-ab` into two boolean flags" do
      File.tempfile("test") do |io|
        ShortFlagsCommand.run(["-ab"], output: io)
        io.rewind
        io.gets_to_end.should eq "true true\n"
      end
    end
  end
end
