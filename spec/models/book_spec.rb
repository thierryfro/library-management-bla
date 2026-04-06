# frozen_string_literal: true

require "rails_helper"

RSpec.describe Book, type: :model do
  it "search matches title author genre case-insensitively" do
    create(:book, title: "Quiet Rivers", author: "Sam Lake", genre: "Nature")
    expect(described_class.search("quiet").count).to eq(1)
    expect(described_class.search("LAKE").count).to eq(1)
    expect(described_class.search("nature").count).to eq(1)
    expect(described_class.search("nope").count).to eq(0)
  end

  it "calculates available copies" do
    book = create(:book, total_copies: 2)
    create(:borrowing, book: book, user: create(:user))
    expect(book.reload.available_copies).to eq(1)
  end
end
