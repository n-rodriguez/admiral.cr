require "spec"
require "../fixtures/*"

describe "sub commands" do
  context "when no subcommand is given" do
    it "runs the parent command" do
      File.tempfile("test") do |io|
        ParentCommand.run([] of String, output: io)
        io.rewind
        io.gets_to_end.should eq "parent ran\n"
      end
    end
  end

  context "when dispatched by name" do
    it "runs the subcommand" do
      File.tempfile("test") do |io|
        ParentCommand.run(["child"], output: io)
        io.rewind
        io.gets_to_end.should eq "child ran\n"
      end
    end
  end

  context "when dispatched by short alias" do
    it "runs the subcommand" do
      File.tempfile("test") do |io|
        ParentCommand.run(["c"], output: io)
        io.rewind
        io.gets_to_end.should eq "child ran\n"
      end
    end
  end

  context "parent context" do
    it "exposes the parent flags to the subcommand" do
      File.tempfile("test") do |io|
        GreetParentCommand.run(["--greeting", "hi", "greet"], output: io)
        io.rewind
        io.gets_to_end.should eq "hi\n"
      end
    end
  end
end
