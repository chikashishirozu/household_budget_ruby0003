ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all
  end
end

class ActionDispatch::IntegrationTest
  # Logs in through the real login endpoint (fixture password: "password1234").
  def sign_in_as(user, password: "password1234")
    post session_path, params: { email_address: user.email_address, password: password }
  end
end
