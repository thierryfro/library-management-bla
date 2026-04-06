# frozen_string_literal: true

module Api
  module V1
    class BorrowingsController < AuthenticatedController
      before_action :set_borrowing, only: %i[show update destroy]

      def index
        authorize Borrowing
        borrowings = policy_scope(Borrowing.includes(:book, :user)).order(created_at: :desc)
        render json: {
          data: borrowings.map { |b| BorrowingSerializer.new(b).as_json }
        }
      end

      def show
        authorize @borrowing
        render json: { data: BorrowingSerializer.new(@borrowing).as_json }
      end

      def create
        authorize Borrowing
        book = Book.find(borrow_params[:book_id])
        result = Library::BorrowBook.call(user: current_user, book: book)
        if result.success?
          render json: { data: BorrowingSerializer.new(result.borrowing.reload).as_json }, status: :created
        else
          status = case result.error_code
                   when "forbidden" then :forbidden
                   when "conflict" then :unprocessable_entity
                   else :unprocessable_entity
                   end
          render json: {
            errors: [{ code: result.error_code, title: result.error_message }]
          }, status: status
        end
      end

      def update
        authorize @borrowing
        flag = params.dig(:borrowing, :returned)
        if flag.nil?
          render json: {
            errors: [{ code: "unsupported", title: "PATCH only supports returning: pass borrowing.returned=true" }]
          }, status: :unprocessable_entity
          return
        end

        unless ActiveModel::Type::Boolean.new.cast(flag)
          render json: {
            errors: [{ code: "unsupported", title: "Only returning a book is supported (returned must be true)" }]
          }, status: :unprocessable_entity
          return
        end

        result = Library::ReturnBook.call(borrowing: @borrowing, librarian: current_user)
        if result.success?
          render json: { data: BorrowingSerializer.new(result.borrowing).as_json }
        else
          st = result.error_code == "forbidden" ? :forbidden : :unprocessable_entity
          render json: {
            errors: [{ code: result.error_code, title: result.error_message }]
          }, status: st
        end
      end

      def destroy
        authorize @borrowing
      end

      private

      def set_borrowing
        @borrowing = policy_scope(Borrowing.includes(:book)).find(params[:id])
      end

      def borrow_params
        params.require(:borrowing).permit(:book_id)
      end
    end
  end
end
