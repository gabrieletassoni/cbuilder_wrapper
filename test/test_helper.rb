ENV["RAILS_ENV"] ||= "test"
# model_driven_api signs the JWT with SECRET_KEY_BASE (or the credentials, absent here). The
# devcontainer sets it, CI doesn't: a fixed test-only value keeps the login tests the same everywhere.
ENV["SECRET_KEY_BASE"] ||= "test-only-secret-key-base-not-used-outside-the-test-suite"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
