# Check every cask: it must parse, and the lines that update.yml rewrites must keep their shape.
require "rbconfig"

casks = Dir.glob("Casks/*.rb").sort
errors = casks.empty? ? ["no cask found in Casks/"] : []

casks.each do |path|
  unless system(RbConfig.ruby, "-c", path, out: File::NULL)
    errors << "#{path}: Ruby syntax error"
    next
  end
  text = File.read(path)
  token = File.basename(path, ".rb")
  errors << "#{path}: cask token must be #{token}" unless text.match?(/^cask "#{Regexp.escape(token)}" do$/)
  errors << "#{path}: needs one `  version \"X.Y.Z\"` line" unless text.scan(/^  version "\d+\.\d+\.\d+"$/).size == 1
  errors << "#{path}: needs one `  sha256` line with 64 hex digits" unless text.scan(/^  sha256 "[0-9a-f]{64}"$/).size == 1
  errors << "#{path}: url must use \#{version}" unless text.match?(/^  url "https:\/\/.*\#\{version\}/)
end

abort errors.join("\n") unless errors.empty?
puts "#{casks.size} cask(s) ok"
