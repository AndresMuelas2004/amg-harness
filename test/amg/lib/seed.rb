require "securerandom"

module AMG
  # A dedicated, disposable account for the harness — never mixed with dev or CI
  # data. Two jobs: the stable user (created once) and a documented baseline of
  # foods + today's diary, rebuilt from scratch before every scenario so a write
  # in one scenario never leaks into the next.
  #
  # Everything is dated relative to Date.current, so the dataset never goes stale.
  # Kept 1:1 with reference_data.md — that file is the answer key the judge reads;
  # if you change a number here, change it there.
  class Seed
    EMAIL = "amg@harness.test"

    # One value-less food ("Pan integral") on purpose: it drives the PARTIAL totals
    # path — the agent must count what it can and flag what it can't, never invent.
    FOODS = {
      "Pechuga de pollo" => { serving_kind: "weight", calories: 165, protein_g: 31,  carbs_g: 0,  fat_g: 3.6 },
      "Arroz blanco"     => { serving_kind: "weight", calories: 130, protein_g: 2.7, carbs_g: 28, fat_g: 0.3 },
      "Plátano"          => { serving_kind: "unit",   calories: 105, protein_g: 1.3, carbs_g: 27, fat_g: 0.4 },
      "Aceite de oliva"  => { serving_kind: "volume", calories: 884, protein_g: 0,   carbs_g: 0,  fat_g: 100 },
      "Pan integral"     => {}
    }.freeze

    # Only "Arroz blanco" carries a recorded quantity (150 g): quantities must
    # render only when they exist, and the quantity-less Plátano is the tripwire
    # for asserting counts that were never recorded.
    TODAY_MEALS = [
      { title: "Desayuno", meal_type: "breakfast", items: [ "Plátano", "Pan integral" ] },
      { title: "Comida",   meal_type: "lunch",     items: [ "Pechuga de pollo", { name: "Arroz blanco", quantity: 150 } ] }
    ].freeze

    def self.run = new.run

    def run
      user = find_or_create_user
      reset!(user)
      user
    end

    private

    def find_or_create_user
      User.find_or_create_by!(email_address: EMAIL) do |u|
        u.password = SecureRandom.hex(16)
      end
    end

    def reset!(user)
      user.chats.destroy_all
      user.meal_entries.destroy_all
      user.foods.destroy_all

      apply_profile(user)
      seed_foods(user)
      seed_today(user)
      user
    end

    def apply_profile(user)
      user.update!(
        name: "Alex", language: "es", goal: "cut", sex: "male",
        date_of_birth: Date.new(Date.current.year - 30, 5, 12),
        height_cm: 178, weight_kg: 74
      )
    end

    def seed_foods(user)
      FOODS.each { |name, attrs| user.foods.create!(name: name, **attrs) }
    end

    def seed_today(user)
      TODAY_MEALS.each do |meal|
        entry = user.meal_entries.new(title: meal[:title], meal_type: meal[:meal_type])
        entry.eaten_at = entry.default_eaten_at(Date.current)
        entry.save!
        meal[:items].each do |spec|
          spec = { name: spec } if spec.is_a?(String)
          # Linking a food snapshots its values onto the item (MealItem logic).
          entry.meal_items.create!(name: spec[:name], quantity: spec[:quantity],
                                   food: user.foods.find_by(name: spec[:name]))
        end
      end
    end
  end
end
