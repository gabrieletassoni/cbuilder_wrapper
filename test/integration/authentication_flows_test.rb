require "test_helper"

# The two real login flows, end to end, as a guard for framework upgrades (Rails 8.1): the
# browser session used by RailsAdmin, and the JWT API login used by the frontends.
class AuthenticationFlowsTest < ActionDispatch::IntegrationTest
  PASSWORD = "Sup3r-Secret-Pass!"

  setup do
    host! "localhost"
    @user = User.create!(email: "admin-flows@example.com", password: PASSWORD, password_confirmation: PASSWORD,
                         admin: true)
  end

  test "Devise session login lets the admin into RailsAdmin" do
    get "/app"
    assert_redirected_to %r{/users/sign_in}, "precondition: RailsAdmin requires a session"

    post "/users/sign_in", params: { user: { email: @user.email, password: PASSWORD } }
    assert_redirected_to %r{/app}

    get "/app"
    assert_response :success
  end

  test "Devise session login rejects a wrong password" do
    post "/users/sign_in", params: { user: { email: @user.email, password: "wrong" } }
    assert_response :unauthorized

    get "/app"
    assert_redirected_to %r{/users/sign_in}
  end

  test "POST /api/v2/authenticate with valid credentials returns the user and a JWT" do
    post "/api/v2/authenticate", params: { auth: { email: @user.email, password: PASSWORD } }, as: :json
    assert_response :success
    assert_equal @user.email, response.parsed_body["email"]
    token = response.headers["Token"]
    assert token.present?, "expected a Token header"

    get "/api/v2/users/#{@user.id}", headers: { "Authorization" => "Bearer #{token}" }
    assert_response :success
  end
end
