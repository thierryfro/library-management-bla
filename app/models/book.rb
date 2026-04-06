# frozen_string_literal: true

class Book < ApplicationRecord
  has_many :borrowings, dependent: :restrict_with_error

  validates :title, :author, :genre, :isbn, presence: true
  validates :total_copies, numericality: { only_integer: true, greater_than: 0 }
  validates :isbn, uniqueness: true

  scope :search, lambda { |term|
    next all if term.blank?

    sanitized = "%#{ActiveRecord::Base.sanitize_sql_like(term.strip)}%"
    where("title ILIKE ? OR author ILIKE ? OR genre ILIKE ?", sanitized, sanitized, sanitized)
  }

  def active_borrowings_count
    if association(:borrowings).loaded?
      borrowings.count { |b| b.returned_at.nil? }
    else
      borrowings.active.count
    end
  end

  def available_copies
    total_copies - active_borrowings_count
  end
end
