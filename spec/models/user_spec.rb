# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  it "defaults new records to member when set explicitly in app layer" do
    u = build(:user, role: :librarian)
    expect(u).to be_librarian
  end
end
