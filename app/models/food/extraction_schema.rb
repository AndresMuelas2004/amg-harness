# ruby_llm only pulls this in when something touches RubyLLM::Tool, which nothing
# here does — so ask for it directly.
require "ruby_llm/schema"

class Food
  # The shape the vision model must answer in: the fields it may fill on a Food,
  # plus its own report on how the read went. Handed to `with_schema`, so the
  # provider constrains decoding to this — we get a typed object back, never prose
  # to parse.
  #
  # Every field is nullable on purpose. "Not on this label" is a real answer, and
  # the prompt asks for null over a guess: an invented number would land in
  # someone's food diary looking exactly like a read one.
  class ExtractionSchema < RubyLLM::Schema
    # What the model may report about the photo itself. Codes, not sentences —
    # they are rendered through t("foods.extraction.issues.<code>"), so free text
    # would arrive in whatever language the model felt like and break i18n.
    ISSUE_CODES = %i[ blurry glare cropped no_table partial_columns ].freeze

    optional :name, description: "The food itself, named as it would appear in a food list. No brand, no packaging format." do
      string
    end
    optional :brand, description: "Manufacturer's brand as printed on the package." do
      string
    end
    optional :description, description: "Short clarifying note or Nutri-Score. Usually null." do
      string
    end
    optional :serving_kind, description: "What the reported numbers are per: 100 g, 100 ml, or one piece." do
      string enum: %w[ weight volume unit ]
    end

    optional :calories, description: "Energy in kcal (not kJ)." do
      number minimum: 0
    end
    optional :fat_g, description: "Fat, grams." do
      number minimum: 0
    end
    optional :saturated_fat_g, description: "Of which saturates, grams." do
      number minimum: 0
    end
    optional :carbs_g, description: "Carbohydrate, grams." do
      number minimum: 0
    end
    optional :sugars_g, description: "Of which sugars, grams." do
      number minimum: 0
    end
    optional :fiber_g, description: "Fibre, grams." do
      number minimum: 0
    end
    optional :protein_g, description: "Protein, grams." do
      number minimum: 0
    end
    optional :salt_g, description: "Salt, grams (not sodium)." do
      number minimum: 0
    end

    string :status, description: "ok when the table was read cleanly, partial when something is missing or uncertain, unreadable when no reliable data could be extracted.",
                    enum: %w[ ok partial unreadable ]
    boolean :nutrition_table_found, description: "Whether a nutrition table is visible and readable in at least one photo."
    number :confidence, description: "Overall confidence in the reported numbers.", minimum: 0, maximum: 1
    array :issues, description: "Codes for what got in the way of the read. Empty when nothing did." do
      string enum: ISSUE_CODES.map(&:to_s)
    end
  end
end
