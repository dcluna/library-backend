class BorrowingsController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_librarian!, only: [ :destroy ]
  before_action :set_book

  # POST /books/:book_id/borrowings
  def create
    # Check if book is available
    @book.with_lock do
      unless @book.available?
        render json: { error: "Book is not available for borrowing" }, status: :unprocessable_entity
        return
      end

      # Create the borrowing
      @borrowing = current_user.borrowings.build(
        book_id: @book.id,
        borrowed_at: Time.current
      )

      if @borrowing.save
        render json: {
                 borrowing: @borrowing,
                 book: @book,
                 message: "Book borrowed successfully"
               }, status: :created
      else
        render json: { errors: @borrowing.errors }, status: :unprocessable_entity
      end
    end
  end

  # DELETE /books/:book_id/borrowings/:id
  def destroy
    # Find the specific borrowing by ID
    @borrowing = Borrowing.find(params[:id])

    # Verify it belongs to the book
    unless @borrowing.book_id == @book.id
      render json: { error: "Borrowing does not belong to this book" }, status: :not_found
      return
    end

    # Check if the borrowing is still active (not already returned)
    if @borrowing.returned_at.present?
      render json: { error: "No active borrowing found for this book" }, status: :not_found
      return
    end

    # Mark the book as returned (soft delete - update returned_at)
    if @borrowing.update(returned_at: Time.current)
      render json: {
        borrowing: @borrowing,
        book: @book,
        message: "Book returned successfully"
      }, status: :ok
    else
      render json: { errors: @borrowing.errors }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Borrowing not found" }, status: :not_found
  end

  private

  def set_book
    @book = Book.find(params[:book_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Book not found" }, status: :not_found
  end

  def authorize_librarian!
    unless current_user&.user_type == "Librarian"
      render json: { error: "Forbidden" }, status: :forbidden
    end
  end
end
