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
  %w[version sha256].zip([/\A  version "\d+\.\d+\.\d+"\n?\z/, /\A  sha256 "[0-9a-f]{64}"\n?\z/]).each do |key, shape|
    lines = text.lines.grep(/^\s*#{key}\b/)
    errors << "#{path}: needs exactly one well-formed `  #{key}` line" unless lines.size == 1 && lines.first.match?(shape)
  end
  errors << "#{path}: url must use \#{version}" unless text.match?(/^  url "https:\/\/.*\#\{version\}/)
end

abort errors.join("\n") unless errors.empty?
puts "#{casks.size} cask(s) ok"
