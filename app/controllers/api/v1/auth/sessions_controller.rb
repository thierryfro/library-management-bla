# frozen_string_literal: true

module Api
  module V1
    module Auth
      class SessionsController < BaseController
        def create
          creds = login_params
          user = User.find_for_database_authentication(email: creds[:email])
          if user&.valid_password?(creds[:password])
            render json: {
              data: {
                user: { id: user.id, email: user.email, role: user.role },
                token: JsonWebToken.encode(user)
              }
            }, status: :ok
          else
            render json: {
              errors: [{ code: "invalid_credentials", title: "Invalid email or password" }]
            }, status: :unauthorized
          end
        end

        def destroy
          head :no_content
        end

        private

        def login_params
          p = params.require(:user).permit(:email, :password)
          p.to_h.symbolize_keys
        end
      end
    end
  end
end
