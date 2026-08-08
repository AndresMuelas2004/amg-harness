# Fixed, read-only nutrition theory (requirements-v1 §Theory, US-05). Not an
# Active Record model: the three approaches are Markdown documents under
# app/content/theory/, one file per language (e.g. cut.es.md). A Theory wraps one
# approach and renders its document to HTML for a locale.
class Theory
  KEYS = %w[cut bulk balanced].freeze
  DIR = Rails.root.join("app/content/theory")

  # Tags kramdown emits for our documents; the view sanitizes against this list.
  # The content is our own static files, but rendering through `sanitize` keeps
  # Brakeman green and guards against a malformed document.
  HTML_TAGS = %w[
    h1 h2 h3 h4 h5 h6 p ul ol li blockquote strong em a code pre
    table thead tbody tr th td hr br del
  ].freeze

  attr_reader :key

  def self.all
    KEYS.map { |key| new(key) }
  end

  # A Theory for a known approach, or nil for anything else.
  def self.find(key)
    new(key) if KEYS.include?(key)
  end

  def initialize(key)
    @key = key
  end

  # The approach document rendered to HTML for `locale`, falling back to the
  # default locale when that translation is missing.
  def html(locale = I18n.locale)
    Kramdown::Document.new(source(locale)).to_html
  end

  # The raw approach document — what the agent reads; the HTML is for screens.
  def markdown(locale = I18n.locale)
    source(locale)
  end

  private
    def source(locale)
      path = DIR.join("#{key}.#{locale}.md")
      path = DIR.join("#{key}.#{I18n.default_locale}.md") unless path.exist?
      path.read
    end
end
