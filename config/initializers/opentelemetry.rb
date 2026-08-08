# OpenTelemetry tracing for the conversational agent, exported to Langfuse.
#
# Every agent turn runs through ruby_llm (see LLM::Turn). This wires an
# OpenTelemetry instrumentation *around* ruby_llm, so each turn — system prompt,
# tool calls, model responses, tokens — is captured and shipped to Langfuse with
# NO change to the agent code. Both callers of LLM::Turn (the streaming Job and
# the AMG harness) get traced for free, the same way they already share the turn.
#
# Opt-in by credentials: with no Langfuse keys set this file does nothing — so
# fresh checkouts, CI and prod stay untouched until asked. Keys come from ENV
# first, then credentials, mirroring config/initializers/ruby_llm.rb.

langfuse_public = ENV.fetch("LANGFUSE_PUBLIC_KEY") { Rails.application.credentials.dig(:langfuse, :public_key) }
langfuse_secret = ENV.fetch("LANGFUSE_SECRET_KEY") { Rails.application.credentials.dig(:langfuse, :secret_key) }

if langfuse_public.present? && langfuse_secret.present? && !Rails.env.test?
  require "base64"
  require "opentelemetry/sdk"
  require "opentelemetry/exporter/otlp"
  require "opentelemetry-instrumentation-ruby_llm"

  # Langfuse ingests OTLP over HTTP with Basic auth (public:secret). EU region.
  langfuse_auth = Base64.strict_encode64("#{langfuse_public}:#{langfuse_secret}")

  OpenTelemetry::SDK.configure do |c|
    c.service_name = "fitmeal-agent"

    # capture_content records the LITERAL prompt and messages — personal data.
    # On outside production (dev runs on fake seeded data); off in prod until
    # deliberately turned on.
    c.use "OpenTelemetry::Instrumentation::RubyLLM", { capture_content: !Rails.env.production? }

    # BatchSpanProcessor ships spans in the background, so tracing adds no latency
    # to the user's turn.
    c.add_span_processor(
      OpenTelemetry::SDK::Trace::Export::BatchSpanProcessor.new(
        OpenTelemetry::Exporter::OTLP::Exporter.new(
          endpoint: "https://cloud.langfuse.com/api/public/otel/v1/traces",
          headers: {
            "Authorization" => "Basic #{langfuse_auth}",
            "x-langfuse-ingestion-version" => "4"
          }
        )
      )
    )
  end
end
