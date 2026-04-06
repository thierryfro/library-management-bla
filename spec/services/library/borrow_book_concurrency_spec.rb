# frozen_string_literal: true

require "rails_helper"

# Threads need committed visibility; default transactional specs keep work uncommitted to other connections.
RSpec.describe Library::BorrowBook, "concurrency" do
  describe "last copy", use_transactional_tests: false do
    it "allows only one successful borrow when two members race" do
      book_id = nil
      user_one_id = nil
      user_two_id = nil

      ActiveRecord::Base.connection_pool.with_connection do
        book = Book.create!(
          title: "Race Book",
          author: "C",
          genre: "Fic",
          isbn: "978concurrenc0001",
          total_copies: 1
        )
        u1 = User.create!(
          email: "race1-#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          password_confirmation: "password123",
          role: :member
        )
        u2 = User.create!(
          email: "race2-#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          password_confirmation: "password123",
          role: :member
        )
        book_id = book.id
        user_one_id = u1.id
        user_two_id = u2.id
      end

      results = Queue.new
      threads = [user_one_id, user_two_id].map do |uid|
        Thread.new do
          ActiveRecord::Base.connection_pool.with_connection do
            user = User.find(uid)
            book = Book.find(book_id)
            results << Library::BorrowBook.call(user: user, book: book)
          end
        end
      end
      threads.each(&:join)

      successes = 2.times.map { results.pop }.count { |r| r.success? }
      expect(successes).to eq(1)
    ensure
      ActiveRecord::Base.connection_pool.with_connection do
        Borrowing.where(book_id: book_id).delete_all if book_id
        Book.where(id: book_id).delete_all if book_id
        User.where(id: [user_one_id, user_two_id].compact).delete_all if user_one_id && user_two_id
      end
    end
  end
end
