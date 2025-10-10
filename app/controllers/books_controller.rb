class BooksController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show, :search ]
  before_action :authorize_librarian!, only: [ :create, :update, :destroy ]
  before_action :set_book, only: [ :show, :update, :destroy ]

  # GET /books
  def index
    unless user_signed_in?
      render json: { error: "Forbidden" }, status: :forbidden
      return
    end

    @books = Book.all
    render json: @books, status: :ok
  end

  # GET /books/:id
  def show
    unless user_signed_in?
      render json: { error: "Forbidden" }, status: :forbidden
      return
    end

    render json: @book, status: :ok
  end

  # POST /books
  def create
    @book = Book.new(book_params)

    if @book.save
      render json: @book, status: :created
    else
      render json: @book.errors, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /books/:id
  def update
    if @book.update(book_params)
      render json: @book, status: :ok
    else
      render json: @book.errors, status: :unprocessable_entity
    end
  end

  # DELETE /books/:id
  def destroy
    @book.destroy
    head :no_content
  end

  private

  def set_book
    @book = Book.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Not Found' }, status: :not_found
  end

  def authorize_librarian!
    unless current_user&.user_type == 'Librarian'
      render json: { error: 'Forbidden' }, status: :forbidden
    end
  end

  def book_params
    params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
  end
end
