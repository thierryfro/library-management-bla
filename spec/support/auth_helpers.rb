# frozen_string_literal: true

module AuthHelpers
  def auth_headers(user)
    {
      "Authorization" => "Bearer #{JsonWebToken.encode(user)}",
      "Content-Type" => "application/json"
    }
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
