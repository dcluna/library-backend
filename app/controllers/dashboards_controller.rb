class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def index
    if current_user.user_type == "Librarian"
      render json: librarian_dashboard, status: :ok
    elsif current_user.user_type == "Member"
      render json: member_dashboard, status: :ok
    else
      render json: { error: "Unknown user type" }, status: :forbidden
    end
  end

  private

  def librarian_dashboard
    {
      total_books: Book.count,
      total_borrowed_books: Borrowing.active.count,
      books_due_today: (Borrowing.due_today.as_json(include: { book: {}, user: { only: :email } })),
      members_with_overdue_books: members_with_overdue_books_data
    }
  end

  def member_dashboard
    {
      active_borrowings: serialize_borrowings(current_user.borrowings.active.includes(:book)),
      returned_borrowings: serialize_borrowings(current_user.borrowings.returned.includes(:book)),
      overdue_borrowings: serialize_overdue_borrowings(current_user.borrowings.overdue.includes(:book))
    }
  end

  def members_with_overdue_books_data
    # Get all users who have overdue borrowings
    user_ids = Borrowing.overdue.select(:user_id)

    User.where(id: user_ids).includes(borrowings: :book).map do |user|
      overdue_borrowings = user.borrowings.overdue

      {
        user: {
          id: user.id,
          email: user.email,
          user_type: user.user_type
        },
        overdue_borrowings: serialize_overdue_borrowings(overdue_borrowings)
      }
    end
  end

  def serialize_borrowings(borrowings)
    borrowings.map do |borrowing|
      {
        id: borrowing.id,
        user_id: borrowing.user_id,
        book_id: borrowing.book_id,
        borrowed_at: borrowing.borrowed_at,
        due_at: borrowing.due_at,
        returned_at: borrowing.returned_at,
        book: {
          id: borrowing.book.id,
          title: borrowing.book.title,
          author: borrowing.book.author,
          genre: borrowing.book.genre,
          isbn: borrowing.book.isbn,
          total_copies: borrowing.book.total_copies
        }
      }
    end
  end

  def serialize_overdue_borrowings(borrowings)
    borrowings.map do |borrowing|
      {
        id: borrowing.id,
        user_id: borrowing.user_id,
        book_id: borrowing.book_id,
        borrowed_at: borrowing.borrowed_at,
        due_at: borrowing.due_at,
        returned_at: borrowing.returned_at,
        days_overdue: borrowing.days_overdue,
        book: {
          id: borrowing.book.id,
          title: borrowing.book.title,
          author: borrowing.book.author,
          genre: borrowing.book.genre,
          isbn: borrowing.book.isbn,
          total_copies: borrowing.book.total_copies
        }
      }
    end
  end
end
