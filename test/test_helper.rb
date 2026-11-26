ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Password shared by every user fixture
    FIXTURE_PASSWORD = "senha123"
  end
end

module ActionDispatch
  class IntegrationTest
    # Provides sign_in / sign_out helpers for Devise
    include Devise::Test::IntegrationHelpers
  end
end
