require "test_helper"

class MessagesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "requires authentication" do
    post messages_path, params: { content: "hola" }

    assert_redirected_to new_registration_path
  end

  test "appends the user's message and enqueues the agent turn" do
    sign_in_as users(:one)

    assert_difference -> { Message.where(role: "user").count }, 1 do
      assert_enqueued_with(job: LLM::ChatStreamJob) do
        post messages_path, params: { content: "¿Cuántas calorías llevo?" }, as: :turbo_stream
      end
    end

    assert_response :success
  end

  test "scopes the message to the signed-in user's own chat" do
    sign_in_as users(:one)

    post messages_path, params: { content: "hola" }, as: :turbo_stream

    assert_equal users(:one), Message.where(role: "user").order(:id).last.chat.user
  end

  test "ignores a blank message" do
    sign_in_as users(:one)

    assert_no_difference -> { Message.count } do
      assert_no_enqueued_jobs do
        post messages_path, params: { content: "   " }, as: :turbo_stream
      end
    end
  end
end
