require "test_helper"

class Zakat::AssistantEntryTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @admin.update!(ai_enabled: true, preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    sign_in @admin
  end

  test "the Zakat pages offer the assistant when it can run" do
    User.any_instance.stubs(:ai_available?).returns(true)
    Ai.stubs(:available?).returns(true)

    get zakat_url

    assert_response :success
    assert_select "a[href='#{new_chat_path(topic: "zakat")}']", text: /#{I18n.t("zakat.shared.ask_assistant")}/
  end

  test "no assistant entry when the member turned AI off" do
    @admin.update!(ai_enabled: false)
    Ai.stubs(:available?).returns(true)

    get zakat_url

    assert_response :success
    assert_select "a[href='#{new_chat_path(topic: "zakat")}']", count: 0
  end

  test "no assistant entry when chat is not available" do
    User.any_instance.stubs(:ai_available?).returns(true)
    Ai.stubs(:available?).returns(false)

    get zakat_url

    assert_select "a[href='#{new_chat_path(topic: "zakat")}']", count: 0
  end

  test "the chat starts with a Zakat question the member can edit" do
    get new_chat_url(topic: "zakat")

    assert_response :success
    assert_select "textarea[name='chat[content]']", text: I18n.t("zakat.shared.assistant_prompt").squish
  end
end
