# AgentBill Ruby SDK

OpenTelemetry-based SDK for automatically tracking and billing AI agent usage.

## Installation

### From GitHub (Recommended)
```ruby
# In your Gemfile
gem 'agentbill', git: 'https://github.com/YOUR-ORG/agentbill-ruby.git'
```

### From RubyGems
```ruby
# In your Gemfile
gem 'agentbill'
```

Then execute:
```bash
bundle install
```

### From Source
```bash
git clone https://github.com/YOUR-ORG/agentbill-ruby.git
cd agentbill-ruby
gem build agentbill.gemspec
gem install agentbill-1.0.0.gem
```

## File Structure

```
agentbill-ruby/
├── README.md
├── agentbill.gemspec
├── lib/
│   ├── agentbill.rb
│   ├── agentbill/
│   │   ├── tracer.rb
│   │   └── version.rb
└── examples/
    └── basic_usage.rb
```

## Quick Start

```ruby
require 'agentbill'
require 'openai'

# Initialize AgentBill
agentbill = AgentBill::Client.init({
  api_key: 'your-api-key',
  customer_id: 'customer-123',
  debug: true
})

# Wrap your OpenAI client
client = agentbill.wrap_openai(OpenAI::Client.new(
  access_token: 'sk-...'
))

# Use normally - all calls are automatically tracked!
response = client.chat({
  model: 'gpt-4',
  messages: [{ role: 'user', content: 'Hello!' }]
})
```

## Features

- ✅ Zero-config instrumentation
- ✅ Accurate token & cost tracking
- ✅ Multi-provider support (OpenAI, Anthropic)
- ✅ Rich metadata capture
- ✅ OpenTelemetry-based

## Configuration

```ruby
config = {
  api_key: 'your-api-key',        # Required
  base_url: 'https://...',         # Optional
  customer_id: 'customer-123',     # Optional
  debug: true                       # Optional
}

agentbill = AgentBill::Client.init(config)
```

## Publishing to RubyGems

### Prerequisites
1. Create a RubyGems account at https://rubygems.org/sign_up
2. Get your API key: `gem signin`

### Publishing Steps
```bash
# Build the gem
gem build agentbill.gemspec

# Push to RubyGems
gem push agentbill-1.0.0.gem
```

## GitHub Repository Setup

1. Create repository: `agentbill-ruby`
2. Push all files from `lib/` directory
3. Tag releases: `git tag v1.0.0 && git push origin v1.0.0`

## License

MIT
