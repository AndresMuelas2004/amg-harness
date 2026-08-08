module MessagesHelper
  # The agent answers in Markdown; render it to a safe subset of HTML. Raw HTML in
  # the model's output is filtered, then the result is sanitized to an allowlist —
  # belt and suspenders, since the content is model-generated.
  RENDERER = Redcarpet::Markdown.new(
    Redcarpet::Render::HTML.new(filter_html: true, no_styles: true, safe_links_only: true, hard_wrap: true),
    no_intra_emphasis: true, fenced_code_blocks: true, autolink: true, tables: true, strikethrough: true
  )
  ALLOWED_TAGS = %w[ p br strong em del ul ol li code pre blockquote a h1 h2 h3 h4 table thead tbody tr th td ].freeze
  ALLOWED_ATTRIBUTES = %w[ href ].freeze

  def markdown(text)
    return "" if text.blank?

    sanitize(RENDERER.render(text), tags: ALLOWED_TAGS, attributes: ALLOWED_ATTRIBUTES)
  end
end
