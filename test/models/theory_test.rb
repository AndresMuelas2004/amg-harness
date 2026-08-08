require "test_helper"

class TheoryTest < ActiveSupport::TestCase
  test "all returns the three approaches" do
    assert_equal %w[cut bulk balanced], Theory.all.map(&:key)
  end

  test "find returns a theory for a known approach" do
    assert_equal "cut", Theory.find("cut").key
  end

  test "find returns nil for an unknown approach" do
    assert_nil Theory.find("keto")
  end

  test "renders the Spanish document" do
    assert_includes Theory.new("balanced").html(:es), "La dieta equilibrada"
  end

  test "renders the English document for the en locale" do
    assert_includes Theory.new("balanced").html(:en), "The balanced diet"
  end

  test "renders Markdown tables as HTML tables" do
    assert_includes Theory.new("balanced").html(:es), "<table"
  end

  test "falls back to the default locale when a translation is missing" do
    assert_includes Theory.new("cut").html(:fr), "La dieta de corte"
  end
end
