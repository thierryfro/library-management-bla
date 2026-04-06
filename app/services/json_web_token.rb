# frozen_string_literal: true

class JsonWebToken
  EXPIRY = 24.hours

  class << self
    def encode(user)
      payload = { user_id: user.id, exp: EXPIRY.from_now.to_i }
      JWT.encode(payload, secret, "HS256")
    end

    def decode(token)
      return nil if token.blank?

      JWT.decode(token, secret, true, { algorithm: "HS256" })[0].with_indifferent_access
    rescue JWT::DecodeError, JWT::ExpiredSignature
      nil
    end

    def secret
      ENV.fetch("JWT_SECRET", Rails.application.credentials.secret_key_base)
    end
  end
end
