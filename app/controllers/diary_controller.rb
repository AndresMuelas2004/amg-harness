class DiaryController < ApplicationController
  def show
    @date = parse_date(params[:date])
    @entries = Current.user.meal_entries.for_day(@date).ordered.includes(:meal_items)
    @new_entry = Current.user.meal_entries.new
  end

  def calendar
    @month = parse_month(params[:month])
    @logged_days = Current.user.meal_entries.days_with_entries(@month)
  end
end
