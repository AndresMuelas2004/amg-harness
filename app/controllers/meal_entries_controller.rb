class MealEntriesController < ApplicationController
  before_action :set_meal_entry, only: %i[ show update destroy ]

  # Quick-add from the diary: a title (+ optional type) creates the entry on the
  # shown day. Foods and the note are added afterwards on the entry surface.
  def create
    date = parse_date(params[:date])
    @meal_entry = Current.user.meal_entries.new(meal_entry_params)
    @meal_entry.eaten_at ||= @meal_entry.default_eaten_at(date)

    if @meal_entry.save
      redirect_to day_of(@meal_entry), notice: t(".saved")
    else
      redirect_to diary_path(date: date), alert: t(".invalid")
    end
  end

  def show
  end

  def update
    if @meal_entry.update(meal_entry_params)
      redirect_to day_of(@meal_entry), notice: t(".saved")
    else
      render :show, status: :unprocessable_entity
    end
  end

  def destroy
    @meal_entry.destroy
    redirect_to day_of(@meal_entry), notice: t(".removed")
  end

  private
    def set_meal_entry
      @meal_entry = Current.user.meal_entries.find(params[:id])
    end

    # Saving/deleting a meal returns to its day in the diary.
    def day_of(entry)
      diary_path(date: entry.eaten_at.to_date)
    end

    def meal_entry_params
      params.require(:meal_entry).permit(
        :title, :meal_type, :description,
        meal_items_attributes: %i[ id name food_id text_start text_length _destroy ]
      )
    end
end
