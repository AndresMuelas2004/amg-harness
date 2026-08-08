module LLM
  module Tools
    class UpdateProfile < Base
      description "Update the user's profile: name, goal, sex, birth date, " \
                  "height or weight. Only provided fields change. Language, " \
                  "email and password are not editable here."
      param :name, desc: "The user's name.", required: false
      param :goal, desc: "One of: balanced, bulk (muscle gain), cut (fat loss).", required: false
      param :sex, desc: "One of: female, male, other.", required: false
      param :date_of_birth, desc: "Birth date in YYYY-MM-DD.", required: false
      param :height_cm, type: :integer, desc: "Height in centimeters.", required: false
      param :weight_kg, type: :number, desc: "Weight in kilograms.", required: false

      def execute(**changes)
        given = changes.compact
        return "Error: nothing to change — provide at least one field." if given.empty?

        if given.key?(:date_of_birth)
          born = parse_date(given[:date_of_birth])
          return invalid_date(given[:date_of_birth]) unless born

          given[:date_of_birth] = born
        end

        before = given.keys.index_with { |field| user.public_send(field) }
        return "Error: could not update the profile — #{user.errors.full_messages.to_sentence}." unless user.update(given)

        "UPDATED — profile: #{summary(given, before)}."
      end

      private

      def summary(given, before)
        given.keys.map { |field| "#{field} #{show(user.public_send(field))} (was #{show(before[field])})" }.join(", ")
      end

      def show(value)
        return "unset" if value.blank?
        return Presenters::Utils.fmt(value) if value.is_a?(Numeric)

        value.to_s
      end
    end
  end
end
