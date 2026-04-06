# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Books", type: :request do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }
  let!(:ruby_book) { create(:book, title: "Ruby Guide", author: "Jane", genre: "Software") }

  describe "GET /api/v1/books" do
    it "requires authentication" do
      get "/api/v1/books"
      expect(response).to have_http_status(:unauthorized)
    end

    it "filters by search query" do
      get "/api/v1/books", params: { q: "ruby" }, headers: auth_headers(member)
      expect(response).to have_http_status(:ok)
      titles = JSON.parse(response.body)["data"].map { |b| b["title"] }
      expect(titles).to include("Ruby Guide")
    end
  end

  describe "GET /api/v1/books/:id" do
    it "requires authentication" do
      get "/api/v1/books/#{ruby_book.id}"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns the book for a member" do
      get "/api/v1/books/#{ruby_book.id}", headers: auth_headers(member)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)["data"]
      expect(json["id"]).to eq(ruby_book.id)
      expect(json["title"]).to eq("Ruby Guide")
    end

    it "returns the book for a librarian" do
      get "/api/v1/books/#{ruby_book.id}", headers: auth_headers(librarian)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["data"]["id"]).to eq(ruby_book.id)
    end

    it "returns 404 for unknown id" do
      get "/api/v1/books/999_999_999", headers: auth_headers(member)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/books/:id" do
    it "returns 403 for members" do
      patch "/api/v1/books/#{ruby_book.id}",
            params: { book: { title: "Hacked" } },
            headers: auth_headers(member),
            as: :json
      expect(response).to have_http_status(:forbidden)
      expect(ruby_book.reload.title).to eq("Ruby Guide")
    end

    it "updates for librarians" do
      patch "/api/v1/books/#{ruby_book.id}",
            params: { book: { title: "Ruby Guide 2e" } },
            headers: auth_headers(librarian),
            as: :json
      expect(response).to have_http_status(:ok)
      expect(ruby_book.reload.title).to eq("Ruby Guide 2e")
    end
  end

  describe "POST /api/v1/books" do
    let(:attrs) do
      {
        title: "New title",
        author: "Author",
        genre: "Fiction",
        isbn: "9781111111111",
        total_copies: 3
      }
    end

    it "returns 403 for members" do
      post "/api/v1/books", params: { book: attrs }, headers: auth_headers(member), as: :json
      expect(response).to have_http_status(:forbidden)
    end

    it "creates for librarians" do
      expect do
        post "/api/v1/books", params: { book: attrs }, headers: auth_headers(librarian), as: :json
      end.to change(Book, :count).by(1)
      expect(response).to have_http_status(:created)
    end
  end

  describe "DELETE /api/v1/books/:id" do
    it "blocks delete when active borrowings exist" do
      b = create(:book)
      create(:borrowing, book: b, user: member)
      delete "/api/v1/books/#{b.id}", headers: auth_headers(librarian)
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
