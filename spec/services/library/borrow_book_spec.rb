# frozen_string_literal: true

require "rails_helper"

RSpec.describe Library::BorrowBook do
  let(:member) { create(:user) }
  let(:librarian) { create(:user, :librarian) }
  let(:book) { create(:book, total_copies: 1) }

  it "creates a borrowing with due_at two weeks after borrowed_at" do
    result = described_class.call(user: member, book: book)
    expect(result.success?).to be true
    expect(result.borrowing.due_at).to be_within(2.seconds).of(result.borrowing.borrowed_at + 2.weeks)
  end

  it "rejects duplicate active loan for same member and book" do
    described_class.call(user: member, book: book)
    result = described_class.call(user: member, book: book)
    expect(result.success?).to be false
    expect(result.error_code).to eq("already_borrowing")
  end

  it "rejects when no librarian tries to borrow" do
    result = described_class.call(user: librarian, book: create(:book, total_copies: 2))
    expect(result.success?).to be false
    expect(result.error_code).to eq("forbidden")
  end

  it "rejects when no copies left" do
    u1 = create(:user)
    u2 = create(:user)
    b = create(:book, total_copies: 1)
    described_class.call(user: u1, book: b)
    result = described_class.call(user: u2, book: b)
    expect(result.success?).to be false
    expect(result.error_code).to eq("no_copies")
  end
end
