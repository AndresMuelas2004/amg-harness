class AgentController < ApplicationController
  def show
    @chat = LLM::ChatFor.call(Current.user)
    @messages = @chat.messages
                     .where(role: %w[ user assistant ])
                     .where.not(content: [ nil, "" ])
                     .order(:id)
  end
end
