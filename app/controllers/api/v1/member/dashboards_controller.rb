# frozen_string_literal: true

module Api
  module V1
    module Member
      class DashboardsController < AuthenticatedController
        def show
          authorize :dashboard, :member?, policy_class: DashboardPolicy
          render json: { data: Library::MemberDashboard.new(current_user).call }
        end
      end
    end
  end
end
