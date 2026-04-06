# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Borrowings", type: :request do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }
  let(:other_member) { create(:user) }
  let(:book) { create(:book, total_copies: 2) }

  describe "GET /api/v1/borrowings" do
    it "lists only the current member borrowings" do
      b_member = create(:book, total_copies: 2)
      b_other = create(:book, total_copies: 2)
      mine = create(:borrowing, user: member, book: b_member)
      theirs = create(:borrowing, user: other_member, book: b_other)

      get "/api/v1/borrowings", headers: auth_headers(member)
      expect(response).to have_http_status(:ok)
      ids = JSON.parse(response.body)["data"].map { |row| row["id"] }
      expect(ids).to contain_exactly(mine.id)
      expect(ids).not_to include(theirs.id)
    end

    it "lists borrowings for multiple users when librarian" do
      b1 = create(:book, total_copies: 3)
      b2 = create(:book, total_copies: 3)
      create(:borrowing, user: member, book: b1)
      create(:borrowing, user: other_member, book: b2)

      get "/api/v1/borrowings", headers: auth_headers(librarian)
      expect(response).to have_http_status(:ok)
      user_ids = JSON.parse(response.body)["data"].map { |row| row["user_id"] }.uniq
      expect(user_ids).to contain_exactly(member.id, other_member.id)
    end
  end

  describe "GET /api/v1/borrowings/:id" do
    let(:borrowing) { create(:borrowing, user: member, book: book) }

    it "returns 200 for the owning member" do
      get "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers(member)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data", "id")).to eq(borrowing.id)
    end

    it "returns 404 for another member" do
      get "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers(other_member)
      expect(response).to have_http_status(:not_found)
    end

    it "allows librarian to view any borrowing" do
      get "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers(librarian)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /api/v1/borrowings" do
    it "creates borrowing for member" do
      post "/api/v1/borrowings",
           params: { borrowing: { book_id: book.id } },
           headers: auth_headers(member),
           as: :json

      expect(response).to have_http_status(:created)
    end

    it "rejects librarian" do
      post "/api/v1/borrowings",
           params: { borrowing: { book_id: book.id } },
           headers: auth_headers(librarian),
           as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /api/v1/borrowings/:id" do
    let(:borrowing) { create(:borrowing, user: member, book: book) }

    it "allows librarian to return" do
      patch "/api/v1/borrowings/#{borrowing.id}",
            params: { borrowing: { returned: true } },
            headers: auth_headers(librarian),
            as: :json

      expect(response).to have_http_status(:ok)
      expect(borrowing.reload.returned_at).to be_present
    end

    it "rejects member returning" do
      patch "/api/v1/borrowings/#{borrowing.id}",
            params: { borrowing: { returned: true } },
            headers: auth_headers(member),
            as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "returns 422 when already returned" do
      borrowing.update!(returned_at: Time.zone.now)
      patch "/api/v1/borrowings/#{borrowing.id}",
            params: { borrowing: { returned: true } },
            headers: auth_headers(librarian),
            as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "DELETE /api/v1/borrowings/:id" do
    let(:borrowing) { create(:borrowing, user: member, book: book) }

    it "is forbidden" do
      delete "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers(librarian)
      expect(response).to have_http_status(:forbidden)
    end
  end
end
