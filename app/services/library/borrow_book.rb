# frozen_string_literal: true

module Library
  class BorrowBook
    Result = Struct.new(:success?, :borrowing, :error_code, :error_message, keyword_init: true)

    def self.call(user:, book:)
      new(user: user, book: book).call
    end

    def initialize(user:, book:)
      @user = user
      @book = book
    end

    def call
      return Result.new(success?: false, error_code: "forbidden", error_message: "Only members can borrow") unless @user.member?

      borrowing_record = nil
      Borrowing.transaction do
        @book.lock!
        if @user.borrowings.active.exists?(book_id: @book.id)
          return Result.new(success?: false, error_code: "already_borrowing", error_message: "Active loan already exists for this book")
        end
        if @book.available_copies <= 0
          return Result.new(success?: false, error_code: "no_copies", error_message: "No copies available")
        end

        borrowed_at = Time.zone.now
        borrowing_record = @user.borrowings.create!(
          book: @book,
          borrowed_at: borrowed_at,
          due_at: borrowed_at + 2.weeks
        )
      end
      Result.new(success?: true, borrowing: borrowing_record)
    rescue ActiveRecord::RecordNotUnique
      Result.new(success?: false, error_code: "conflict", error_message: "Could not complete borrow (duplicate active loan or concurrency conflict)")
    end
  end
end
