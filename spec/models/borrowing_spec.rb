# frozen_string_literal: true

require "rails_helper"

RSpec.describe Borrowing, type: :model do
  it "rejects due_at before borrowed_at" do
    b = build(:borrowing, borrowed_at: Time.zone.now, due_at: 1.day.ago)
    expect(b).not_to be_valid
  end

  it "knows overdue for active loans" do
    b = create(:borrowing, borrowed_at: 3.weeks.ago, due_at: 1.week.ago)
    expect(b.overdue?).to be true
    b.update!(returned_at: Time.zone.now)
    expect(b.overdue?).to be false
  end
end
