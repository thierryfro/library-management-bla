# frozen_string_literal: true

module Api
  module V1
    module Auth
      class RegistrationsController < BaseController
        def create
          user = User.new(sign_up_params)
          user.role = :member
          if user.save
            render json: {
              data: {
                user: serialize_user(user),
                token: JsonWebToken.encode(user)
              }
            }, status: :created
          else
            render json: {
              errors: user.errors.map { |e|
                { code: e.type.to_s, field: e.attribute.to_s, title: e.full_message }
              }
            }, status: :unprocessable_entity
          end
        end

        private

        def sign_up_params
          params.require(:user).permit(:email, :password, :password_confirmation)
        end

        def serialize_user(user)
          { id: user.id, email: user.email, role: user.role }
        end
      end
    end
  end
end
