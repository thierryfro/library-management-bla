# frozen_string_literal: true

module Api
  module V1
    class AuthenticatedController < BaseController
      before_action :authenticate_with_jwt!

      after_action :verify_authorized, if: -> { @current_user.present? }
      after_action :verify_policy_scoped, if: lambda {
        @current_user.present? && request.get? && action_name == "index"
      }

      private

      def authenticate_with_jwt!
        payload = JsonWebToken.decode(bearer_token)
        @current_user = User.find_by(id: payload&.dig(:user_id))
        return if @current_user

        render json: {
          errors: [{ code: "unauthorized", title: "Invalid or missing bearer token" }]
        }, status: :unauthorized
      end

      def bearer_token
        request.headers.fetch("Authorization", "").split.last
      end

      def current_user
        @current_user
      end

      def pundit_user
        current_user
      end
    end
  end
end
