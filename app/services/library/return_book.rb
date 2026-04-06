# frozen_string_literal: true

module Library
  class ReturnBook
    Result = Struct.new(:success?, :borrowing, :error_code, :error_message, keyword_init: true)

    def self.call(borrowing:, librarian:)
      new(borrowing: borrowing, librarian: librarian).call
    end

    def initialize(borrowing:, librarian:)
      @borrowing = borrowing
      @librarian = librarian
    end

    def call
      unless @librarian.librarian?
        return Result.new(success?: false, error_code: "forbidden", error_message: "Only librarians can mark returns")
      end
      if @borrowing.returned_at.present?
        return Result.new(success?: false, error_code: "already_returned", error_message: "This borrowing was already returned")
      end

      @borrowing.update!(returned_at: Time.zone.now)
      Result.new(success?: true, borrowing: @borrowing.reload)
    end
  end
end
