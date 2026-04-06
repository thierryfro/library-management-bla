# frozen_string_literal: true

require "rails_helper"

RSpec.describe Library::ReturnBook do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }
  let(:book) { create(:book, total_copies: 1) }
  let(:borrowing) { create(:borrowing, user: member, book: book) }

  it "rejects non-librarians" do
    result = described_class.call(borrowing: borrowing, librarian: member)
    expect(result.success?).to be false
    expect(result.error_code).to eq("forbidden")
    expect(borrowing.reload.returned_at).to be_nil
  end

  it "marks returned_at for librarian" do
    result = described_class.call(borrowing: borrowing, librarian: librarian)
    expect(result.success?).to be true
    expect(result.borrowing.returned_at).to be_present
  end

  it "returns already_returned on second call" do
    described_class.call(borrowing: borrowing, librarian: librarian)
    result = described_class.call(borrowing: borrowing.reload, librarian: librarian)
    expect(result.success?).to be false
    expect(result.error_code).to eq("already_returned")
  end
end
