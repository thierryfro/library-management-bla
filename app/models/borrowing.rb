# frozen_string_literal: true

class Borrowing < ApplicationRecord
  belongs_to :user
  belongs_to :book

  scope :active, -> { where(returned_at: nil) }
  scope :returned, -> { where.not(returned_at: nil) }

  validates :borrowed_at, :due_at, presence: true
  validate :due_on_or_after_borrow, if: -> { borrowed_at.present? && due_at.present? }

  def active?
    returned_at.nil?
  end

  def overdue?(reference_time = Time.zone.now)
    active? && due_at < reference_time
  end

  private

  def due_on_or_after_borrow
    errors.add(:due_at, "must be on or after borrowed_at") if due_at < borrowed_at
  end
end
