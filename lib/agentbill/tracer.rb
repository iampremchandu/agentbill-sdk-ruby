require 'net/http'
require 'json'
require 'securerandom'

module AgentBill
  class Span
    attr_accessor :name, :trace_id, :span_id, :attributes, :start_time, :end_time, :status

    def initialize(name, trace_id, span_id, attributes)
      @name = name
      @trace_id = trace_id
      @span_id = span_id
      @attributes = attributes
      @start_time = (Time.now.to_f * 1_000_000_000).to_i
      @end_time = nil
      @status = { code: 0 }
    end

    def set_attributes(attrs)
      @attributes.merge!(attrs)
    end

    def set_status(code, message = '')
      @status = { code: code, message: message }
    end

    def finish
      @end_time = (Time.now.to_f * 1_000_000_000).to_i
    end
  end

  class Tracer
    def initialize(config)
      @config = config
      @base_url = config[:base_url] || 'https://uenhjwdtnxtchlmqarjo.supabase.co'
      @api_key = config[:api_key]
      @customer_id = config[:customer_id]
      @debug = config[:debug] || false
      @spans = []
    end

    def start_span(name, attributes)
      trace_id = SecureRandom.hex(16)
      span_id = SecureRandom.hex(8)

      attributes['service.name'] = 'agentbill-ruby-sdk'
      attributes['customer.id'] = @customer_id if @customer_id

      span = Span.new(name, trace_id, span_id, attributes)
      @spans << span
      span
    end

    def flush
      return if @spans.empty?

      payload = build_otlp_payload
      uri = URI("#{@base_url}/functions/v1/otel-collector")

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true

      request = Net::HTTP::Post.new(uri.path)
      request['Authorization'] = "Bearer #{@api_key}"
      request['Content-Type'] = 'application/json'
      request.body = payload.to_json

      response = http.request(request)

      puts "AgentBill flush: #{response.code}" if @debug

      @spans.clear if response.code.to_i == 200
    rescue => e
      puts "AgentBill flush error: #{e.message}" if @debug
    end

    private

    def build_otlp_payload
      {
        resourceSpans: [{
          resource: {
            attributes: [
              { key: 'service.name', value: { stringValue: 'agentbill-ruby-sdk' } },
              { key: 'service.version', value: { stringValue: '1.0.0' } }
            ]
          },
          scopeSpans: [{
            scope: { name: 'agentbill', version: '1.0.0' },
            spans: @spans.map { |span| span_to_otlp(span) }
          }]
        }]
      }
    end

    def span_to_otlp(span)
      {
        traceId: span.trace_id,
        spanId: span.span_id,
        name: span.name,
        kind: 1,
        startTimeUnixNano: span.start_time.to_s,
        endTimeUnixNano: (span.end_time || (Time.now.to_f * 1_000_000_000).to_i).to_s,
        attributes: span.attributes.map { |k, v| { key: k, value: value_to_otlp(v) } },
        status: span.status
      }
    end

    def value_to_otlp(value)
      case value
      when String
        { stringValue: value }
      when Integer, Float
        { intValue: value.to_i }
      when TrueClass, FalseClass
        { boolValue: value }
      else
        { stringValue: value.to_s }
      end
    end
  end
end
