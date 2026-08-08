# Development seed: one account with a little data so `bin/setup` lands on a
# usable, populated app. Idempotent — safe to run repeatedly.

user = User.find_or_create_by!(email_address: "user@test.com") do |u|
  u.password = "11111111"
  u.name = "Dev"
  u.language = "es"
  u.goal = "balanced"
end

# A small private food catalog (matched by name, so re-running won't duplicate).
# One food is just a name, to exercise the "values optional" path.
foods = {
  "Salmón fresco"   => { serving_kind: "weight", calories: 208, protein_g: 20,  carbs_g: 0,   fat_g: 13 },
  "Arroz blanco"    => { serving_kind: "weight", calories: 130, protein_g: 2.7, carbs_g: 28,  fat_g: 0.3 },
  "Yogur natural"   => { serving_kind: "unit",   calories: 59,  protein_g: 10,  carbs_g: 3.6, fat_g: 0.4 },
  "Aceite de oliva" => { serving_kind: "volume", calories: 884, protein_g: 0,   carbs_g: 0,   fat_g: 100 },
  "Avena"           => {}
}
foods.each do |name, attrs|
  user.foods.find_or_create_by!(name: name) { |food| food.assign_attributes(attrs) }
end

# A day of meals — only when today is empty, so re-running is a no-op. Items link
# to the catalog foods above, which snapshots their values onto each item.
meals = [
  { title: "Desayuno", meal_type: "breakfast", items: [ "Avena", "Yogur natural" ] },
  { title: "Comida",   meal_type: "lunch",     items: [ "Salmón fresco", "Arroz blanco" ] }
]
if user.meal_entries.for_day(Date.current).none?
  meals.each do |meal|
    entry = user.meal_entries.new(title: meal[:title], meal_type: meal[:meal_type])
    entry.eaten_at = entry.default_eaten_at(Date.current)
    entry.save!
    meal[:items].each do |food_name|
      entry.meal_items.create!(name: food_name, food: user.foods.find_by(name: food_name))
    end
  end
end

puts "Seeded #{user.email_address} — #{user.foods.count} foods, #{user.meal_entries.count} meal entries."
