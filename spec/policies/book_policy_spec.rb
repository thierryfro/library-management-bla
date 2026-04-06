# frozen_string_literal: true

require "rails_helper"

RSpec.describe BookPolicy do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }
  let(:book) { create(:book) }

  it "permits librarians to mutate books" do
    expect(described_class.new(librarian, book).create?).to be true
    expect(described_class.new(librarian, book).update?).to be true
    expect(described_class.new(librarian, book).destroy?).to be true
  end

  it "denies members book mutations" do
    expect(described_class.new(member, book).create?).to be false
    expect(described_class.new(member, book).update?).to be false
    expect(described_class.new(member, book).destroy?).to be false
  end

  it "allows any authenticated role to read the catalog" do
    expect(described_class.new(librarian, book).index?).to be true
    expect(described_class.new(member, book).show?).to be true
  end
end
