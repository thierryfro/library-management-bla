# frozen_string_literal: true

require "rails_helper"

RSpec.describe BorrowingPolicy do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }
  let(:other) { create(:user) }
  let(:borrowing) { create(:borrowing, user: member) }

  it "allows members to create borrowings" do
    expect(described_class.new(member, Borrowing).create?).to be true
  end

  it "disallows librarians from creating borrowings via member flow" do
    expect(described_class.new(librarian, Borrowing).create?).to be false
  end

  it "scopes members to their own borrowings" do
    resolved = described_class::Scope.new(member, Borrowing.all).resolve
    expect(resolved).to contain_exactly(borrowing)
  end

  it "lets a member see own borrowing only" do
    expect(described_class.new(member, borrowing).show?).to be true
    expect(described_class.new(other, borrowing).show?).to be false
  end

  it "lets librarians see any borrowing" do
    expect(described_class.new(librarian, borrowing).show?).to be true
  end

  it "forbids destroy for everyone (business rule)" do
    expect(described_class.new(librarian, borrowing).destroy?).to be false
    expect(described_class.new(member, borrowing).destroy?).to be false
  end
end
