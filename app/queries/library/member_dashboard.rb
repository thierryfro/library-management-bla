# frozen_string_literal: true

module Library
  class MemberDashboard
    def initialize(user)
      @user = user
    end

    def call
      now = Time.zone.now
      rows = @user.borrowings.active.includes(:book).order(due_at: :asc)
      {
        active_borrowings: rows.map { |b| serialize_borrowing(b, now) }
      }
    end

    private

    def serialize_borrowing(borrowing, now)
      {
        id: borrowing.id,
        book: {
          id: borrowing.book.id,
          title: borrowing.book.title,
          author: borrowing.book.author
        },
        borrowed_at: borrowing.borrowed_at,
        due_at: borrowing.due_at,
        overdue: borrowing.overdue?(now)
      }
    end
  end
end
