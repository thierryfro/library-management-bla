# frozen_string_literal: true

module Api
  module V1
    class BooksController < AuthenticatedController
      before_action :set_book, only: %i[show update destroy]

      def index
        authorize Book
        books = policy_scope(Book.includes(:borrowings)).search(params[:q])
        render json: { data: books.map { |b| BookSerializer.new(b).as_json } }
      end

      def show
        authorize @book
        render json: { data: BookSerializer.new(@book).as_json }
      end

      def create
        authorize Book
        book = Book.new(book_params)
        if book.save
          render json: { data: BookSerializer.new(book).as_json }, status: :created
        else
          render_validation_errors(book)
        end
      end

      def update
        authorize @book
        if @book.update(book_params)
          render json: { data: BookSerializer.new(@book).as_json }
        else
          render_validation_errors(@book)
        end
      end

      def destroy
        authorize @book
        unless @book.destroy
          return render json: {
            errors: @book.errors.map { |e|
              { code: e.type.to_s, field: e.attribute.to_s, title: e.full_message }
            }
          }, status: :unprocessable_entity
        end

        head :no_content
      end

      private

      def set_book
        @book = policy_scope(Book.includes(:borrowings)).find(params[:id])
      end

      def book_params
        params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
      end

      def render_validation_errors(record)
        render json: {
          errors: record.errors.map { |e|
            { code: e.type.to_s, field: e.attribute.to_s, title: e.full_message }
          }
        }, status: :unprocessable_entity
      end
    end
  end
end
