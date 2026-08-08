require "test_helper"
require "vips"

class Food::ExtractFromPhotosTest < ActiveSupport::TestCase
  # The chat is the only thing faked (same seam LLM::Turn's tests use): its `ask`
  # returns the hash a schema-constrained answer carries. No network, no key.
  # What's under test is everything after that — how a model's answer becomes a
  # Result the form can trust.

  # A full schema answer: every field present, most of them null, like the
  # provider sends it.
  BLANK_ANSWER = {
    "name" => nil, "brand" => nil, "description" => nil, "serving_kind" => nil,
    "calories" => nil, "fat_g" => nil, "saturated_fat_g" => nil, "carbs_g" => nil,
    "sugars_g" => nil, "fiber_g" => nil, "protein_g" => nil, "salt_g" => nil,
    "status" => "ok", "nutrition_table_found" => true, "confidence" => 0.9,
    "issues" => []
  }.freeze

  test "builds its own vision chat, which the model registry doesn't carry" do
    # The registry only knows the agent's text model, and the chat is built in
    # the default argument — so a vision model that can't resolve raises right
    # here, where every other test hands in its own chat and never would.
    assert_nothing_raised { Food::ExtractFromPhotos.new([ "label.png" ]) }
  end

  test "turns a clean read into the food's attributes" do
    result = extract(answer(
      name: "Yogur griego natural", brand: "Hacendado", serving_kind: "weight",
      calories: 97.0, fat_g: 5.0, saturated_fat_g: 3.4, carbs_g: 3.6,
      sugars_g: 3.6, fiber_g: 0.0, protein_g: 9.0, salt_g: 0.13
    ))

    assert_equal :ok, result.status
    assert_equal "Yogur griego natural", result.attributes[:name]
    assert_equal "weight", result.attributes[:serving_kind]
    assert_equal 5.0, result.attributes[:fat_g]
    assert_empty result.issues
  end

  test "leaves out the fields the label didn't carry" do
    # Absent, not nil: assigning a nil over a Food would blank what the person
    # already typed.
    result = extract(answer(name: "Sal marina", salt_g: 99.0, status: "partial"))

    assert_equal({ name: "Sal marina", salt_g: 99.0 }, result.attributes)
  end

  test "downgrades a confident read that never found the table" do
    result = extract(answer(name: "Galletas María", brand: "Fontaneda",
                            nutrition_table_found: false, status: "ok"))

    assert_equal :partial, result.status
  end

  test "adds its own warning when the numbers contradict each other" do
    # Fat and its sub-row swapped: 91 g of saturates inside 20 g of fat.
    result = extract(answer(
      name: "Aceite de oliva", serving_kind: "weight", status: "ok",
      calories: 180.0, fat_g: 20.0, saturated_fat_g: 91.0, carbs_g: 0.0, protein_g: 0.0
    ))

    assert_equal [ :saturated_over_fat ], result.issues
    assert_equal :partial, result.status
  end

  test "fills nothing when the model couldn't read the photos" do
    result = extract(answer(status: "unreadable", name: "Algo",
                            issues: [ "blurry" ], confidence: 0.1))

    assert_equal :unreadable, result.status
    assert_empty result.attributes
    assert_equal [ :blurry ], result.issues
  end

  test "skips the sanity check when the model already says unreadable" do
    # Fat and its sub-row contradict each other, but the model already gave up
    # on this read — cross-checking discarded values would just be confusing.
    result = extract(answer(status: "unreadable", name: "Algo",
                            fat_g: 2.0, saturated_fat_g: 5.0, issues: [ "blurry" ]))

    assert_equal [ :blurry ], result.issues
  end

  test "degrades a low-confidence ok to partial" do
    result = extract(answer(name: "Yogur griego natural", calories: 97.0, fat_g: 5.0,
                            carbs_g: 3.6, protein_g: 9.0, confidence: 0.3))

    assert_equal :partial, result.status
  end

  test "keeps a high-confidence ok as ok" do
    result = extract(answer(name: "Yogur griego natural", calories: 97.0, fat_g: 5.0,
                            carbs_g: 3.6, protein_g: 9.0, confidence: 0.9))

    assert_equal :ok, result.status
  end

  test "doesn't degrade an ok when the model reports no confidence" do
    result = extract(answer(name: "Yogur griego natural", calories: 97.0, fat_g: 5.0,
                            carbs_g: 3.6, protein_g: 9.0, confidence: nil))

    assert_equal :ok, result.status
  end

  test "drops issue codes it has no translation for" do
    result = extract(answer(status: "partial", issues: [ "blurry", "cosmic_rays" ]))

    assert_equal [ :blurry ], result.issues
  end

  test "reports the service as unavailable when the provider fails" do
    result = extract(error: RubyLLM::Error.new("boom"))

    assert_equal :unreadable, result.status
    assert_equal [ :service_unavailable ], result.issues
    assert_empty result.attributes
  end

  test "reports the service as unavailable when the read times out" do
    # ruby_llm re-raises transport failures as Faraday's own, unwrapped.
    result = extract(error: Faraday::TimeoutError.new("too slow"))

    assert_equal :unreadable, result.status
    assert_equal [ :service_unavailable ], result.issues
  end

  test "reports the service as unavailable when the answer isn't structured" do
    # Schema ignored: ruby_llm leaves the content a String when the JSON is bad.
    result = extract("Lo siento, no puedo leer esta imagen")

    assert_equal :unreadable, result.status
    assert_equal [ :service_unavailable ], result.issues
  end

  test "sends the model a processed copy of the photo, not the original" do
    chat = FakeChat.new(answer, nil)

    Food::ExtractFromPhotos.call([ Rails.root.join("test/fixtures/files/label.png") ], chat: chat)

    sent = chat.images.first
    assert_instance_of Tempfile, sent
    assert File.exist?(sent.path)
    assert_operator File.size(sent.path), :>, 0
  end

  test "shrinks a photo bigger than the limit down to it" do
    Dir.mktmpdir do |dir|
      oversized = File.join(dir, "big.png")
      Vips::Image.black(2600, 2000).write_to_file(oversized)
      chat = FakeChat.new(answer, nil)

      Food::ExtractFromPhotos.call([ oversized ], chat: chat)

      sent = Vips::Image.new_from_file(chat.images.first.path)
      assert_operator [ sent.width, sent.height ].max, :<=, Food::ExtractFromPhotos::MAX_IMAGE_SIDE
    end
  end

  private

  def answer(**overrides)
    BLANK_ANSWER.merge(overrides.transform_keys(&:to_s))
  end

  def extract(content = nil, error: nil)
    Food::ExtractFromPhotos.call([ "label.png" ], chat: FakeChat.new(content, error))
  end

  # Stands in for ruby_llm's chat: the fluent setters return self, and `ask`
  # answers with whatever the test wants the provider to have said.
  class FakeChat
    Message = Struct.new(:content, :input_tokens, :output_tokens)

    attr_reader :images

    def initialize(content, error)
      @content = content
      @error = error
    end

    def with_temperature(*) = self
    def with_schema(*) = self

    def ask(*, with:)
      @images = with
      raise @error if @error

      Message.new(@content)
    end
  end
end
