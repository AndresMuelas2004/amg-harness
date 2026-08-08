module MealEntriesHelper
  # The signed-in user's catalog, as JSON for the inline reference editor
  # (client-side live matching). Only id + name are needed to search and link.
  def food_catalog_json
    Current.user.foods.by_name.map { |food| { id: food.id, name: food.name } }.to_json
  end

  # The meal title with its inline references wrapped in blue `.ref` spans, using
  # each linked item's text_start/text_length. Server-rendered read view — works
  # with JS off; the form's live overlay mirrors it. Malformed spans (overlapping
  # or out of range) are skipped so a bad position never breaks the title.
  def highlighted_title(meal_entry)
    title = meal_entry.title.to_s
    refs = meal_entry.meal_items.select do |item|
      item.text_start.present? && item.text_length.to_i.positive?
    end.sort_by(&:text_start)

    return title if refs.empty?

    parts = []
    cursor = 0
    refs.each do |ref|
      start = ref.text_start
      stop = [ start + ref.text_length, title.length ].min
      next if start < cursor || start >= title.length

      parts << title[cursor...start]
      parts << tag.span(title[start...stop], class: "ref")
      cursor = stop
    end
    parts << title[cursor..]
    safe_join(parts)
  end
end
