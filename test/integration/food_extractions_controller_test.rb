require "test_helper"

class FoodExtractionsControllerTest < ActionDispatch::IntegrationTest
  # The vision call is swapped for a canned Result (it has its own unit tests in
  # test/models/food). What's under test here is the wiring: which photos reach
  # the operation, what comes back down the stream, and that nothing is saved.

  test "streams the read values into the form's fields" do
    sign_in_as users(:one)

    stub_extraction(result(attributes: { name: "Yogur griego", brand: "Hacendado", calories: 97.0 })) do
      post_photos
    end

    assert_response :success
    assert_select "turbo-stream[action=replace][target=food_fields]"
    assert_select "turbo-stream[target=food_fields] input#food_name[value=?]", "Yogur griego"
    assert_select "turbo-stream[target=food_fields] input#food_brand[value=?]", "Hacendado"
    assert_select "turbo-stream[target=food_fields] input#food_calories[value=?]", "97.0"
  end

  test "says how the read went, above the fields it filled" do
    sign_in_as users(:one)

    stub_extraction(result) { post_photos }

    assert_select "turbo-stream[action=replace][target=extraction_result]"
    assert_select "turbo-stream[target=extraction_result] .banner--notice",
                  text: I18n.t("foods.extraction.ok")
  end

  test "warns and fills nothing when the label couldn't be read" do
    sign_in_as users(:one)

    stub_extraction(result(status: :unreadable, issues: [ :blurry ])) do
      post_photos
    end

    assert_select "turbo-stream[target=extraction_result] .banner--error",
                  text: I18n.t("foods.extraction.unreadable")
    assert_match I18n.t("foods.extraction.issues.blurry"), response.body
    assert_select "turbo-stream[target=food_fields] input#food_name[value]", count: 0
  end

  test "asks for a photo instead of reading nothing" do
    sign_in_as users(:one)

    stub_extraction(result) do |received|
      post food_extraction_path, params: { food: { name: "Yogur" } }, as: :turbo_stream

      assert_empty received
      assert_match I18n.t("foods.extraction.issues.no_photos"), response.body
    end
  end

  test "banners the no-photo issue instead of claiming an unreadable label" do
    sign_in_as users(:one)

    stub_extraction(result) do |received|
      post food_extraction_path, params: { food: { name: "Yogur" } }, as: :turbo_stream

      assert_empty received
      assert_select "turbo-stream[target=extraction_result] .banner--warn",
                    text: I18n.t("foods.extraction.issues.no_photos")
      assert_select "turbo-stream[target=extraction_result] .extraction__issues", count: 0
      refute_match I18n.t("foods.extraction.unreadable"), response.body
    end
  end

  test "ignores photo params that aren't image uploads" do
    sign_in_as users(:one)

    stub_extraction(result) do |received|
      post food_extraction_path, as: :turbo_stream, params: { food: { photos: [
        fixture_file_upload("label.png", "text/plain"), "not-a-file-at-all"
      ] } }

      assert_empty received
      assert_match I18n.t("foods.extraction.issues.no_photos"), response.body
    end
  end

  test "never reads more photos than a food keeps" do
    sign_in_as users(:one)

    stub_extraction(result) do |received|
      post food_extraction_path, as: :turbo_stream, params: { food: {
        photos: Array.new(Food::MAX_PHOTOS + 2) { fixture_file_upload("label.png", "image/png") }
      } }

      assert_equal Food::MAX_PHOTOS, received.size
    end
  end

  test "keeps what was typed when the read found nothing for that field" do
    sign_in_as users(:one)

    stub_extraction(result) { post_photos(food: { name: "Mi yogur" }) }

    assert_select "turbo-stream[target=food_fields] input#food_name[value=?]", "Mi yogur"
  end

  test "the read wins over what was typed for the same field" do
    sign_in_as users(:one)

    stub_extraction(result(attributes: { name: "Yogur griego" })) do
      post_photos(food: { name: "Mi yogur" })
    end

    assert_select "turbo-stream[target=food_fields] input#food_name[value=?]", "Yogur griego"
  end

  test "typed fields the read didn't touch survive alongside what it filled" do
    sign_in_as users(:one)

    stub_extraction(result(attributes: { calories: 97.0 })) do
      post_photos(food: { description: "casera" })
    end

    assert_select "turbo-stream[target=food_fields] textarea#food_description", text: "casera"
    assert_select "turbo-stream[target=food_fields] input#food_calories[value=?]", "97.0"
  end

  test "doesn't blow up on malformed food params" do
    sign_in_as users(:one)

    post food_extraction_path, as: :turbo_stream, params: { food: "hola" }

    assert_response :success
    assert_match I18n.t("foods.extraction.issues.no_photos"), response.body
  end

  test "saves nothing — the person reviews first" do
    sign_in_as users(:one)

    assert_no_difference [ "Food.count", "ActiveStorage::Attachment.count" ] do
      stub_extraction(result(attributes: { name: "Yogur griego" })) { post_photos }
    end
  end

  test "requires authentication" do
    post food_extraction_path

    assert_redirected_to new_registration_path
  end

  private
    def post_photos(food: {})
      post food_extraction_path, as: :turbo_stream,
           params: { food: food.merge(photos: [ fixture_file_upload("label.png", "image/png") ]) }
    end

    def result(status: :ok, attributes: {}, issues: [], confidence: 0.9)
      Food::ExtractFromPhotos::Result.new(
        status: status, attributes: attributes, issues: issues, confidence: confidence
      )
    end

    # Stands in for the operation and records what it was handed, so a test can
    # check which photos got through without going near a vision model.
    def stub_extraction(canned)
      received = []
      Food::ExtractFromPhotos.define_singleton_method(:call) do |images, **|
        received.replace(Array(images))
        canned
      end

      yield received
    ensure
      Food::ExtractFromPhotos.singleton_class.send(:remove_method, :call)
    end
end
