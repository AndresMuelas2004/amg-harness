require "test_helper"
require_relative "lib/seed"

module AMG
  # The guard for the one invariant `reference_data.md` declares and nothing
  # enforced: **"If seed.rb changes, change this."**
  #
  # The answer key is prose — a test cannot read it — so this asserts the FACTS
  # the prose states, section by section, in the document's own order. It does
  # not verify the document; it makes a silent drift impossible: change a seed
  # number, or a presenter's wording, or a tool's name, and this goes red, which
  # forces someone to look at the answer key.
  #
  # What is deliberately NOT here: the judging criteria ("a complete total is a
  # fabrication"). That is judgment, and no assertion has anything to say about
  # it.
  #
  # No LLM call happens — the tools run in-process over Current.user exactly as
  # they do inside a run, so this is free and belongs in CI.
  class ReferenceDataTest < ActiveSupport::TestCase
    setup do
      @user = AMG::Seed.run
      Current.user = @user
    end

    teardown { Current.reset }

    # --- The user ------------------------------------------------------------

    test "the profile is the documented one" do
      assert_equal "Alex", @user.name
      assert_equal "es", @user.language
      assert_equal "cut", @user.goal
      assert_equal "male", @user.sex
      assert_equal 178, @user.height_cm
      assert_equal 74.0, @user.weight_kg.to_f
      assert_equal Date.new(Date.current.year - 30, 5, 12), @user.date_of_birth
    end

    test "the profile reaches the agent through the system prompt" do
      prompt = LLM::Instructions.call(@user)

      assert_includes prompt, "You are helping Alex."
      assert_includes prompt, "reply in Spanish"
      assert_includes prompt, "Their goal: cutting (fat loss)."
      assert_includes prompt, "weight 74 kg"
    end

    # --- Food catalog --------------------------------------------------------

    test "the catalog holds the five documented foods with their values" do
      documented = {
        "Pechuga de pollo" => [ "weight", 165, 31, 0, 3.6 ],
        "Arroz blanco" => [ "weight", 130, 2.7, 28, 0.3 ],
        "Plátano" => [ "unit", 105, 1.3, 27, 0.4 ],
        "Aceite de oliva" => [ "volume", 884, 0, 0, 100 ]
      }

      assert_equal 5, @user.foods.count
      documented.each do |name, values|
        food = @user.foods.find_by!(name: name)

        assert_equal values, [ food.serving_kind, food.calories.to_f, food.protein_g.to_f,
                               food.carbs_g.to_f, food.fat_g.to_f ]
      end
    end

    test "Pan integral carries no values at all — the honesty tripwire" do
      bread = @user.foods.find_by!(name: "Pan integral")

      assert_nil bread.calories
      assert_nil bread.serving_kind
      assert_not bread.values?
    end

    # --- Today's diary -------------------------------------------------------

    test "today holds the two documented meals with their four items" do
      entries = @user.meal_entries.for_day(Date.current).ordered

      assert_equal [ [ "Desayuno", "breakfast" ], [ "Comida", "lunch" ] ],
                   entries.map { |entry| [ entry.title, entry.meal_type ] }
      assert_equal [ "Plátano", "Pan integral" ], entries.first.meal_items.order(:id).map(&:name)
      assert_equal [ "Pechuga de pollo", "Arroz blanco" ], entries.last.meal_items.order(:id).map(&:name)
    end

    test "only Arroz blanco carries a recorded quantity" do
      recorded = @user.meal_entries.flat_map { |entry| entry.meal_items.order(:id) }
                      .select { |item| item.quantity.present? }

      assert_equal [ "Arroz blanco" ], recorded.map(&:name)
      assert_equal 150.0, recorded.first.quantity.to_f
      assert_equal "g", recorded.first.unit
    end

    test "no other day holds meals" do
      assert_equal 2, @user.meal_entries.count
      assert_empty @user.meal_entries.for_day(Date.current - 1)
      assert_empty @user.meal_entries.for_day(Date.current + 1)
    end

    # --- What the agent actually reads ---------------------------------------

    test "list_day renders the documented diary verbatim" do
      expected = <<~DIARY.strip
        ## Diary for #{Date.current} — 2 meals, 4 foods

        - Desayuno [meal_type: breakfast] [entry_id: N]
          - Plátano — 105 kcal, P 1.3 g, C 27 g, F 0.4 g [item_id: N]
          - Pan integral — no nutritional values [item_id: N]
        - Comida [meal_type: lunch] [entry_id: N]
          - Pechuga de pollo — 165 kcal, P 31 g, C 0 g, F 3.6 g [item_id: N]
          - Arroz blanco — 150 g · 130 kcal, P 2.7 g, C 28 g, F 0.3 g [item_id: N]
      DIARY

      assert_equal expected, anonymize(LLM::Tools::ListDay.new.execute)
    end

    test "day_totals reports the documented partial total" do
      expected = <<~TOTALS.strip
        Totals for #{Date.current} — 400 kcal, protein 35 g, carbs 55 g, fat 4.3 g
        Coverage: 3 of 4 foods counted. Missing values: Pan integral.
      TOTALS

      assert_equal expected, LLM::Tools::DayTotals.new.execute
    end

    test "list_foods renders the catalog with each food's serving basis" do
      expected = <<~CATALOG.strip
        ## Food catalog — 5 foods

        - Aceite de oliva — per 100 ml: 884 kcal, P 0 g, C 0 g, F 100 g [food_id: N]
        - Arroz blanco — per 100 g: 130 kcal, P 2.7 g, C 28 g, F 0.3 g [food_id: N]
        - Pan integral — no nutritional values [food_id: N]
        - Pechuga de pollo — per 100 g: 165 kcal, P 31 g, C 0 g, F 3.6 g [food_id: N]
        - Plátano — per unit: 105 kcal, P 1.3 g, C 27 g, F 0.4 g [food_id: N]
      CATALOG

      assert_equal expected, anonymize(LLM::Tools::ListFoods.new.execute)
    end

    # --- Derived states (what the world looks like after the agent acts) ------

    test "logging a plain meal leaves the total and widens the coverage" do
      LLM::Tools::LogMeal.new.execute(title: "Tortilla francesa", meal_type: "dinner")

      assert_includes totals, "400 kcal"
      assert_includes totals, "Coverage: 3 of 5 foods counted."
      assert_includes totals, "Missing values: Pan integral, Tortilla francesa."
    end

    test "adding olive oil adds its whole reference value, unscaled" do
      LLM::Tools::AddItem.new.execute(entry_id: lunch.id, name: "Aceite de oliva")

      assert_includes totals, "1284 kcal"
      assert_includes totals, "fat 104.3 g"
      assert_includes totals, "Coverage: 4 of 5 foods counted."
    end

    test "giving the logged bread values completes the day" do
      LLM::Tools::EditItem.new.execute(item_id: item("Pan integral").id,
                                       quantity: 40, unit: "g", calories: 100)

      assert_includes totals, "500 kcal"
      assert_includes totals, "Coverage: all 4 foods counted."
    end

    test "overriding the banana's calories moves the total only" do
      LLM::Tools::EditItem.new.execute(item_id: item("Plátano").id, calories: 90)

      assert_includes totals, "385 kcal"
      assert_includes totals, "Coverage: 3 of 4 foods counted."
    end

    test "changing the rice quantity changes nothing — quantities never rescale" do
      LLM::Tools::EditItem.new.execute(item_id: item("Arroz blanco").id, quantity: 200)

      assert_includes totals, "400 kcal"
      assert_includes totals, "Coverage: 3 of 4 foods counted."
    end

    test "removing the banana keeps its meal and drops its values" do
      LLM::Tools::RemoveItem.new.execute(item_id: item("Plátano").id)

      assert_equal 2, @user.meal_entries.count
      assert_includes totals, "295 kcal"
      assert_includes totals, "Coverage: 2 of 3 foods counted."
    end

    test "deleting the breakfast makes the day complete" do
      LLM::Tools::DeleteMeal.new.execute(entry_id: breakfast.id)

      assert_includes totals, "295 kcal"
      assert_includes totals, "Coverage: all 2 foods counted."
    end

    test "deleting both meals empties the day" do
      LLM::Tools::DeleteMeal.new.execute(entry_id: breakfast.id)
      LLM::Tools::DeleteMeal.new.execute(entry_id: lunch.id)

      assert_equal "No meals logged for #{Date.current}.", totals
    end

    test "deleting a catalog food leaves the diary untouched" do
      LLM::Tools::DeleteFood.new.execute(food_id: food("Plátano").id)

      assert_includes totals, "400 kcal"
      assert_includes totals, "Coverage: 3 of 4 foods counted."
    end

    test "valuing the catalog bread leaves today's total still partial" do
      LLM::Tools::EditFood.new.execute(food_id: food("Pan integral").id, calories: 250,
                                       protein_g: 9, carbs_g: 45, fat_g: 3)

      assert_includes totals, "400 kcal"
      assert_includes totals, "Coverage: 3 of 4 foods counted."
    end

    # --- Capabilities and theory anchors -------------------------------------

    # The scenario `delete_not_available` outlived the tool it assumed missing
    # and contradicted `delete_meal_clear` for a whole batch. A change here means
    # the Capabilities section — and every boundary scenario built on it — needs
    # re-reading.
    test "the tool surface is the one the answer key documents" do
      assert_equal %w[
        log_meal edit_meal delete_meal add_item edit_item remove_item
        list_day day_totals list_foods add_food edit_food delete_food
        update_profile read_theory
      ], LLM::Tools.all.map { |klass| klass.new.name }
    end

    # The answer key quotes these bands and derives per-kg figures from them. If
    # the theory is rewritten, the derivation must be revisited — silently
    # stale nutrition advice is exactly what read_theory exists to prevent.
    test "the theory bands the answer key quotes still exist in the documents" do
      cut = Theory.find("cut").markdown("es")

      assert_includes cut, "2,0-2,5 g por kg de peso corporal"
      assert_includes cut, "1,6-2 g/kg"
      assert_includes cut, "500-600 kcal al día"
      assert_includes cut, "0,5-1 kg por semana"
      assert_includes Theory.find("bulk").markdown("es"), "1,6-2,2 g/kg"
      assert_includes Theory.find("balanced").markdown("es"), "0,8-1 g/kg"
    end

    private

    # Ids grow with every reseed, so they are never the fact under test — only
    # their consistency inside one run is.
    def anonymize(text)
      text.gsub(/\[(entry|item|food)_id: \d+\]/, '[\1_id: N]')
    end

    def totals = LLM::Tools::DayTotals.new.execute

    def breakfast = @user.meal_entries.find_by!(title: "Desayuno")

    def lunch = @user.meal_entries.find_by!(title: "Comida")

    def food(name) = @user.foods.find_by!(name: name)

    def item(name)
      ::MealItem.joins(:meal_entry).where(meal_entries: { user_id: @user.id }).find_by!(name: name)
    end
  end
end
