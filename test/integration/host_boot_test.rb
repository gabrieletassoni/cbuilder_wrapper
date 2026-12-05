require "test_helper"

# Guards for framework upgrades (Rails 8.1): the host only assembles ATOMs (the Thecore gems,
# cbuilder and cbuilder_<TARGET_LOCALE>), so an ATOM or a gem that no longer works with the new
# Rails shows up first when the whole app is loaded, as production does with eager_load, and
# when the public API answers.
class HostBootTest < ActionDispatch::IntegrationTest
  test "the whole application, ATOMs included, eager loads" do
    assert_nothing_raised { Rails.application.eager_load! }
  end

  test "the public version endpoint answers with the host version" do
    host! "localhost"
    get "/api/v2/info/version"

    assert_response :success
    assert_match(/\A\d+\.\d+\.\d+\z/, response.parsed_body["version"])
    assert_equal Rails.root.join("version").read.strip, response.parsed_body["version"]
  end
end
