# frozen_string_literal: true

module Api
  module V1
    class BaseController < ApplicationController
      include Pundit::Authorization

      rescue_from Pundit::NotAuthorizedError, with: :forbidden
      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

      private

      def forbidden(_exception)
        render json: {
          errors: [{ code: "forbidden", title: "You are not authorized to perform this action" }]
        }, status: :forbidden
      end

      def record_not_found(_exception)
        render json: {
          errors: [{ code: "not_found", title: "Resource not found" }]
        }, status: :not_found
      end
    end
  end
end
