ENV["RAILS_ENV"] ||= "test"
# ruby_llm's OpenRouter provider requires this key in its constructor even when
# a chat is only ever built, never sent (Food::ExtractFromPhotos' vision chat).
# CI and any checkout without config/master.key have no real key, so without
# this placeholder that construction raises ConfigurationError.
ENV["OPENROUTER_API_KEY"] ||= "test-key-never-used"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
