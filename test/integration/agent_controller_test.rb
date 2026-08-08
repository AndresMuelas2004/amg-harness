require "test_helper"

class AgentControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    get agent_path

    assert_redirected_to new_registration_path
  end

  test "shows the empty state when the conversation has no messages" do
    sign_in_as users(:one)

    get agent_path

    assert_response :success
    assert_select "#agent_empty h2.agent-empty__title", text: I18n.t("agent.show.empty_title")
  end

  test "shows an active composer that posts to the agent" do
    sign_in_as users(:one)

    get agent_path

    assert_select "form.composer[action=?]", messages_path
    assert_select "form.composer input[name=content]:not([disabled])"
  end

  test "renders the conversation and hides the empty state when there are messages" do
    sign_in_as users(:one)
    chat = LLM::ChatFor.call(users(:one))
    chat.create_user_message("¿Cuántas calorías llevo?")
    chat.messages.create!(role: "assistant", content: "Llevas 500 kcal.")

    get agent_path

    assert_response :success
    assert_select ".msg--user .msg__bubble", text: /Cuántas calorías/
    assert_select ".msg--assistant .msg__bubble", text: /500 kcal/
    assert_select "#agent_empty", false
  end

  test "leads back to home" do
    sign_in_as users(:one)

    get agent_path

    assert_select ".topbar__btn[href=?]", root_path
  end

  test "renders under the shell without a bottom bar" do
    sign_in_as users(:one)

    get agent_path

    assert_select ".sidebar"
    assert_select ".bottom-bar", false
  end

  test "subscribes to the chat stream through a permanent source watched for resync" do
    sign_in_as users(:one)

    get agent_path

    assert_select ".agent[data-controller=?]", "auto-scroll resync" do
      assert_select "turbo-cable-stream-source#chat_stream[data-resync-target=source][data-turbo-permanent]"
    end
  end

  test "opts the screen into morph refreshes that preserve scroll" do
    sign_in_as users(:one)

    get agent_path

    assert_select "head meta[name=turbo-refresh-method][content=morph]"
    assert_select "head meta[name=turbo-refresh-scroll][content=preserve]"
  end

  test "keeps the composer permanent so a resync never wipes typed text" do
    sign_in_as users(:one)

    get agent_path

    assert_select "form.composer#composer[data-turbo-permanent]"
  end

  test "keeps the thinking indicator up while a turn is pending" do
    sign_in_as users(:one)
    chat = LLM::ChatFor.call(users(:one))
    chat.create_user_message("Hola")

    get agent_path

    assert_select "#answer_stream #answer_body .dots"
  end

  test "renders an idle stream target once the turn is answered" do
    sign_in_as users(:one)
    chat = LLM::ChatFor.call(users(:one))
    chat.create_user_message("Hola")
    chat.messages.create!(role: "assistant", content: "¡Hola!")

    get agent_path

    assert_select "#answer_stream"
    assert_select "#answer_stream .dots", false
  end
end
