# Split contacts by mail provider from the MX host you looked up for each address.
module MxProviderSplit
  VERSION = "1.0.0"

  # Provider labels, checked in order against the MX host name.
  RULES = [
    {"google", ["aspmx.l.google.com", ".googlemail.com", ".google.com"]},
    {"microsoft", [".mail.protection.outlook.com", ".outlook.com"]},
    {"gateway", [".pphosted.com", ".mimecast.com", ".barracudanetworks.com", ".iphmx.com"]},
  ]

  def self.provider(mx : String) : String
    h = mx.strip.downcase.chomp(".")
    return "no mx" if h.empty?
    RULES.each do |(label, needles)|
      needles.each do |n|
        return label if n.starts_with?(".") ? h.ends_with?(n) || h == n[1..] : h == n
      end
    end
    "other"
  end

  def self.split(text : String) : Hash(String, Array(String))
    lines = text.lines.map(&.strip).reject(&.empty?)
    raise ArgumentError.new("empty input") if lines.empty?
    head = lines.shift.split(",").map(&.strip)
    ei = head.index("email") || raise ArgumentError.new("missing column: email")
    mi = head.index("mx_host") || raise ArgumentError.new("missing column: mx_host")
    out = Hash(String, Array(String)).new { |h, k| h[k] = [] of String }
    lines.each do |l|
      f = l.split(",").map(&.strip)
      out[provider(f[mi]? || "")] << f[ei]
    end
    out
  end

  def self.render(groups : Hash(String, Array(String))) : String
    total = groups.values.sum(&.size)
    String.build do |s|
      s << "provider".ljust(12) << "contacts".rjust(9) << "share".rjust(8) << "\n"
      (%w(google microsoft gateway other) + ["no mx"]).each do |k|
        n = groups.has_key?(k) ? groups[k].size : 0
        s << k.ljust(12) << n.to_s.rjust(9) << ("%.1f%%" % (total == 0 ? 0.0 : n * 100.0 / total)).rjust(8) << "\n"
      end
      main = (groups["google"]?.try(&.size) || 0) + (groups["microsoft"]?.try(&.size) || 0)
      s << "total #{total}, on Google or Microsoft mail #{main}\n"
    end
  end
end
