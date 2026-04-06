# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Dashboards", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }

  describe "GET /api/v1/librarian/dashboard" do
    it "forbids members" do
      get "/api/v1/librarian/dashboard", headers: auth_headers(member)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns aggregates" do
      book = create(:book, total_copies: 2)
      create(:borrowing, user: member, book: book, borrowed_at: 5.days.ago, due_at: Time.zone.today.middle_of_day)
      get "/api/v1/librarian/dashboard", headers: auth_headers(librarian)
      expect(response).to have_http_status(:ok)
      data = JSON.parse(response.body)["data"]
      expect(data["total_books"]).to be >= 1
      expect(data["total_borrowed_active"]).to be >= 1
    end

    it "counts due today and overdue members when time is frozen" do
      overdue_user = create(:user)
      today_user = create(:user)
      b_over = create(:book, total_copies: 2)
      b_today = create(:book, total_copies: 2)

      travel_to Time.zone.local(2026, 6, 15, 12, 0, 0) do
        create(
          :borrowing,
          user: overdue_user,
          book: b_over,
          borrowed_at: Time.zone.local(2026, 6, 1, 10, 0, 0),
          due_at: Time.zone.local(2026, 6, 14, 18, 0, 0)
        )
        create(
          :borrowing,
          user: today_user,
          book: b_today,
          borrowed_at: Time.zone.local(2026, 6, 1, 10, 0, 0),
          due_at: Time.zone.local(2026, 6, 15, 18, 0, 0)
        )

        get "/api/v1/librarian/dashboard", headers: auth_headers(librarian)
        expect(response).to have_http_status(:ok)
        data = JSON.parse(response.body)["data"]

        expect(data["due_today_count"]).to eq(1)
        expect(data["overdue_members"].length).to eq(1)
        expect(data["overdue_members"].first["email"]).to eq(overdue_user.email)
        expect(data["overdue_members"].first["overdue_borrowings"].length).to eq(1)
      end
    end
  end

  describe "GET /api/v1/member/dashboard" do
    it "forbids librarians" do
      get "/api/v1/member/dashboard", headers: auth_headers(librarian)
      expect(response).to have_http_status(:forbidden)
    end

    it "lists active loans for member" do
      book = create(:book)
      create(:borrowing, user: member, book: book)
      get "/api/v1/member/dashboard", headers: auth_headers(member)
      expect(response).to have_http_status(:ok)
      list = JSON.parse(response.body).dig("data", "active_borrowings")
      expect(list.length).to eq(1)
    end
  end
end
