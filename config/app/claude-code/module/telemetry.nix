{
  programs.claude-code.settings.env = {
    CLAUDE_CODE_ENABLE_TELEMETRY = "1";
    CLAUDE_CODE_ENHANCED_TELEMETRY_BETA = "1";

    OTEL_METRICS_EXPORTER = "otlp";
    OTEL_LOGS_EXPORTER = "otlp";
    OTEL_TRACES_EXPORTER = "otlp";

    OTEL_EXPORTER_OTLP_PROTOCOL = "http/protobuf";
    OTEL_EXPORTER_OTLP_HEADERS = "X-Greptime-DB-Name=claude_code";
    OTEL_EXPORTER_OTLP_METRICS_ENDPOINT = "http://127.0.0.1:4000/v1/otlp/v1/metrics";
    OTEL_EXPORTER_OTLP_LOGS_ENDPOINT = "http://127.0.0.1:4000/v1/otlp/v1/logs";
    OTEL_EXPORTER_OTLP_TRACES_ENDPOINT = "http://127.0.0.1:4000/v1/otlp/v1/traces";
    OTEL_EXPORTER_OTLP_TRACES_HEADERS = "X-Greptime-Pipeline-Name=greptime_trace_v1";

    OTEL_METRICS_INCLUDE_VERSION = "true";
    OTEL_METRICS_INCLUDE_ENTRYPOINT = "true";
    OTEL_METRICS_INCLUDE_REPOSITORY = "true";

    OTEL_LOG_USER_PROMPTS = "1";
    OTEL_LOG_TOOL_DETAILS = "1";
    OTEL_LOG_TOOL_CONTENT = "1";
    OTEL_LOG_MANAGED_SETTINGS = "1";
  };
}
