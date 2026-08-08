class Food
  # Deterministic cross-checks on what the vision model claims to have read.
  #
  # These are WARNINGS, never validations: real labels break Atwater through
  # rounding alone, and a Food has only ever demanded non-negative numbers. Their
  # job is the one failure a schema cannot catch — a number read confidently and
  # wrong (a misplaced decimal, a sub-row swapped with its parent). The person is
  # about to review these fields anyway; this tells them where to look.
  class ExtractionSanityCheck
    extend Callable

    # How far the Atwater estimate may sit from the printed kcal before we say
    # anything, relative to the estimate itself. Wide on purpose: rounding and
    # polyols still move it even with fibre folded into the estimate below.
    CALORIE_TOLERANCE = 0.2

    # Floor for the tolerance above, in kcal. A purely relative tolerance lets
    # a tiny estimate wave through any nearby number (10 kcal expected passes
    # a printed 30) and can't fire at all when the estimate is zero — exactly
    # when a printed calorie count above zero is the clearest kind of mismatch.
    CALORIE_FLOOR = 20.0

    def initialize(attributes)
      @attributes = attributes
    end

    def call
      [ calorie_mismatch, saturates_exceed_fat, sugars_exceed_carbs, macros_exceed_100 ].compact
    end

    private

    # Atwater: a gram of carbohydrate or protein carries ~4 kcal, a gram of fat
    # ~9, a gram of fibre ~2. If the printed energy is nowhere near that, one of
    # the values was misread.
    def calorie_mismatch
      return unless [ calories, carbs, protein, fat ].all?

      expected = (4 * carbs) + (4 * protein) + (9 * fat)
      expected += 2 * fiber if fiber

      tolerance = [ expected * CALORIE_TOLERANCE, CALORIE_FLOOR ].max
      :numbers_dont_add_up if (calories - expected).abs > tolerance
    end

    def saturates_exceed_fat
      :saturated_over_fat if saturated_fat && fat && saturated_fat > fat
    end

    def sugars_exceed_carbs
      :sugars_over_carbs if sugars && carbs && sugars > carbs
    end

    # Per 100 g/ml the macros cannot outweigh the 100 g/ml holding them.
    def macros_exceed_100
      return unless per_100?

      macros = [ fat, carbs, protein ].compact
      :exceeds_100g if macros.any? && macros.sum > 100
    end

    def per_100?
      %w[ weight volume ].include?(@attributes[:serving_kind])
    end

    def calories = @attributes[:calories]
    def fat = @attributes[:fat_g]
    def saturated_fat = @attributes[:saturated_fat_g]
    def carbs = @attributes[:carbs_g]
    def sugars = @attributes[:sugars_g]
    def fiber = @attributes[:fiber_g]
    def protein = @attributes[:protein_g]
  end
end
