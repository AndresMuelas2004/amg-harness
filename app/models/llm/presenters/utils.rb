module LLM
  module Presenters
    # Shared formatting facts for tool responses. One place decides how numbers
    # and ids render, so every tool describes the same thing the same way.
    module Utils
      extend self

      # "%g" drops trailing zeros. Never call this with a value that doesn't
      # exist — absence is named or omitted, not rendered as 0.
      def fmt(number)
        format("%g", number.to_f)
      end

      def id_tag(kind, id)
        "[#{kind}_id: #{id}]"
      end
    end
  end
end
