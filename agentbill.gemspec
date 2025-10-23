require_relative 'lib/agentbill/version'

Gem::Specification.new do |spec|
  spec.name          = "agentbill"
  spec.version       = AgentBill::VERSION
  spec.authors       = ["AgentBill"]
  spec.email         = ["support@agentbill.com"]

  spec.summary       = "OpenTelemetry-based SDK for tracking AI agent usage and billing"
  spec.description   = "Automatically track and bill AI agent usage with zero-config instrumentation for OpenAI, Anthropic, and more"
  spec.homepage      = "https://github.com/agentbill/agentbill-ruby"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/agentbill/agentbill-ruby"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{\A(?:test|spec|features)/}) }
  end
  spec.require_paths = ["lib"]

  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
