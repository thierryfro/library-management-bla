# frozen_string_literal: true

module Library
  class LibrarianDashboard
    def self.call
      new.call
    end

    def call
      today = Time.zone.today
      day_range = today.all_day
      cutoff = today.beginning_of_day

      {
        total_books: Book.count,
        total_borrowed_active: Borrowing.active.count,
        due_today_count: Borrowing.active.where(due_at: day_range).count,
        overdue_members: overdue_members_payload(cutoff)
      }
    end

    private

    def overdue_members_payload(cutoff)
      Borrowing.active
        .where("borrowings.due_at < ?", cutoff)
        .includes(:user, :book)
        .order(:due_at)
        .group_by(&:user_id)
        .map do |_uid, borrowings_list|
          user = borrowings_list.first.user
          {
            user_id: user.id,
            email: user.email,
            overdue_borrowings: borrowings_list.map do |b|
              { id: b.id, book_title: b.book.title, due_at: b.due_at }
            end
          }
        end
    end
  end
end
