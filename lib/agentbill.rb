require 'net/http'
require 'json'
require 'securerandom'
require_relative 'agentbill/version'
require_relative 'agentbill/tracer'

module AgentBill
  class Client
    attr_reader :config, :tracer

    def initialize(config)
      @config = config
      @tracer = Tracer.new(config)
    end

    def self.init(config)
      new(config)
    end

    def wrap_openai(client)
      original_method = client.method(:chat)
      
      client.define_singleton_method(:chat) do |params|
        start_time = Time.now
        
        span = @tracer.start_span('openai.chat.completion', {
          'model' => params[:model] || 'unknown',
          'provider' => 'openai'
        })
        
        begin
          response = original_method.call(params)
          
          latency = ((Time.now - start_time) * 1000).round
          span.set_attributes({
            'response.prompt_tokens' => response.dig(:usage, :prompt_tokens),
            'response.completion_tokens' => response.dig(:usage, :completion_tokens),
            'response.total_tokens' => response.dig(:usage, :total_tokens),
            'latency_ms' => latency
          })
          span.set_status(0)
          
          response
        rescue => e
          span.set_status(1, e.message)
          raise
        ensure
          span.finish
        end
      end
      
      client
    end

    def wrap_anthropic(client)
      original_method = client.method(:messages)
      
      client.define_singleton_method(:messages) do |params|
        start_time = Time.now
        
        span = @tracer.start_span('anthropic.message', {
          'model' => params[:model] || 'unknown',
          'provider' => 'anthropic'
        })
        
        begin
          response = original_method.call(params)
          
          latency = ((Time.now - start_time) * 1000).round
          span.set_attributes({
            'response.input_tokens' => response.dig(:usage, :input_tokens),
            'response.output_tokens' => response.dig(:usage, :output_tokens),
            'latency_ms' => latency
          })
          span.set_status(0)
          
          response
        rescue => e
          span.set_status(1, e.message)
          raise
        ensure
          span.finish
        end
      end
      
      client
    end

    def track_signal(event_name:, revenue: 0, data: {})
      uri = URI("#{@config[:base_url] || 'https://bgwyprqxtdreuutzpbgw.supabase.co'}/functions/v1/record-signals")
      
      payload = {
        event_name: event_name,
        revenue: revenue,
        customer_id: @config[:customer_id],
        timestamp: Time.now.to_i,
        data: data
      }
      
      begin
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true
        
        request = Net::HTTP::Post.new(uri.path)
        request['Authorization'] = "Bearer #{@config[:api_key]}"
        request['Content-Type'] = 'application/json'
        request.body = payload.to_json
        
        response = http.request(request)
        
        if @config[:debug]
          puts "[AgentBill] Signal tracked: #{event_name}, revenue: $#{revenue}"
        end
      rescue => e
        if @config[:debug]
          puts "[AgentBill] Failed to track signal: #{e.message}"
        end
      end
    end

    def flush
      @tracer.flush
    end
  end
end
