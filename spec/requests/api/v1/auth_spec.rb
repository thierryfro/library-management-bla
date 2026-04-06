# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "returns 422 when password_confirmation does not match" do
      post "/api/v1/auth/register",
           params: {
             user: {
               email: "bad-confirm@example.com",
               password: "password123",
               password_confirmation: "different"
             }
           }.to_json,
           headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "creates a member user and returns a token" do
      post "/api/v1/auth/register",
           params: {
             user: {
               email: "new@example.com",
               password: "password123",
               password_confirmation: "password123"
             }
           }.to_json,
           headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json.dig("data", "user", "role")).to eq("member")
      expect(json.dig("data", "token")).to be_present
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, email: "login@example.com", password: "password123") }

    it "returns 401 for bad password" do
      post "/api/v1/auth/login",
           params: { user: { email: user.email, password: "wrong" } }.to_json,
           headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns token for valid credentials" do
      post "/api/v1/auth/login",
           params: { user: { email: user.email, password: "password123" } }.to_json,
           headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig("data", "token")).to be_present
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    it "returns 204" do
      delete "/api/v1/auth/logout"
      expect(response).to have_http_status(:no_content)
    end
  end
end
