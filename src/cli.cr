require "./mx_provider_split"

args = ARGV.dup
if args.empty? || args.includes?("-h") || args.includes?("--help")
  STDERR.puts "usage: mx-provider-split contacts.csv [--list google]\n" \
              "CSV columns: email, mx_host (the MX host you looked up). More: https://www.onegtmlab.dev/glossary/mx-record"
  exit 2
end
file = args.shift
list = nil
begin
  until args.empty?
    flag = args.shift
    val = args.shift? || raise ArgumentError.new("#{flag} needs a value")
    if flag == "--list"
      list = val
    else
      raise ArgumentError.new("unknown option #{flag}")
    end
  end
  groups = MxProviderSplit.split(File.read(file))
  if list
    (groups[list]? || [] of String).each { |e| puts e }
  else
    print MxProviderSplit.render(groups)
  end
rescue ex : ArgumentError | File::NotFoundError
  STDERR.puts "error: #{ex.message}"
  exit 1
end
