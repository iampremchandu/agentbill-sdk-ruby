require 'agentbill'
require 'openai'

# Initialize AgentBill with your API key
agentbill = AgentBill::Client.init({
  api_key: ENV['AGENTBILL_API_KEY'] || 'your-api-key',
  base_url: ENV['AGENTBILL_BASE_URL'],
  customer_id: 'customer-123',
  debug: true
})

# Wrap your OpenAI client
client = agentbill.wrap_openai(OpenAI::Client.new(
  access_token: ENV['OPENAI_API_KEY']
))

# Use OpenAI normally - tracking is automatic!
response = client.chat({
  model: 'gpt-4o-mini',
  messages: [
    { role: 'system', content: 'You are a helpful assistant.' },
    { role: 'user', content: 'What is the capital of France?' }
  ]
})

puts response['choices'][0]['message']['content']

# All usage (tokens, cost, latency) is automatically tracked to your AgentBill dashboard
