class Array(T)
  def self.new(argv : ::Admiral::ArgumentList)
    argv.map { |arg| T.new arg }
  end
end

struct Set(T)
  def self.new(argv : ::Admiral::ArgumentList)
    argv.map { |arg| T.new arg }.to_set
  end
end

def String.new(sv : ::Admiral::StringValue)
  sv.to_s
end

def Bool.new(sv : ::Admiral::StringValue)
  value = sv.downcase
  if %w(1 y yes t true).includes? value
    true
  elsif %w(0 n no f false).includes? value
    false
  else
    raise ::Admiral::Error.new("'#{sv.value}' is not a valid Bool value")
  end
end

# Conversion failures on user input must surface as `Admiral::Error` (which the
# command rescues into a clean message) rather than raw `ArgumentError`, which
# would escape with a backtrace and a non-zero exit.
def Int.new(sv : ::Admiral::StringValue)
  sv.to_i
rescue ::ArgumentError
  raise ::Admiral::Error.new("'#{sv.value}' is not a valid Int value")
end

{% for int in %w(8 16 32 64).map(&.id) %}
  def Int{{ int }}.new(sv : ::Admiral::StringValue)
    sv.to_i{{ int }}
  rescue ::ArgumentError
    raise ::Admiral::Error.new("'#{sv.value}' is not a valid Int{{ int }} value")
  end

  def UInt{{ int }}.new(sv : ::Admiral::StringValue)
    sv.to_u{{ int }}
  rescue ::ArgumentError
    raise ::Admiral::Error.new("'#{sv.value}' is not a valid UInt{{ int }} value")
  end
{% end %}

def Float.new(sv : ::Admiral::StringValue)
  sv.to_f
rescue ::ArgumentError
  raise ::Admiral::Error.new("'#{sv.value}' is not a valid Float value")
end

{% for fl in %w(32 64).map(&.id) %}
  def Float{{ fl }}.new(sv : ::Admiral::StringValue)
    sv.to_f{{ fl }}
  rescue ::ArgumentError
    raise ::Admiral::Error.new("'#{sv.value}' is not a valid Float{{ fl }} value")
  end
{% end %}
