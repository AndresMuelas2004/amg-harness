class MessagesController < ApplicationController
  # Sends a message to the agent. Thin: append the user's message to today's chat
  # and hand the turn to the streaming job. The user's bubble + a thinking
  # indicator come back immediately as a Turbo Stream; the answer streams in over
  # the cable subscription.
  def create
    @chat = LLM::ChatFor.call(Current.user)
    content = params[:content].to_s.strip

    if content.present?
      @message = @chat.create_user_message(content)
      LLM::ChatStreamJob.perform_later(@chat)
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to agent_path }
    end
  end
end
