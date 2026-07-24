require "spec"
require "../fixtures/*"

describe "boolean flags" do
  context "with no flags" do
    it "returns the declared defaults" do
      File.tempfile("test") do |io|
        BoolFlagCommand.run([] of String, output: io)
        io.rewind
        io.gets_to_end.should eq "active=true debug=false\n"
      end
    end
  end

  context "a default-true flag negated with `--no-`" do
    it "becomes false" do
      File.tempfile("test") do |io|
        BoolFlagCommand.run(["--no-active"], output: io)
        io.rewind
        io.gets_to_end.should eq "active=false debug=false\n"
      end
    end
  end

  context "a default-true flag set explicitly" do
    it "stays true" do
      File.tempfile("test") do |io|
        BoolFlagCommand.run(["--active"], output: io)
        io.rewind
        io.gets_to_end.should eq "active=true debug=false\n"
      end
    end
  end

  context "a default-false flag switched on" do
    it "becomes true" do
      File.tempfile("test") do |io|
        BoolFlagCommand.run(["--debug"], output: io)
        io.rewind
        io.gets_to_end.should eq "active=true debug=true\n"
      end
    end
  end
end
