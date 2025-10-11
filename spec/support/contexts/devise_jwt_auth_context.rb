RSpec.shared_context "devise-jwt auth headers" do
  require 'devise/jwt/test_helpers'

  def devise_jwt_headers(user)
    Devise::JWT::TestHelpers.auth_headers({ 'Accept' => 'application/json', 'Content-Type' => 'application/json' }, user)
  end
end
