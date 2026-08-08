# Reads the photos the person just picked and hands the food form back with its
# fields filled in.
#
# Stateless on purpose: nothing is created, nothing is attached. The photos are
# still sitting in the form's file input, so the person reviews what the model
# proposed, fixes what it got wrong, and saves through FoodsController as always.
class FoodExtractionsController < ApplicationController
  # Someone mashing "Procesar" burns a vision-model call each time; this is the
  # same shape as sessions/passwords/registrations, just answering with the
  # result banner instead of a redirect (see rate_limited.turbo_stream.erb).
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> {
    @result = Food::ExtractFromPhotos::Result.failed(:rate_limited)
    respond_to do |format|
      format.turbo_stream { render :rate_limited, status: :too_many_requests }
      # No JS: same fallback as create's own format.html, plus the reason why.
      format.html { redirect_back fallback_location: new_food_path, alert: t("foods.extraction.issues.rate_limited") }
    end
  }

  def create
    @result = photos.any? ? Food::ExtractFromPhotos.call(photos) : missing_photos
    # What was already on the form — typed by hand on `new`, or rendered from the
    # persisted food on `edit` — with whatever the read actually found laid on
    # top. Only the fields the extraction filled are overridden; everything else
    # on screen survives the round trip.
    @food = Current.user.foods.new(typed_attributes.merge(@result.attributes))

    respond_to do |format|
      format.turbo_stream
      # No JS: the file input can't be rehydrated after a POST, so there is
      # nothing to fill in — bounce back to where the form was submitted from.
      format.html { redirect_back fallback_location: new_food_path }
    end
  end

  private
    # Real image uploads only, never more than a food keeps.
    def photos
      @photos ||= Array(food_params[:photos]).select { |photo| image?(photo) }
                                              .first(Food::MAX_PHOTOS)
    end

    def image?(photo)
      photo.respond_to?(:content_type) && photo.content_type.to_s.start_with?("image/")
    end

    def missing_photos
      Food::ExtractFromPhotos::Result.failed(:no_photos)
    end

    # The typed fields carried over from the form, keyed the same way the
    # extraction itself may fill them in — so the merge in `create` overrides
    # only what was actually read. Never the photos; `photos` above handles
    # those on its own.
    def typed_attributes
      food_params.permit(*Food::ExtractFromPhotos::FIELDS).to_h.symbolize_keys.compact_blank
    end

    # A client sending `food` as anything but a hash (or not at all) has nothing
    # typed to recover — treat it as empty rather than blow up on it.
    def food_params
      params[:food].is_a?(ActionController::Parameters) ? params[:food] : ActionController::Parameters.new
    end
end
