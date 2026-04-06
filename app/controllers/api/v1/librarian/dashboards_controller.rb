# frozen_string_literal: true

module Api
  module V1
    module Librarian
      class DashboardsController < AuthenticatedController
        def show
          authorize :dashboard, :librarian?, policy_class: DashboardPolicy
          render json: { data: Library::LibrarianDashboard.call }
        end
      end
    end
  end
end
