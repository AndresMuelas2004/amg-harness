class FoodsController < ApplicationController
  before_action :set_food, only: %i[ edit update destroy ]

  def index
    @foods = Current.user.foods.by_name
  end

  def new
    @food = Current.user.foods.new
  end

  def create
    @food = Current.user.foods.new(food_params)

    if @food.save
      redirect_to foods_path, notice: t(".saved")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @food.update(food_params)
      redirect_to foods_path, notice: t(".saved")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @food.destroy
    redirect_to foods_path, notice: t(".removed")
  end

  private
    def set_food
      @food = Current.user.foods.find(params[:id])
    end

    def food_params
      params.require(:food).permit(
        :name, :brand, :description, :serving_kind,
        :calories, :protein_g, :carbs_g, :fat_g,
        :saturated_fat_g, :sugars_g, :fiber_g, :salt_g,
        photos: []
      ).then { |permitted| reject_blank_photos(permitted) }
    end

    # An empty file field submits a blank `photos` entry; assigning that to
    # `has_many_attached` would purge the stored photos. Drop the key unless real
    # files came in (so submitting the form without re-picking keeps them), and
    # cap the set at what a food keeps.
    def reject_blank_photos(permitted)
      photos = Array(permitted[:photos]).compact_blank
      if photos.any?
        permitted[:photos] = photos.first(Food::MAX_PHOTOS)
      else
        permitted.delete(:photos)
      end
      permitted
    end
end
