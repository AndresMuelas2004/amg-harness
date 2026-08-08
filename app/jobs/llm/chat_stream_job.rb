module LLM
  # Runs one agent turn for a chat: sets the acting user (jobs have no session),
  # streams the model's answer to the browser over Turbo, and lets acts_as persist
  # the messages. Streaming APPENDS each token delta into the live #answer_body
  # (tiny messages, "only what's new") rather than re-sending the whole answer per
  # token. Once complete, the final answer is rendered (server-side Markdown) and
  # appended to the conversation as a persisted bubble.
  class ChatStreamJob < ApplicationJob
    def perform(chat)
      Current.user = chat.user
      first = true

      # The turn itself (model, temperature, instructions, tools, the tool loop)
      # is defined in LLM::Turn — shared verbatim with the AMG harness. Here we
      # only stream: the first token clears the thinking indicator; the rest append.
      LLM::Turn.call(chat) do |chunk|
        next if chunk.content.blank?

        first ? start_answer(chat, chunk.content) : append_answer(chat, chunk.content)
        first = false
      end

      commit_answer(chat)
    rescue StandardError => e
      # Any failure must reach the user and stop the thinking indicator — never
      # leave the turn hanging.
      Rails.logger.error("[agent] #{e.class}: #{e.message}\n#{Array(e.backtrace).first(5).join("\n")}")
      stream_failure(chat)
    ensure
      Current.reset
    end

    private

    def start_answer(chat, text)
      Turbo::StreamsChannel.broadcast_update_to(
        [ chat, :messages ], target: "answer_body", html: ERB::Util.html_escape(text)
      )
    end

    def append_answer(chat, text)
      Turbo::StreamsChannel.broadcast_append_to(
        [ chat, :messages ], target: "answer_body", html: ERB::Util.html_escape(text)
      )
    end

    def commit_answer(chat)
      message = last_answer(chat)
      if message
        Turbo::StreamsChannel.broadcast_before_to(
          [ chat, :messages ], target: "answer_stream",
          partial: "messages/message", locals: { message: message }
        )
      end
      clear_stream(chat)
    end

    def stream_failure(chat)
      Turbo::StreamsChannel.broadcast_replace_to(
        [ chat, :messages ], target: "answer_stream", partial: "messages/error"
      )
    end

    def clear_stream(chat)
      Turbo::StreamsChannel.broadcast_replace_to(
        [ chat, :messages ], target: "answer_stream",
        html: %(<div id="answer_stream"></div>).html_safe
      )
    end

    def last_answer(chat)
      chat.messages.where(role: "assistant").where.not(content: [ nil, "" ]).order(:id).last
    end
  end
end
