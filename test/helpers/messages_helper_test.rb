require "test_helper"

class MessagesHelperTest < ActionView::TestCase
  test "renders markdown to HTML" do
    assert_equal "<p>Llevas <strong>500</strong> kcal.</p>\n", markdown("Llevas **500** kcal.")
  end

  test "renders a list" do
    html = markdown("- Pollo\n- Arroz")

    assert_includes html, "<li>Pollo</li>"
    assert_includes html, "<li>Arroz</li>"
  end

  test "strips raw HTML from the model's output" do
    html = markdown("Hola <script>alert(1)</script>")

    assert_not_includes html, "<script>"
  end

  test "is blank for empty content" do
    assert_equal "", markdown(nil)
    assert_equal "", markdown("")
  end
end
